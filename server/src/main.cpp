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

namespace {

struct Config {
    std::string host = "0.0.0.0";
    std::uint16_t port = 8080;
    std::string database = "tempo.db";
    std::string name = "Tempo Server";
    std::size_t threads = 2;
    bool exitOnStdinEof = false;
};

void printUsage(const char* program)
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

Config parseArgs(int argc, char** argv)
{
    Config config;
    for (int i = 1; i < argc; ++i) {
        const std::string arg = argv[i];
        auto value = [&]() -> std::string {
            if (i + 1 >= argc) {
                std::cerr << "missing value for " << arg << "\n";
                std::exit(2);
            }
            return argv[++i];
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
                printUsage(argv[0]);
                std::exit(0);
            } else {
                std::cerr << "unknown option " << arg << "\n";
                printUsage(argv[0]);
                std::exit(2);
            }
        } catch (const std::logic_error&) {
            std::cerr << "invalid value for " << arg << "\n";
            std::exit(2);
        }
    }
    return config;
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
    const auto config = parseArgs(argc, argv);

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
        .setUploadPath((std::filesystem::temp_directory_path() / "tempo-server-uploads").string());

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
