"""Measures the Luau `rivet build` writes for every Rivet file in the repository, against
Studio's two large-file settings (README.md beside this file). Needs the compiler built:
cd compiler && cargo build --release. Run from anywhere: python3 platform/large-files/measure.py"""

import os
import subprocess
import sys
import tempfile

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
RIVET = os.path.join(ROOT, "compiler", "target", "release", "rivet")
LINES = 5000  # LargeFileLineCountThreshold, its default in Studio's settings
BYTES = 1000000  # LargeFileThreshold, its default in Studio's settings
LINE_CHARS = 5000  # the other reading: 5,000 characters on one line (README.md)


def sources():
    for top in ("tests", "sketch", "docs"):
        for d, _, files in os.walk(os.path.join(ROOT, top)):
            for f in sorted(files):
                if f.endswith(".rivet"):
                    yield os.path.join(d, f)


def main():
    if not os.path.exists(RIVET):
        sys.exit("build the compiler first: cd compiler && cargo build --release")
    rows, seen, refused = [], set(), 0
    with tempfile.TemporaryDirectory() as tmp:
        out = os.path.join(tmp, "out.luau")
        for src in sorted(sources()):
            if subprocess.run([RIVET, "build", src, "-o", out], capture_output=True).returncode != 0:
                refused += 1
                continue
            luau = open(out, "rb").read()
            if luau in seen:  # the same program kept in two places
                continue
            seen.add(luau)
            rivet = open(src, "rb").read()
            lines = luau.split(b"\n")
            rows.append({
                "file": os.path.relpath(src, ROOT),
                "rivet_lines": rivet.count(b"\n"),
                "rivet_bytes": len(rivet),
                "lines": luau.count(b"\n"),
                "bytes": len(luau),
                "longest": max(len(l.decode("utf-8")) for l in lines),
            })
    print(f"Rivet files: {len(rows) + refused} read, {refused} refused or not a program,"
          f" {len(rows)} different Luau files written")
    print(f"Most lines: {max(r['lines'] for r in rows)}; most bytes: {max(r['bytes'] for r in rows)};"
          f" longest line: {max(r['longest'] for r in rows)} characters")
    print(f"Over {LINES} lines: {sum(r['lines'] > LINES for r in rows)}")
    print(f"Over {BYTES} bytes: {sum(r['bytes'] > BYTES for r in rows)}")
    print(f"With a line over {LINE_CHARS} characters: {sum(r['longest'] > LINE_CHARS for r in rows)}")
    diff = [r["lines"] - r["rivet_lines"] for r in rows]
    print(f"Luau lines minus Rivet lines: from {min(diff)} to {max(diff)}")
    print()
    print("The ten longest lines, with each file's size against its Rivet:")
    print(f"{'longest':>8} {'lines':>6} {'bytes':>8} {'Rivet B':>8} {'ratio':>6}  file")
    for r in sorted(rows, key=lambda r: -r["longest"])[:10]:
        print(f"{r['longest']:>8} {r['lines']:>6} {r['bytes']:>8} {r['rivet_bytes']:>8}"
              f" {r['bytes'] / r['rivet_bytes']:>5.1f}x  {r['file']}")
    print()
    print("Game-like programs:")
    for r in rows:
        if os.path.basename(r["file"]) in ("blaster.rivet", "hill-built.rivet"):
            print(f"{r['longest']:>8} {r['lines']:>6} {r['bytes']:>8} {r['rivet_bytes']:>8}"
                  f" {r['bytes'] / r['rivet_bytes']:>5.1f}x  {r['file']}")


main()
