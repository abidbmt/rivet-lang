#!/bin/sh
# Pain 64: research/cores.md. What a Luau execution task can time of running on several cores,
# on real Roblox: research/bench/cores.luau as the task, through tools/roblox-run.py, once as it
# is and once with `--!native` at its top.
#
#     sh research/bench/cores.sh > research/bench/cores.out
set -e
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
cp "$here/cores.luau" "$T/interpreted.luau"
{ printf -- '--!native\n'; cat "$here/cores.luau"; } > "$T/native.luau"
for kind in interpreted native; do
    echo "== on Roblox, $kind"
    for try in 1 2 3; do
        out=$(python3 "$root/tools/roblox-run.py" "$T/$kind.luau" 2>&1) && break
        sleep 10
    done
    printf '%s\n' "$out" | sed -n '/^--- what the task printed ---$/,/^---$/p' | sed '1d;$d'
    printf '%s\n' "$out" | grep -q "^task COMPLETE"
done
