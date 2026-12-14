# Counts, in each cloned repository, the lines of code that go to each of the 40 pains (pains.py).
#
# A line is a non-blank line with its comments removed. Test files (a path part named test, tests, spec, bench,
# __tests__ and the like: pains.TEST_PATH) are left out, except for the pains about testing and speed (28, 31, 39). A file copied into several repositories counts once,
# in the repository whose history starts first, so vendored copies of a library do not count again. Luau is
# counted in every repository; TypeScript only in roblox-ts projects (a package.json that names @rbxts or roblox-ts).
#
# Run as: python3 code.py /tmp/rc/repos out/code.json
# It also writes out/code-samples.json: up to 60 matched lines per pain, picked at random, for the precision check.
# Each repository's entry names the commit counted (head) and its license; a line from a repository without one is
# left out of the samples.
import bisect, hashlib, json, os, random, re, subprocess, sys
from collections import defaultdict
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from pains import PAINS, SKIP_DIRS, TEST_PATH, SERVER_PATH, CLIENT_PATH, compiled, marks_of

TEST_OK = {28, 31, 39}
OTHER = ('.rs', '.go', '.js', '.py', '.c', '.cpp', '.h', '.hpp', '.cs', '.zig', '.java', '.kt')

_LUAU_TOK = re.compile(r'--\[(=*)\[|--|\[(=*)\[|["\'`]')


def strip_luau(src):
    """The source with comments removed, keeping strings and line breaks. --! directives are kept."""
    out, i, n = [], 0, len(src)
    while i < n:
        m = _LUAU_TOK.search(src, i)
        if not m:
            out.append(src[i:]); break
        out.append(src[i:m.start()])
        t = m.group(0)
        if t.startswith('--['):            # block comment
            end = src.find(']' + m.group(1) + ']', m.end())
            end = n if end < 0 else end + len(m.group(1)) + 2
            out.append('\n' * src.count('\n', m.start(), end)); i = end
        elif t == '--':                    # line comment (a --! directive at a line's start is kept)
            end = src.find('\n', m.end()); end = n if end < 0 else end
            if src.startswith('--!', m.start()) and (m.start() == 0 or src[m.start() - 1] == '\n'):
                out.append(src[m.start():end])
            i = end
        elif t.startswith('['):            # long string
            end = src.find(']' + m.group(2) + ']', m.end())
            end = n if end < 0 else end + len(m.group(2)) + 2
            out.append(src[m.start():end]); i = end
        else:                              # quoted string
            j = m.end()
            while j < n:
                c = src[j]
                if c == '\\': j += 2; continue
                if c == t or (c == '\n' and t != '`'): break
                j += 1
            out.append(src[m.start():j + 1]); i = j + 1
    return ''.join(out)


_TS_TOK = re.compile(r'/\*|//|["\'`]')


def strip_ts(src):
    out, i, n = [], 0, len(src)
    while i < n:
        m = _TS_TOK.search(src, i)
        if not m:
            out.append(src[i:]); break
        out.append(src[i:m.start()])
        t = m.group(0)
        if t == '/*':
            end = src.find('*/', m.end()); end = n if end < 0 else end + 2
            out.append('\n' * src.count('\n', m.start(), end)); i = end
        elif t == '//':
            end = src.find('\n', m.end()); i = n if end < 0 else end
        else:
            j = m.end()
            while j < n:
                c = src[j]
                if c == '\\': j += 2; continue
                if c == t or (c == '\n' and t != '`'): break
                j += 1
            out.append(src[m.start():j + 1]); i = j + 1
    return ''.join(out)


def match_lines(lines, pats, marks):
    """For each pain, the indexes of the lines that match any of its patterns. Each pattern scans the whole file
    once (multiline), and a match counts for the line it starts on."""
    text = '\n'.join(lines)
    starts, pos = [], 0
    for l in lines:
        starts.append(pos); pos += len(l) + 1
    hits = {}
    for n, plist in pats.items():
        idx = set()
        for mark, rx, ex in plist:
            if mark is not None and mark not in marks: continue
            for m in rx.finditer(text):
                k = bisect.bisect_right(starts, m.start()) - 1
                if k in idx: continue
                if ex and ex.search(lines[k]): continue
                idx.add(k)
        if idx: hits[n] = sorted(idx)
    return hits


def first_commit(repo):
    r = subprocess.run(['git', '-C', repo, 'log', '--reverse', '--format=%as', '--max-parents=0'], capture_output=True, text=True)
    return (r.stdout.split() or ['9999'])[0]


LICENSE_FILE = re.compile(r'^(licen[sc]e|copying|unlicense)([.-][\w.-]+)?$', re.I)


def license_of(repo):
    """The license file at the repository's root, or the license its package manifest names; None if neither."""
    for f in sorted(os.listdir(repo)):
        if LICENSE_FILE.match(f) and os.path.isfile(os.path.join(repo, f)): return f
    for man, rx in (('package.json', r'"license"\s*:\s*"([^"]+)"'), ('wally.toml', r'^\s*license\s*=\s*"([^"]+)"'),
                    ('pesde.toml', r'^\s*license\s*=\s*"([^"]+)"')):
        try: m = re.search(rx, open(os.path.join(repo, man), errors='replace').read(), re.M)
        except OSError: continue
        if m and m.group(1).strip().upper() not in ('', 'UNLICENSED', 'NONE'): return m.group(1).strip()
    return None


def head_of(repo):
    return subprocess.run(['git', '-C', repo, 'rev-parse', 'HEAD'], capture_output=True, text=True).stdout.strip()


def is_rbxts(repo):
    for dp, dn, fn in os.walk(repo):
        dn[:] = [d for d in dn if d not in SKIP_DIRS]
        if 'package.json' in fn:
            try: t = open(os.path.join(dp, 'package.json'), errors='replace').read()
            except OSError: continue
            if '@rbxts/' in t or '"roblox-ts"' in t or '@flamework/' in t: return True
    return False


def main(root, out_path):
    C = compiled()
    raw = {n for n in PAINS if PAINS[n].get('raw')}
    luau_pats = {n: c['luau'] for n, c in C.items() if c['luau'] and n not in raw}
    ts_pats = {n: c['ts'] for n, c in C.items() if c['ts'] and n not in raw}
    raw_pats = {'luau': {n: C[n]['luau'] for n in raw}, 'ts': {n: C[n]['ts'] for n in raw}}
    files_pats = {n: c['files'] for n, c in C.items() if c['files']}
    paths = {n: re.compile(PAINS[n]['path']) for n in PAINS if PAINS[n].get('path')}
    rngs = {}   # one random stream per detector, so changing one detector leaves the others' samples as they were
    samples = {('luau', n): [] for n in PAINS} | {('ts', n): [] for n in PAINS}
    seen = defaultdict(int)
    per_file = []          # (repo, path, lang, hash, nlines, is_test, side, {pain: count})
    repos = {}
    for d in sorted(os.listdir(root)):
        p = os.path.join(root, d)
        if not os.path.isdir(os.path.join(p, '.git')): continue
        rb = is_rbxts(p)
        lic = license_of(p)
        other = defaultdict(int); config = defaultdict(int)
        for dp, dn, fn in os.walk(p):
            dn[:] = [x for x in dn if x not in SKIP_DIRS]
            for f in fn:
                fp = os.path.join(dp, f); rel = os.path.relpath(fp, p).replace(os.sep, '/')
                for n, rx in files_pats.items():
                    if rx.search(rel):
                        try: k = sum(1 for l in open(fp, errors='replace') if l.strip())
                        except OSError: k = 0
                        if k <= 2000: config[n] += k
                ext = os.path.splitext(f)[1]
                if ext in OTHER:
                    try: other[ext] += sum(1 for l in open(fp, errors='replace') if l.strip())
                    except OSError: pass
                lang = 'luau' if ext in ('.lua', '.luau') else 'ts' if ext in ('.ts', '.tsx') and not f.endswith('.d.ts') else None
                if not lang: continue
                if f.endswith(('.d.luau', '.d.lua')): continue
                try: src = open(fp, errors='replace').read()
                except OSError: continue
                if len(src) > 2_000_000: continue
                code = strip_luau(src) if lang == 'luau' else strip_ts(src)
                lines = [l for l in code.splitlines() if l.strip()]
                if lang == 'ts' and not rb:
                    other['.ts'] += len(lines); continue
                h = hashlib.sha1('\n'.join(l.strip() for l in lines).encode()).hexdigest()
                test = bool(TEST_PATH.search(rel))
                side = 'server' if SERVER_PATH.search(rel) else 'client' if CLIENT_PATH.search(rel) else None
                marks = marks_of(code)
                hits = match_lines(lines, luau_pats if lang == 'luau' else ts_pats, marks)
                raw_lines = [l for l in src.splitlines() if l.strip()]
                for n, ix in match_lines(raw_lines, raw_pats[lang], marks).items():
                    hits[n] = ix
                raw_hit = set(n for n in raw_pats[lang])
                hits = {n: ix for n, ix in hits.items() if (not paths.get(n) or paths[n].search(rel)) and d not in PAINS[n].get('not_repos', ())}
                counts = {n: len(ix) for n, ix in hits.items() if not test or n in TEST_OK}
                for n, ix in hits.items():
                    if test and n not in TEST_OK: continue
                    src_lines = raw_lines if n in raw_hit else lines
                    for k in ix:   # reservoir sample over all matched lines
                        key = (lang, n); seen[key] += 1; s = samples[key]
                        # Code without a license is only counted, never copied: its line is left out of the sample.
                        item = dict(repo=d, path=rel, line=src_lines[k].strip()[:200] if lic else '')
                        if len(s) < 60: s.append(item)
                        else:
                            rng = rngs.setdefault(key, random.Random(f'{lang}:{n}'))
                            j = rng.randrange(seen[key])
                            if j < 60: s[j] = item
                per_file.append((d, rel, lang, h, len(lines), test, side, counts))
        repos[d] = dict(first=first_commit(p), head=head_of(p), license=lic, rbxts=rb, other=dict(other), config=dict(config))
        print(d, len(per_file), file=sys.stderr)
    # Each file's content counts once, in the repository whose history starts first.
    owner = {}
    for d, rel, lang, h, nl, test, side, counts in per_file:
        if nl == 0: continue
        if h not in owner or (repos[d]['first'], d) < (repos[owner[h]]['first'], owner[h]): owner[h] = d
    agg = {d: dict(repos[d], luau=0, luau_test=0, ts=0, ts_test=0, luau_copied=0, files=0,
                   pains_luau=defaultdict(int), pains_ts=defaultdict(int), dup15=0) for d in repos}
    counted = set()
    side_of = defaultdict(lambda: defaultdict(set))   # repo -> hash -> {sides}
    copies = defaultdict(lambda: defaultdict(int))
    for d, rel, lang, h, nl, test, side, counts in per_file:
        a = agg[d]
        if lang == 'luau' and not test and side:
            side_of[d][h].add(side); copies[d][h] += 1
        if owner.get(h) != d or (d, h) in counted:
            if lang == 'luau' and not test: a['luau_copied'] += nl
            continue
        counted.add((d, h)); a['files'] += 1
        key = lang + ('_test' if test else '')
        a[key] += nl
        for n, c in counts.items(): a['pains_' + lang][n] += c
    lines_of = {}
    for d, rel, lang, h, nl, test, side, counts in per_file: lines_of[h] = nl
    for d, hs in side_of.items():
        for h, sides in hs.items():
            if len(sides) == 2: agg[d]['dup15'] += lines_of[h] * (copies[d][h] - 1)
    for a in agg.values():
        a['pains_luau'] = dict(a['pains_luau']); a['pains_ts'] = dict(a['pains_ts'])
    json.dump(agg, open(out_path, 'w'), indent=0)
    json.dump({f'{l}:{n}': dict(total=seen[(l, n)], sample=s) for (l, n), s in samples.items() if s},
              open(os.path.join(os.path.dirname(out_path), 'code-samples.json'), 'w'), indent=1)


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
