# Fetches every repository the pain ranking counted (research/pains/out/code.json), at the very commit it counted,
# with no history: about 1,000 repositories, 8 at a time. Blobs over 1 MB (place files, images) are left out.
# Run as: python3 clone.py /tmp/rc/heads
import json, os, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

here = os.path.dirname(os.path.abspath(__file__))
dest = sys.argv[1]
os.makedirs(dest, exist_ok=True)
code = json.load(open(os.path.join(here, '..', 'pains', 'out', 'code.json')))


def fetch(d):
    p = os.path.join(dest, d)
    if os.path.isfile(os.path.join(p, '.done')): return None
    owner, name = d.split('_', 1)          # GitHub owners hold no '_'; the clone folders are owner_name
    head = code[d]['head']
    env = dict(os.environ, GIT_TERMINAL_PROMPT='0')
    run = lambda *a: subprocess.run(['git', '-C', p, *a], capture_output=True, env=env, timeout=900)
    subprocess.run(['rm', '-rf', p]); os.makedirs(p)
    try:
        run('init', '-q')
        run('remote', 'add', 'origin', f'https://github.com/{owner}/{name}')
        r = run('fetch', '-q', '--depth', '1', '--filter=blob:limit=1m', 'origin', head)
        if r.returncode: return d
        if run('checkout', '-q', 'FETCH_HEAD').returncode: return d
    except subprocess.TimeoutExpired:
        return d
    open(os.path.join(p, '.done'), 'w').close()
    return None


with ThreadPoolExecutor(8) as ex:
    failed = [d for d in ex.map(fetch, sorted(code)) if d]
open(os.path.join(dest, '..', 'failed-heads.txt'), 'w').write(''.join(f + '\n' for f in failed))
print(f'{len(code)} listed, {len(code) - len(failed)} fetched, {len(failed)} failed')
