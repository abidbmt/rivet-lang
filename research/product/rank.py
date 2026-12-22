"""Ranks what Anvil is missing, as research/pains/rank.py ranks the pains: each measure gives a
place, as a fraction (1 is first, 0 is last; ties share the mean of their places), and an item's
score is the mean of its places. Writes ranking.md and out/ranking.json.

Product items (items.py) have three measures:
  standard   the share of the reference toolchains that ship it, y 1 and p 0.5, over the
             columns where it means something
  built      collected Roblox projects built to do it (verdicts.py, read by hand)
  asked      likes on the DevForum top topics that ask for it (verdicts.py, read by hand)
Language features (language.py) have three:
  standard   the share of the eight languages that have it
  roblox     the Luau that does its job in the collected code, per 1,000 lines
  ours       our own games' and ports' workarounds (own.py, read by hand)

Run as: python3 -I research/product/rank.py   (from the repository's top)
"""
import csv, json, os, sys

here = os.path.dirname(os.path.abspath(__file__))
top = os.path.dirname(os.path.dirname(here))
sys.path.insert(0, here)
from items import ITEMS, TOOLCHAINS  # noqa: E402
from language import FEATURES, LANGS  # noqa: E402
from verdicts import DEVFORUM, PROJECTS  # noqa: E402
import own  # noqa: E402

# What the owner had to ask for, though every toolchain ships it.
OWNER = {
    'P1': 'asked for `anvil setup` (2026-12-15)',
    'P2': '"It would be nice if i could just run an update command" (2026-12-15)',
    'P6': 'asked for `anvil new` (2026-12-15)',
}


def share(cells):
    v = [c for c in cells.values() if c != '-']
    return sum({'y': 1, 'p': 0.5, 'n': 0}[c] for c in v) / len(v) if v else None


def places(values):
    """id -> value (None left out) to id -> place as a fraction, ties sharing their mean."""
    have = sorted((v, k) for k, v in values.items() if v is not None)
    n = len(have)
    out, i = {}, 0
    have.sort(key=lambda x: -x[0])
    while i < n:
        j = i
        while j + 1 < n and have[j + 1][0] == have[i][0]:
            j += 1
        mean_rank = (i + j) / 2  # 0-based
        for _, k in have[i:j + 1]:
            out[k] = 1 - mean_rank / (n - 1) if n > 1 else 1.0
        i = j + 1
    return out


def rank(rows, measures):
    """Ranks the rows Anvil has not built; built ones, and those with a written reason why not, are
    listed after, unranked."""
    done = ('built', 'not')
    built = [r for r in rows if r['anvil'].startswith(done)]
    rows = [r for r in rows if not r['anvil'].startswith(done)]
    p = {m: places({r['id']: r[m] for r in rows}) for m in measures}
    for r in rows:
        got = [p[m][r['id']] for m in measures if r['id'] in p[m]]
        r['score'] = sum(got) / len(got)
        for m in measures:
            r[m + '_place'] = p[m].get(r['id'])
    rows.sort(key=lambda r: (-r['score'], int(r['id'][1:])))
    for i, r in enumerate(rows):
        r['rank'] = i + 1
    for r in built:
        r['rank'], r['score'] = status(r['anvil']), None
    return rows + built


def products():
    likes = {}
    for t in csv.DictReader(open(os.path.join(top, 'research/pains/new/devforum.tsv')), delimiter='\t'):
        likes[t['id']] = (int(t['likes']), t['title'])
    kinds = list(csv.DictReader(open(os.path.join(top, 'research/pains/kinds.tsv')), delimiter='\t'))
    plugins = [k['repository'] for k in kinds if k['plugin'] == '1']
    rows = []
    for it in ITEMS:
        keep = PROJECTS[it['id']]
        if it['id'] == 'P7':
            keep = plugins
        topics = DEVFORUM[it['id']]
        missing = [t for t in topics if t not in likes]
        assert not missing, (it['id'], missing)
        rows.append(dict(id=it['id'], area=it['area'], name=it['name'], anvil=it['anvil'],
                         standard=share(it['std']), built=None if keep is None else len(keep),
                         asked=sum(likes[t][0] for t in topics), topics=len(topics),
                         std=it['std'], owner=OWNER.get(it['id'])))
    return rank(rows, ['standard', 'built', 'asked'])


def language():
    forms = json.load(open(os.path.join(top, 'research/forms/out/forms.json')))
    summary = json.load(open(os.path.join(top, 'research/forms/out/summary.json')))
    lines = sum(p['lines'] for p in forms.values())
    rows = []
    for f in FEATURES:
        rate = projects = None
        if f['luau']:
            if f['luau'][0].startswith('form:'):
                s = summary[f['luau'][0][5:]]
                rate, projects = s['all'], s['projects']
            else:
                uses = sum(p['names'].get(n, 0) for p in forms.values() for n in f['luau'])
                rate = uses / lines * 1000
                projects = sum(1 for p in forms.values() if any(n in p['names'] for n in f['luau'])) / len(forms)
        rows.append(dict(id=f['id'], name=f['name'], anvil=f['anvil'],
                         standard=None if f['std'] is None else share(f['std']),
                         roblox=rate, roblox_projects=projects, ours=f['own'], std=f['std'],
                         before=f.get('before'), where=f.get('where')))
    return rank(rows, ['standard', 'roblox', 'ours']), len(forms), lines


def status(s):
    return s.split(':')[0]


def cells(std, cols):
    if std is None:
        return ' | '.join('—' for _ in cols)
    return ' | '.join({'y': '✓', 'p': '½', 'n': '·', '-': '—'}[std[c]] for c in cols)


def f(x, d=2):
    return '—' if x is None else (f'{x:.{d}f}' if isinstance(x, float) else str(x))


def main():
    prod = products()
    lang, n_forms, n_lines = language()
    json.dump(dict(products=prod, language=lang), open(os.path.join(here, 'out/ranking.json'), 'w'), indent=1)
    L = ['# What Anvil is missing, ranked', '',
         'Written by `rank.py`. How each number is made is in [README.md](README.md). '
         'Each measure gives a place from 1 (first) to 0 (last); the score is the mean of the places. '
         'Items Anvil has built, and those with a written reason why not ("not"), are listed but are not gaps.', '',
         '## The product: getting, learning, writing, running and shipping Anvil', '',
         '"Standard" is the share of the ten reference toolchains that ship the item (✓ ships it, ½ part, · not, — not Roblox\'s). '
         '"Built" counts the collected Roblox projects made to do it, out of 1,046. '
         '"Asked" is the likes on the DevForum top topics that ask for it, out of 3,395 topics.', '',
         '| Rank | Item | Anvil today | Standard | Built | Asked (topics) | Score | ' + ' | '.join(TOOLCHAINS) + ' |',
         '|---|---|---|---|---|---|---|' + '---|' * len(TOOLCHAINS)]
    for r in prod:
        owner = ' **The owner asked.**' if r['owner'] else ''
        L.append(f"| {r['rank']} | {r['id']}. {r['name']}{owner} | {status(r['anvil'])} | {f(r['standard'])} | "
                 f"{f(r['built'])} | {r['asked']} ({r['topics']}) | {f(r['score'])} | {cells(r['std'], TOOLCHAINS)} |")
    L += ['', '## The language', '',
          f'"Standard" is the share of eight languages that have the feature. "Roblox" is the Luau that does its job in the '
          f'collected code, per 1,000 lines, over {n_forms} projects and {n_lines:,} lines, with the share of projects that use it. '
          f'"Ours" counts the places our games and ports do it by hand ({own.n_lines:,} lines). — is a measure that does not apply. '
          'A feature Anvil has built is listed last, unranked.', '',
          '| Rank | Feature | Anvil today | Standard | Roblox per 1,000 lines (projects) | Ours | Score | ' + ' | '.join(LANGS) + ' |',
          '|---|---|---|---|---|---|---|' + '---|' * len(LANGS)]
    for r in lang:
        rb = '—' if r['roblox'] is None else f"{r['roblox']:.2f} ({100 * r['roblox_projects']:.0f}%)"
        L.append(f"| {r['rank']} | {r['id']}. {r['name']} | {status(r['anvil'])} | {f(r['standard'])} | {rb} | "
                 f"{f(r['ours'])} | {f(r['score'])} | {cells(r['std'], LANGS)} |")
    L += ['', '## What Anvil has of each', '']
    for r in prod:
        L.append(f"- **{r['id']}. {r['name']}**: {r['anvil']}")
    L.append('')
    for r in lang:
        L.append(f"- **{r['id']}. {r['name']}**: {r['anvil']}")
    L += ['', '## Precision', '',
          'What each pattern matched and what was kept after reading it (verdicts.py). The projects for P7 are every '
          'project kinds.py marks as a Studio plugin, so nothing was matched by a pattern; P23 is not counted (README.md, "Limits").', '',
          '| Item | DevForum topics matched | Kept | Projects matched | Kept |', '|---|---|---|---|---|']
    df = list(csv.DictReader(open(os.path.join(here, 'out/devforum.tsv')), delimiter='\t'))
    pj = list(csv.DictReader(open(os.path.join(here, 'out/projects.tsv')), delimiter='\t'))
    for it in ITEMS:
        i = it['id']
        md = sum(1 for r in df if r['item'] == i)
        mp = sum(1 for r in pj if r['item'] == i)
        kp = PROJECTS[i]
        L.append(f"| {i}. {it['name']} | {md} | {len(DEVFORUM[i])} | {'—' if i in ('P7', 'P23') else mp} | "
                 f"{'all plugins' if i == 'P7' else ('—' if kp is None else len(kp))} |")
    L += ['', '## Our own code, before', '',
          'Where our games do by hand what a missing feature does.', '']
    for r in sorted(lang, key=lambda r: int(r['id'][1:])):
        if r['before']:
            L += [f"{r['id']}. {r['name']}: `{r['where']}`", '', '```anvil', r['before'], '```', '']
    open(os.path.join(here, 'ranking.md'), 'w').write('\n'.join(L).rstrip() + '\n')


if __name__ == '__main__':
    main()
