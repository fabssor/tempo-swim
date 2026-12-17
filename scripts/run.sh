#!/usr/bin/env bash
# Builds the server and starts the Linux client. The client starts the
# server itself when "On this computer" is chosen, and stops it on close.
#
#   scripts/run.sh                       client (with the debug server binary)
#   scripts/run.sh --release             release builds of server and client
#   scripts/run.sh --server-only         only a standalone server (Ctrl+C stops it)
#   scripts/run.sh --server-only --port 9000 --db x.db
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

port=8080
db="$ROOT/tempo.db"
server_only=0
release=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --server-only) server_only=1 ;;
    --release) release=1 ;;
    --port) port="${2:?--port needs a value}"; shift ;;
    --db) db="$(realpath -m "${2:?--db needs a value}")"; shift ;;
    -h|--help) sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) fail "unknown argument: $1 (see --help)" ;;
  esac
  shift
done

if [[ $release -eq 1 ]]; then
  server_build="$SERVER_DIR/build-release"; type=Release; mode=release
else
  server_build="$SERVER_DIR/build"; type=Debug; mode=debug
fi

configure_and_build "$server_build" "$type"

if [[ $server_only -eq 1 ]]; then
  step "Server on port $port, database $db"
  cd "$ROOT" && exec "$server_build/tempo_server" --port "$port" --db "$db"
fi

step "Starting client ($mode)"
cd "$CLIENT_DIR" && exec flutter run -d linux "--$mode" \
  --dart-define=TEMPO_SERVER_BINARY="$server_build/tempo_server"
