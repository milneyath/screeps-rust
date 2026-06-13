# arenaborg

A minimal **Screeps Arena** bot written in **Rust**, compiled to WASM and copied
into the local arena/tutorial folder the game watches. Adapted from the
[`screeps-arena-starter-rust`](https://github.com/rustyscreeps/screeps-arena-starter-rust),
with a self-contained `bake.sh` so you **don't** need the (arena-branch)
`cargo-screeps` tool — just `wasm-pack`.

Each tick the game runs `main.mjs`, which calls the Rust `wasm_loop` export. This
repo solves the first Arena tutorial ("Loop and Import") — it moves the first
creep to the first flag (`src/lib.rs`), the Rust equivalent of:

```js
import { getObjectsByPrototype } from 'game/utils';
import { Creep, Flag } from 'game/prototypes';

export function loop() {
    var creeps = getObjectsByPrototype(Creep);
    var flags = getObjectsByPrototype(Flag);
    creeps[0].moveTo(flags[0]);
}
```

## Prerequisites (one-time)

```sh
# Rust toolchain (https://rustup.rs) + the wasm target
rustup target add wasm32-unknown-unknown

# wasm-pack drives the build; wasm-opt is invoked by the release profile
cargo install wasm-pack wasm-opt
```

## Configure

Edit `config.sh` and point `DEST` at the arena folder. Convert your Windows path
to a WSL `/mnt` path — e.g.
`C:\Users\nmiln\ScreepsArena\tutorial-loop_and_import` becomes
`/mnt/c/Users/nmiln/ScreepsArena/tutorial-loop_and_import` (the default).

For a tutorial, leave `FEATURES` empty. For a competitive arena, set it to the
matching feature (e.g. `arena-spawn-and-swamp`).

## Build & copy

```sh
./bake.sh
```

This compiles the Rust to WASM and copies four files into `DEST`:

- `main.mjs` — the entry the game runs each tick
- `text-encoder-polyfill.js` — `TextEncoder`/`TextDecoder` polyfill (see below)
- `arenaborg.js` — wasm-bindgen JS glue
- `arenaborg_bg.wasm.bin` — the compiled WASM (Arena imports `.bin` files as bytes)

### The TextEncoder/TextDecoder polyfill

Arena's isolated-vm runtime has no `TextEncoder`/`TextDecoder`, but the
wasm-bindgen glue instantiates them at module-load time — without the polyfill
you get `ReferenceError: TextDecoder is not defined`. `main.mjs` imports
`text-encoder-polyfill.js` **first**, so the globals exist before the glue
evaluates. It's the same polyfill the World starter uses, vendored with its
trailing call forced onto `globalThis` (Arena ESM has no `global`/`self` and
module-scope `this` is `undefined`).

Then (re)load the arena in the Screeps Arena client. Watch the in-game console —
`hello arena! 1`, `hello arena! 2`, … means the Rust WASM is running.

## How it differs from the World bot

Screeps World uploads code modules over the API (see `rustybots/rustyborg` +
`tools/bake` + `tools/deploy`). Arena instead **reads a folder on disk**, so
`bake.sh` copies files into place rather than uploading. The `.wasm` is renamed
to `.wasm.bin` because Arena's loader imports `.bin` files as raw bytes
(`import wasm_bytes from "./arenaborg_bg.wasm.bin"`).
