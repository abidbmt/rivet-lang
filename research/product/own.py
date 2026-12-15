"""Our own code's workarounds: for each language feature in language.py, the places in the
games and ports (examples/ and ports/, the programs people would write; tests/cases are left
out, since they test forms on purpose) where the code does by hand what the feature would do.
Writes out/own.tsv, one row a match, for reading by hand, and prints the count per feature.

Run as: python3 -I research/product/own.py   (from the repository's top)
"""
import os, re, sys
from collections import defaultdict

here = os.path.dirname(os.path.abspath(__file__))
top = os.path.dirname(os.path.dirname(here))


def files():
    for d in ('examples', 'ports'):
        for root, _, names in os.walk(os.path.join(top, d)):
            for n in sorted(names):
                if n.endswith('.rivet'):
                    p = os.path.join(root, n)
                    yield os.path.relpath(p, top), open(p).read().split('\n')


def program(path):
    """The game or port a file belongs to: its first two folders."""
    return '/'.join(path.split('/')[:2])


hits = defaultdict(list)  # feature -> [(file, line, text)]


def hit(f, path, i, lines):
    hits[f].append((path, i + 1, lines[i].strip()))


progs = defaultdict(list)
for path, lines in files():
    progs[program(path)].append((path, lines))

for prog, fl in progs.items():
    enums, methods = set(), defaultdict(set)
    types = defaultdict(list)
    for path, lines in fl:
        struct = None
        for i, l in enumerate(lines):
            m = re.match(r'(pub )?(saved |synced |input |asset |tag |entity )*(struct|enum) (\w+)', l)
            if m:
                struct = m.group(4) if m.group(3) == 'struct' else None
                if m.group(3) == 'enum':
                    enums.add(m.group(4))
            elif re.match(r'\S', l) and not l.startswith('}'):
                struct = None
            m = re.match(r'    (pub )?fn (\w+)\(self', l)
            if m and struct:
                methods[m.group(2)].add((struct, path, i))
            for t in re.findall(r':\s*(fn\([^)]*\)(?:\s*->\s*[\w\[\]: ?]+)?|\[[\w ?]+:\s*\[[^\]]+\]\]|\[\[[^\]]+\]\])', l):
                types[t.strip()].append((path, i))
    for path, lines in fl:
        for i, l in enumerate(lines):
            s = l.strip()
            nxt = [x.strip() for x in lines[i + 1:i + 4]]
            # L1: a hand-written sort swaps neighbours.
            if re.search(r'(\w+)\[(\w+)\] = \1\[\2 - 1\]', l):
                hit('L1', path, i, lines)
            # L2: a loop that finds, a loop that maps or filters into a new list, a pop by hand.
            if s.startswith('for ') and len(nxt) >= 2 and re.match(r'if .*\{$', nxt[0]) and re.match(r'return \S', nxt[1]):
                hit('L2', path, i, lines)
            m = re.match(r'(let|var) (\w+)(: \[[^\]:]+\])? = \[\]$', s)
            if m and any(re.match(r'for ', x) for x in lines[i + 1:i + 4]) and \
                    any(m.group(2) + '.push(' in x for x in lines[i + 1:i + 8]):
                hit('L2', path, i, lines)
            if re.search(r'\.remove\((\w+)\.len\(\)\)', l):
                hit('L2', path, i, lines)
            # L8: a struct method doing what an operator would.
            if re.match(r'\s+(pub )?fn (add|plus|minus|sub|subtract|times|mul|scale|scaled|lerp|equals|same_as)\(self', l):
                hit('L8', path, i, lines)
            # L10: a flag set inside an inner loop to leave the outer one.
            m = re.match(r'if (not )?(\w+) \{ break \}$|if (not )?(\w+) \{$', s)
            if m and nxt and nxt[0] == 'break':
                name = m.group(2) or m.group(4)
                if any(re.match(r'\s*var ' + name + r' = (false|true)$', x) for x in lines[max(0, i - 30):i]):
                    hit('L10', path, i, lines)
            m = re.match(r'if (not )?(\w+) \{ break \}$', s)
            if m and any(re.match(r'\s*var ' + m.group(2) + r' = (false|true)$', x) for x in lines[max(0, i - 30):i]):
                hit('L10', path, i, lines)
            # L11: fields taken out one by one: `let x = p.x` twice or more in a row.
            m = re.match(r'let (\w+) = (\w+)\.(\w+)$', s)
            if m and m.group(1) == m.group(3) and nxt:
                m2 = re.match(r'let (\w+) = (\w+)\.(\w+)$', nxt[0])
                prev = re.match(r'let (\w+) = (\w+)\.(\w+)$', lines[i - 1].strip()) if i else None
                if m2 and m2.group(2) == m.group(2) and m2.group(1) == m2.group(3) and not (prev and prev.group(2) == m.group(2)):
                    hit('L11', path, i, lines)
            # L12: a check that stops: `if x { error(...) }` and nothing else in the block.
            if re.match(r'if .*\{$', s) and nxt and nxt[0].startswith('error(') and len(nxt) > 1 and nxt[1] == '}':
                hit('L12', path, i, lines)
            # L13: a generic function handed a function to reach what a bound would name.
            if re.match(r'(pub )?fn \w+\[\w+(, \w+)*\]\(.*fn\(\w+\)', s):
                hit('L13', path, i, lines)
            # L14: two structs compared field by field.
            if re.search(r'(\w+)\.(\w+) == (\w+)\.\2 and \1\.(\w+) == \3\.\4', l) and not s.startswith('and '):
                hit('L14', path, i, lines)
            # L15: a sub-list copied item by item over a range.
            if re.match(r'for (\w+) in .+\.\..+\{$', s) and nxt and re.match(r'\w+\.push\(\w+\[\w+\]\)$', nxt[0]):
                hit('L15', path, i, lines)
            # L7: text built across lines with `+`.
            if re.search(r'"\s*\+$', l) and nxt and nxt[0].startswith('"'):
                hit('L7', path, i, lines)
            # L5: a free function that takes an enum and matches on it.
            m = re.match(r'(pub )?fn \w+\((\w+): (\w+)[,)]', s)
            if m and m.group(3) in enums and any(('match ' + m.group(2) + ' {') in x for x in lines[i + 1:i + 6]):
                hit('L5', path, i, lines)
    # L4: one method name on two or more structs of a program: one behaviour, no shared name for it.
    for name, where in methods.items():
        if len({s for s, _, _ in where}) >= 2 and name not in ('next',):
            for s, path, i in sorted(where):
                hits['L4'].append((path, i + 1, f'{s}.{name}'))
    # L6: a long type written out two or more times in a program.
    for t, where in types.items():
        if len(where) >= 2:
            for path, i in where:
                hits['L6'].append((path, i + 1, t))

n_lines = sum(len(ls) for fl in progs.values() for _, ls in fl)

if __name__ == '__main__':
    os.makedirs(os.path.join(here, 'out'), exist_ok=True)
    with open(os.path.join(here, 'out/own.tsv'), 'w') as f:
        f.write('feature\tfile\tline\ttext\n')
        for k in sorted(hits, key=lambda k: int(k[1:])):
            for path, ln, text in hits[k]:
                f.write(f'{k}\t{path}\t{ln}\t{text}\n')
    print(f'{len(progs)} programs, {n_lines} lines')
    for k in sorted(hits, key=lambda k: int(k[1:])):
        print(k, len(hits[k]), len({program(p) for p, _, _ in hits[k]}))
