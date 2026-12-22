#!/bin/sh
# Builds the measuring host (host.cpp) against the Luau release the tests run on, the one in
# tools/luau-version, which tools/build-luau.sh builds first if it is not there, and prints where it is.
#
#   sh tools/measure/build.sh        # then: python3 tools/measure.py
#
# Kept beside that release's build, in $ANVIL_LUAU_HOME (default ~/.cache/anvil-luau)/<version>/measure,
# and rebuilt when host.cpp is newer. Needs a C++17 compiler.
set -e
root=$(cd "$(dirname "$0")/../.." && pwd)
version=$(tr -d ' \n' < "$root/tools/luau-version")
home=${ANVIL_LUAU_HOME:-$HOME/.cache/anvil-luau}
dir=$home/$version
sh "$root/tools/build-luau.sh" > /dev/null
out=$dir/measure
if [ ! -x "$out" ] || [ "$root/tools/measure/host.cpp" -nt "$out" ]; then
  b=$dir/build
  ${CXX:-c++} -std=c++17 -O2 -DNDEBUG -o "$out" "$root/tools/measure/host.cpp" \
    -I"$dir/VM/include" -I"$dir/VM/src" -I"$dir/Common/include" -I"$dir/Compiler/include" \
    -I"$dir/Ast/include" -I"$dir/CodeGen/include" \
    "$b/libLuau.Compiler.a" "$b/libLuau.Ast.a" "$b/libLuau.CodeGen.a" "$b/libLuau.VM.a" \
    "$b/libLuau.Bytecode.a" "$b/libLuau.Common.a" -lpthread >&2
fi
echo "$out"
