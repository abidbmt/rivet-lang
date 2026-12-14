# Finds the bug-fix commits in each cloned repository and sorts them by the pains (pains.py).
#
# A bug-fix commit is a commit (not a merge, not a bot's) whose first line says it fixes something (pains.FIX), and
# that changes code or a tool's config; fixes to docs alone are left out. A commit found in several repositories
# (a fork, a copy of the history) counts once. Each fix gets a pain from two kinds of evidence:
#   message  its message matches the pain's msg pattern
#   diff     its diff shows the pain: in a small fix (at most 40 added lines of code, tests left out), an added
#            line matches the pain's code patterns; or a removed and an added line differ in one telling way
#            ("pairs" below); or it changes the pain's files (config, tests, scripts)
# A fix can have several pains, or none.
#
# Run as: python3 fixes.py /tmp/rc/repos out/fixes.json
# It also writes out/fix-samples.json: up to 40 fixes per pain and kind of evidence, picked at random.
import json, os, random, re, subprocess, sys
from collections import defaultdict
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from pains import PAINS, FIX, BOT, TEST_PATH, compiled, marks_of
from code import strip_luau, strip_ts, is_rbxts, license_of

SMALL = 40          # added code lines, at most, for "added" evidence
PAIRS_MAX = 200     # changed lines, at most, for "pairs" evidence
NOT_FIX = re.compile(r'^\s*(v?\d+\.\d+(\.\d+)?\b|release\b|bump\b|version\b|merge\b|revert\b|"?revert)', re.I)
CODE_EXT = ('.lua', '.luau', '.ts', '.tsx')
OTHER_SRC = ('.rs', '.cs', '.c', '.cc', '.cpp', '.h', '.hpp', '.go', '.py', '.js', '.mjs', '.cjs', '.zig', '.java', '.kt', '.swift')
DIFF_EXCLUDE = [':!*.rbxl', ':!*.rbxm', ':!*.rbxlx', ':!*.rbxmx', ':!*.png', ':!*.jpg', ':!*.jpeg', ':!*.gif',
                ':!*.svg', ':!*.ico', ':!*.ttf', ':!*.otf', ':!*.mp3', ':!*.ogg', ':!*.wav', ':!*.fbx', ':!*.obj',
                ':!*.lock', ':!*.md', ':!*.min.js', ':!*.map', ':!*.json.lock', ':!*.d.ts']
CONFIG_FILES = {n: re.compile(PAINS[n]['files']) for n in PAINS if PAINS[n].get('files')}
LUNE_PATH = re.compile(PAINS[31]['path'])
TEMPLATE_LINE = re.compile(r'^\s*(- \[[ xX]\]|#{1,6}\s|co-authored-by:|signed-off-by:|<!--|\*\*|\|)', re.I)
KEYWORDS = set('and or not true false nil local then end if else elseif for while do repeat until return function '
               'break continue in self type export typeof pairs ipairs next const let var new this'.split())
IDENT = re.compile(r'[A-Za-z_]\w*')
STRING = re.compile(r'"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'|`(?:\\.|[^`\\])*`')


def git(repo, *args):
    return subprocess.run(['git', '-C', repo, *args], capture_output=True, text=True, errors='replace').stdout


def lev(a, b):
    if abs(len(a) - len(b)) > 2: return 3
    prev = list(range(len(b) + 1))
    for i, ca in enumerate(a, 1):
        cur = [i]
        for j, cb in enumerate(b, 1):
            cur.append(min(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + (ca != cb)))
        prev = cur
    return prev[-1]


def one_ident_change(r, a):
    """If r and a differ in exactly one identifier outside strings, and nothing else, return (old, new)."""
    r2, a2 = STRING.sub('""', r.strip()), STRING.sub('""', a.strip())
    tr, ta = IDENT.findall(r2), IDENT.findall(a2)
    if len(tr) != len(ta) or IDENT.sub('_', r2) != IDENT.sub('_', a2): return None
    diff = [(x, y) for x, y in zip(tr, ta) if x != y]
    if len(set(diff)) != 1: return None
    return diff[0]


def only_string_change(r, a):
    r, a = r.strip(), a.strip()
    if r == a: return False
    return STRING.sub('""', r) == STRING.sub('""', a) and STRING.search(r) is not None


def pair_lines(hunks):
    """Removed and added lines that face each other: in a hunk with as many of each, in order."""
    out = []
    for rem, add in hunks:
        if len(rem) == len(add): out.extend(zip(rem, add))
    return out


REMOTE_LINE = re.compile(r'Remote|FireServer|FireClient|FireAllClients|InvokeServer|InvokeClient|OnServerEvent|OnClientEvent|Knit\.Get')
NAME_LINE = re.compile(r'(Get|Set)Attribute|AttributeChangedSignal|GetTagged|HasTag|AddTag|RemoveTag|InstanceAddedSignal|CollectionService|\.Name\s*[=~!]=|FindFirstChild|WaitForChild')


def uses(name, text):
    return len(re.findall(r'(?<![\w.:])' + re.escape(name) + r'\b', text)) + len(re.findall(r'[.:]' + re.escape(name) + r'\b', text))


def pairs_evidence(kind, pairs, adds, ts_file, after=''):
    """Evidence lines for a pairs:<kind> pain, or []. after is the file as the fix left it."""
    ev = []
    code_after = (strip_ts if ts_file else strip_luau)(after) if after and kind in ('typo', 'rename') else ''
    if kind == 'typo':
        # One name swapped for a near spelling, and the old spelling is gone from the file: it was a typo.
        for r, a in pairs:
            ch = one_ident_change(r, a)
            if ch and min(len(ch[0]), len(ch[1])) >= 4 and lev(ch[0], ch[1]) <= 2 and not {ch[0], ch[1]} & KEYWORDS \
                    and after and uses(ch[0], after) == 0 and uses(ch[1], code_after) > 0:
                ev.append(f'{ch[0]} -> {ch[1]}: {a.strip()[:120]}')
    elif kind == 'rename':
        # The same name swapped on several lines for a name already used elsewhere in the file, and the old name
        # gone from it: uses left behind by a rename.
        subs = defaultdict(list)
        for r, a in pairs:
            ch = one_ident_change(r, a)
            if ch and min(len(ch[0]), len(ch[1])) >= 3 and lev(ch[0], ch[1]) > 2 and not {ch[0], ch[1]} & KEYWORDS:
                subs[ch].append(a.strip()[:120])
        for (old, new), ls in subs.items():
            if len(ls) >= 2 and after and uses(old, after) == 0 and uses(new, code_after) > len(ls):
                ev.append(f'{old} -> {new} ({len(ls)} lines): {ls[0]}')
    elif kind == 'dotcolon':
        if not ts_file:
            for r, a in pairs:
                r, a = r.strip(), a.strip()
                if len(r) == len(a):
                    d = [k for k in range(len(r)) if r[k] != a[k]]
                    if len(d) == 1 and {r[d[0]], a[d[0]]} == {'.', ':'} and re.match(r'\w+\s*\(', a[d[0] + 1:]):
                        ev.append(a[:120])
    elif kind == 'pairs':
        for r, a in pairs:
            if re.sub(r'\bipairs\(', 'pairs(', r) == re.sub(r'\bipairs\(', 'pairs(', a) and r != a: ev.append(a.strip()[:120])
    elif kind == 'string_remote':
        ev = [a.strip()[:120] for r, a in pairs if only_string_change(r, a) and REMOTE_LINE.search(a)]
    elif kind == 'string_name':
        ev = [a.strip()[:120] for r, a in pairs if only_string_change(r, a) and NAME_LINE.search(a)]
    elif kind == 'require':
        ev = [a.strip()[:120] for r, a in pairs if 'require(' in r and 'require(' in a and r.strip() != a.strip()]
    elif kind == 'spawn_error':
        ev = [l.strip()[:120] for l in adds if re.search(r'\bxpcall\(|\bcoroutine\.close\(|\bdebug\.traceback\(', l)
              or (re.search(r'\b(task\.spawn|task\.defer|coroutine\.wrap|spawn)\(', l) and re.search(r'\bx?pcall\b', l))]
    return ev


def parse_log(repo):
    raw = git(repo, 'log', '--no-merges', '--no-renames', '--name-only',
              '--format=%x1e%H%x1f%an%x1f%ae%x1f%as%x1f%B%x1d', 'HEAD')
    for rec in raw.split('\x1e')[1:]:
        head, _, files = rec.partition('\x1d')
        parts = head.split('\x1f', 4)
        if len(parts) < 5: continue
        sha, an, ae, date, body = parts
        yield sha, an, ae, date, body.strip(), [f for f in files.strip().splitlines() if f.strip()]


def parse_diff(text):
    """sha -> {path: [(removed lines, added lines) per hunk]}"""
    out, sha, path, hunk = {}, None, None, None
    for line in text.split('\n'):
        if line.startswith('\x1eCOMMIT '):
            sha = line[8:].strip(); out[sha] = {}; path = None; continue
        if sha is None: continue
        if line.startswith('diff --git '):
            m = re.match(r'diff --git a/(.*) b/(.*)$', line); path = m.group(2) if m else None
            out[sha].setdefault(path, []); hunk = None; continue
        if path is None: continue
        if line.startswith('@@'):
            hunk = ([], []); out[sha][path].append(hunk); continue
        if hunk is None or line.startswith(('+++', '---')): continue
        if line.startswith('+'): hunk[1].append(line[1:])
        elif line.startswith('-'): hunk[0].append(line[1:])
    return out


def blob_texts(repo, specs):
    """The text of each sha:path, read in one git cat-file --batch."""
    if not specs: return {}
    p = subprocess.run(['git', '-C', repo, 'cat-file', '--batch'], input=('\n'.join(specs) + '\n').encode(),
                       capture_output=True, env=dict(os.environ, GIT_NO_LAZY_FETCH='1'))
    out, data, i = {}, p.stdout, 0
    for spec in specs:
        nl = data.find(b'\n', i)
        if nl < 0: break
        header = data[i:nl].decode(errors='replace').split()
        if len(header) == 3 and header[1] == 'blob':
            size = int(header[2]); out[spec] = data[nl + 1:nl + 1 + size].decode(errors='replace'); i = nl + 1 + size + 1
        else:
            i = nl + 1
    return out


def main(root, out_path):
    C = compiled()
    rngs = {}   # one random stream per pain and kind of evidence
    seen_sha = set()
    samples = defaultdict(list); seen = defaultdict(int)
    result = {}
    unmatched = []   # the fixes no pain finds: where new pains are looked for (new-pains.md)
    for d in sorted(os.listdir(root)):
        repo = os.path.join(root, d)
        if not os.path.isdir(os.path.join(repo, '.git')): continue
        rb = is_rbxts(repo)
        lic = license_of(repo)
        commits = 0; fixes = []; docs_only = 0; bot = 0
        for sha, an, ae, date, body, files in parse_log(repo):
            commits += 1
            subject = body.split('\n', 1)[0]
            if not FIX.search(subject) or NOT_FIX.search(subject): continue
            if BOT.search(an) or BOT.search(ae) or BOT.search(subject): bot += 1; continue
            if sha in seen_sha: continue
            seen_sha.add(sha)
            code = [f for f in files if f.endswith(CODE_EXT) and not f.endswith('.d.ts')]
            conf = [f for f in files if any(rx.search(f) for rx in CONFIG_FILES.values()) or f.endswith(('package.json', 'tsconfig.json'))]
            if not code and not conf: docs_only += 1; continue
            # What the commit says it fixes: its first line, and each later line that itself says it fixes something
            # (the list a squashed pull request keeps). The rest of a body (templates, notes) is left out.
            msg = '\n'.join([subject] + [l for l in body.split('\n')[1:] if FIX.search(l) and not TEMPLATE_LINE.search(l)])[:2000]
            fixes.append(dict(sha=sha, date=date, subject=subject[:160], msg=msg, files=files))
        # Diffs, 100 fixes at a time.
        diffs = {}
        for k in range(0, len(fixes), 100):
            shas = [f['sha'] for f in fixes[k:k + 100]]
            t = subprocess.run(['git', '-C', repo, 'show', '--no-renames', '-U0', '--format=%x1eCOMMIT %H', *shas, '--', '.', *DIFF_EXCLUDE],
                               capture_output=True, text=True, errors='replace', env=dict(os.environ, GIT_NO_LAZY_FETCH='1')).stdout
            diffs.update(parse_diff(t))
        # The file after each small fix, for the patterns that need to know what file they are in.
        small_specs = []
        for f in fixes:
            df = diffs.get(f['sha'], {})
            f['added_code'] = sum(len(a) for p, hs in df.items() if p.endswith(CODE_EXT) and not TEST_PATH.search(p) for _, a in hs)
            f['changed'] = sum(len(r) + len(a) for p, hs in df.items() for r, a in hs)
            if f['added_code'] <= SMALL or f['changed'] <= PAIRS_MAX:
                small_specs += [f"{f['sha']}:{p}" for p in df if p.endswith(CODE_EXT) and not TEST_PATH.search(p)]
        texts = blob_texts(repo, small_specs)
        per = defaultdict(lambda: dict(msg=0, diff=0, any=0, both=0))
        unclassified = 0
        for f in fixes:
            df = diffs.get(f['sha'], {})
            pains_msg = {n for n in PAINS if C[n]['msg'].search(f['msg']) and d not in PAINS[n].get('not_repos', ())}
            ev = defaultdict(list)
            changed = sum(len(r) + len(a) for p, hs in df.items() for r, a in hs)
            for p, hs in df.items():
                is_code = p.endswith(CODE_EXT)
                ts_file = p.endswith(('.ts', '.tsx'))
                test = bool(TEST_PATH.search(p))
                if not is_code or test or (ts_file and not rb): continue
                adds = [l for _, a in hs for l in a]
                strip = strip_ts if ts_file else strip_luau
                adds_c = [l for l in strip('\n'.join(adds)).split('\n') if l.strip()]
                # A line that was only moved or re-indented is not new.
                removed = {' '.join(l.split()) for l in strip('\n'.join(l for r, _ in hs for l in r)).split('\n') if l.strip()}
                adds_new = [l for l in adds_c if ' '.join(l.split()) not in removed]
                pairs = [(strip(r), strip(a)) for r, a in pair_lines(hs)]
                if f['added_code'] <= SMALL:
                    marks = marks_of(texts.get(f"{f['sha']}:{p}", ''))
                    for n in PAINS:
                        if PAINS[n]['diff'] not in ('added',) and n not in (12, 26): continue
                        for mark, rx, ex in C[n]['ts' if ts_file else 'luau']:
                            if mark is not None and mark not in marks: continue
                            for l in adds_new:
                                if rx.search(l) and not (ex and ex.search(l)): ev[n].append(l.strip()[:120])
                if changed <= PAIRS_MAX:
                    after = texts.get(f"{f['sha']}:{p}", '')
                    for n in PAINS:
                        dk = PAINS[n]['diff'] or ''
                        if dk.startswith('pairs:'): ev[n] += pairs_evidence(dk[6:], pairs, adds_c, ts_file, after)
            paths = list(df) or f['files']
            code_paths = [p for p in f['files'] if p.endswith(CODE_EXT)]
            # Code in another language (a compiler, a runtime) counts as code the fix changed.
            other = [p for p in f['files'] if p.endswith(OTHER_SRC) and not TEST_PATH.search(p)]
            if code_paths and all(TEST_PATH.search(p) for p in code_paths) and not other: ev[28].append('changes only tests: ' + ', '.join(code_paths[:3]))
            # A fix to the tools: it changes their files and no game code (code outside tests and scripts).
            game_code = [p for p in code_paths if not TEST_PATH.search(p) and not LUNE_PATH.search(p)]
            if not game_code and not other:
                for n in (30, 32, 33, 35):
                    hit = [p for p in f['files'] if CONFIG_FILES[n].search(p)]
                    if hit: ev[n].append('changes ' + ', '.join(hit[:3]))
                for p, hs in df.items():   # a manifest change that is more than its version line
                    if CONFIG_FILES[34].search(p) and any(not re.match(r'\s*version\s*=', l) for r, a in hs for l in r + a if l.strip()):
                        ev[34].append('changes ' + p); break
                lune = [p for p in f['files'] if LUNE_PATH.search(p) and p.endswith(('.lua', '.luau'))]
                if lune and d not in PAINS[31]['not_repos']: ev[31].append('changes ' + ', '.join(lune[:3]))
            pains_diff = {n for n, e in ev.items() if e}
            allp = pains_msg | pains_diff
            if not allp:
                unclassified += 1
                unmatched.append(dict(repo=d, sha=f['sha'][:10], date=f['date'], msg=f['msg'][:600],
                                      files=[p for p in f['files'] if not p.endswith(('.md', '.lock'))][:8],
                                      added=f['added_code']))
            for n in allp:
                c = per[n]
                c['any'] += 1
                if n in pains_msg: c['msg'] += 1
                if n in pains_diff: c['diff'] += 1
                if n in pains_msg and n in pains_diff: c['both'] += 1
                how = 'both' if n in pains_msg and n in pains_diff else 'msg' if n in pains_msg else 'diff'
                key = f'{n}:{how}'; seen[key] += 1
                # Code without a license is only counted: its lines are left out, the files it changed are kept.
                evidence = [e if lic or e.startswith(('changes ', 'changes only tests: ')) else '' for e in ev.get(n, [])[:3]]
                item = dict(repo=d, sha=f['sha'][:10], subject=f['subject'], evidence=evidence)
                if len(samples[key]) < 40: samples[key].append(item)
                else:
                    j = rngs.setdefault(key, random.Random(key)).randrange(seen[key])
                    if j < 40: samples[key][j] = item
        result[d] = dict(commits=commits, fixes=len(fixes), docs_only=docs_only, bot=bot, unclassified=unclassified,
                         small=sum(1 for f in fixes if f['added_code'] <= SMALL), pains={n: dict(v) for n, v in per.items()})
        print(d, commits, len(fixes), file=sys.stderr)
    json.dump(result, open(out_path, 'w'), indent=0)
    json.dump({k: dict(total=seen[k], sample=v) for k, v in sorted(samples.items())},
              open(os.path.join(os.path.dirname(out_path), 'fix-samples.json'), 'w'), indent=1)
    json.dump(unmatched, open(os.path.join(os.path.dirname(out_path), 'unmatched-fixes.json'), 'w'), indent=0)


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
