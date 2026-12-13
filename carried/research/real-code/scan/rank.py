# Part of research/real-code (2026-12-13). Paths are where that scan put things: /tmp/dl/wally-index for a clone of
# UpliftGames/wally-index, /tmp/repos for one clone per line of repos.txt, /tmp/scan for the outputs.
import json, re
from collections import Counter, defaultdict
a = json.load(open('all.json'))
rev = Counter()
for o in a:
    if o['reg']!='wally': continue
    for d in o.get('deps',[]):
        n = d.split('@')[0].lower()
        if n.split('/')[0] != o['name'].split('/')[0].lower():  # not same scope
            rev[n]+=1
w = [o for o in a if o['reg']=='wally']
for o in w: o['rev']=rev[o['name'].lower()]
w.sort(key=lambda o:-o['rev'])
for o in w[:160]:
    print(o['rev'], o['nversions'], o['name'], o['license'], (o['repo'] or '')[:60], '|', (o['desc'] or '')[:70])
