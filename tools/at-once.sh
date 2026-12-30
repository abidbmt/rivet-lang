#!/bin/sh
# Builds test programs of the compiler and runs several at once: most of them keep one core of four busy.
#
#   cd compiler && sh ../tools/at-once.sh 3 --lib --bins --test place --test docs     # at most three at once
#
# Says of each how long it took, and of one that failed all that it printed. Exits 1 when one failed or didn't build.
at_once=$1
shift
built=$(mktemp)
if ! cargo test --no-run "$@" 2> "$built"; then
  cat "$built"
  exit 1
fi
sed -n 's/^ *Executable .*(\(.*\))$/\1/p' "$built" | xargs -P "$at_once" -n 1 sh -c '
  said=$(mktemp) began=$(date +%s)
  "$0" > "$said" 2>&1
  code=$?
  [ $code = 0 ] || { echo "FAILED  $0, exit $code:"; cat "$said"; }
  echo "$(($(date +%s) - began)) s  $(basename "$0"): $(grep "^test result" "$said")"
  rm -f "$said"
  exit $code'
code=$?
rm -f "$built"
[ $code = 0 ]
