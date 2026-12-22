#!/bin/sh
# Pain 53, web services: every library in the collection that makes a game's web requests, by hand
# and Rivet (web.rivet, at -O1), each a file in web/ (web/ts/src/ for the roblox-ts ones, compiled
# by roblox-ts 3.0.0), run by web.luau against web/standin.luau's service off Roblox, interpreted
# (-O2) and native (--codegen -O2), and with ROBLOX=1 its costs on Roblox, in two Luau execution tasks,
# where JSON is Roblox's own and no request leaves the task. First, what each checker says of the
# same slips before they run: Rivet's compiler, TypeScript on web/ts/wrong/, and luau-lsp, strict,
# with Roblox's types, on web/wrong/. Last, with ROBLOX=1, what Roblox itself does with requests it
# refuses before sending them, and with JSON (web/roblox.luau): no request reaches a server.
#   ROBLOX=1 sh research/bench/web.sh > research/bench/web.out
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
L=${RIVET_LUAU:-luau}
REPOS=${REPOS:-/tmp/rc/repos}
TOOLS=${TOOLS:-/tmp/rc/tools}
T=${TMPDIR:-/tmp}/rivet-bench/web
mkdir -p "$T"
rm -rf "$T/game" && mkdir -p "$T/game/ts"
cp "$here"/web/*.luau "$T/game/"
rm "$T/game/roblox.luau"

# Rivet's program, built as a game is, its functions handed to the bench.
rivet="$root/compiler/target/release/rivet"
(cd "$root/compiler" && cargo build --release -q)
rm -rf "$T/rivet-game" && mkdir -p "$T/rivet-game" && cp "$here/web.rivet" "$T/rivet-game/main.rivet"
"$rivet" build "$T/rivet-game" -O1 > /dev/null 2>&1 || { "$rivet" build "$T/rivet-game" -O1; exit 1; }
fns=$(grep -o '^pub fn [a-z_]*' "$here/web.rivet" | sed 's/^pub fn //' | awk '{ printf "%s%s = %s", (NR > 1 ? ", " : ""), $1, $1 }')
awk -v r="return { $fns }" '/^return nil$/ { print r; exit } { print }' "$T/rivet-game/build/luau/main.luau" > "$T/game/rivet-program.luau"
grep -q '^return { coins_at' "$T/game/rivet-program.luau" || { echo "web.sh: Rivet's program did not end in return nil"; exit 1; }

# The roblox-ts versions, and TypeScript on the slips.
rm -rf "$T/ts" && cp -r "$here/web/ts" "$T/ts"
(cd "$T/ts" && npm install --ignore-scripts --no-audit --no-fund --loglevel=error > /dev/null && ./node_modules/.bin/rbxtsc > "$T/rbxtsc.out" 2>&1) ||
  { echo "web.sh: roblox-ts did not compile the versions"; cat "$T/rbxtsc.out"; exit 1; }
for f in "$T"/ts/out/*.luau; do cp "$f" "$T/game/ts/"; done

echo "Luau $(head -1 "$root/tools/luau-version"), TypeScript $("$T/ts/node_modules/.bin/tsc" --version | cut -d' ' -f2), $(date -u +%F)"
echo "== before it runs: what each checker says of the slips"
# Rivet: the program with each slip added, as a copy compiled.
for m in secret-joined secret-shown secret-in-body header-number get-with-body answer-read answer-cast key-written from-a-client; do
  case "$m" in
    secret-joined) slip='pub fn header() -> string {
    let key = HttpService.GetSecret("bank_key")
    "Bearer " + key
}' ;;
    secret-shown) slip='pub fn header() -> string {
    let key = HttpService.GetSecret("bank_key")
    "Bearer {key}"
}' ;;
    secret-in-body) slip='pub fn send() -> any {
    let key = HttpService.GetSecret("bank_key")

    let options: [string: any] = [
        "Url": "https://bank.example/coins",
        "Method": "POST",
        "Body": key,
    ]

    await HttpService.RequestAsync(options)
}' ;;
    header-number) slip='pub fn send() -> any {
    let headers: [string: any] = ["x-api-key": 12]

    let options: [string: any] = [
        "Url": "https://bank.example/coins",
        "Headers": headers,
    ]

    await HttpService.RequestAsync(options)
}' ;;
    get-with-body) slip='pub fn send() -> any {
    let options: [string: any] = [
        "Url": "https://bank.example/coins",
        "Method": "GET",
        "Body": "\{}",
    ]

    await HttpService.RequestAsync(options)
}' ;;
    answer-read) slip='pub fn coins() -> int {
    let data = HttpService.JSONDecode("\{}")
    data.coinz + 1
}' ;;
    answer-cast) slip='struct Player {
    coins: int
}

pub fn coins(body: string) -> int {
    let data = HttpService.JSONDecode(body) as Player
    data.coins
}' ;;
    key-written) slip='pub fn send() -> any {
    let headers: [string: any] = ["x-api-key": "bank-key-written-in-the-code"]

    let options: [string: any] = [
        "Url": "https://bank.example/coins",
        "Headers": headers,
    ]

    await HttpService.RequestAsync(options)
}' ;;
    from-a-client) slip='client {
    spawn {
        let options: [string: any] = ["Url": "https://bank.example/coins"]
        let answer = catch await HttpService.RequestAsync(options)
        print(answer)
    }
}' ;;
  esac
  rm -rf "$T/m" && mkdir -p "$T/m"
  { cat "$here/web.rivet"; echo; printf '%s\n' "$slip"; } > "$T/m/main.rivet"
  said=$( (cd "$T/m" && "$rivet" check . 2>&1) | grep -v 'is never called\|^ *help: remove it\|^ *[0-9]* | pub fn\|^ *| *\^*$\|warnings\?$' | grep -v '^ *$' || true)
  echo "rivet | $m | ${said:-says nothing}" | head -1
  printf '%s\n' "$said" | sed -n '2,$p' | grep -v '^ *[0-9]* |' | sed 's/^/  /' || true
done
# TypeScript: each file in web/ts/wrong/ beside the versions, with the same settings.
for f in "$here"/web/ts/wrong/*.ts; do
  b=$(basename "$f")
  cp "$f" "$T/ts/src/w-$b"
  printf '{ "extends": "./tsconfig.json", "compilerOptions": { "noEmit": true, "skipLibCheck": true }, "files": ["src/w-%s"] }\n' "$b" > "$T/ts/one.json"
  out=$(cd "$T/ts" && ./node_modules/.bin/tsc -p one.json 2>&1 | sed "s|^src/w-$b||") || true
  rm "$T/ts/src/w-$b"
  echo "typescript | $b | $(printf '%s' "$out" | grep -c 'error TS' || true) errors"
  if [ -n "$out" ]; then printf "%s\n" "$out" | grep 'error TS' | cut -c1-240 | sed 's/^/  /'; fi
done
# luau-lsp: each file in web/wrong/, strict, with Roblox's types as luau-lsp writes them
# (scripts/globalTypes.None.d.luau in its repository).
lsp="$TOOLS/luau-lsp/luau-lsp"
defs="$REPOS/JohnnyMorganz_luau-lsp/scripts/globalTypes.None.d.luau"
if [ -x "$lsp" ] && [ -f "$defs" ]; then
  echo "luau-lsp $("$lsp" --version), Roblox's types from luau-lsp $(git -C "$REPOS/JohnnyMorganz_luau-lsp" log -1 --format='%h %cs')"
  rm -rf "$T/la" && mkdir -p "$T/la"
  for f in "$here"/web/wrong/*.luau; do
    b=$(basename "$f")
    cp "$f" "$T/la/$b"
    said=$(cd "$T/la" && unshare -n "$lsp" analyze --definitions=@roblox="$defs" "$b" 2>&1 | grep -v '^\[INFO\]' | awk -v b="$b(" 'index($0, b) == 1 { if (line != "") print line; line = $0; next } line != "" { sub(/^[\t ]+/, " "); line = line " " $0; next } END { if (line != "") print line }' | cut -c1-240) || true
    echo "luau-lsp | $b | $(printf '%s' "$said" | grep -c . || true) errors"
    if [ -n "$said" ]; then printf "%s\n" "$said" | sed "s|^$b||; s/^/  /"; fi
  done
else
  echo "luau-lsp | not built: sh research/bench/fetch-tools.sh"
fi

# The mounts.
specs="Game=$T/game $(awk '$1 == "web" { for (i = 2; i <= NF; i++) print $i }' "$here/mounts.txt" | sed "s|=|=$REPOS/|") Nevermore/loader=$here/nevermore-loader.luau"
games="Game,Nevermore/HttpPromise,Red/Fetch,RatplierHttp,Requestly,HttpQueue,PlayFabInternal,TrelloHttp,node_modules/@rbxts/services,node_modules/@rbxts/fetch,node_modules/@rbxts/fetch-patched"

python3 "$here/bundle.py" --game=$games "$T/all.luau" "$here/web.luau" $specs
echo "== interpreted, -O2"
$L -O2 "$T/all.luau"
echo "== native, --codegen -O2"
$L --codegen -O2 "$T/all.luau" | grep '^time '
[ -n "$ROBLOX" ] || exit 0
echo "== on Roblox, two Luau execution tasks: the costs"
# Two tasks, half the versions each, since all of them in one comes near a task's time limit.
for half in "decode alone;by hand;by hand, Roblox's advice;Rivet;HttpPromise;Fetch;http;requestly" \
  "http-queue;@rbxts/fetch;@rbxts/fetch-patched;tool_pack;Alloy's Net;PlayFab;Supabase;Trello"; do
  python3 "$here/bundle.py" --roblox --instances --small --only="$half" --game=$games "$T/roblox.luau" "$here/web.luau" $specs
  size=$(wc -c < "$T/roblox.luau")
  [ "$size" -le 1048576 ] || { echo "web | all | $size bytes, past Roblox's 1 MB"; exit 1; }
  for wait in 30 60 120 0; do
    out=$(python3 "$root/tools/roblox-run.py" "$T/roblox.luau" 2>&1) || true
    printf "%s\n" "$out" | grep -q 'answered 429' && [ "$wait" -gt 0 ] || break
    sleep "$wait"
  done
  printf "%s\n" "$out" | grep ' | ' || echo "web | all | the task stopped: $(printf "%s\n" "$out" | tail -1)"
done
echo "== Roblox itself: requests it refuses before sending, and JSON"
for wait in 30 60 120 0; do
  out=$(python3 "$root/tools/roblox-run.py" "$here/web/roblox.luau" 2>&1) || true
  printf "%s\n" "$out" | grep -q 'answered 429' && [ "$wait" -gt 0 ] || break
  sleep "$wait"
done
printf "%s\n" "$out" | grep ' | ' || echo "web | roblox | the task stopped: $(printf "%s\n" "$out" | tail -1)"
