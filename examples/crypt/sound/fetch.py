"""Fetches the recordings that credits.md names from archive.org:  python3 fetch.py <folder>"""
import os, re, subprocess, sys, urllib.parse
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
rows = re.findall(r'^\| (\w+) \| [^|]+ \| ([^|]+\.flac) \| (\d{4}) \|$', open(HERE + '/credits.md').read(), re.M)
os.makedirs(sys.argv[1], exist_ok=True)

def get(row):
    key, path, year = row
    out = f'{sys.argv[1]}/{key}.flac'
    if not os.path.exists(out):
        url = f'https://archive.org/download/sonniss-gdc-{year}-game-audio-bundle-normalized/' + urllib.parse.quote(path)
        subprocess.run(['curl', '-sSfL', '--retry', '5', '--retry-all-errors', '-o', out + '.part', url], check=True)
        os.rename(out + '.part', out)

# archive.org cuts off more than a few at once.
with ThreadPoolExecutor(6) as pool:
    list(pool.map(get, rows))
print(len(rows), 'recordings')
