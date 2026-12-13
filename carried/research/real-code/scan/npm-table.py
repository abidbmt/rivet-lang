# Part of research/real-code (2026-12-13). Writes ../scanned-npm.md from the npm pass: npm-collect.py's packages,
# analyze.py over the cloned repositories, and analyze.py --published over the tarballs of the rest.
# Run as: python3 npm-table.py <npm.json> <analysis of clones.json> <folder of clones> <analysis of tarballs.json>
#                              <folder of tarballs> <file of repositories that failed to clone>
import json, os, re, subprocess, sys
from collections import Counter, defaultdict
here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here)
repo_of = __import__('npm-repos').repo_of
npm = json.load(open(sys.argv[1])); pk = npm['packages']
ar, rroot, at, troot = json.load(open(sys.argv[2])), sys.argv[3], json.load(open(sys.argv[4])), sys.argv[5]
gone = sorted({l.split()[1] for l in open(sys.argv[6]) if l.strip()}, key=str.lower)
counted = {}
for f, where in (('repos.txt', 'scanned.md'), ('discord-repos.txt', 'scanned-discord.md')):
    for l in open(os.path.join(here, f)):
        if l.strip(): counted.setdefault(l.strip().lower(), where)
LANG = {'.rs': 'Rust', '.ts': 'TypeScript', '.tsx': 'TypeScript', '.js': 'JavaScript', '.go': 'Go', '.py': 'Python', '.c': 'C', '.cpp': 'C++', '.h': 'C', '.hpp': 'C++', '.cs': 'C#', '.zig': 'Zig', '.kt': 'Kotlin', '.java': 'Java'}
FEAT = ['strict', 'native', 'buffer', 'remotes', 'datastore', 'step', 'parallel']

def lic_of(r, folder, pkgs):
    lic = r['license']
    if lic.startswith('other:'): return 'Its own'
    if lic: return lic
    named = sorted({p['license'] for p in pkgs if p.get('license')})
    if named: return 'None; package.json says ' + ', '.join(named)
    return 'None'

def main_lang(r, published):
    other = defaultdict(int)
    for ext, n in r['other'].items(): other[LANG[ext]] += n
    main = 'Luau'
    if other:
        lang, n = max(other.items(), key=lambda x: x[1])
        if n > r['loc']: main = lang
    return main, sum(other.values())

def pkg_cell(ps):
    names = sorted(p['name'] for p in ps)
    shown = ', '.join(f'`{n}`' for n in names[:3])
    return shown + (f' and {len(names) - 3} more' if len(names) > 3 else '')

by_repo = defaultdict(list)
for p in pk:
    r = repo_of(p)
    if r: by_repo[r.lower()].append(p)
gone_l = {g.lower() for g in gone}
rows = []
for d, r in ar.items():
    name = d.replace('_', '/', 1)
    ps = by_repo[name.lower()]
    commit = subprocess.run(['git', '-C', os.path.join(rroot, d), 'rev-parse', '--short=10', 'HEAD'], capture_output=True, text=True).stdout.strip()
    main, oth = main_lang(r, False)
    rows.append(dict(link=f'[{name}](https://github.com/{name})', at=f'`{commit}`', lic=lic_of(r, os.path.join(rroot, d), ps), main=main,
                     loc=r['loc'], oth=oth, first=r['first'], last=r['last'], commits=r['commits'], authors=r['authors'],
                     f={k: r['fcounts'][k] + r['tsfcounts'][k] for k in FEAT}, ps=ps, src='repository', key=name.lower()))
tar_by = {p['name'].lstrip('@').replace('/', '_', 1): p for p in pk}
for d, r in at.items():
    p = tar_by[d]
    main, oth = main_lang(r, True)
    vers = [t for t in (p.get('first'), p.get('published')) if t]
    rows.append(dict(link=f'[{p["name"]}](https://www.npmjs.com/package/{p["name"]})', at=p['version'], lic=lic_of(r, None, [p]),
                     main=main, loc=r['loc'], oth=oth, first=(p.get('first') or '')[:10], last=(p.get('published') or '')[:10],
                     commits=f'{p["nversions"]} versions', authors=len(p.get('maintainers') or []),
                     f={k: r['fcounts'][k] + r['tsfcounts'][k] for k in FEAT}, ps=[p],
                     src='tarball; repository gone' if repo_of(p) and repo_of(p).lower() in gone_l else 'tarball; names no repository', key=p['name']))
for x in rows: x['dl'] = sum(p.get('downloads') or 0 for p in x['ps'])
rows.sort(key=lambda x: (-x['dl'], -(x['loc'] + x['oth']), x['key']))

# Depended on: other packages of the set naming it in dependencies or peerDependencies of their newest version, leaving
# out packages from the same repository or with a maintainer in common, as rank.py leaves out Wally's same scope.
names = {p['name'] for p in pk}
rev = Counter()
for p in pk:
    for dname in p.get('deps', []):
        if dname not in names or dname == p['name']: continue
        q = next(o for o in pk if o['name'] == dname)
        same_repo = repo_of(p) and repo_of(q) and repo_of(p).lower() == repo_of(q).lower()
        if same_repo or set(p.get('maintainers') or []) & set(q.get('maintainers') or []): continue
        rev[dname] += 1

already = sorted({repo_of(p) for p in pk if repo_of(p) and repo_of(p).lower() in counted}, key=str.lower)
nrepo = sum(1 for p in pk if repo_of(p))
in2026 = sum(1 for p in pk if (p.get('published') or '').startswith('2026'))
first2026 = sum(1 for p in pk if (p.get('first') or '').startswith('2026'))
nolic = sum(1 for p in pk if not p.get('license'))
dep = sum(1 for p in pk if p.get('deprecated'))
scope = Counter(p['name'].split('/')[0] if '/' in p['name'] else p['name'] for p in pk)
mains = Counter(x['main'] for x in rows if x['src'] == 'repository')
lics = Counter(re.sub(r'^None.*', 'None', x['lic']) for x in rows)
tar_rows = [x for x in rows if x['src'] != 'repository']
fy = Counter((x['first'] or '?')[:4] for x in rows if x['src'] == 'repository')
ly = Counter((x['last'] or '?')[:4] for x in rows if x['src'] == 'repository')
summary = dict(packages=len(pk), scopes=dict(scope), replica=npm['replica'], search=npm['search'], search_only=npm['search_only'],
               with_repo=nrepo, repos=len(by_repo), already=len(already), cloned=len(ar), gone=len(gone), tarballs=len(at),
               published_2026=in2026, first_2026=first2026, no_license=nolic, deprecated=dep,
               downloads=sum(p.get('downloads') or 0 for p in pk), main_languages=dict(mains), licenses=dict(lics),
               first_year=dict(sorted(fy.items())), last_year=dict(sorted(ly.items())),
               luau_lines=sum(x['loc'] for x in rows if x['src'] == 'repository'),
               ts_lines=sum(ar[d]['tsloc'] for d in ar), published_luau_lines=sum(x['loc'] for x in tar_rows))

out = ['# npm: every @rbxts package, with Flamework and roblox-ts', '',
       f"Made by `scan/npm-collect.py`, `scan/npm-repos.py`, `scan/npm-clone.sh`, `scan/npm-tarballs.py`, `scan/analyze.py` and `scan/npm-table.py` on {npm['read']}. "
       f"npm is where roblox-ts packages live. Read: every package of the `@rbxts` scope ({scope['@rbxts']}), of `@flamework` ({scope['@flamework']}) with `rbxts-transformer-flamework` (Flamework, whose macros live in the transformer), and `roblox-ts` itself (the compiler), "
       f"{len(pk)} packages. The scope was listed twice, because neither list is whole: npm's replica gave {npm['replica']} names and npm's search {npm['search']}, "
       f"{len(npm['search_only'])} of them only in the search ({', '.join('`' + n + '`' for n in npm['search_only'])}).", '',
       f"{nrepo} packages name a GitHub repository, in their newest version or the newest one that names any (three by hand: `@flamework/components`, `@flamework/networking` and `@rbxts/compiler-types` name none; `scan/npm-repos.py` holds where they live), {len(by_repo)} repositories in all. "
       f"{len(already)} of these are already counted in [scanned.md](scanned.md) or [scanned-discord.md](scanned-discord.md) and are not repeated here. Of the rest, {len(ar)} were cloned and counted, and {len(gone)} could not be cloned (deleted, renamed or private), listed at the end. "
       f"Each package with no repository, or whose repository is gone, was counted from its newest tarball instead: {len(at)} packages. So every package is counted, once, in one row of the table below.", '',
       'Columns are as in [scanned-discord.md](scanned-discord.md), with three changes for roblox-ts. '
       '**Each feature column counts Luau and TypeScript files together**: the same patterns run over both (a TypeScript file that calls `FireServer` or `GetDataStore` counts), so a project written in TypeScript shows what it does; `--!strict` and `--!native` only exist in Luau. '
       '**A tarball row** links the package on npm, names its version for the commit, its first and newest publish for the commits, its number of versions for the commit count and its maintainers for the authors; its Luau lines are the Luau it published, mostly what roblox-ts wrote from TypeScript, and its other lines are mostly `.d.ts` types. '
       '**Downloads** are npm\'s for the month before the read, summed over every package a row holds. Rows are sorted by downloads.', '',
       '| Repository or package | Commit | License | Main language | Luau lines | Other lines | First commit | Last commit | Commits | Authors | strict | native | buffer | remotes | data | step | parallel | npm packages | Downloads a month | Counted from |',
       '|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|']
for x in rows:
    f = x['f']
    out.append(f"| {x['link']} | {x['at']} | {x['lic']} | {x['main']} | {x['loc']:,} | {x['oth']:,} | {x['first']} | {x['last']} | {x['commits']} | {x['authors']} | "
               f"{f['strict']} | {f['native']} | {f['buffer']} | {f['remotes']} | {f['datastore']} | {f['step']} | {f['parallel']} | {pkg_cell(x['ps'])} | {x['dl']:,} | {x['src']} |")
out += ['', '## The most depended-on packages on npm', '',
        f"How many other packages of these {len(pk)} name each one in `dependencies` or `peerDependencies` of their newest version, leaving out packages from the same repository or with a maintainer in common, as Wally's count leaves out the same scope. "
        "A sign of how established a package is; like Wally's, it counts packages, not games, which npm cannot see.", '',
        '| Package | Depended on by | Downloads a month | License |', '|---|---|---|---|']
lic_by = {p['name']: p.get('license') or 'none given' for p in pk}
dl_by = {p['name']: p.get('downloads') or 0 for p in pk}
for n, c in sorted(rev.items(), key=lambda x: (-x[1], x[0]))[:40]:
    out.append(f'| `{n}` | {c} | {dl_by[n]:,} | {lic_by[n]} |')
out += ['', '## Already counted elsewhere', '', ', '.join(f'`{a}`' for a in already) + '.', '',
        '## Could not be cloned', '', 'Their packages are counted from their tarballs above.', '', ', '.join(f'`{g}`' for g in gone) + '.', '']
open(os.path.join(here, '..', 'scanned-npm.md'), 'w').write('\n'.join(out))
json.dump(summary, open(os.path.join(here, 'npm-summary.json'), 'w'), indent=1)
print(json.dumps(summary, indent=1))
print('top depended', sorted(rev.items(), key=lambda x: -x[1])[:15])
