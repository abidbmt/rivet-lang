# Part of research/real-code (2026-12-13). Reads npm, the registry roblox-ts packages live on, the way collect.py reads
# Wally, pesde and Ember: every package of the @rbxts scope, plus @flamework and rbxts-transformer-flamework (Flamework)
# and roblox-ts (the compiler).
# Run as: python3 npm-collect.py <output.json>
# The scope is listed twice, because neither list is whole on its own: npm's replica (_all_docs between "@rbxts/" and
# "@rbxts0") and npm's search for "rbxts", "flamework" and the keywords roblox-ts and rbxts, kept to names in the scopes (a plain
# search for "roblox-ts" matches nearly half a million packages). Each name's full
# packument gives its newest version, license, repository, dependencies and dates; api.npmjs.org gives its downloads.
import json, sys, time, urllib.parse, urllib.request
from concurrent.futures import ThreadPoolExecutor

UA = {'User-Agent': 'curl/8.5.0'}
SCOPES = ['@rbxts/', '@flamework/']
EXTRA = ['roblox-ts', 'rbxts-transformer-flamework']  # the compiler, and Flamework's transformer, where its macros live

def get(u, tries=8):
    for i in range(tries):
        wait = 2 ** i
        try:
            return json.load(urllib.request.urlopen(urllib.request.Request(u, headers=UA), timeout=60))
        except urllib.error.HTTPError as e:
            if e.code == 404: return None
            if i == tries - 1: raise
            if e.code == 429: wait = max(int(e.headers.get('Retry-After') or 0), 10 * (i + 1))
        except Exception:
            if i == tries - 1: raise
        time.sleep(wait)

def replica(scope):
    names, start = [], json.dumps(scope)
    while True:
        q = urllib.parse.urlencode({'startkey': start, 'endkey': json.dumps(scope[:-1] + '0'), 'limit': 1000})
        rows = [r['id'] for r in get('https://replicate.npmjs.com/_all_docs?' + q)['rows'] if r['id'] not in names]
        if not rows: return names
        names += rows
        start = json.dumps(rows[-1])

def search(text):
    found, frm = set(), 0
    while True:
        d = get(f'https://registry.npmjs.org/-/v1/search?text={urllib.parse.quote(text)}&size=250&from={frm}')
        found |= {o['package']['name'] for o in d['objects']}
        frm += 250
        if not d['objects'] or frm >= d['total']: return found

from_replica = set(EXTRA)
for s in SCOPES: from_replica |= set(replica(s))
from_search = set()
for t in ['rbxts', 'keywords:roblox-ts', 'keywords:rbxts', 'flamework']:
    from_search |= {n for n in search(t) if n.startswith(tuple(SCOPES))}
names = sorted(from_replica | from_search)
print(f'replica {len(from_replica)}, search {len(from_search)}, search only {len(from_search - from_replica)}, together {len(names)}')

def repo_url(r):
    if isinstance(r, dict): return r.get('url'), r.get('directory')
    return r, None

done = [0]
def one(name):
    done[0] += 1
    if done[0] % 100 == 0: print('read', done[0], flush=True)
    p = get('https://registry.npmjs.org/' + name.replace('/', '%2f'))
    if p is None or 'versions' not in p:
        return dict(reg='npm', name=name, unpublished=True, times=(p or {}).get('time'))
    latest = p.get('dist-tags', {}).get('latest') or max(p['versions'], key=lambda v: p['time'].get(v, ''))
    v = p['versions'][latest]
    # The newest version that names a repository: some packages dropped the field in later versions.
    named = [p['versions'][k] for k in sorted(p['versions'], key=lambda k: p['time'].get(k, ''), reverse=True)
             if p['versions'][k].get('repository')]
    url, directory = repo_url(v.get('repository') or p.get('repository') or (named[0]['repository'] if named else None))
    lic = v.get('license') or p.get('license')
    if isinstance(lic, dict): lic = lic.get('type')
    times = {k: t for k, t in p.get('time', {}).items() if k not in ('created', 'modified')}
    return dict(reg='npm', name=name, version=latest, nversions=len(p['versions']), desc=v.get('description'), license=lic,
                repo=url, directory=directory, homepage=v.get('homepage'), deprecated=v.get('deprecated'),
                deps=sorted(set(v.get('dependencies', {})) | set(v.get('peerDependencies', {}))),
                first=min(times.values()) if times else None, published=p.get('time', {}).get(latest),
                maintainers=sorted(m.get('name', '') for m in p.get('maintainers', [])),
                unpacked=v.get('dist', {}).get('unpackedSize'), tarball=v.get('dist', {}).get('tarball'),
                downloads=None)

def downloads(o):
    if not o.get('unpublished'):
        o['downloads'] = (get(f'https://api.npmjs.org/downloads/point/last-month/{o["name"]}') or {}).get('downloads')

with ThreadPoolExecutor(8) as ex:
    out = list(ex.map(one, names))
with ThreadPoolExecutor(2) as ex:  # the downloads API answers 429 to more
    list(ex.map(downloads, out))
json.dump(dict(read=time.strftime('%Y-%m-%d'), replica=len(from_replica), search=len(from_search),
               search_only=sorted(from_search - from_replica), packages=out), open(sys.argv[1], 'w'), indent=0)
print(len(out), 'packages,', sum(1 for o in out if o.get('unpublished')), 'unpublished')
