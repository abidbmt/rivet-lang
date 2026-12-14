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
