# arenaborg build config — sourced by ./bake.sh
#
# This is a plain shell file: KEY="value", no spaces around the `=`.

# Where Screeps Arena watches for your bot's code. Point this at the
# tutorial/arena folder. Convert your Windows path to a WSL /mnt path, e.g.
#   C:\Users\nmiln\ScreepsArena\tutorial-loop_and_import
# becomes:
DEST="/mnt/c/Users/nmiln/ScreepsArena/tutorial-loop_and_import"

# Cargo feature for the arena you're playing. Leave EMPTY for tutorials.
# For the competitive arenas, set one of:
#   arena-capture-the-flag | arena-spawn-and-swamp | arena-collect-and-control
FEATURES=""

# Build profile: "release" (optimised, slower compile) or "dev" (faster).
PROFILE="release"
