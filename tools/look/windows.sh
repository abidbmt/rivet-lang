#!/bin/sh
# Builds what a game in a window needs on Windows, here on Linux: the drawer and our Luau, and prints where both lie, as
# `tools/window.py --with` wants them. About four minutes the first time.
#
#   apt-get install g++-mingw-w64-x86-64-posix && rustup target add x86_64-pc-windows-gnu
#   python3 tools/window.py examples/farm --pack farm.exe --with $(sh tools/look/windows.sh)
#
# A build is kept in $RIVET_WINDOWS_HOME (default ~/.cache/rivet-windows). `tools/build-luau.sh` builds the Luau that each
# release carries, on GitHub's own Windows with Microsoft's compiler. This one is for a trial that can't wait for a release. Before
# somebody gets it, start it in Wine: with a folder from `Z:`, since Wine reads a path that begins with `/` as one of Linux.
set -e
look=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$look/../.." && pwd)
home=${RIVET_WINDOWS_HOME:-$HOME/.cache/rivet-windows}
version=$(tr -d ' \n' < "$root/tools/luau-version")
target=x86_64-pc-windows-gnu
cc=x86_64-w64-mingw32
export CARGO_TARGET_X86_64_PC_WINDOWS_GNU_LINKER=$cc-gcc-posix
mkdir -p "$home"
{
  RUSTFLAGS="-C target-feature=+crt-static" cargo build --release --target $target --manifest-path "$look/Cargo.toml"
  cargo build --release --target $target --manifest-path "$root/compiler/stand/Cargo.toml" --target-dir "$home/target"
  if [ ! -d "$home/$version/.git" ]; then
    git -c advice.detachedHead=false clone -q --depth 1 --branch "$version" https://github.com/luau-lang/luau "$home/$version"
  fi
  git -C "$home/$version" checkout -q -- .
  git -C "$home/$version" apply "$root/compiler/stand/luau.patch"
  printf 'set(CMAKE_SYSTEM_NAME Windows)\nset(CMAKE_SYSTEM_PROCESSOR x86_64)\nset(CMAKE_C_COMPILER %s-gcc-posix)\nset(CMAKE_CXX_COMPILER %s-g++-posix)\n' $cc $cc > "$home/cross.cmake"
  # The same way of rounding as everywhere else (`build-luau.sh`), and nothing that the other machine would have to have.
  cmake -S "$home/$version" -B "$home/build" "-DCMAKE_TOOLCHAIN_FILE=$home/cross.cmake" -DCMAKE_BUILD_TYPE=Release \
    -DLUAU_BUILD_TESTS=OFF -DLUAU_EXTERN_C=ON -DCMAKE_CXX_FLAGS=-ffp-contract=off -DCMAKE_EXE_LINKER_FLAGS=-static \
    "-DCMAKE_CXX_STANDARD_LIBRARIES=$home/target/$target/release/libstand.a -lkernel32 -luser32 -ladvapi32 -lntdll -luserenv -lws2_32 -ldbghelp -lsynchronization"
  rm -f "$home/build/luau.exe"
  cmake --build "$home/build" --target Luau.Repl.CLI -j"$(nproc)"
} > "$home/log" 2>&1 || { tail -n 30 "$home/log" >&2; exit 1; }
echo "${CARGO_TARGET_DIR:-$look/target}/$target/release/look.exe $home/build/luau.exe"
