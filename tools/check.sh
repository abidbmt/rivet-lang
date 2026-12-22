#!/bin/sh
# Every check a pull request needs, run here in the thread's own container on
# the branch merged with main. A thread merges once this passes; nothing waits
# on GitHub Actions.
#
#   sh tools/check.sh            catch up to main, then every check
#   sh tools/check.sh --editors  and VS Code's and Neovim's own tests too,
#                                which run by themselves when the branch
#                                changes editors/ or compiler/src/editor/
set -eu
cd "$(git rev-parse --show-toplevel)"
root=$(pwd)
editors=no
[ "${1:-}" = "--editors" ] && editors=yes

began=$(date +%s)
say() { printf '\n== %s (%ss in)\n' "$*" "$(( $(date +%s) - began ))"; }

say "Main merged in"
python3 tools/catch-up.py --no-test

say "Luau and bison"
eval "$(sh tools/build-luau.sh)"
export RIVET_LUAU
if ! command -v bison > /dev/null; then
  if [ "$(id -u)" = 0 ]; then apt-get install -y -q bison > /dev/null || { apt-get update -q > /dev/null && apt-get install -y -q bison > /dev/null; }
  else sudo apt-get install -y -q bison > /dev/null || { sudo apt-get update -q > /dev/null && sudo apt-get install -y -q bison > /dev/null; }
  fi
fi
bison --version | head -1

say "Format and lint"
cd "$root/compiler"
cargo fmt --check
cargo clippy -q --all-targets -- -D warnings

say "The playground builds against the compiler"
(cd "$root/site/playground" && cargo check -q)
cd "$root/compiler"

say "cargo test"
# The grammar test reads every program and every program one token away,
# half of cargo test's time. Unless the grammar or the parser changed, it
# reads only the programs this branch changed; CI reads them all.
changed=$(git diff --name-only origin/main...HEAD)
if ! printf '%s\n' "$changed" | grep -qE '^compiler/(grammar/|src/syntax/|tests/syntax\.rs)'; then
  RIVET_GRAMMAR_ONLY=$(printf '%s\n' "$changed" | grep -E '\.rivet$|^language\.md$' || true)
  export RIVET_GRAMMAR_ONLY
fi
if [ -n "${RIVET_WRITTEN:-}" ]; then
  # The lander has just written every expected file with these tests, under
  # RIVET_ACCEPT=1, which runs every other check they hold: run the rest.
  rest=""
  for t in tests/*.rs; do
    t=$(basename "$t" .rs)
    case " $RIVET_WRITTEN " in *" $t "*) ;; *) rest="$rest --test $t" ;; esac
  done
  # shellcheck disable=SC2086
  cargo test -q --lib --bins $rest
  cargo test -q --doc
else
  cargo test -q
fi

say "Every example's tests, off Roblox"
cd "$root"
for p in examples/*/; do
  if grep -qs '^test(' "$p"*.rivet; then
    cargo run -q --manifest-path compiler/Cargo.toml -- test "$p"
  fi
done

say "Every example builds into a place and a model"
for p in examples/*/; do
  cargo run -q --manifest-path compiler/Cargo.toml -- place "$p" > /dev/null
done
cargo run -q --manifest-path compiler/Cargo.toml -- place examples/hello --archive > /dev/null

say "Each starting point's workflow, as GitHub runs it, with this rivet"
cargo build -q --manifest-path compiler/Cargo.toml
bin=$(mktemp -d)
cp compiler/target/debug/rivet "$bin/"
for s in starters/*/; do
  start=$(basename "$s")
  game="$(mktemp -d)/$start"
  "$bin/rivet" new "$game" "$start" > /dev/null
  python3 tools/run-workflow.py "$game" --rivet "$bin" > "$game.log" 2>&1 || { cat "$game.log"; exit 1; }
  tail -1 "$game.log"
done

if git diff --name-only origin/main...HEAD | grep -qE '^(editors/|compiler/src/editor/)'; then
  editors=yes
fi
if [ "$editors" = yes ]; then
  say "The editors"
  cargo build -q --manifest-path compiler/Cargo.toml
  (cd editors/vscode && npm ci --silent && xvfb-run -a npm test)
  nvim=${NVIM:-$(command -v nvim || true)}
  if [ -z "$nvim" ]; then
    # Neovim's newest release, fetched again each day.
    dir="$HOME/.cache/rivet-nvim/stable-$(date -u +%F)"
    if [ ! -x "$dir/nvim-linux-x86_64/bin/nvim" ]; then
      mkdir -p "$dir"
      curl -fsSL "https://github.com/neovim/neovim/releases/download/stable/nvim-linux-x86_64.tar.gz" | tar xz -C "$dir"
    fi
    nvim="$dir/nvim-linux-x86_64/bin/nvim"
  fi
  NVIM="$nvim" sh editors/nvim/test/run.sh
fi

say "Every check passes on $(git log -1 --format='%h') (main $(git log -1 --format='%h' origin/main) merged in)"
