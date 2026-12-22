#!/bin/sh
# Installs the newest Anvil release on macOS or Linux: anvil, luau and the
# VS Code extension, through `anvil setup`. Anvil's releases are public, so it
# needs no sign-in:
#
#   curl -fsSL https://raw.githubusercontent.com/abidbmt/rivet-lang/main/install.sh | sh
set -eu

repo=abidbmt/rivet-lang
case "$(uname -s)" in
  Darwin) zip=anvil-macos.zip ;;
  Linux) zip=anvil-linux.zip ;;
  *) echo "install.sh is for macOS and Linux; on Windows use install.ps1" >&2; exit 1 ;;
esac

dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
curl -fsSL -o "$dir/$zip" "https://github.com/$repo/releases/latest/download/$zip"
cd "$dir"
unzip -q "$zip"
chmod +x anvil luau
./anvil setup
