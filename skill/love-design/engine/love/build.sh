#!/bin/sh
set -eu
cd "$(dirname "$0")"
cc="${LOVE:-lovec}"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export BLOOD_DB="$tmp/db" BLOOD_CACHE_DIR="$tmp/cache" BLOOD_JOBS=3
export BLOOD_CC="$PWD/macos-clang" MACOSX_DEPLOYMENT_TARGET=14.0
"$cc" build flow --offline --target wasm32-unknown --release --emit cdylib -o "$tmp/flow.wasm"
"$cc" build flow --offline --release --emit staticlib -o "$tmp/libflow.a"
cp "$tmp/flow.wasm" "$tmp/libflow.a" ../
"$cc" build coverage --offline --target wasm32-unknown --release --emit cdylib -o "$tmp/coverage.wasm"
cp "$tmp/coverage.wasm" ../../scripts/
