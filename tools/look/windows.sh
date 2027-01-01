#!/bin/sh
# Fetches what a game in a window needs on Windows, the drawer and our Luau, and prints where both lie, as `tools/window.py --with`
# wants them:
#
#   python3 tools/window.py examples/farm --pack farm.exe --with $(sh tools/look/windows.sh)
#
# GitHub's own Windows builds both for each change of them (`look.yml`), and a small game came up there with them. Never build them
# here: what is translated for Windows on Linux runs in Wine and crashes at its first step on a real one.
#
# `--name` prints what the files of this checkout are called there.
set -e
root=$(cd "$(dirname "$0")/../.." && pwd)
name=window-$(git -C "$root" rev-parse HEAD:tools/look | cut -c1-16)-$(git -C "$root" rev-parse HEAD:compiler/stand | cut -c1-16)-$(tr -d ' \n\r' < "$root/tools/luau-version")
[ "$1" = --name ] && echo "$name" && exit
repo=repos/abidbmt/rivet-lang/actions
to=${RIVET_WINDOWS_HOME:-$HOME/.cache/rivet-windows}/$name
if [ ! -e "$to/luau.exe" ]; then
  id=$(gh api "$repo/artifacts?name=$name" --jq '[.artifacts[] | select(.expired | not)][0].id // empty')
  if [ -z "$id" ]; then
    echo "GitHub has no $name: start look.yml on a branch with this checkout (gh api -X POST $repo/workflows/look.yml/dispatches -f ref=<branch>)" >&2
    exit 1
  fi
  mkdir -p "$to"
  gh api "$repo/artifacts/$id/zip" > "$to/built.zip"
  unzip -q -o "$to/built.zip" -d "$to"
  rm "$to/built.zip"
fi
echo "$to/look.exe $to/luau.exe"
