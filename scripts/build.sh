#!/usr/bin/env bash
# Builds the server and/or the Linux client.
#
#   scripts/build.sh                 debug build of server and client
#   scripts/build.sh server          only the server (server/build)
#   scripts/build.sh client          only the client
#   scripts/build.sh --release       release builds, packaged into dist/linux/
#
# Release output: dist/linux/client/ (the Flutter bundle, run ./TEMPO)
# and dist/linux/tempo_server.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

release=0
what=all
for arg in "$@"; do
  case "$arg" in
    --release) release=1 ;;
    server|client|all) what="$arg" ;;
    -h|--help) sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) fail "unknown argument: $arg (see --help)" ;;
  esac
done

if [[ $release -eq 1 ]]; then
  server_build="$SERVER_DIR/build-release"; type=Release; mode=release
else
  server_build="$SERVER_DIR/build"; type=Debug; mode=debug
fi

if [[ $what != client ]]; then
  configure_and_build "$server_build" "$type"
fi

if [[ $what != server ]]; then
  step "Building client (linux, $mode)"
  (cd "$CLIENT_DIR" && flutter pub get >/dev/null && flutter build linux "--$mode")
fi

bundle="$CLIENT_DIR/build/linux/x64/$mode/bundle"

if [[ $release -eq 1 && $what == all ]]; then
  step "Packaging dist/linux"
  dist="$ROOT/dist/linux"
  rm -rf "$dist"
  mkdir -p "$dist"
  cp -r "$bundle" "$dist/client"
  cp "$server_build/tempo_server" "$dist/"
  strip "$dist/tempo_server"
  echo "Done: $dist"
else
  # "if", not "&&": a false test as the last command would make the script exit 1.
  if [[ $what != client ]]; then echo "Server: $server_build/tempo_server"; fi
  if [[ $what != server ]]; then echo "Client: $bundle/"; fi
fi
