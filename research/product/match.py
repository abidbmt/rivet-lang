"""Finds, for each item in items.py, the DevForum topics that ask for it, the collected
projects built to do it, and the bug fixes no pain matched that are about it. Writes
out/devforum.tsv, out/projects.tsv and out/fixes.tsv, each row an item and one match, for
reading by hand (verdicts.tsv).

Run as: python3 -I research/product/match.py   (from the repository's top)
"""
import csv, json, os, re, sys

here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here)
from items import ITEMS  # noqa: E402

top = os.path.dirname(os.path.dirname(here))
csv.field_size_limit(10**8)


def rx(p):
    return re.compile(p, re.I)


topics = list(csv.DictReader(open(os.path.join(top, 'research/pains/new/devforum.tsv')), delimiter='\t'))
projects = list(csv.DictReader(open(os.path.join(top, 'research/pains/kinds.tsv')), delimiter='\t'))
fixes = json.load(open(os.path.join(top, 'research/pains/out/unmatched-fixes.json')))

os.makedirs(os.path.join(here, 'out'), exist_ok=True)
seen = set()
with open(os.path.join(here, 'out/devforum.tsv'), 'w') as f:
    f.write('item\tid\tlikes\tcategory\ttitle\n')
    for it in ITEMS:
        r = rx(it['df'])
        for t in topics:
            key = (it['id'], t['id'])
            if r.search(t['title']) and key not in seen:
                seen.add(key)
                f.write(f"{it['id']}\t{t['id']}\t{t['likes']}\t{t['category']}\t{t['title']}\n")

with open(os.path.join(here, 'out/projects.tsv'), 'w') as f:
    f.write('item\trepository\tkind\treadme\n')
    for it in ITEMS:
        for p in projects:
            if it['proj'] == r'^PLUGIN$':
                hit = p['plugin'] == '1'
            else:
                hit = rx(it['proj']).search(p['repository'].replace('_', ' ') + ' ' + p['readme'])
            if hit:
                f.write(f"{it['id']}\t{p['repository']}\t{p['kind']}\t{p['readme'][:150]}\n")

with open(os.path.join(here, 'out/fixes.tsv'), 'w') as f:
    f.write('item\trepository\tsha\tby\tmessage\n')
    for it in ITEMS:
        rm, rf = rx(it['fix']), rx(it['files'])
        for x in fixes:
            by = 'msg' if rm.search(x['msg'].split('\n')[0]) else ('files' if any(rf.search(p) for p in x['files']) else '')
            if by:
                f.write(f"{it['id']}\t{x['repo']}\t{x['sha']}\t{by}\t{' '.join(x['msg'].split())[:150]}\n")
