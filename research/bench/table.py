#!/usr/bin/env python3
"""Prints a benchmark's saved run (name.out, from run.sh) as Markdown tables: one per workload,
a row per library, a column per run (on Roblox, native, interpreted), in microseconds per op.

    python3 research/bench/table.py cleanup
"""
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))


def main():
    runs, cur = {}, None
    for line in open(os.path.join(HERE, sys.argv[1] + ".out"), encoding="utf-8"):
        if line.startswith("== "):
            cur = line[3:].split(",")[0].strip()
            continue
        m = re.match(r"(.*) \| (.*) \| ([\d.]+) us", line.strip())
        if m:
            runs.setdefault(m[1], {}).setdefault(m[2], {})[cur] = float(m[3])
    cols = [c for c in ("on Roblox", "native", "interpreted") if any(c in v for rows in runs.values() for v in rows.values())]
    for title, rows in runs.items():
        print(f"**{title}**, µs each\n")
        print("| | " + " | ".join(cols) + " |")
        print("|---|" + "---|" * len(cols))
        for lib, v in rows.items():
            print(f"| {lib} | " + " | ".join(f"{v[c]:,.2f}" if c in v else "" for c in cols) + " |")
        print()


if __name__ == "__main__":
    main()
