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

## Android and iOS (skeleton)

`client/android` and `client/ios` exist so that the client compiles for phones. Phones and
tablets only connect to a server: the start page shows just "Connect to server"
(`canHostServerProvider` in `connection/platform_support.dart`), the scoreboard full screen
uses the system immersive mode instead of `window_manager`. Application id is
`dev.tempo.tempo_client` on Android (as on Linux; iOS bundle id `dev.tempo.tempoClient`,
underscores are not allowed there), display name "Tempo", version from `pubspec.yaml`.

- Android: needs the Android SDK (Android Studio, or the command line tools plus
  `flutter config --android-sdk`) and JDK 17. `cd client && flutter build apk --debug` (verified locally; the first run downloads
  Gradle plus NDK, CMake and an extra platform, about 3 GB and 15 minutes).
- iOS: needs a Mac with Xcode. `cd client && flutter build ios --release --no-codesign`.
  Cannot be built on Linux or Windows.
- Servers on the local network speak plain HTTP, so Android allows cleartext traffic
  (`usesCleartextTraffic`) and iOS has `NSAllowsLocalNetworking` plus a local network usage
  text in `Info.plist`; both go away once the communication is encrypted.
- `.github/workflows/build-mobile.yml` (manual, and on push to main) builds an unsigned Android
  debug APK and an unsigned iOS build. Signing (Android keystore, Apple certificates and
  profiles) and store publishing are open; the release has the Android APK (signed with the debug key, installable but not for the
  Play Store), iOS is not in `release.yml`.
- The layouts of the other pages are made for desktop windows and not yet adapted to
  phones.

### Trying the Android app on an emulator (WSL2)

Everything lives in the home folder, no root needed except for the `kvm` group:

- JDK 17 (`JAVA_HOME`), the Android command line tools and the packages `platform-tools`,
  `emulator`, `platforms/android-36`, `build-tools/36.0.0` and
  `system-images/android-36/google_apis/x86_64`, installed with
  `cmdline-tools/latest/bin/android sdk install <package>`; `flutter config --android-sdk <dir>
  --jdk-dir <jdk>`; create a device with `avdmanager create avd -n tempo_pixel -k
  "system-images;android-36;google_apis;x86_64" -d pixel_7`.
- The emulator needs `/dev/kvm`: `sudo usermod -aG kvm $USER`, then `wsl --shutdown` once.
- `emulator -avd tempo_pixel -no-window -no-audio -gpu swiftshader_indirect` (or without
  `-no-window` to see it with WSLg), then `flutter run -d emulator-5554` or
  `flutter build apk --debug` and `adb install -r build/app/outputs/flutter-apk/app-debug.apk`.
- The emulator reaches the host as `10.0.2.2`: start `tempo_server --port 8099`, enter
  `10.0.2.2` and `8099` on the start page.
- Memory: the emulator (about 2 GB) and a Gradle build at the same time can starve each other
  (the emulator then shows "System UI isn't responding"); build first, then start the emulator.

## GitHub Actions

Workflows are in `.github/workflows/` (written without being run yet; the first runs may
need fixes).

- `ci.yml`: on every push and pull request, installs the apt packages from "Building on
  Linux" and Flutter 3.50.3 (pinned in `FLUTTER_VERSION`, change it together with the
  local Flutter), then runs `scripts/check.sh`. The server build folder (Drogon) and the
  Flutter/pub caches are cached.
- `build-linux-server.yml` and `build-linux-client.yml`: the release builds for Linux
  (`scripts/build.sh --release server` / `client`) when their files change, and by hand; the
  results are workflow artifacts.
- `build-windows-server.yml` and `build-windows-client.yml`: build and test the Windows server (MSVC, vcpkg) and
  build the Windows client (`flutter build windows`) when their files change, and by hand,
  without making a release.
- `release.yml`: pushing a tag like `v1.0.0` builds client and server for Linux
  (`scripts/build.sh --release`, `tempo-1.0.0-linux-x64.tar.gz`) and Windows
  (`tempo-1.0.0-windows-x64.zip`, `tempo_server.exe` next to `TEMPO.exe`) and the Android app
  (`tempo-1.0.0-android.apk`) and creates the
  GitHub release "Tempo 1.0.0" with all three attached. Each archive unpacks into one folder named
  like the archive:

  ```bash
  git tag v1.0.0 && git push origin v1.0.0
  ```

