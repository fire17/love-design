#!/bin/sh
set -eu
cd "$(dirname "$0")"
LOVE="${LOVE:-lovec}"
TEMP=$(mktemp -d)
trap 'rm -rf "$TEMP"' EXIT
export BLOOD_DB="$TEMP/db" BLOOD_CACHE_DIR="$TEMP/cache" BLOOD_JOBS=2
mkdir -p build
python3 generate.py
if [ "$(uname -s)" = Darwin ]; then export BLOOD_CC="$PWD/macos-clang" MACOSX_DEPLOYMENT_TARGET=14.0; fi
"$LOVE" build taste --target wasm32-unknown --offline --release --emit cdylib -o "$PWD/build/taste.wasm"
"$LOVE" build taste --offline --release --emit staticlib -o "$PWD/build/libtaste.a"
mkdir -p ../docs ../skill/love-design/scripts
cp build/taste.wasm ../skill/love-design/scripts/taste.wasm
python3 assemble.py
