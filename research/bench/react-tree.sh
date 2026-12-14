#!/bin/sh
# Lays out react-lua the way its own packages find each other, for research/bench/screens.luau:
# $REPOS/react-tree/node_modules/@jsdotlua/<module>, with a .luaurc whose alias @pkg is that
# folder. React's five modules come from the clone of jsdotlua/react-lua in the collection
# (df4b407, 2024-12-04, MIT); the polyfills it requires come from npm at the versions below
# (all MIT). Tests and test helpers are left out.
#   sh research/bench/react-tree.sh
set -e
REPOS=${REPOS:-/tmp/rc/repos}
react="$REPOS/jsdotlua_react-lua"
tree="$REPOS/react-tree"
[ "$(git -C "$react" rev-parse HEAD)" = df4b4072e3aa78fc64850f8ca8b696084f305d75 ] || { echo "react-tree.sh: $react is not at df4b407"; exit 1; }
rm -rf "$tree"
mkdir -p "$tree/node_modules/@jsdotlua" "$tree/npm"
echo '{"aliases": {"pkg": "./node_modules"}}' > "$tree/.luaurc"
for m in react react-roblox shared scheduler react-reconciler; do
  cp -r "$react/modules/$m/src" "$tree/node_modules/@jsdotlua/$m"
done
for p in boolean:1.2.7 collections:1.2.7 console:1.2.7 es7-types:1.2.7 instance-of:1.2.7 \
         luau-polyfill:1.2.7 math:1.2.7 number:1.2.7 string:1.2.7 timers:1.2.7 promise:3.5.0; do
  name=${p%%:*}; v=${p#*:}
  curl -sf "https://registry.npmjs.org/@jsdotlua/$name/-/$name-$v.tgz" -o "$tree/npm/$name.tgz"
  mkdir -p "$tree/npm/$name" && tar xzf "$tree/npm/$name.tgz" -C "$tree/npm/$name"
  main=src; [ "$name" = promise ] && main=lib
  cp -r "$tree/npm/$name/package/$main" "$tree/node_modules/@jsdotlua/$name"
done
curl -sf "https://registry.npmjs.org/symbol-luau/-/symbol-luau-1.0.1.tgz" -o "$tree/npm/symbol-luau.tgz"
mkdir -p "$tree/npm/symbol-luau" && tar xzf "$tree/npm/symbol-luau.tgz" -C "$tree/npm/symbol-luau"
cp -r "$tree/npm/symbol-luau/package/src" "$tree/node_modules/symbol-luau"
find "$tree/node_modules" \( -name __tests__ -o -name __testUtils__ -o -name jest \) -type d -prune -exec rm -rf {} +
find "$tree/node_modules" \( -name '*.spec.lua' -o -name '*.spec.luau' \) -delete
