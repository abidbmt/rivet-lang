# Builds corpus F for research/bench/tools.py: real Luau from licensed games and libraries in the
# collection, up to 2,500 lines a project, in a fixed order, about 250,000 lines in all.
#   python3 -I research/bench/tools-corpus.py research/out/census.json /tmp/rc/repos out/
import json, os, shutil, sys
census = json.load(open(sys.argv[1]))
repos, dest = sys.argv[2], sys.argv[3]
OK = ("MIT", "Apache-2.0", "BSD", "ISC", "MPL-2.0", "Unlicense", "zlib", "0BSD", "CC0")
SKIP = {"packages", "node_modules", "vendor", "_index", "devpackages", "serverpackages", ".git", "include", "out", "build", "dist"}
total, projects = 0, 0
for r in sorted(census, key=lambda r: r["name"].lower()):
    if r.get("source") != "repository" or r.get("kind") not in ("game", "library", "framework") or r.get("language") != "luau":
        continue
    if not any((r.get("license") or "").startswith(x) for x in OK):
        continue
    src = os.path.join(repos, r["name"].replace("/", "_"))
    if not os.path.isdir(src):
        continue
    lines = 0
    for root, dirs, files in os.walk(src):
        dirs[:] = sorted(d for d in dirs if d.lower() not in SKIP)
        for f in sorted(files):
            if not f.endswith((".lua", ".luau")):
                continue
            p = os.path.join(root, f)
            try:
                n = open(p, encoding="utf-8").read().count("\n")
            except (UnicodeDecodeError, OSError):
                continue
            if n == 0 or n > 3000 or lines + n > 2500:
                continue
            out = os.path.join(dest, os.path.relpath(p, repos))
            os.makedirs(os.path.dirname(out), exist_ok=True)
            shutil.copyfile(p, out)
            lines += n
    if lines:
        total += lines
        projects += 1
    if total >= 250000:
        break
print(f"{projects} projects, {total} lines")
