#!/bin/sh
# The package managers of pain 34 on the dependency lists of four real projects in the collection,
# each as its wally.toml has it: Wally (the baseline), ember (its own migrate turns the wally.toml
# into ember.toml) and pesde (the same packages as Wally dependencies). Each install starts from
# an empty home folder, so nothing is cached. These need the network (GitHub and api.wally.run),
# so they are the only tools here that run with it.
#   sh research/bench/fetch-tools.sh; sh research/bench/packages.sh > research/bench/packages.out
TOOLS=${TOOLS:-/tmp/rc/tools}
REPOS=${REPOS:-/tmp/rc/repos}
WORK=${WORK:-/tmp/anvil-bench/packages}
export SSL_CERT_FILE=${SSL_CERT_FILE:-/root/.ccr/ca-bundle.crt}
rm -rf "$WORK" && mkdir -p "$WORK"
echo "$(date -u +%F), $(nproc) cores; each install from an empty cache"
now() { date +%s.%N; }
for p in flipbook-labs_flipbook imavafe_avalog EgoMoose_photobooth-plugin nightcycle_synthetic; do
  deps=$(grep -cE '^[A-Za-z0-9_]+ *= *"[a-z0-9_-]+/[a-z0-9_-]+@' "$REPOS/$p/wally.toml")
  echo "== $p at $(git -C "$REPOS/$p" rev-parse --short HEAD): $deps dependencies in wally.toml"
  for m in wally embr pesde; do
    d="$WORK/$p/$m"; mkdir -p "$d/home"; cd "$d" || exit 1
    cp "$REPOS/$p/wally.toml" .
    case $m in
      wally) cmd="$TOOLS/wally/wally install" ;;
      embr) HOME="$d/home" "$TOOLS/ember/embr" migrate > /dev/null 2>&1; cmd="$TOOLS/ember/embr install" ;;
      pesde)
        python3 -I - "$REPOS/$p/wally.toml" > pesde.toml <<'EOF'
import re, sys
deps = re.findall(r'^(\w+) *= *"([^@"]+)@([^"]+)"', open(sys.argv[1]).read(), re.M)
print('name = "anvil/bench"\nversion = "0.1.0"\n\n[target]\nenvironment = "roblox"\n')
print('[indices]\ndefault = "https://github.com/pesde-pkg/index"\n')
print('[wally_indices]\ndefault = "https://github.com/UpliftGames/wally-index"\n\n[dependencies]')
for alias, name, version in deps:
    print(f'{alias} = {{ wally = "{name}", version = "{version}" }}')
EOF
        rm wally.toml; cmd="$TOOLS/pesde/pesde install" ;;
    esac
    start=$(now)
    out=$(HOME="$d/home" timeout 600 $cmd 2>&1)
    code=$?
    took=$(echo "$(now) - $start" | bc)
    n=$(find "$d" -mindepth 1 -maxdepth 3 -type d \( -path '*/Packages/_Index/*' -o -path '*/roblox_packages/.pesde/*' -o -path '*/roblox_packages/.ember/*' \) | wc -l)
    last=$(echo "$out" | grep -v '^\s*$' | grep -iE 'conflict|error|fail|downloaded|installed|done' | head -2 | tr '\n' ' ' | cut -c1-260)
    printf 'packages | %s | %s | exit %s | %.1f s | %s package folders | %s\n' "$p" "$m" "$code" "$took" "$n" "$last"
  done
done
