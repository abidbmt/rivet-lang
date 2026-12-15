#!/bin/sh
# Installs the newest Rivet release on macOS or Linux: rivet, luau and the
# VS Code extension, through `rivet setup`. While Rivet is private, it
# downloads with the GitHub CLI's sign-in (`gh auth login` once):
#
#   gh api -H "Accept: application/vnd.github.raw" repos/abidbmt/rivet-lang/contents/install.sh | sh
set -eu

repo=abidbmt/rivet-lang
case "$(uname -s)" in
  Darwin) zip=rivet-macos.zip ;;
  Linux) zip=rivet-linux.zip ;;
  *) echo "install.sh is for macOS and Linux; on Windows use install.ps1" >&2; exit 1 ;;
esac

dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
if command -v gh > /dev/null; then
  gh release download --repo "$repo" --pattern "$zip" --dir "$dir"
else
  curl -fsSL -o "$dir/$zip" "https://github.com/$repo/releases/latest/download/$zip"
fi
cd "$dir"
unzip -q "$zip"
chmod +x rivet luau
./rivet setup
