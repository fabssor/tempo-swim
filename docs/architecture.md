# Architecture

## Repository layout

| Folder | Content |
|---|---|
| `protocol/` | Protobuf schema shared by server and client (`proto/tempo/v1/*.proto`) |
| `server/` | C++20 server: Drogon (HTTP + server-sent events), SQLite |
| `client/` | Flutter app (Linux and Windows desktop; web later), Riverpod for state |
| `docs/` | Requirements, design notes and these docs |
| `scripts/` | Build, run, check and clean scripts (see [development.md](development.md)) |

## How server and clients talk

- **REST** (`/api/v1/...`) for reads and writes. Bodies are the protobuf messages in
  their proto3 JSON form.
- **Server-sent events** (`GET /api/v1/events`) push every change to all clients.
  Every change increments a global **revision**; it is the SSE event id, so a client
  that reconnects with `Last-Event-ID` gets exactly the events it missed.
- Every write is recorded in the `audit_log` table (who, when, old and new value).

## API

| Endpoint | Description |
|---|---|
| `GET /api/v1/info` | Server name, version, instance id, current revision |
| `GET /api/v1/connections` | Number of open live connections (devices, the caller included) |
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
