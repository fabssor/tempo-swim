# Shared settings for the scripts in this folder. Sourced, not run.

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SERVER_DIR="$ROOT/server"
CLIENT_DIR="$ROOT/client"

# Flutter lives in ~/flutter/bin on the dev machine; protoc-gen-dart in ~/.pub-cache/bin.
export PATH="$HOME/flutter/bin:$HOME/.pub-cache/bin:$PATH"

step() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
fail() { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }

# configure_and_build <build-dir> <build-type>
# Builds the server and fails if the compiler printed a warning for our own code
# (warnings in third-party code under _deps/ are ignored). Ninja only shows output
# for files compiled in this run, so unchanged files are not re-checked.
configure_and_build() {
  local dir="$1" type="$2" log cached
  # A build folder configured at another path (e.g. after renaming the project
  # folder) cannot be reused: CMake stores absolute paths.
  cached="$(sed -n 's/^CMAKE_CACHEFILE_DIR:INTERNAL=//p' "$dir/CMakeCache.txt" 2>/dev/null || true)"
  if [[ -n "$cached" && "$cached" != "$dir" ]]; then
    step "Build folder was configured at $cached; recreating it"
    rm -rf "$dir"
  fi
  if [[ ! -f "$dir/build.ninja" ]]; then
    step "Configuring server ($type) in ${dir#"$ROOT"/} (first time downloads and builds Drogon, ~2 min)"
    cmake -S "$SERVER_DIR" -B "$dir" -G Ninja -DCMAKE_BUILD_TYPE="$type"
  fi
  step "Building server ($type)"
  log="$(mktemp)"
  cmake --build "$dir" 2>&1 | tee "$log"
  local status=${PIPESTATUS[0]}
  if [[ $status -ne 0 ]]; then rm -f "$log"; fail "server build failed"; fi
  if grep 'warning:' "$log" | grep -qv '/_deps/'; then rm -f "$log"; fail "server build printed warnings"; fi
  rm -f "$log"
}

# A free TCP port on localhost.
free_port() {
  python3 -c 'import socket; s=socket.socket(); s.bind(("127.0.0.1",0)); print(s.getsockname()[1])'
}

# wait_for_server <host:port>: waits up to 10 s for GET /api/v1/info.
wait_for_server() {
  for _ in $(seq 50); do
    curl -fsS "http://$1/api/v1/info" >/dev/null 2>&1 && return 0
    sleep 0.2
  done
  return 1
}
