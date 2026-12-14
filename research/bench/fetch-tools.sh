#!/bin/sh
# Fetches the tools research/bench/tools.py times, into $TOOLS (default /tmp/rc/tools): each tool's
# own Linux release from GitHub, at the version named, or, where there is none that runs here, a
# build of the clone in $REPOS at the commit the census read. A build fetches its crates first and
# then compiles with no network. Tools run later with no network either (tools.py).
#   sh research/bench/fetch-tools.sh
set -e
TOOLS=${TOOLS:-/tmp/rc/tools}
REPOS=${REPOS:-/tmp/rc/repos}
mkdir -p "$TOOLS"
gh=https://github.com
zip() { # name url: a release .zip, unpacked into $TOOLS/name
  [ -d "$TOOLS/$1" ] && return 0
  mkdir -p "$TOOLS/$1"
  curl -fsSL -o "$TOOLS/$1/dl.zip" "$2"
  python3 -I -c "import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])" "$TOOLS/$1/dl.zip" "$TOOLS/$1"
  rm "$TOOLS/$1/dl.zip"
  chmod +x "$TOOLS/$1"/* 2>/dev/null || true
}
txz() { # name url: a release .tar.xz
  [ -d "$TOOLS/$1" ] && return 0
  mkdir -p "$TOOLS/$1"
  curl -fsSL "$2" | tar -xJ -C "$TOOLS/$1"
}
zip rojo $gh/rojo-rbx/rojo/releases/download/v7.7.1/rojo-7.7.1-linux-x86_64.zip
zip fuse $gh/LithHash/Fuse/releases/download/v0.2.0/fuse-linux-x86_64.zip
zip larvae $gh/larvae-luau/larvae/releases/download/v0.11.0/larvae-linux-x86_64.zip
zip stylua $gh/JohnnyMorganz/StyLua/releases/download/v2.7.0/stylua-linux-x86_64.zip
zip luau-lsp $gh/JohnnyMorganz/luau-lsp/releases/download/1.71.0/luau-lsp-linux-x86_64.zip
zip selene $gh/Kampfkarren/selene/releases/download/0.33.0/selene-0.33.0-linux.zip
zip darklua $gh/seaofvoices/darklua/releases/download/v0.19.0/darklua-linux-x86_64.zip
zip lune $gh/filiptibell/lune/releases/download/v0.11.2/lune-0.11.2-linux-x86_64.zip
zip lute $gh/luau-lang/lute/releases/download/v1.0.1-nightly.20261214/lute-linux-x86_64.zip
zip pesde "$gh/daimond113/pesde/releases/download/v0.7.6%2Bregistry.0.2.4/pesde-0.7.6-linux-x86_64.zip"
zip ember $gh/ember-luau/ember/releases/download/v1.1.0/embr-linux-x86_64.zip
zip wally $gh/UpliftGames/wally/releases/download/v0.3.2/wally-v0.3.2-linux.zip
txz breathers $gh/0hirume/breathers/releases/download/v0.6.7/breathers-x86_64-unknown-linux-gnu.tar.xz
# Argon copies itself into ~/.argon/bin, adds that to PATH in ~/.bashrc and deletes the download,
# unless it runs from a folder named bin; so it is kept in one.
if [ ! -x "$TOOLS/argon/bin/argon" ]; then
  zip argon-dl $gh/argon-rbx/argon/releases/download/2.0.29/argon-2.0.29-linux-x86_64.zip
  mkdir -p "$TOOLS/argon/bin" && mv "$TOOLS/argon-dl/argon" "$TOOLS/argon/bin/argon" && rm -rf "$TOOLS/argon-dl"
fi
# instar's Linux release needs glibc 2.43; it is built from its clone, with its Luau submodule.
if [ ! -x "$TOOLS/instar/instar" ]; then
  (cd "$REPOS/instar-luau_instar" && git submodule update --init --depth 1 crates/bridge/vendor/luau &&
    cargo fetch --locked -q && CARGO_TARGET_DIR="$TOOLS/.build/instar" unshare -n cargo build --release --offline --locked -q -p instar-cli)
  mkdir -p "$TOOLS/instar" && cp "$TOOLS/.build/instar/release/instar" "$TOOLS/instar/instar"
fi
# Part 2: runtimes (runtimes.py), language servers (lsp.py), grammars (grammars.sh).
zip r-engine $gh/Anime-Vanguards/r-engine/releases/download/v0.28.0/r-engine-0.28.0-linux-x86_64.zip
zip zune-rel $gh/Scythe-Technology/zune/releases/download/v0.5.9/zune-0.5.9-linux-x86_64.zip
if [ ! -x "$TOOLS/tree-sitter/tree-sitter" ]; then
  mkdir -p "$TOOLS/tree-sitter"
  curl -fsSL $gh/tree-sitter/tree-sitter/releases/download/v0.27.3/tree-sitter-linux-x64.gz | gunzip > "$TOOLS/tree-sitter/tree-sitter"
  chmod +x "$TOOLS/tree-sitter/tree-sitter"
fi
# luau-lsp's Roblox definitions at its release, which it otherwise downloads when it starts.
[ -f "$TOOLS/defs/globalTypes.d.luau" ] || { mkdir -p "$TOOLS/defs" &&
  curl -fsSL -o "$TOOLS/defs/globalTypes.d.luau" https://raw.githubusercontent.com/JohnnyMorganz/luau-lsp/1.71.0/scripts/globalTypes.d.luau; }
# The grammar zed-luau pins, beside the one in the collection.
[ -d "$REPOS/4teapo_tree-sitter-luau" ] || { git clone -q $gh/4teapo/tree-sitter-luau "$REPOS/4teapo_tree-sitter-luau" &&
  git -C "$REPOS/4teapo_tree-sitter-luau" checkout -q 4f09f79945de3d5575b079103d86a515030c62ab; }
# Built from the clones at the commits the census read: seal, vara and Lehua (Rust), Zune (Zig 0.17.1),
# lunaut (C++). Each fetches what it needs first and then builds with no network.
BUILD=${BUILD:-/tmp/rc/build}
cargo_build() { # name clone toolchain
  [ -x "$BUILD/$1/release/$1" ] && return 0
  (cd "$REPOS/$2" && cargo "$3" fetch --locked -q && CARGO_TARGET_DIR="$BUILD/$1" unshare -n cargo "$3" build --release --offline --locked -q)
}
cargo_build seal seal-runtime_seal +nightly
cargo_build vara vara-runtime_vara +stable
cargo_build lehua thekingofspace_LehuaLang +stable
if [ ! -x "$BUILD/zune/bin/zune" ]; then
  [ -x "$TOOLS/zig/zig" ] || { mkdir -p "$TOOLS/zig" && curl -fsSL https://ziglang.org/download/0.17.1/zig-x86_64-linux-0.17.1.tar.xz | tar -xJ -C "$TOOLS/zig" --strip-components=1; }
  (cd "$REPOS/Scythe-Technology_zune" && "$TOOLS/zig/zig" build --fetch && unshare -n "$TOOLS/zig/zig" build -Doptimize=ReleaseFast --prefix "$BUILD/zune")
fi
if [ ! -x "$BUILD/lunaut/lunaut" ]; then
  (cd "$REPOS/TheExeDEV_lunaut" && git submodule update --init --depth 1 &&
    cmake -S . -B "$BUILD/lunaut" -G Ninja -DCMAKE_BUILD_TYPE=Release > /dev/null && unshare -n cmake --build "$BUILD/lunaut")
fi
# Part 3: renaming (rename.py). instar downloads Roblox's types the first time a project needs them,
# which a run with no network cannot, so they go into its cache here.
cache="${XDG_CACHE_HOME:-$HOME/.cache}/instar/roblox"
mkdir -p "$cache"
for f in metadata.json none.d.luau local.d.luau plugin.d.luau roblox.d.luau; do
  [ -f "$cache/$f" ] || curl -fsSL -o "$cache/$f" "https://instar-luau.github.io/instar/roblox/$f"
done
# Alloy at the commit the census read, built from its clone, without LTO to build sooner.
if [ ! -x "$BUILD/alloy/release/alloy" ]; then
  (cd "$REPOS/alloy-luau_alloy" && cargo fetch --locked -q &&
    CARGO_PROFILE_RELEASE_LTO=false CARGO_PROFILE_RELEASE_CODEGEN_UNITS=16 CARGO_TARGET_DIR="$BUILD/alloy" \
      unshare -n cargo build --release --offline --locked -q -p alloy-luau)
fi
