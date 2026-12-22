#!/bin/sh
# Runs Neovim itself, headless, with this plugin and nothing else, on a copy
# of the compiler's editor game, and checks what the owner would see. The
# checks are in check.lua.
#
# NVIM names Neovim (default `nvim`); ANVIL_BIN the anvil command (default
# the compiler's debug build).
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
repo=$(cd "$here/../.." && pwd)
nvim=${NVIM:-nvim}
bin=${ANVIL_BIN:-$repo/compiler/target/debug/anvil}
[ -x "$bin" ] || { echo "no anvil command at $bin: cargo build first, or set ANVIL_BIN" >&2; exit 1; }
game=$(mktemp -d)
trap 'rm -rf "$game"' EXIT
cp "$repo"/compiler/tests/editor/game/*.av "$game"/
# Studio, for :AnvilPlay: a program that writes down how it was started.
printf '#!/bin/sh\necho "$@" > "%s/.studio-opened"\n' "$game" > "$game/.studio.sh"
chmod +x "$game/.studio.sh"
ANVIL_STUDIO=$game/.studio.sh ANVIL_PLUGINS_DIR=$game/.plugins ANVIL_GAME=$game "$nvim" --headless --clean \
  --cmd "set runtimepath^=$here" \
  --cmd "let g:anvil_path = '$bin'" \
  -c "luafile $here/test/check.lua"
