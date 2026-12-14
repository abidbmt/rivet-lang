#!/bin/sh
# Clones every repository of the collected projects (carried/research/real-code/scan: repos.txt, discord-repos.txt,
# npm-repos.txt), once each, with its whole history but without blobs over 1 MB (place files, images), so code and
# its diffs are all local. Lists those that could not be cloned.
# Run as: sh clone.sh /tmp/rc/repos   (about 1,100 repositories; 8 at a time)
dest=$1
here=$(cd "$(dirname "$0")" && pwd)
scan="$here/../../carried/research/real-code/scan"
mkdir -p "$dest"
cat "$scan/repos.txt" "$scan/discord-repos.txt" "$scan/npm-repos.txt" | grep -v '^$' |
  awk '{ k = tolower($0); if (!(k in seen)) { seen[k] = 1; print } }' > "$dest/../list.txt"
: > "$dest/../failed.txt"
xargs -P 8 -I{} sh -c '
  d="$0/$(echo {} | sed "s|/|_|")"
  [ -d "$d/.git" ] && exit 0
  GIT_TERMINAL_PROMPT=0 timeout 900 git clone -q --no-tags --filter=blob:limit=1m "https://github.com/{}" "$d" 2>/dev/null ||
    { rm -rf "$d"; echo "{}" >> "$1"; }
' "$dest" "$dest/../failed.txt" < "$dest/../list.txt"
echo "$(wc -l < "$dest/../list.txt") listed, $(ls "$dest" | wc -l) cloned, $(wc -l < "$dest/../failed.txt") failed"
