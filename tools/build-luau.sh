#!/bin/sh
# Builds Luau's command-line tools, `luau`, `luau-compile` and `luau-analyze`, from a release tag, and prints the line
# that names them for the tests. With no argument it builds the release the tests run on, the one in
# tools/luau-version; with one, such as 0.749, it builds that release, for the platform watch to try.
#
#   eval "$(sh tools/build-luau.sh)"         # then: cd compiler && cargo test
#   sh tools/build-luau.sh 0.749             # a newer release, beside the others
#
# A build is kept in $RIVET_LUAU_HOME (default ~/.cache/rivet-luau), one folder a release, and is
# reused when it is there. Needs git, cmake and a C++ compiler; a build takes a few minutes.
set -e
root=$(cd "$(dirname "$0")/.." && pwd)
version=${1:-$(tr -d ' \n' < "$root/tools/luau-version")}
home=${RIVET_LUAU_HOME:-$HOME/.cache/rivet-luau}
dir=$home/$version
if [ ! -x "$dir/build/luau" ] || [ ! -x "$dir/build/luau-compile" ] ||
   [ ! -x "$dir/build/luau-analyze" ]; then
  rm -rf "$dir"
  mkdir -p "$home"
  git -c advice.detachedHead=false clone -q --depth 1 --branch "$version" https://github.com/luau-lang/luau "$dir" >&2
  log=$home/$version.log
  # Some machines' compilers join a `*` and a `+` into one step that rounds once, so a vector's length ended on another
  # digit there. Without that every build rounds twice, as Luau's native code and its released builds do.
  if ! { cmake -S "$dir" -B "$dir/build" -DCMAKE_BUILD_TYPE=Release -DCMAKE_CXX_FLAGS=-ffp-contract=off &&
         cmake --build "$dir/build" --target Luau.Repl.CLI Luau.Compile.CLI Luau.Analyze.CLI -j"$(nproc 2>/dev/null || echo 2)"; } >"$log" 2>&1; then
    tail -n 30 "$log" >&2
    echo "Luau $version did not build; the whole output is in $log" >&2
    exit 1
  fi
fi
echo "Luau $version, commit $(git -C "$dir" rev-parse --short HEAD) of $(git -C "$dir" log -1 --format=%cs)" >&2
echo "export RIVET_LUAU=$dir/build/luau"
