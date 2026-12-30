#!/bin/sh
# Builds Luau's command-line tools, `luau`, `luau-compile` and `luau-analyze`, from a release tag, and prints the line
# that names them for the tests. `luau` has in it what of the test server is in Rust (compiler/stand). With no argument
# it builds the release the tests run on, the one in tools/luau-version; with one, such as 0.749, it builds that release,
# for the platform watch to try.
#
#   eval "$(sh tools/build-luau.sh)"         # then: cd compiler && cargo test
#   sh tools/build-luau.sh 0.749             # a newer release, beside the others
#
# A build is kept in $RIVET_LUAU_HOME (default ~/.cache/rivet-luau), one folder a release, and is
# reused when it is there. Needs git, cmake, cargo and a C++ compiler; a build takes a few minutes, and a quarter of
# one where only compiler/stand changed.
set -e
root=$(cd "$(dirname "$0")/.." && pwd)
version=${1:-$(tr -d ' \n' < "$root/tools/luau-version")}
home=${RIVET_LUAU_HOME:-$HOME/.cache/rivet-luau}
stand=$root/compiler/stand
# What Rust's own library asks of each system, and paths as Windows' own programs read them.
lib=libstand.a exe='' libs=
case $(uname -s) in
  MINGW* | MSYS*)
    lib=stand.lib exe=.exe home=$(cygpath -m "$home") stand=$(cygpath -m "$stand")
    libs='kernel32.lib user32.lib advapi32.lib ntdll.lib userenv.lib ws2_32.lib dbghelp.lib synchronization.lib' ;;
  Linux) libs='-lpthread -ldl -lm' ;;
esac
dir=$home/$version
made_of=$(cat "$stand/Cargo.toml" "$stand/luau.patch" "$stand"/src/*.rs "$root/tools/build-luau.sh" | git hash-object --stdin)

if [ "$(cat "$dir/rivet/made-of" 2> /dev/null)" != "$made_of" ]; then
  mkdir -p "$home"
  log=$home/$version.log
  made() {
    if [ ! -d "$dir/.git" ]; then
      rm -rf "$dir"
      git -c advice.detachedHead=false clone -q --depth 1 --branch "$version" https://github.com/luau-lang/luau "$dir"
    fi &&
    mkdir -p "$dir/rivet" &&
    git -C "$dir" checkout -q -- . && git -C "$dir" apply "$stand/luau.patch" &&
    cargo build --release --manifest-path "$stand/Cargo.toml" --target-dir "$dir/rivet/target" &&
    cp "$dir/rivet/target/release/$lib" "$dir/rivet/$lib" &&
    # Some machines' compilers join a `*` and a `+` into one step that rounds once, so a vector's length ended on another
    # digit there. Without that every build rounds twice, as Luau's native code and its released builds do. Microsoft's
    # does so by itself.
    if [ -n "$exe" ]; then set --; else set -- -DCMAKE_CXX_FLAGS=-ffp-contract=off; fi &&
    # clang's build runs the games' tests 4 % faster than gcc's (measured 30 December 2026). A folder that gcc built in
    # begins anew: cmake forgets what it was told when its compiler changes.
    if [ "$(uname -s)" = Linux ] && [ -z "${CXX:-}" ] && command -v clang > /dev/null && command -v clang++ > /dev/null; then
      set -- "$@" -DCMAKE_C_COMPILER=clang -DCMAKE_CXX_COMPILER=clang++
      grep -q 'CMAKE_CXX_COMPILER:.*clang' "$dir/build/CMakeCache.txt" 2> /dev/null || rm -rf "$dir/build"
    fi &&
    cmake -S "$dir" -B "$dir/build" -DCMAKE_BUILD_TYPE=Release -DLUAU_BUILD_TESTS=OFF -DLUAU_EXTERN_C=ON \
      "-DCMAKE_CXX_STANDARD_LIBRARIES=$dir/rivet/$lib $libs" "$@" &&
    rm -f "$dir/build/luau$exe" "$dir/build/Release/luau$exe" &&
    cmake --build "$dir/build" --config Release --target Luau.Repl.CLI Luau.Compile.CLI Luau.Analyze.CLI \
      -j"$(nproc 2>/dev/null || echo 2)"
  }
  if ! made > "$log" 2>&1; then
    tail -n 30 "$log" >&2
    echo "Luau $version did not build; the whole output is in $log" >&2
    echo false # so that `eval` fails too, and nobody goes on without a Luau
    exit 1
  fi
  echo "$made_of" > "$dir/rivet/made-of"
fi
luau=$dir/build/luau$exe
[ -x "$luau" ] || luau=$dir/build/Release/luau$exe
echo "Luau $version, commit $(git -C "$dir" rev-parse --short HEAD) of $(git -C "$dir" log -1 --format=%cs)" >&2
echo "export RIVET_LUAU=$luau"
