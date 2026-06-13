#!/usr/bin/env bash
#
# bake.sh — compile arenaborg (Rust → WASM) and copy the deployable files into
# the Screeps Arena folder set in config.sh. This is the self-contained
# equivalent of `cargo screeps deploy`, so you don't need to install the
# (arena-branch) cargo-screeps tool — just wasm-pack.
#
# Usage:
#   ./bake.sh
#
# It produces these files in $DEST that the game loads:
#   main.mjs                 — the entry the game runs each tick
#   text-encoder-polyfill.js — TextEncoder/TextDecoder (Arena's runtime lacks them)
#   arenaborg.js             — wasm-bindgen JS glue
#   arenaborg_bg.wasm.bin    — the compiled WASM (renamed; Arena imports .bin as bytes)

set -euo pipefail

# Always run from the project dir (where this script lives), regardless of cwd.
cd "$(dirname "$0")"

# --- load config ------------------------------------------------------------
if [[ ! -f config.sh ]]; then
  echo "bake: config.sh not found next to bake.sh" >&2
  exit 1
fi
# shellcheck source=config.sh
source ./config.sh

: "${DEST:?bake: set DEST in config.sh (the arena folder to copy into)}"
PROFILE="${PROFILE:-release}"
FEATURES="${FEATURES:-}"

# Crate name comes from Cargo.toml; wasm-pack names its output after it, with
# hyphens turned into underscores.
CRATE="$(grep -m1 '^name *=' Cargo.toml | cut -d'"' -f2)"
CRATE_UND="${CRATE//-/_}"

# --- toolchain check (the usual scaffolding pain point) ---------------------
if ! command -v wasm-pack >/dev/null 2>&1; then
  echo "bake: wasm-pack not found on PATH." >&2
  echo "  Install the Rust → WASM toolchain (one-time):" >&2
  echo "    rustup target add wasm32-unknown-unknown" >&2
  echo "    cargo install wasm-pack wasm-opt" >&2
  exit 1
fi
if command -v rustup >/dev/null 2>&1 \
   && ! rustup target list --installed 2>/dev/null | grep -q wasm32-unknown-unknown; then
  echo "bake: the wasm32-unknown-unknown target is not installed." >&2
  echo "    rustup target add wasm32-unknown-unknown" >&2
  exit 1
fi

# --- build ------------------------------------------------------------------
echo "bake: building $CRATE ($PROFILE${FEATURES:+, features=$FEATURES})..."
WP_ARGS=(build --target web)
if [[ "$PROFILE" == "dev" ]]; then
  WP_ARGS+=(--dev)
else
  WP_ARGS+=(--release)
fi
# Cargo passthrough args go after `--`.
if [[ -n "$FEATURES" ]]; then
  WP_ARGS+=(-- --features "$FEATURES")
fi
wasm-pack "${WP_ARGS[@]}"

GLUE="pkg/${CRATE_UND}.js"
WASM="pkg/${CRATE_UND}_bg.wasm"
if [[ ! -f "$GLUE" || ! -f "$WASM" ]]; then
  echo "bake: wasm-pack did not produce $GLUE / $WASM" >&2
  exit 1
fi

# --- copy into the arena folder ---------------------------------------------
mkdir -p "$DEST"
cp javascript/main.mjs               "$DEST/main.mjs"
cp javascript/text-encoder-polyfill.js "$DEST/text-encoder-polyfill.js"
cp "$GLUE"                           "$DEST/${CRATE_UND}.js"
cp "$WASM"                           "$DEST/${CRATE_UND}_bg.wasm.bin"

echo "bake: copied into $DEST"
echo "  main.mjs"
echo "  text-encoder-polyfill.js"
echo "  ${CRATE_UND}.js"
echo "  ${CRATE_UND}_bg.wasm.bin"
echo "bake: done — (re)load the arena in the game to pick it up."
