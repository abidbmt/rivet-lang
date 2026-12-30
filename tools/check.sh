#!/bin/sh
# Every check a pull request needs, here, as GitHub runs them
# (.github/workflows/tests.yml): for when GitHub can't.
#
#   sh tools/check.sh             every check
#   sh tools/check.sh --editors   and VS Code's and Neovim's own tests too, which
#                                 run by themselves when the branch changes
#                                 editors/ or compiler/src/editor/
#   sh tools/check.sh --starters  only each starting point's workflow
set -eu
cd "$(git rev-parse --show-toplevel)"
root=$(pwd)
rivet=$root/compiler/target/debug/rivet

began=$(date +%s)
say() { printf '\n== %s (%ss in)\n' "$*" "$(( $(date +%s) - began ))"; }

starters() {
  say "Each starting point's workflow, as GitHub runs it, with this rivet"
  cargo build -q --manifest-path compiler/Cargo.toml
  bin=$(mktemp -d)
  cp "$rivet" "$bin/"
  for s in starters/*/; do
    start=$(basename "$s")
    game="$(mktemp -d)/$start"
    "$bin/rivet" new "$game" "$start" > /dev/null
    python3 tools/run-workflow.py "$game" --rivet "$bin" > "$game.log" 2>&1 || { cat "$game.log"; exit 1; }
    tail -1 "$game.log"
  done
}

eval "$(sh tools/build-luau.sh)"
export RIVET_LUAU
if [ "${1:-}" = "--starters" ]; then
  starters
  exit
fi

git fetch -q origin main
changed=$(git diff --name-only origin/main...HEAD)
touches() { printf '%s\n' "$changed" | grep -qE "$1"; }

say "Nothing in our pages is gone"
python3 tools/stale.py

say "The search of our pages still finds what was once missed"
python3 tools/known.py --check

say "No two games hold the same twenty lines"
python3 tools/twice.py

say "The picture tool still knows the test server"
python3 tools/watch.py --fits

say "Format and lint"
cd "$root/compiler"
cargo fmt --check
cargo clippy -q --all-targets -- -D warnings
(cd stand && cargo fmt --check && cargo clippy -q -- -D warnings)

say "The playground builds against the compiler"
(cd "$root/site/playground" && rustup target add wasm32-unknown-unknown 2>/dev/null && cargo check -q --target wasm32-unknown-unknown)

say "cargo test"
cargo test -q
if touches '^compiler/(grammar/|src/syntax/|tests/syntax\.rs)'; then
  command -v bison > /dev/null || { echo "The grammar test needs bison 3.8: apt-get install bison"; exit 1; }
  say "The grammar test"
  cargo test -q --test syntax -- --ignored
fi

cd "$root"
say "Every example builds into a place and a model"
cargo build -q --manifest-path compiler/Cargo.toml
printf '%s\n' examples/*/ | xargs -P 4 -I {} "$rivet" place {} > /dev/null
"$rivet" place examples/hello --archive > /dev/null

starters

if [ "${1:-}" = "--editors" ] || touches '^(editors/|compiler/src/editor/)'; then
  say "The editors"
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

say "Every check passes on $(git log -1 --format='%h')"
