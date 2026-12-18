# Development

How to build, run and check Tempo. For how the pieces fit together, see
[architecture.md](architecture.md).

## Scripts (Linux)

| Script | What it does |
|---|---|
| `scripts/build.sh` | Debug build of server and client (`server` / `client` to build only one) |
| `scripts/build.sh --release` | Release builds, packaged into `dist/linux/` (`tempo_server` and `client/TEMPO`) |
| `scripts/run.sh` | Builds the server and starts the client, which starts the server itself for "On this computer" (via `--dart-define=TEMPO_SERVER_BINARY`). `--release` builds and runs release builds. `--server-only [--port N] [--db file]` runs a standalone server instead |
| `scripts/check.sh` | Every check before finishing work: server build without warnings, `tempo_tests`, `flutter analyze`, `flutter test`, and the integration tests against a temporary server. `--quick` skips the integration tests |
| `scripts/clean.sh` | Removes build output: server build folders, Flutter build and `dist/` (`server` / `client` to clean only one). `--data` also deletes the local `tempo.db` after asking |
| `protocol/generate_dart.sh` | Regenerates the Dart protobuf code |

The scripts expect Flutter in `~/flutter/bin` or on the `PATH`. If the project folder
was moved or renamed, they recreate the stale CMake build folder automatically.

## Building on Linux

Prerequisites (Ubuntu):

```bash
sudo apt install build-essential clang cmake ninja-build pkg-config git \
  libgtk-3-dev libx11-dev libxi-dev liblzma-dev protobuf-compiler libprotobuf-dev \
  libsqlite3-dev libjsoncpp-dev uuid-dev zlib1g-dev libssl-dev
```

Flutter: <https://docs.flutter.dev/get-started/install/linux>

### Server

Drogon is downloaded and built automatically on the first configure.

```bash
cd server
cmake -S . -B build -G Ninja
cmake --build build
./build/tempo_tests                    # unit tests
./build/tempo_server --port 8080 --db tempo.db
```

`tempo_server --help` lists all options.

### Client

```bash
cd client
flutter run -d linux                  # or: flutter build linux
flutter test                          # unit and widget tests
```

Integration tests against a running server:

```bash
TEMPO_SERVER=localhost:8080 flutter test test/server_integration_test.dart
```

## Changing the protocol

1. Edit the `.proto` files in `protocol/proto/tempo/v1/`.
2. The server regenerates its C++ code automatically on the next build.
3. Regenerate the Dart code (checked in, so client builds don't need `protoc`):

   ```bash
   dart pub global activate protoc_plugin   # once
   ./protocol/generate_dart.sh
   ```

Only add fields with new numbers; never reuse or renumber existing ones.

## Building on Windows

`scripts\build.ps1` (PowerShell, on Windows itself, not WSL) builds `tempo_server.exe` and the
client and packages them into `dist\windows\` (`TEMPO.exe` and `tempo_server.exe` in one
folder; the client looks for the server next to itself, `TEMPO_SERVER_BINARY` overrides).
Needs Visual Studio 2022 (C++ workload), CMake, Ninja, git and Flutter. The server's
dependencies (protobuf, sqlite3, jsoncpp, zlib, openssl) come from vcpkg with the
`x64-windows-static` triplet (so there are no extra DLLs); the script clones vcpkg to `.vcpkg`
unless `VCPKG_ROOT` is set. Drogon is fetched and built by CMake as on Linux.

Status: the Windows build is written but **untested** (no Windows machine so far); expect to fix
small things on the first run. The server takes its arguments as UTF-8 from the UTF-16 command
line, so data folders with umlauts work.

## GitHub Actions

Workflows are in `.github/workflows/` (written without being run yet; the first runs may
need fixes).

- `ci.yml`: on every push and pull request, installs the apt packages from "Building on
  Linux" and Flutter 3.50.3 (pinned in `FLUTTER_VERSION`, change it together with the
  local Flutter), then runs `scripts/check.sh`. The server build folder (Drogon) and the
  Flutter/pub caches are cached.
- `release.yml`: pushing a tag like `v1.0.0` builds client and server for Linux
  (`scripts/build.sh --release`, tar.gz) and Windows (zip with `tempo_server.exe` next to
  the client) and creates the GitHub release with both attached:

  ```bash
  git tag v1.0.0 && git push origin v1.0.0
  ```

  The Windows server step is marked TODO until the Windows server build is merged.
