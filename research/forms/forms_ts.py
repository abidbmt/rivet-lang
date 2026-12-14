# Counts the forms roblox-ts code is written in, beside forms.py's Luau: the same rules for which files count (the
# folders research/pains skips, tests left out, a file copied into several repositories counted once), in the
# roblox-ts projects research/pains/kinds.tsv lists, tools left out as rank.py leaves them out. Each file is read by
# TypeScript's own parser (count-ts.js); a file it cannot parse is left out and its lines are reported, and so is
# a file of data, as in forms.py.
#
# Run as: python3 forms_ts.py /tmp/rc/heads out/forms-ts.json
# Needs node and typescript 5.9.3:  npm install --prefix /tmp/tsparse typescript@5.9.3
import csv, hashlib, json, os, subprocess, sys
from collections import Counter, defaultdict

here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(here, '..', 'pains'))
from pains import SKIP_DIRS, TEST_PATH            # noqa: E402
from code import strip_ts                        # noqa: E402

TS_HOME = os.environ.get('TS_HOME', '/tmp/tsparse')


def main(root, out_path):
    code = json.load(open(os.path.join(here, '..', 'pains', 'out', 'code.json')))
    kinds = {r['repository']: r for r in csv.DictReader(open(os.path.join(here, '..', 'pains', 'kinds.tsv')), delimiter='\t')}
    repos = sorted(d for d, r in kinds.items() if r['language'] == 'roblox-ts' and r['kind'] != 'tool' and d in code)
    meta, owner = [], {}
    for d in repos:
        p = os.path.join(root, d)
        for dp, dn, fn in os.walk(p):
            dn[:] = sorted(x for x in dn if x not in SKIP_DIRS)
            for f in sorted(fn):
                if not f.endswith(('.ts', '.tsx')) or f.endswith('.d.ts'): continue
                fp = os.path.join(dp, f); rel = os.path.relpath(fp, p).replace(os.sep, '/')
                if TEST_PATH.search(rel): continue
                try: src = open(fp, errors='replace').read()
                except OSError: continue
                if len(src) > 2_000_000: continue
                lines = [l for l in strip_ts(src).splitlines() if l.strip()]
                if not lines: continue
                h = hashlib.sha1('\n'.join(l.strip() for l in lines).encode()).hexdigest()
                meta.append((d, rel, fp, h, len(lines)))
                if h not in owner or (code[d]['first'], d) < (code[owner[h]]['first'], owner[h]): owner[h] = d
    seen, todo = set(), []
    for t in meta:
        if owner[t[3]] != t[0] or t[3] in seen: continue
        seen.add(t[3]); todo.append(t)
    print(f'{len(todo)} files to read', file=sys.stderr)
    env = dict(os.environ, NODE_PATH=os.path.join(TS_HOME, 'node_modules'))
    r = subprocess.run(['node', os.path.join(here, 'count-ts.js')], input='\n'.join(t[2] for t in todo) + '\n',
                       capture_output=True, text=True, env=env)
    res = {}
    for line in r.stdout.splitlines():
        j = json.loads(line); res[j['path']] = j
    agg = defaultdict(lambda: dict(lines=0, files=0, unparsed_lines=0, unparsed_files=0, data_lines=0, data_files=0,
                                   forms=Counter(), names=Counter()))
    for d, rel, fp, h, nl in todo:
        a = agg[d]; j = res.get(fp)
        if not j or not j['ok']:
            a['unparsed_lines'] += nl; a['unparsed_files'] += 1; continue
        if j['forms'].get('table.items', 0) >= max(100, 0.8 * nl):          # a file of data, as forms.py
            a['data_lines'] += nl; a['data_files'] += 1; continue
        a['lines'] += nl; a['files'] += 1
        a['forms'].update(j['forms']); a['names'].update(j['names'])
    out = {d: dict(a, forms=dict(a['forms']), names=dict(a['names']), kind=kinds[d]['kind'], license=code[d]['license'],
                   head=code[d]['head']) for d, a in sorted(agg.items())}
    json.dump(out, open(out_path, 'w'), indent=0)


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
