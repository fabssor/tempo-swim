#!/usr/bin/env bash
# Removes build output. The next build starts from scratch (the server's first
# configure downloads and builds Drogon again, ~2 min).
#
#   scripts/clean.sh            server builds, client build, dist/, uploads/
#   scripts/clean.sh server     only server/build and server/build-release
#   scripts/clean.sh client     only the Flutter build (flutter clean)
#   scripts/clean.sh --data     also delete the local database ./tempo.db (asks first)
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

what=all
data=0
for arg in "$@"; do
  case "$arg" in
    server|client|all) what="$arg" ;;
    --data) data=1 ;;
    -h|--help) sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) fail "unknown argument: $arg (see --help)" ;;
  esac
done

remove() {
  for path in "$@"; do
    if [[ -e "$path" ]]; then
      echo "removing ${path#"$ROOT"/}"
      rm -rf "$path"
    fi
  done
}

if [[ $what != client ]]; then
  step "Cleaning server"
  remove "$SERVER_DIR"/build "$SERVER_DIR"/build-* "$SERVER_DIR/.cache"
fi

if [[ $what != server ]]; then
  step "Cleaning client"
  (cd "$CLIENT_DIR" && flutter clean >/dev/null)
  echo "flutter clean done"
fi

if [[ $what == all ]]; then
  step "Cleaning packages and server upload folder"
  remove "$ROOT/dist" "$ROOT/uploads"
fi

if [[ $data -eq 1 ]]; then
  step "Local database"
  db_files=("$ROOT"/tempo.db "$ROOT"/tempo.db-wal "$ROOT"/tempo.db-shm)
  existing=()
  for f in "${db_files[@]}"; do [[ -e "$f" ]] && existing+=("$f"); done
  if [[ ${#existing[@]} -eq 0 ]]; then
    echo "no local database"
  else
    read -r -p "Delete ${existing[*]#"$ROOT"/} (all competitions in it are lost)? [y/N] " answer
    if [[ $answer == [yY] ]]; then remove "${existing[@]}"; else echo "kept"; fi
  fi
fi

echo "Done."
