#!/bin/sh
# Builds Anvil for Windows, macOS and Linux on one Linux machine, into out/:
# anvil-windows.zip, anvil-macos.zip and anvil-linux.zip, each holding anvil,
# luau and the VS Code extension carrying that anvil, as `anvil setup` and
# `anvil update` (compiler/src/update.rs) read them. Windows is built with
# MinGW, macOS (Apple silicon) with zig; only the Linux build is run here.
#
#   ANVIL_VERSION=0.2.7 ANVIL_COMMIT=<sha> sh tools/release-build.sh
#
# The release workflow builds each system on that system; this is for a
# thread that needs the zips without it, such as for the project files.
set -eu
cd "$(git rev-parse --show-toplevel)"
root=$(pwd)
: "${ANVIL_VERSION:?set ANVIL_VERSION, such as 0.2.7}"
: "${ANVIL_COMMIT:=$(git rev-parse HEAD)}"
export ANVIL_VERSION ANVIL_COMMIT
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
  say "anvil $ANVIL_VERSION for $os"
  cd "$root/compiler"
  case $os in
    windows) cargo build -q --release --target "$target" \
               --config "target.$target.linker=\"x86_64-w64-mingw32-gcc\"" ;;
    macos) cargo zigbuild -q --release --target "$target" ;;
    *) cargo build -q --release --target "$target" ;;
  esac
  bin="$root/compiler/target/$target/release/anvil$exe"

  mkdir -p "$work/$os"
  curl -fsSL -o "$work/$os/luau.zip" \
    "https://github.com/luau-lang/luau/releases/download/$luau_version/$luau_zip"
  (cd "$work/$os" && unzip -q -o luau.zip && chmod +x luau* || true)
  [ -f "$work/$os/luau$exe" ] || { echo "no luau$exe in $luau_zip" >&2; exit 1; }

  say "The extension for $vscode, carrying anvil"
  cd "$root/editors/vscode"
  [ -d node_modules ] || npm ci --silent
  rm -rf bin
  mkdir -p bin
  cp "$bin" bin/
  npm version "$ANVIL_VERSION" --no-git-tag-version --allow-same-version > /dev/null
  npm run -s build
  npx --yes vsce package --target "$vscode" --no-dependencies \
    --out "$work/$os/anvil-vscode-$vscode.vsix" > /dev/null
  git checkout -q -- package.json package-lock.json 2> /dev/null || true
  rm -rf bin

  cp "$bin" "$work/$os/"
  (cd "$work/$os" && zip -q "$out/anvil-$os.zip" "anvil$exe" "luau$exe" "anvil-vscode-$vscode.vsix")
  cp "$work/$os/anvil-vscode-$vscode.vsix" "$out/"
done

say "The Linux build makes a place, formats a game and runs a new game's tests"
cd "$work/linux"
./anvil --version
./anvil --version | grep -q "anvil $ANVIL_VERSION"
./anvil place "$root/examples/hello" > /dev/null
./anvil fmt "$root/examples/beacons"
git -C "$root" diff --exit-code examples/beacons
./anvil new "$work/my-game" > /dev/null
grep -q "anvil = \"$ANVIL_VERSION\"" "$work/my-game/anvil.toml"
ANVIL_LUAU="$work/linux/luau" ./anvil test "$work/my-game"
./anvil place "$work/my-game" > /dev/null

say "Built"
ls -la "$out"
