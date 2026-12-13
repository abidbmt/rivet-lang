# Part of research/real-code (2026-12-13). Paths are where that scan put things: /tmp/dl/wally-index for a clone of
# UpliftGames/wally-index, /tmp/repos for one clone per line of repos.txt, /tmp/scan for the outputs.
import json, os, sys, urllib.request, glob
out = []
# Wally: latest non-prerelease version of each package
root = '/tmp/dl/wally-index'
def vkey(v):
    import re
    core = v.split('-')[0].split('+')[0]
    parts = [int(x) if x.isdigit() else 0 for x in core.split('.')]
    return (parts, '-' not in v)
for scope in os.listdir(root):
    d = os.path.join(root, scope)
    if not os.path.isdir(d) or scope.startswith('.'): continue
    for f in os.listdir(d):
        if f == 'owners.json': continue
        vers = []
        for line in open(os.path.join(d, f), encoding='utf-8', errors='replace'):
            line=line.strip()
            if not line: continue
            try: vers.append(json.loads(line))
            except Exception: pass
        if not vers: continue
        best = max(vers, key=lambda v: vkey(v['package']['version']))
        p = best['package']
        out.append(dict(reg='wally', name=p['name'], version=p['version'], nversions=len(vers),
            desc=p.get('description'), license=p.get('license'), repo=p.get('repository') or p.get('homepage'),
            deps=sorted(set(list(best.get('dependencies',{}).values())+list(best.get('server-dependencies',{}).values())))))
def get(u):
    return json.load(urllib.request.urlopen(urllib.request.Request(u, headers={"User-Agent":"curl/8.5.0"}), timeout=30))
# pesde
off = 0
while True:
    r = get(f'https://registry.pesde.dev/v1/search?query=&offset={off}')
    for p in r['data']:
        out.append(dict(reg='pesde', name=p['name'], version=p['version'], desc=p.get('description'),
            license=p.get('license'), repo=p.get('repository'), published=p.get('published_at'),
            targets=[t['kind'] for t in p.get('targets',[])]))
    off += len(r['data'])
    if not r['data'] or off >= r['count']: break
# ember
page = 1
while True:
    r = get(f'https://api.emberpm.dev/v1/search?page={page}&per_page=50')
    for p in r['results']:
        out.append(dict(reg='ember', name=p['name'], version=p['version'], desc=p.get('description'),
            downloads=p.get('downloads'), published=p.get('published_at'), targets=p.get('targets'), language=p.get('language')))
    if len(r['results']) < r.get("per_page",50): break
    page += 1
json.dump(out, open('/tmp/scan/all.json','w'), indent=0)
from collections import Counter
print(Counter(o['reg'] for o in out))
