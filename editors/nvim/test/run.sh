#!/bin/sh
# Runs Neovim itself, headless, with this plugin and nothing else, on a copy
# of the compiler's editor game, and checks what the owner would see. The
# checks are in check.lua.
#
# NVIM names Neovim (default `nvim`); RIVET_BIN the rivet command (default
# the compiler's debug build).
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
repo=$(cd "$here/../.." && pwd)
nvim=${NVIM:-nvim}
bin=${RIVET_BIN:-$repo/compiler/target/debug/rivet}
[ -x "$bin" ] || { echo "no rivet command at $bin: cargo build first, or set RIVET_BIN" >&2; exit 1; }
game=$(mktemp -d)
trap 'rm -rf "$game"' EXIT
cp "$repo"/compiler/tests/editor/game/*.rivet "$game"/
RIVET_GAME=$game "$nvim" --headless --clean \
  --cmd "set runtimepath^=$here" \
  --cmd "let g:rivet_path = '$bin'" \
  -c "luafile $here/test/check.lua"
