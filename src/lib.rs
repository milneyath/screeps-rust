use log::*;
use screeps_arena::{constants::prototypes, game};
use wasm_bindgen::prelude::*;

mod logging;

fn setup() {
    logging::setup_logging(logging::Info);
}

// `loop` is reserved, so the export is named `wasm_loop`; javascript/main.mjs wraps it in the `loop` the game calls each tick.
#[wasm_bindgen(js_name = wasm_loop)]
pub fn tick() {
    let tick = game::utils::get_ticks();

    if tick == 1 {
        setup();
        info!("rustyborg loaded");
    }

    let creeps = game::utils::get_objects_by_prototype(prototypes::CREEP);
    let flags = game::utils::get_objects_by_prototype(prototypes::FLAG);
    if let (Some(creep), Some(flag)) = (creeps.first(), flags.first()) {
        creep.move_to(flag.as_ref(), None);
    }
}
