#include "api/routes.h"
#include "events/event_hub.h"
#include "storage/store.h"

#include <drogon/drogon.h>

#include <charconv>
#include <cstdlib>
#include <filesystem>
#include <iostream>
#include <random>
#include <string>
#include <thread>
#include <vector>

#ifdef _WIN32
#include <fcntl.h>
#include <io.h>
// clang-format off
#include <windows.h>
#include <shellapi.h>
// clang-format on
#endif

namespace {

// The program arguments as UTF-8. On Windows argv is in the ANSI code page, which
// breaks data folders with umlauts (C:\Users\Jürgen); the command line is taken
// as UTF-16 and converted instead. SQLite and the std::string paths expect UTF-8.
std::vector<std::string> commandLine(int argc, char** argv)
{
    std::vector<std::string> args;
#ifdef _WIN32
    (void)argc;
    (void)argv;
    int count = 0;
    wchar_t** wide = CommandLineToArgvW(GetCommandLineW(), &count);
    if (wide) {
        for (int i = 0; i < count; ++i) {
            const int size = WideCharToMultiByte(CP_UTF8, 0, wide[i], -1, nullptr, 0, nullptr, nullptr);
            std::string utf8(size > 1 ? static_cast<std::size_t>(size - 1) : 0, '\0');
            if (size > 1) {
                WideCharToMultiByte(CP_UTF8, 0, wide[i], -1, utf8.data(), size, nullptr, nullptr);
            }
            args.push_back(std::move(utf8));
        }
        LocalFree(wide);
        return args;
    }
#endif
    for (int i = 0; i < argc; ++i) {
        args.emplace_back(argv[i]);
    }
    return args;
}

struct Config {
    std::string host = "0.0.0.0";
    std::uint16_t port = 8080;
    std::string database = "tempo.db";
    std::string name = "Tempo Server";
    std::size_t threads = 2;
    bool exitOnStdinEof = false;
};

void printUsage(const std::string& program)
{
    std::cout << "Usage: " << program << " [options]\n"
              << "  --host <address>   listen address (default 0.0.0.0)\n"
              << "  --port <port>      listen port (default 8080)\n"
              << "  --db <file>        SQLite database file (default tempo.db)\n"
              << "  --name <name>      server name shown to clients\n"
              << "  --threads <n>      I/O threads (default 2)\n"
              << "  --exit-on-stdin-eof  stop when stdin is closed (used when the app starts\n"
              << "                     the server: it stops even if the app crashes)\n"
              << "  --help             show this help\n";
}

// The whole of [text] as a number from min to max; std::invalid_argument if it
// is anything else.
template <typename Number>
Number parseNumber(const std::string& text, Number min, Number max)
{
    Number number{};
    const auto* end = text.data() + text.size();
    const auto [parsed, error] = std::from_chars(text.data(), end, number);
    if (error != std::errc{} || parsed != end || number < min || number > max) {
        throw std::invalid_argument(text);
    }
    return number;
}

Config parseArgs(const std::vector<std::string>& args)
{
    Config config;
    const auto argc = static_cast<int>(args.size());
    for (int i = 1; i < argc; ++i) {
        const std::string& arg = args[static_cast<std::size_t>(i)];
        auto value = [&]() -> std::string {
            if (i + 1 >= argc) {
                std::cerr << "missing value for " << arg << "\n";
                std::exit(2);
            }
            return args[static_cast<std::size_t>(++i)];
        };
        try {
            if (arg == "--host") {
                config.host = value();
            } else if (arg == "--port") {
                config.port = parseNumber<std::uint16_t>(value(), 1, 65535);
            } else if (arg == "--db") {
                config.database = value();
            } else if (arg == "--name") {
                config.name = value();
            } else if (arg == "--threads") {
                // 0: one per CPU core.
                config.threads = parseNumber<std::size_t>(value(), 0, 256);
            } else if (arg == "--exit-on-stdin-eof") {
                config.exitOnStdinEof = true;
            } else if (arg == "--help" || arg == "-h") {
                printUsage(args[0]);
                std::exit(0);
            } else {
                std::cerr << "unknown option " << arg << "\n";
                printUsage(args[0]);
                std::exit(2);
            }
        } catch (const std::logic_error&) {
            std::cerr << "invalid value for " << arg << "\n";
            std::exit(2);
        }
    }
    return config;
}

// C++20 path::u8string() is a std::u8string; the rest of the code uses UTF-8 in std::string.
std::string utf8Path(const std::filesystem::path& path)
{
    const auto text = path.u8string();
    return {reinterpret_cast<const char*>(text.data()), text.size()};
}

std::string randomInstanceId()
{
    std::random_device rd;
    std::mt19937_64 gen(rd());
    static constexpr char kHex[] = "0123456789abcdef";
    std::string id(16, '0');
    for (auto& c : id) {
        c = kHex[gen() % 16];
    }
    return id;
}

}  // namespace

int main(int argc, char** argv)
{
#ifdef _WIN32
    // UTF-8 console output (the app reads it as UTF-8), and no CRLF translation on
    // the pipe the app uses to signal that it is gone.
    SetConsoleOutputCP(CP_UTF8);
    _setmode(_fileno(stdin), _O_BINARY);
#endif
    const auto config = parseArgs(commandLine(argc, argv));

    std::shared_ptr<tempo::storage::Store> store;
    try {
        store = std::make_shared<tempo::storage::Store>(config.database);
    } catch (const std::exception& e) {
        std::cerr << "cannot open database: " << e.what() << "\n";
        return 1;
    }

    auto hub = std::make_shared<tempo::events::EventHub>(randomInstanceId(), store->revision());
    store->setCommitListener([hub](const tempo::v1::Event& event) { hub->publish(event); });

    tempo::api::registerRoutes({config.name}, store, hub);

    auto& app = drogon::app();
    app.addListener(config.host, config.port)
        .setThreadNum(config.threads)
        .setLogLevel(trantor::Logger::kInfo)
        // Drogon creates its upload folder at startup, by default in the working
        // directory, which is the user's data folder. There are no uploads.
        .setUploadPath(utf8Path(std::filesystem::temp_directory_path() / "tempo-server-uploads"));

    // Keep SSE connections alive and detect disconnected clients.
    app.getLoop()->runEvery(15.0, [hub] { hub->heartbeat(); });

    // Close event streams while the event loops are still running.
    auto shutdown = [hub] {
        hub->closeAll();
        drogon::app().quit();
    };
    app.setTermSignalHandler(shutdown);
    app.setIntSignalHandler(shutdown);

    if (config.exitOnStdinEof) {
        // Blocks until the parent process closes the pipe or exits.
        std::thread([shutdown] {
            char buffer[256];
            while (std::cin.read(buffer, sizeof buffer) || std::cin.gcount() > 0) {
            }
            drogon::app().getLoop()->queueInLoop(shutdown);
        }).detach();
    }

    LOG_INFO << "Tempo server " << TEMPO_SERVER_VERSION << " listening on " << config.host << ":" << config.port
             << ", database " << config.database << ", revision " << store->revision();
    app.run();
    return 0;
}
