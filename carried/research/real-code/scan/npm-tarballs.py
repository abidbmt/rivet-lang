# Part of research/real-code (2026-12-13). Downloads the newest tarball of each npm package whose source could not be
# cloned (it names no GitHub repository, or the repository is gone or private) and unpacks it into <folder>/<scope>_<name>,
# so analyze.py can count what was published: mostly the Luau roblox-ts wrote, and the .d.ts types beside it.
# Run as: python3 npm-tarballs.py <npm.json> <file of repositories that failed to clone> <folder>
import io, json, os, sys, tarfile, time, urllib.request
from concurrent.futures import ThreadPoolExecutor
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
repo_of = __import__('npm-repos').repo_of

pk = json.load(open(sys.argv[1]))['packages']
failed = {l.split()[1].lower() for l in open(sys.argv[2]) if l.strip()}
dest = sys.argv[3]
todo = [o for o in pk if o.get('tarball') and (not repo_of(o) or repo_of(o).lower() in failed)]

def one(o):
    d = os.path.join(dest, o['name'].lstrip('@').replace('/', '_', 1))
    if os.path.isdir(d): return
    for i in range(4):
        try:
            data = urllib.request.urlopen(urllib.request.Request(o['tarball'], headers={'User-Agent': 'curl/8.5.0'}), timeout=120).read()
            break
        except Exception:
            if i == 3: raise
            time.sleep(5 * (i + 1))
    with tarfile.open(fileobj=io.BytesIO(data)) as t:
        os.makedirs(d)
        for m in t.getmembers():  # files only, and never outside the folder
            name = os.path.normpath(m.name.split('/', 1)[-1])  # drop the tarball's top folder, "package/"
            if not m.isfile() or name.startswith(('..', '/')): continue
            out = os.path.join(d, name)
            os.makedirs(os.path.dirname(out), exist_ok=True)
            with open(out, 'wb') as f: f.write(t.extractfile(m).read())

with ThreadPoolExecutor(8) as ex: list(ex.map(one, todo))
print(len(todo), 'tarballs')
