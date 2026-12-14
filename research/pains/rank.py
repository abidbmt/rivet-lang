# Ranks the 40 pains from code.py's and fixes.py's counts, by kind of project, and writes ranking.md and
# out/ranking.json.
#
# Code: for each project, the lines that go to a pain per 1,000 lines of its code (tests left out); for each
# kind, the mean over its projects with at least 300 lines, so each project weighs the same and one big
# monorepo does not decide a kind. Fixes: for each project, the share of its bug-fix commits that show the pain;
# for each kind, the mean over its projects with at least 10 fixes. Both are scaled by the detector's precision,
# measured by reading a random sample of what it matched (precision.tsv). Each kind ranks the pains on each
# measure; a pain's score is the mean of its two places, as a fraction (1 is first, 0 is last); the overall
# order is the mean score over the four kinds, so games count as much as libraries though they are fewer.
#
# Run as: python3 rank.py
import csv, json, os, sys
from collections import defaultdict
here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here)
from pains import PAINS

MIN_LINES, MIN_FIXES = 300, 10
KINDS = ['game', 'library', 'framework', 'tool']
PLURAL = dict(game='games', library='libraries', framework='frameworks', tool='tools')
PLURAL['roblox-ts'] = 'roblox-ts'
CONFIG = {n for n, p in PAINS.items() if p['kind'] == 'config'}


def load():
    code = json.load(open(os.path.join(here, 'out/code.json')))
    fixes = json.load(open(os.path.join(here, 'out/fixes.json')))
    kinds = {r['repository']: r for r in csv.DictReader(open(os.path.join(here, 'kinds.tsv')), delimiter='\t')}
    prec = {}
    for r in csv.DictReader(open(os.path.join(here, 'precision.tsv')), delimiter='\t'):
        v = r['verdicts'].strip()
        if v: prec[(int(r['pain']), r['evidence'])] = (v.count('y'), len(v))
    return code, fixes, kinds, prec


def p_of(prec, n, ev):
    y, k = prec.get((n, ev), (None, 0))
    return y / k if k else 1.0


def code_num(c, n, lang):
    if n in CONFIG: return c['config'].get(str(n), 0)
    if n == 15: return c['dup15'] if lang == 'luau' else 0
    return c['pains_' + lang].get(str(n), 0)


def main():
    code, fixes, kinds, prec = load()
    groups = {k: [d for d, r in kinds.items() if r['kind'] == k and r['language'] == 'luau'] for k in KINDS}
    # roblox-ts projects that run in a game; its tools (compilers, CLIs, plugins) are mostly Node code.
    groups['roblox-ts'] = [d for d, r in kinds.items() if r['language'] == 'roblox-ts' and r['kind'] != 'tool']
    out = {}
    for g, repos in groups.items():
        lang = 'ts' if g == 'roblox-ts' else 'luau'
        crepos = [d for d in repos if code[d][lang] >= MIN_LINES]
        frepos = [d for d in repos if d in fixes and fixes[d]['fixes'] >= MIN_FIXES]
        res = {}
        for n in PAINS:
            has_code = PAINS[n]['kind'] is not None and (lang == 'luau' or PAINS[n]['ts'] or n in CONFIG)
            pc = p_of(prec, n, 'code-' + lang) if n not in CONFIG else 1.0
            rates = []
            for d in crepos:
                den = code[d][lang] + (code[d]['ts' if lang == 'luau' else 'luau'] if n in CONFIG else 0)
                rates.append(code_num(code[d], n, lang) / den * 1000 * pc)
            pm, pd, pb = (p_of(prec, n, 'fix-msg'), p_of(prec, n, 'fix-diff'), p_of(prec, n, 'fix-both'))
            shares, total, touched = [], 0.0, 0
            for d in repos:
                if d not in fixes: continue
                x = fixes[d]['pains'].get(str(n))
                adj = ((x['msg'] - x['both']) * pm + (x['diff'] - x['both']) * pd + x['both'] * pb) if x else 0.0
                total += adj; touched += bool(x)
                if d in frepos: shares.append(adj / fixes[d]['fixes'])
            res[n] = dict(
                code=(sum(rates) / len(rates)) if has_code and rates else None,
                code_any=(sum(1 for r in rates if r > 0) / len(rates)) if has_code and rates else None,
                code_lines=round(sum(code_num(code[d], n, lang) for d in repos) * pc) if has_code else None,
                fix=sum(shares) / len(shares) if shares else 0.0,
                fix_count=round(total), fix_repos=touched)
        for key in ('code', 'fix'):
            order = sorted((n for n in PAINS if res[n][key] is not None), key=lambda n: -res[n][key])
            for i, n in enumerate(order):
                res[n][key + '_rank'] = i + 1
                res[n][key + '_place'] = 1 - i / (len(order) - 1)
        for n in PAINS:
            places = [res[n][k + '_place'] for k in ('code', 'fix') if res[n].get(k + '_place') is not None]
            res[n]['score'] = sum(places) / len(places)
        order = sorted(PAINS, key=lambda n: -res[n]['score'])
        for i, n in enumerate(order): res[n]['rank'] = i + 1
        out[g] = dict(projects=len(repos), code_projects=len(crepos), fix_projects=len(frepos),
                      lines=sum(code[d][lang] for d in repos), fixes=sum(fixes[d]['fixes'] for d in repos if d in fixes),
                      pains=res)
    overall = {n: sum(out[k]['pains'][n]['score'] for k in KINDS) / len(KINDS) for n in PAINS}
    order = sorted(PAINS, key=lambda n: -overall[n])
    json.dump(dict(groups=out, overall={n: dict(score=overall[n], rank=i + 1) for i, n in enumerate(order)}),
              open(os.path.join(here, 'out/ranking.json'), 'w'), indent=1)
    write_md(out, overall, order, prec)


def f1(x): return '—' if x is None else f'{x:.1f}'


def pct(x): return f'{100 * x:.1f}%'


def write_md(out, overall, order, prec):
    L = []
    L.append('# The 40 pains, ranked by real code\n')
    L.append('Written by `rank.py` from `out/code.json`, `out/fixes.json`, `kinds.tsv` and `precision.tsv`. '
             'How each number is made is in [README.md](README.md).\n')
    L.append('| Group | Projects | Lines of code | Counted for code (≥300 lines) | Bug-fix commits | Counted for fixes (≥10 fixes) |')
    L.append('|---|---|---|---|---|---|')
    for g in KINDS + ['roblox-ts']:
        o = out[g]
        L.append(f"| {PLURAL[g]}{' (Luau)' if g != 'roblox-ts' else ' (games, libraries and frameworks, TypeScript)'} | {o['projects']} | {o['lines']:,} | {o['code_projects']} | {o['fixes']:,} | {o['fix_projects']} |")
    L.append('\n## The order\n')
    L.append('Overall is the mean of the four kinds\' scores. Each kind\'s column is its own place for the pain, from its code and fixes together. '
             '"Code" is lines per 1,000 lines of code, the mean over projects; "fixes" is the share of bug-fix commits, the mean over projects. Both are after precision.\n')
    L.append('| Overall | Pain | Games | Libraries | Frameworks | Tools | Games: code | Games: fixes | Libraries: code | Libraries: fixes | roblox-ts: code | roblox-ts: fixes |')
    L.append('|---|---|---|---|---|---|---|---|---|---|---|---|')
    for i, n in enumerate(order):
        g, l, fw, t, ts = (out[k]['pains'][n] for k in KINDS + ['roblox-ts'])
        L.append(f"| {i + 1} | {n}. {PAINS[n]['short']} | {g['rank']} | {l['rank']} | {fw['rank']} | {t['rank']} | "
                 f"{f1(g['code'])} | {pct(g['fix'])} | {f1(l['code'])} | {pct(l['fix'])} | {f1(ts['code'])} | {pct(ts['fix'])} |")
    for g in KINDS + ['roblox-ts']:
        o = out[g]
        L.append(f"\n## {'roblox-ts projects' if g == 'roblox-ts' else PLURAL[g].capitalize()}\n")
        L.append(f"{o['projects']} projects, {o['lines']:,} lines of {'TypeScript' if g == 'roblox-ts' else 'Luau'} (tests left out), {o['fixes']:,} bug-fix commits. "
                 f"Code is the mean over the {o['code_projects']} projects with at least {MIN_LINES} lines; fixes over the {o['fix_projects']} with at least {MIN_FIXES} fixes.\n")
        L.append('| Place | Pain | Code per 1,000 lines | Projects with any | Lines | Code place | Share of fixes | Fixes | Projects with a fix | Fix place |')
        L.append('|---|---|---|---|---|---|---|---|---|---|')
        for n in sorted(PAINS, key=lambda n: o['pains'][n]['rank']):
            r = o['pains'][n]
            L.append(f"| {r['rank']} | {n}. {PAINS[n]['short']} | {f1(r['code'])} | {'—' if r['code_any'] is None else pct(r['code_any'])} | "
                     f"{'—' if r['code_lines'] is None else format(r['code_lines'], ',')} | {r.get('code_rank', '—')} | {pct(r['fix'])} | {r['fix_count']:,} | {r['fix_repos']} | {r['fix_rank']} |")
    L.append('\n## Precision\n')
    L.append('Of a random sample of what each detector matched, the share that really is the pain (precision.tsv; the samples and verdicts are in out/precision-samples.json). '
             'Every count above is scaled by it. "—" is a detector that does not exist; config counts are exact.\n')
    L.append('| Pain | Code (Luau) | Code (TypeScript) | Fix: message only | Fix: diff only | Fix: both |')
    L.append('|---|---|---|---|---|---|')
    for n in PAINS:
        cells = []
        for ev in ('code-luau', 'code-ts', 'fix-msg', 'fix-diff', 'fix-both'):
            y, k = prec.get((n, ev), (None, 0))
            cells.append(f'{y}/{k}' if k else '—')
        L.append(f"| {n}. {PAINS[n]['short']} | " + ' | '.join(cells) + ' |')
    open(os.path.join(here, 'ranking.md'), 'w').write('\n'.join(L) + '\n')


if __name__ == '__main__':
    main()
