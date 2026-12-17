# Tempo

Tempo (**T**imes, **E**ntries, **M**eets, **P**lacings, **O**verall ranking) is software to
organize and run swimming competitions: registration, heats and lanes, manual time entry
and live leaderboards. One server holds the data; any number of clients on the local
network connect to it and see changes live.

See [docs/requirements.md](docs/requirements.md) for the agreed scope.

## Repository layout

| Folder | Content |
|---|---|
| `protocol/` | Protobuf schema shared by server and client (`proto/tempo/v1/*.proto`) |
| `server/` | C++20 server: Drogon (HTTP + server-sent events), SQLite |
| `client/` | Flutter app (Linux and Windows desktop; web later), Riverpod for state |
| `docs/` | Requirements and design notes |

## Architecture in short

- **REST** (`/api/v1/...`) for reads and writes. Bodies are the protobuf messages in
  their proto3 JSON form.
- **Server-sent events** (`GET /api/v1/events`) push every change to all clients.
  Every change increments a global **revision**; it is the SSE event id, so a client
  that reconnects with `Last-Event-ID` gets exactly the events it missed.
- Every write is recorded in the `audit_log` table (who, when, old and new value).

| Endpoint | Description |
|---|---|
| `GET /api/v1/info` | Server name, version, instance id, current revision |
| `GET /api/v1/events` | Live event stream (`?since=<revision>` or `Last-Event-ID`) |
| `GET /api/v1/competitions` | List competitions |
| `POST /api/v1/competitions` | Create a competition |
| `GET /api/v1/competitions/{id}` | Competition with its disciplines |
| `PUT /api/v1/competitions/{id}` | Update name, date, location |
| `DELETE /api/v1/competitions/{id}` | Delete a competition and everything in it |
| `PUT /api/v1/competitions/{id}/age-groups` | Replace the age groups |
| `POST /api/v1/competitions/{id}/disciplines` | Add a discipline (appended to the running order) |
| `PUT /api/v1/competitions/{id}/discipline-order` | Set the running order |
| `PUT /api/v1/disciplines/{id}` | Update a discipline (distance/stroke fixed while participants are registered) |
| `DELETE /api/v1/disciplines/{id}` | Delete a discipline (rejected while participants are registered) |
| `GET /api/v1/competitions/{id}/clubs` | List clubs |
| `POST /api/v1/competitions/{id}/clubs` | Create a club |
| `PUT /api/v1/clubs/{id}` | Rename a club |
| `DELETE /api/v1/clubs/{id}` | Delete a club (rejected while it has participants) |
| `GET /api/v1/competitions/{id}/participants` | List participants with their registrations |
| `POST /api/v1/competitions/{id}/participants` | Create a participant (optionally registered right away) |
| `PUT /api/v1/participants/{id}` | Update personal data |
| `DELETE /api/v1/participants/{id}` | Delete a participant and their registrations |
| `PUT /api/v1/participants/{id}/disciplines` | Set the disciplines a participant is registered for |
| `POST /api/v1/competitions/{id}/participant-import` | Copy participants from another competition |
| `GET /api/v1/competitions/{id}/heats` | Heats and lanes of every discipline |
| `POST /api/v1/disciplines/{id}/heats/seed` | Replace the discipline's heats with a random seeding per category |
| `PUT /api/v1/disciplines/{id}/heats` | Replace the discipline's heats (manual editing; empty list clears) |
| `GET /api/v1/competitions/{id}/results` | Results of every discipline |
| `PUT /api/v1/disciplines/{id}/results/{participant}` | Enter or overwrite a result (time, DNS, DNF or DSQ) |
| `DELETE /api/v1/disciplines/{id}/results/{participant}` | Clear a result |

Request and response messages are defined in `protocol/proto/tempo/v1/api.proto`, events in
`events.proto`. Errors return `ErrorResponse` with code `invalid_argument` /
`invalid_json` (400), `not_found` (404) or `internal` (500).

## Start page: on this computer or connect to a server

The client never presents itself as "starting a server". The start page offers:

- **On this computer**: choose a data folder (remembered; the database is `tempo.db`
  inside it). The client starts the bundled `tempo_server` for it and stops it on close.
  *Allow other devices to connect* off: the server listens on `127.0.0.1` on a random
  free port, so only this PC can open the data. On: it listens on all interfaces on
  port 8080, and the sidebar shows the address other devices enter.
- **Connect to server**: host and port of a server elsewhere on the network.

The client looks for `tempo_server` (`.exe` on Windows) next to its executable or one
folder up (as in `dist/linux/`), or at `TEMPO_SERVER_BINARY` given via `--dart-define`.
It starts the server with `--exit-on-stdin-eof`, so the server also stops if the app
crashes.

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

### Changing the protocol

1. Edit the `.proto` files in `protocol/proto/tempo/v1/`.
2. The server regenerates its C++ code automatically on the next build.
3. Regenerate the Dart code (checked in, so client builds don't need `protoc`):

   ```bash
   dart pub global activate protoc_plugin   # once
   ./protocol/generate_dart.sh
   ```

Only add fields with new numbers; never reuse or renumber existing ones.

## Building on Windows

Not set up yet. The client builds with `flutter build windows`. For the server the
plan is CMake with protobuf and SQLite from vcpkg; Drogon is fetched by CMake as on
Linux.

## License

Copyright (C) 2026 Fabian Sorkalla

Tempo is free software: you can redistribute it and/or modify it under the terms of the
GNU Affero General Public License, version 3 only (`AGPL-3.0-only`), as published by the
Free Software Foundation. It is distributed in the hope that it will be useful, but
WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR
A PARTICULAR PURPOSE. See [LICENSE](LICENSE) for the full text.

The Barlow fonts in `client/assets/fonts/` are licensed under the SIL Open Font License,
Version 1.1 ([OFL.txt](client/assets/fonts/OFL.txt)).
