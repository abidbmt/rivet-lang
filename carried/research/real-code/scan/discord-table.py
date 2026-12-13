# Part of research/real-code (2026-12-13). Writes ../scanned-discord.md from the second pass over the Discord's forum.
# Run as: python3 discord-table.py <analysis.json from analyze.py> <folder of clones> <file of names that failed to clone>
import json, os, re, subprocess, sys
a = json.load(open(sys.argv[1])); root = sys.argv[2]
gone = [l.split()[1] for l in open(sys.argv[3]) if l.strip()]
names = [l.strip() for l in open(os.path.join(os.path.dirname(__file__), 'discord-repos.txt')) if l.strip()]
LANG = {'.rs': 'Rust', '.ts': 'TypeScript', '.tsx': 'TypeScript', '.js': 'JavaScript', '.go': 'Go', '.py': 'Python', '.c': 'C', '.cpp': 'C++', '.h': 'C', '.hpp': 'C++', '.cs': 'C#', '.zig': 'Zig', '.kt': 'Kotlin', '.java': 'Java'}
rows = []
for d, r in a.items():
    other = {}
    for ext, n in r['other'].items():
        other[LANG[ext]] = other.get(LANG[ext], 0) + n
    main = 'Luau'
    if other:
        lang, n = max(other.items(), key=lambda x: x[1])
        if n > r['loc']:
            main = lang
    commit = subprocess.run(['git', '-C', os.path.join(root, d), 'rev-parse', '--short=10', 'HEAD'], capture_output=True, text=True).stdout.strip()
    rows.append((r['loc'], d.replace('_', '/', 1), commit, r, main, sum(other.values())))
rows.sort(key=lambda x: (-x[0], x[1].lower()))
out = ['# The Discord, second pass: every repository its forum links', '',
       f'Made by `scan/analyze.py` and `scan/discord-table.py` on 2026-12-13. The `projects` forum of the Roblox OSS Community Discord had 830 posts; 597 link one or more GitHub repositories, {len(names)} in all ([scan/discord-repos.txt](scan/discord-repos.txt)). The {len(names) - len(rows) - len(gone)} already in [scanned.md](scanned.md) are counted there. Of the rest, {len(rows)} were cloned and counted below, and {len(gone)} could not be cloned (deleted, renamed or private), listed at the end. Posts that link a site, a DevForum thread or the Creator Store and no repository are not counted.',
       '', 'Columns are as in [scanned.md](scanned.md): lines are Luau lines that are not blank or comments, and each feature column counts the files that use it. "Main language" is Luau unless another language has more non-blank lines; "other lines" counts Rust, TypeScript, JavaScript, Go, Python, C, C++, C#, Zig, Kotlin and Java together. "None" under license means no license file was found at the top of the repository, so nothing in it may be copied; where a package file names a license without its text, the cell says so, and a port would first ask the author.', '',
       '| Repository | Commit | License | Main language | Luau lines | Other lines | First commit | Last commit | Commits | Authors | strict | native | buffer | remotes | data | step | parallel |',
       '|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|']
for loc, name, commit, r, main, oth in rows:
    lic = r['license'] or 'None'
    if not r['license']:
        for f in ('wally.toml', 'pesde.toml', 'Cargo.toml', 'package.json'):
            fp = os.path.join(root, name.replace('/', '_', 1), f)
            m = os.path.isfile(fp) and re.search(r'^\s*"?license"?\s*[=:]\s*"([^"]+)"', open(fp, errors='replace').read(), re.M)
            if m:
                lic = f'None; {f} says {m.group(1)}'
                break
    if lic.startswith('other:'):
        lic = 'Its own'
    f = r['fcounts']
    out.append(f"| [{name}](https://github.com/{name}) | `{commit}` | {lic} | {main} | {loc:,} | {oth:,} | {r['first']} | {r['last']} | {r['commits']} | {r['authors']} | {f['strict']} | {f['native']} | {f['buffer']} | {f['remotes']} | {f['datastore']} | {f['step']} | {f['parallel']} |")
out += ['', '## Could not be cloned', '', ', '.join(f'`{g}`' for g in sorted(gone, key=str.lower)) + '.', '']
open(os.path.join(os.path.dirname(__file__), '..', 'scanned-discord.md'), 'w').write('\n'.join(out))
print(len(rows), len(gone))
