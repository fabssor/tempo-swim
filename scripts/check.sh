#!/usr/bin/env bash
# Runs every check that must pass before finishing work (see CLAUDE.md):
#   1. server builds without warnings     2. tempo_tests
#   3. flutter analyze                    4. flutter test (unit and widget)
#   5. integration tests against a temporary server with an empty database
#
#   scripts/check.sh            all checks
#   scripts/check.sh --quick    skip the integration tests
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

quick=0
for arg in "$@"; do
  case "$arg" in
    --quick) quick=1 ;;
    -h|--help) sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) fail "unknown argument: $arg (see --help)" ;;
  esac
done

step "Versions of client and server agree"
client_version="$(sed -n 's/^version: *\([0-9.]*\).*/\1/p' "$CLIENT_DIR/pubspec.yaml")"
server_version="$(sed -n 's/^project(tempo_server VERSION \([0-9.]*\).*/\1/p' "$SERVER_DIR/CMakeLists.txt")"
[[ -n "$client_version" && "$client_version" == "$server_version" ]] ||
  fail "client version ($client_version, pubspec.yaml) and server version ($server_version, server/CMakeLists.txt) differ"

configure_and_build "$SERVER_DIR/build" Debug

step "Server unit tests"
"$SERVER_DIR/build/tempo_tests"

cd "$CLIENT_DIR"
step "flutter analyze"
flutter analyze

step "flutter test"
flutter test --exclude-tags integration

if [[ $quick -eq 0 ]]; then
  step "Integration tests"
  tmp="$(mktemp -d)"
  port="$(free_port)"
  "$SERVER_DIR/build/tempo_server" --host 127.0.0.1 --port "$port" \
      --db "$tmp/test.db" --name "check.sh" >"$tmp/server.log" 2>&1 &
  server_pid=$!
  trap 'kill $server_pid 2>/dev/null; wait $server_pid 2>/dev/null; rm -rf "$tmp"' EXIT
  wait_for_server "127.0.0.1:$port" || { cat "$tmp/server.log"; fail "test server did not start"; }
  TEMPO_SERVER="127.0.0.1:$port" TEMPO_SERVER_BINARY="$SERVER_DIR/build/tempo_server" \
    flutter test --tags integration
fi

printf '\n\033[1;32mAll checks passed.\033[0m\n'
