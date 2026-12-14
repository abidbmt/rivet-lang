# Prints the first k random samples of what a detector matched, numbered, for the precision check.
# Each verdict in precision.tsv is one letter per sample, in this order: y (it is the pain) or n (it is not).
# TypeScript samples leave out tools, since the roblox-ts group in the ranking does.
# Run as: python3 samples.py code-luau 1 [k]     python3 samples.py fix-msg 17 [k]
import csv, json, os, sys
here = os.path.dirname(os.path.abspath(__file__))
ev, n = sys.argv[1], sys.argv[2]
k = int(sys.argv[3]) if len(sys.argv) > 3 else 20
if ev.startswith('code-'):
    s = json.load(open(os.path.join(here, 'out/code-samples.json'))).get(f"{ev[5:]}:{n}", dict(total=0, sample=[]))
    if ev == 'code-ts':
        tools = {r['repository'] for r in csv.DictReader(open(os.path.join(here, 'kinds.tsv')), delimiter='\t') if r['kind'] == 'tool'}
        s['sample'] = [it for it in s['sample'] if it['repo'] not in tools]
    print(f'# {ev} pain {n}: {s["total"]} matches, {len(s["sample"])} in the sample')
    for i, it in enumerate(s['sample'][:k]): print(f'{i + 1:2} {it["line"][:150]}   [{it["repo"]}]')
else:
    s = json.load(open(os.path.join(here, 'out/fix-samples.json'))).get(f"{n}:{ev[4:]}", dict(total=0, sample=[]))
    print(f'# {ev} pain {n}: {s["total"]} fixes')
    for i, it in enumerate(s['sample'][:k]):
        print(f'{i + 1:2} {it["subject"][:110]}   [{it["repo"]} {it["sha"]}]' + (f'\n     {" | ".join(e[:110] for e in it["evidence"][:2])}' if it['evidence'] else ''))
