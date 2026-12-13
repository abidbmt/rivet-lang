"""The SHA-256 port: the original and the Rivet, driven by the same inputs and timed.

    python3 tests/ports/rbx-cryptography/port.py           # same output, every level, checked against hashlib
    python3 tests/ports/rbx-cryptography/port.py --bench 5 # and five full runs of the bench, read as limit 3 reads

Needs the compiler built and RIVET_LUAU (or `luau` on the PATH). The original is run as copied, with its three
`require` lines given stand-ins and its module plumbing after `Caches.Register` cut (HMAC, HKDF and the lazy table
are not ported): `runnable_original` says exactly what changes.
"""
import hashlib
import os
import random
import re
import subprocess
import sys
import tempfile
from pathlib import Path
from statistics import median

here = Path(__file__).resolve().parent
root = here.parents[2]
rivet = root / "compiler/target/release/rivet"
luau = os.environ.get("RIVET_LUAU", "luau")
LEVELS = [["-O0"], ["-O1"], ["-O2"], ["-O2", "--codegen"]]
RIVET_LEVELS = [{}, {"RIVET_ONE_TEST": "off"}, {"RIVET_LOOP_LOCALS": "off"}, {"RIVET_INLINE": "off"},
                {"RIVET_HOLD": "off"}, {"RIVET_CLEAR": "off"}]


def runnable_original():
    """The original as copied, with stand-ins for its requires and its plumbing cut; then the two calls
    play.luau makes. SHA224.luau is `Digest(Message, IV_224, 28)` after the same buffer test."""
    text = (here / "original/SHA256.luau").read_text()
    text = re.sub(r'local Conversions = require\("[^"]*"\)\nlocal Lazy = require\("[^"]*"\)\n'
                  r'local Caches = require\("[^"]*"\)\nlocal ToHexBuffer = Conversions.ToHexBuffer\n',
                  "local ToHexBuffer: any = nil\n", text)
    text = text[: text.index("Caches.Register")]
    assert "require" not in text
    return text + ("local function sha256(m: buffer): buffer return SHA256(m) end\n"
                   "local function sha224(m: buffer): buffer\n"
                   "\tif typeof(m) ~= \"buffer\" then error(`Message must be a buffer, got {typeof(m)}`, 2) end\n"
                   "\treturn Digest(m, IV_224, 28)\nend\n")


def rivet_luau(env=None, name="sha256.rivet"):
    done = subprocess.run([str(rivet), "build", str(here / name)], capture_output=True, text=True,
                          env={**os.environ, **(env or {})})
    if done.returncode != 0:
        raise SystemExit(done.stderr)
    return done.stdout


def offsets_unchecked(text):
    """The unrolled Rivet's Luau writes `at + 4` to `at + 60` with no range check: the compiler proves each away,
    since `at` is at most `upTo - 64` and `upTo` is an int (queue row port-sha256-proofs, compiler/src/bounds.rs)."""
    assert len(re.findall(r"buffer\.readu32\(blocks, at \+ [1-9]\d*\)", text)) == 15, "an offset is not written as itself"
    rounds = text.split("for block = 0", 1)[1].split("\nend", 1)[0]
    assert "_rivet_int_stop(" not in rounds, "a range check is left in the rounds"
    return text


def run(text, flags=()):
    with tempfile.TemporaryDirectory() as folder:
        path = Path(folder) / "case.luau"
        path.write_text(text)
        done = subprocess.run([luau, *flags, str(path)], capture_output=True, text=True, timeout=600)
    if done.returncode != 0:
        raise SystemExit(f"luau {flags} stopped:\n{done.stderr}")
    return done.stdout


def hashlib_lines():
    """What play.luau should print, from Python's hashlib."""
    def data(n):
        return bytes((i * 7 + 3) % 256 for i in range(n))
    out = []
    for text in ["", "abc", "abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq",
                 "abcdefghbcdefghicdefghijdefghijkefghijklfghijklmghijklmnhijklmnoijklmnopjklmnopqklmnopqrlmnopqrs"
                 "mnopqrstnopqrstu", "The quick brown fox jumps over the lazy dog"]:
        out.append(f'sha256 "{text}" {hashlib.sha256(text.encode()).hexdigest()}')
        out.append(f'sha224 "{text}" {hashlib.sha224(text.encode()).hexdigest()}')
    for n in range(301):
        out.append(f"sha256 bytes({n}) {hashlib.sha256(data(n)).hexdigest()}")
    out.append(f"sha224 bytes(1000) {hashlib.sha224(data(1000)).hexdigest()}")
    out.append(f"sha256 a hundred thousand a {hashlib.sha256(b'a' * 100000).hexdigest()}")
    return "\n".join(out) + "\n"


def same():
    play = (here / "play.luau").read_text()
    want = hashlib_lines()
    expected = (here / "expected.out").read_text()
    assert want == expected, "expected.out is not what hashlib gives"
    forms = [("original", runnable_original()), ("hand-loop", (here / "hand-loop.luau").read_text())]
    for name in ["sha256.rivet", "sha256-unrolled.rivet"]:
        forms += [(f"{name} at {env or 'default'}", rivet_luau(env, name)) for env in RIVET_LEVELS]
    offsets_unchecked(rivet_luau(None, "sha256-unrolled.rivet"))
    for name, text in forms:
        for flags in LEVELS:
            got = run(text + "\n" + play, flags)
            assert got == want, f"{name} at luau {' '.join(flags)} differs from hashlib"
            print(f"same as hashlib: {name}, luau {' '.join(flags)}")


def bench(runs):
    """Each form in its own process, taking turns; each process prints its median of 15 rounds."""
    bench = (here / "bench.luau").read_text()
    forms = {"original": runnable_original(), "rivet-loop": rivet_luau(), "hand-loop": (here / "hand-loop.luau").read_text(),
             "rivet-unrolled": rivet_luau(None, "sha256-unrolled.rivet")}
    times = {}
    for r in range(runs):
        for flags in [["-O2"], ["-O2", "--codegen"]]:
            level = " ".join(flags)
            for name, text in forms.items():
                out = run(text + "\n" + bench, flags)
                for line in out.splitlines():
                    m = re.match(r"(\w+) ([\d.]+) ms (\w+)", line)
                    times.setdefault((level, m.group(1)), {}).setdefault(name, []).append((float(m.group(2)), m.group(3)))
        print(f"run {r + 1} of {runs} done", file=sys.stderr)
    rng = random.Random(2026_12_13)

    def ratio(top, bottom):
        boots = sorted(100 * median(rng.choice(top) for _ in top) / median(rng.choice(bottom) for _ in bottom)
                       for _ in range(10_000))
        return 100 * median(top) / median(bottom), boots[250], boots[9749]

    print(f"{runs} full runs, each form one process a level a run")
    for (level, case), forms_t in times.items():
        ends = {e for xs in forms_t.values() for _, e in xs}
        assert len(ends) == 1, ("forms ended differently", level, case, ends)
        bar = [t for t, _ in forms_t["original"]]
        print(f"== {case}, luau {level}: original {median(bar):.3f} ms")
        for name, xs in forms_t.items():
            if name == "original":
                continue
            ts = [t for t, _ in xs]
            share, lo, hi = ratio(bar, ts)
            verdict = f"short of the original by {100 - share:.1f} points" if hi < 100 else (
                "ahead" if lo > 100 else "level, within the noise")
            print(f"  {name} {median(ts):.3f} ms: share {share:.1f}% [{lo:.1f}, {hi:.1f}], {verdict}")


if __name__ == "__main__":
    if not (here / "expected.out").exists() or "--write" in sys.argv:
        (here / "expected.out").write_text(hashlib_lines())
    same()
    if "--bench" in sys.argv:
        bench(int(sys.argv[sys.argv.index("--bench") + 1]))
