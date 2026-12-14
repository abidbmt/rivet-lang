#!/bin/sh
# Every Rivet game in examples/, built into a place by `rivet place` and run in r-engine (pain 31):
# the place loaded whole (`--snapshot`), a server and its client in one process
# (`--run-context loopback`), playing for 10 seconds of the engine's own clock, with no network. `--place-id 1` stands for a published place, so that
# a game's saves reach r-engine's in-memory data stores and nothing else.
# Each game is copied to a scratch folder first, so nothing is written into examples/.
#   sh research/bench/fetch-tools.sh; sh research/bench/rivet-in-r-engine.sh > research/bench/rivet-in-r-engine.out
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
TOOLS=${TOOLS:-/tmp/rc/tools}
WORK=${WORK:-/tmp/rivet-bench/r-engine}
RIVET=${RIVET:-$ROOT/compiler/target/release/rivet}
R=$TOOLS/r-engine/r-engine
rm -rf "$WORK" && mkdir -p "$WORK"
echo "$(date -u +%F), $(nproc) cores; $($R --version 2>&1 | head -1); rivet from $(git -C "$ROOT" rev-parse --short HEAD)"
for game in "$ROOT"/examples/*/; do
  name=$(basename "$game")
  cp -r "$game" "$WORK/$name"
  rm -rf "$WORK/$name/build"
  if ! "$RIVET" place "$WORK/$name" > "$WORK/$name.build" 2>&1; then
    echo "game | $name | does not build: $(tail -1 "$WORK/$name.build")"
    continue
  fi
  cd "$WORK/$name/build" || exit 1
  unshare -n "$R" run --snapshot place.rbxl --run-context loopback \
    --mode play --seconds 10 --place-id 1 > "$WORK/$name.json" 2> "$WORK/$name.err"
  code=$?
  python3 -I - "$name" "$code" "$WORK/$name.json" "$WORK/$name.err" <<'EOF'
import json, sys
name, code, out, err = sys.argv[1:]
try:
    run = json.loads(open(out).read().strip().splitlines()[-1])
except (ValueError, IndexError):
    print(f"game | {name} | exit {code} | no summary: {open(err).read().strip()[-200:]}")
    sys.exit()
loop = run.get("loopback", {})
lines = [o for o in run.get("output", []) if "default player scripts" not in o["message"]]
said = "; ".join(f'{o["side"]} {o["kind"]}: {o["message"][:90]}' for o in lines[:3])
print(f'game | {name} | {run["status"]} | {run["errors"]} errors | {run["frames"]} frames | '
      f'{loop.get("replicated", {}).get("created", 0)} instances made | '
      f'{loop.get("replicated", {}).get("writes", 0)} writes | '
      f'{loop.get("toClient", {}).get("messages", 0)} messages to the client | '
      f'{len(lines)} lines out | {said}')
EOF
  tail -1 "$WORK/$name.err" | sed "s/^/time | $name | /"
done
# A stop planted in coin-field: two seconds in, a `spawn` block calls `error`. r-engine has to
# report it, with the Rivet lines Rivet's own stop names.
cp -r "$ROOT/examples/coin-field" "$WORK/planted" && rm -rf "$WORK/planted/build"
printf '\nspawn {\n    await task.wait(2)\n    error("planted")\n}\n' >> "$WORK/planted/main.rivet"
"$RIVET" place "$WORK/planted" > /dev/null 2>&1 || { echo "planted | does not build"; exit 1; }
cd "$WORK/planted/build" || exit 1
unshare -n "$R" run --snapshot place.rbxl --run-context loopback --mode play --seconds 10 --place-id 1 2> /dev/null \
  | tail -1 | python3 -I -c '
import json, sys
run = json.loads(sys.stdin.read())
said = [o["message"].replace("\n", " / ") for o in run["output"] if o["kind"] == "error"]
status, errors = run["status"], run["errors"]
print(f"planted | coin-field with a stop | {status} | {errors} errors | {said}")'
