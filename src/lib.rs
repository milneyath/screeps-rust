//! A Screeps **Arena** bot written in Rust, compiled to WASM and dropped into
//! the arena/tutorial folder the game watches (see config.sh + bake.sh). Each
//! tick the game calls the `wasm_loop` export.
//!
//! This solves the first Arena tutorial ("Loop and Import"): move our first
//! creep to the first flag. The JavaScript version is:
//!
//! ```js
//! import { getObjectsByPrototype } from 'game/utils';
//! import { Creep, Flag } from 'game/prototypes';
//!
//! export function loop() {
//!     var creeps = getObjectsByPrototype(Creep);
//!     var flags = getObjectsByPrototype(Flag);
//!     creeps[0].moveTo(flags[0]);
//! }
//! ```

use log::*;
use screeps_arena::{constants::prototypes, game};
use wasm_bindgen::prelude::*;

// Only needed by the feature-gated arena strategy below; importing them
// unconditionally would warn on the (feature-less) tutorial build.
#[cfg(feature = "arena-spawn-and-swamp")]
use screeps_arena::{constants::Part, prelude::*};

mod logging;

fn setup() {
    logging::setup_logging(logging::Info);
}

// `loop` is reserved, so the export is named `wasm_loop`; javascript/main.mjs
// wraps it in the `loop` the game calls each tick.
#[wasm_bindgen(js_name = wasm_loop)]
pub fn tick() {
    let tick = game::utils::get_ticks();

    if tick == 1 {
        setup();
        info!("rust bot loaded — tutorial: move the first creep to the first flag");
    }

    // Tutorial: move our first creep to the first flag. `get_objects_by_prototype`
    // returns a Vec, so `.first()` is the safe equivalent of JS's `creeps[0]` /
    // `flags[0]`. `move_to` takes any object with x/y (a Flag has a position) as
    // a &JsValue, which `flag.as_ref()` provides.
    let creeps = game::utils::get_objects_by_prototype(prototypes::CREEP);
    let flags = game::utils::get_objects_by_prototype(prototypes::FLAG);
    if let (Some(creep), Some(flag)) = (creeps.first(), flags.first()) {
        creep.move_to(flag.as_ref(), None);
    }

    // Strategy for the Spawn & Swamp arena — only compiled in when its feature
    // is enabled. A worked example of reading and acting on game objects.
    #[cfg(feature = "arena-spawn-and-swamp")]
    {
        let mut enemy_spawn = None;
        let spawns = game::utils::get_objects_by_prototype(prototypes::STRUCTURE_SPAWN);
        warn!("spawns {}", spawns.len());
        for spawn in spawns {
            if spawn.my().unwrap_or(false) {
                spawn.spawn_creep(&[Part::Move, Part::Attack]);
            } else {
                enemy_spawn = Some(spawn);
            }
        }

        let creeps = game::utils::get_objects_by_prototype(prototypes::CREEP);
        warn!("creeps {}", creeps.len());
        for creep in creeps {
            if creep.my() {
                match &enemy_spawn {
                    Some(t) => {
                        creep.move_to(t.as_ref(), None);
                        creep.attack(t);
                    }
                    None => {}
                }
            }
        }
    }
}
