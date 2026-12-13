#!/usr/bin/env bash
# Generates the Dart protobuf classes for the Flutter client.
# Requires: protoc, and protoc-gen-dart (`dart pub global activate protoc_plugin`).
# The C++ classes are generated automatically by the server's CMake build.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROTO_DIR="$ROOT/protocol/proto"
OUT_DIR="$ROOT/client/lib/src/generated"

export PATH="$HOME/.pub-cache/bin:$HOME/flutter/bin:$PATH"

rm -rf "$OUT_DIR"
mkdir -p "$OUT_DIR"
protoc --proto_path="$PROTO_DIR" --dart_out="$OUT_DIR" \
  $(cd "$PROTO_DIR" && find . -name '*.proto' | sed 's|^\./||' | sort)

echo "Dart code generated in $OUT_DIR"
