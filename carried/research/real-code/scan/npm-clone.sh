#!/bin/sh
# Part of research/real-code (2026-12-13). Clones each repository of a list into a folder, as owner_name, with its full
# history but only the newest files (--filter=blob:none), and lists those that could not be cloned.
# Run as: sh npm-clone.sh npm-repos.txt /tmp/npmrepos /tmp/npmrepos-failed.txt
list=$1; dest=$2; failed=$3
mkdir -p "$dest"; : > "$failed"
grep -v '^$' "$list" | xargs -P 8 -I{} sh -c '
  d="$0/$(echo {} | sed "s|/|_|")"
  [ -d "$d/.git" ] && exit 0
  GIT_TERMINAL_PROMPT=0 timeout 600 git clone -q --filter=blob:none "https://github.com/{}" "$d" 2>/dev/null || { rm -rf "$d"; echo "failed {}" >> "$1"; }
' "$dest" "$failed"
echo "$(ls "$dest" | wc -l) cloned, $(wc -l < "$failed") failed"
