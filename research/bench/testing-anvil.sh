#!/bin/sh
# Runs the six tests of research/bench/testing.luau as Anvil's own tests (testing-anvil/six), and
# times `anvil test` on 50 and 200 tests that each check one number against a program with one
# test: the difference over 49 or 199 is the time per test, in a program of that size. "makes a Part" is left out of six/main.av,
# since a test that makes an Instance does not compile; it is shown at the end.
#   sh research/bench/testing-anvil.sh >> research/bench/testing.out
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
R=${ANVIL:-$root/compiler/target/release/anvil}
T=${TMPDIR:-/tmp}/anvil-bench/anvil-test
mkdir -p "$T/one" "$T/fifty" "$T/many" "$T/part"
echo "== anvil test, $(git -C "$root" log -1 --format=%h), off Roblox"
"$R" test "$here/testing-anvil/six" | sed 's/^/anvil test | /' || true
for n in 1 50 200; do
  dir=$T/$(case $n in 1) echo one ;; 50) echo fifty ;; *) echo many ;; esac)
  { printf 'fn same(i: int) -> int {\n    i\n}\n'; i=1; while [ $i -le $n ]; do printf '\ntest("t%d") {\n    expect(same(%d) == %d)\n}\n' $i $i $i; i=$((i + 1)); done; } > "$dir/main.av"
done
python3 - "$R" "$T" <<'PY'
import statistics, subprocess, sys, time
anvil, t = sys.argv[1], sys.argv[2]
def median(folder):
    times = []
    for _ in range(5):
        start = time.perf_counter()
        subprocess.run([anvil, "test", f"{t}/{folder}"], capture_output=True)
        times.append(time.perf_counter() - start)
    return statistics.median(times)
one, fifty, many = median("one"), median("fifty"), median("many")
print(f"whole run | anvil test | 1 test | {one:.3f} s")
print(f"whole run | anvil test | 50 tests | {fifty:.3f} s")
print(f"whole run | anvil test | 200 tests | {many:.3f} s")
print(f"per test | anvil test | {(fifty - one) / 49 * 1e6:.0f} us in a program of 50 tests, one Luau process a test")
print(f"per test | anvil test | {(many - one) / 199 * 1e6:.0f} us in a program of 200 tests")
PY
printf 'test("makes a Part") {\n    let part = Part(Anchored: true)\n    expect(part.Anchored == true)\n    part.Destroy()\n}\n' > "$T/part/main.av"
"$R" test "$T/part" 2>&1 | head -2 | sed 's/^/anvil test | makes a Part | /' || true
