#!/bin/sh
# Builds Rivet for Windows, macOS and Linux on one Linux machine, into out/:
# rivet-windows.zip, rivet-macos.zip and rivet-linux.zip, each holding rivet,
# luau and the VS Code extension carrying that rivet, as `rivet setup` and
# `rivet update` (compiler/src/update.rs) read them. Windows is built with
# MinGW, macOS (Apple silicon) with zig; only the Linux build is run here.
#
#   RIVET_VERSION=0.2.7 RIVET_COMMIT=<sha> sh tools/release-build.sh
#
# The release workflow builds each system on that system; this is for a
# thread that needs the zips without it, such as for the project files.
set -eu
cd "$(git rev-parse --show-toplevel)"
root=$(pwd)
: "${RIVET_VERSION:?set RIVET_VERSION, such as 0.2.7}"
: "${RIVET_COMMIT:=$(git rev-parse HEAD)}"
export RIVET_VERSION RIVET_COMMIT
export CARGO_PROFILE_RELEASE_DEBUG=false CARGO_PROFILE_RELEASE_STRIP=true

say() { printf '\n== %s\n' "$*"; }
need() { command -v "$1" > /dev/null; }
sudo_() { if [ "$(id -u)" = 0 ]; then "$@"; else sudo "$@"; fi; }

say "Tools: Rust's three targets, MinGW, zig"
rustup target add x86_64-unknown-linux-gnu x86_64-pc-windows-gnu aarch64-apple-darwin > /dev/null
need x86_64-w64-mingw32-gcc || { sudo_ apt-get update -q > /dev/null; sudo_ apt-get install -y -q gcc-mingw-w64-x86-64 > /dev/null; }
need cargo-zigbuild || python3 -m pip install -q --user ziglang cargo-zigbuild 2> /dev/null \
  || python3 -m pip install -q --break-system-packages ziglang cargo-zigbuild
export PATH="$HOME/.local/bin:$PATH"

luau_version=$(cat tools/luau-version)
out="$root/out"
rm -rf "$out"
mkdir -p "$out"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# os, Rust target, Luau's zip, VS Code's target, .exe or nothing
for row in \
  "linux x86_64-unknown-linux-gnu luau-ubuntu.zip linux-x64 -" \
  "windows x86_64-pc-windows-gnu luau-windows.zip win32-x64 .exe" \
  "macos aarch64-apple-darwin luau-macos.zip darwin-arm64 -"
do
  set -- $row
  os=$1 target=$2 luau_zip=$3 vscode=$4 exe=$5
  [ "$exe" = - ] && exe=
  say "rivet $RIVET_VERSION for $os"
  cd "$root/compiler"
  case $os in
    windows) cargo build -q --release --target "$target" \
               --config "target.$target.linker=\"x86_64-w64-mingw32-gcc\"" ;;
    macos) cargo zigbuild -q --release --target "$target" ;;
    *) cargo build -q --release --target "$target" ;;
  esac
  bin="$root/compiler/target/$target/release/rivet$exe"

  mkdir -p "$work/$os"
  curl -fsSL -o "$work/$os/luau.zip" \
    "https://github.com/luau-lang/luau/releases/download/$luau_version/$luau_zip"
  (cd "$work/$os" && unzip -q -o luau.zip && chmod +x luau* || true)
  [ -f "$work/$os/luau$exe" ] || { echo "no luau$exe in $luau_zip" >&2; exit 1; }

  say "The extension for $vscode, carrying rivet"
  cd "$root/editors/vscode"
  [ -d node_modules ] || npm ci --silent
  rm -rf bin
  mkdir -p bin
  cp "$bin" bin/
  npm version "$RIVET_VERSION" --no-git-tag-version --allow-same-version > /dev/null
  npm run -s build
  npx --yes vsce package --target "$vscode" --no-dependencies \
    --out "$work/$os/rivet-vscode-$vscode.vsix" > /dev/null
  git checkout -q -- package.json package-lock.json 2> /dev/null || true
  rm -rf bin

  cp "$bin" "$work/$os/"
  (cd "$work/$os" && zip -q "$out/rivet-$os.zip" "rivet$exe" "luau$exe" "rivet-vscode-$vscode.vsix")
  cp "$work/$os/rivet-vscode-$vscode.vsix" "$out/"
done

say "The Linux build makes a place, formats a game and runs a new game's tests"
cd "$work/linux"
./rivet --version
./rivet --version | grep -q "rivet $RIVET_VERSION"
./rivet place "$root/examples/hello" > /dev/null
./rivet fmt "$root/examples/beacons"
git -C "$root" diff --exit-code examples/beacons
./rivet new "$work/my-game" > /dev/null
grep -q "rivet = \"$RIVET_VERSION\"" "$work/my-game/rivet.toml"
RIVET_LUAU="$work/linux/luau" ./rivet test "$work/my-game"
./rivet place "$work/my-game" > /dev/null

say "Built"
ls -la "$out"
