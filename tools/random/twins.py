"""Changes to a program that must not change what it prints.

Each is a function `(root, uid, rng) -> bool` that changes the node numbered
`uid` in place, or says no when it doesn't fit there. A program and its twin
differ by a list of such changes, each kept as `(name, uid, seed)`, so the
cutter can make the twin again from a smaller program.

What they rest on: a line's values are worked out as they are written, left to
right, each before the next, and `x += v` works out `v` before it reads `x`.
"""

import random
import re

from programs import COMMON, LITERALS
from tree import EXPRS, LINES, Node, block, cases, from_text, path_to, swap_in

NEVER = "never_so"  # a `var` that is always false, though a function that never runs sets it
TRUTH = "truth"  # the same, always true

CLOBBERS = {
    "int": ["{} = 0"],
    "P": ["{}.a = 0", "{}.xs = []", "{}.k = .Mid", "{}.v = V(x: 9, y: 9)", "{}.e = .A", "{}.o = nil"],
    "[int]": ["{}.clear()", "{}.push(1)"],
    "[int: int]": ["{}.clear()", "{}[1] = 1"],
    "K": ["{} = .Mid"],
    "E": ["{} = .B(4)"],
    "V": ["{} = V(x: 9, y: 9)"],
    "int?": ["{} = nil"],
    "string": ['{} = "x"'],
    "Spark": ["{}.at = 0", "{}.lit = true", "{}.mark = nil", "douse({})"],
}
CHANGES = ("P", "[int]", "E")  # what a name for it doesn't keep as it was
GLOBALS = [("g0", "int"), ("gl", "[int]"), ("gm", "[int: int]"), ("gp", "P")]


def has(node, *kinds):
    return any(n.kind in kinds for n in node.walk())


def waits(node):
    return any("await" in p for n in node.walk() for p in n.parts if isinstance(p, str))


def leaves(node):
    """Whether a line inside can go past the node's end: `return`, `break`, `?? continue` and the like."""
    return any(
        n.kind in ("return", "leave", "tail") or any(w in p for p in n.parts if isinstance(p, str) for w in ("?? return", "?? continue", "?? break"))
        for n in node.walk()
    )


def line_of(root, uid):
    """The block, line and node of `uid`, and the nodes between the last two."""
    path = path_to(root, uid)
    if not path:
        return None
    at = max((i for i, n in enumerate(path) if n.kind in LINES), default=0)
    if at < 1 or path[at - 1].kind != "block":
        return None
    return path[at - 1], path[at], path[-1], path[at + 1 : -1]


def before(home, line, new):
    i = next(i for i, l in enumerate(home.parts) if l is line)
    home.parts[i:i] = new


def let(name, type, value):
    return Node("let", [f"let {name}: {type} = ", value], name=name, of=type, mutable=False)


def always(node):
    """The parts of a line or value that are always worked out, first to last."""
    if node.kind in ("lazy", "match", "if", "for"):
        return node.kids[:1]
    if node.kind in ("call", "let", "set", "do", "print", "return", "tail", "range"):
        return [k for k in node.kids if k.kind != "block"]
    return []


# On a line


def hoist(root, uid, rng):
    """Each value a line works out is moved into a `let` of its own, in order: all of them, or the first few."""
    found = line_of(root, uid)
    if not found or found[1] is not found[2]:
        return False
    home, line = found[0], found[1]
    room = rng.choice([1, 2, 3, 99, 99])
    made = []

    def flat(e, top):
        nonlocal room
        whole = True
        shows = any('"' in p for p in e.parts if isinstance(p, str))
        inside = any("grid[" in p for p in e.parts if isinstance(p, str))
        for kid in always(e):
            if any(re.search(r"\bshare\b(?! = )", p) for p in e.parts[: e.parts.index(kid)] if isinstance(p, str)):
                whole = False  # a name that every thread sets, read before the next value is worked out
                break
            if shows and kid.type in CHANGES:
                whole = False  # text shows it as it is before the next value is worked out
                break
            if inside:
                whole = False  # its list in the list is read before the next value is worked out
                break
            new = flat(kid, False)
            if new is None:
                whole = False
                break
            if new is not kid:
                swap_in(e, kid, new)
        if not whole:
            return None
        if top or e.kind in ("lit", "lambda"):
            return e
        if e.type is None or room <= 0:
            return None
        if any("?? " in p and p.strip() != "??" for p in e.parts if isinstance(p, str)):
            return None  # it leaves the block, so it stays the whole of its line
        room -= 1
        n = f"h{e.uid}"
        made.append(let(n, e.type, e))
        return Node("var", [n], e.type)

    flat(line, True)
    before(home, line, made)
    return bool(made)


def never_changed(root, uid, rng):
    """Before a line, lines that never run and change what the names around hold."""
    found = line_of(root, uid)
    if not found or found[1] is not found[2]:
        return False
    home, line = found[0], found[1]
    names = list(GLOBALS)
    for n in path_to(root, uid):
        if n.kind == "block":
            for l in n.parts:
                if l is line or path_to(l, uid):
                    break
                if l.kind == "let" and (l.info["mutable"] or l.info["of"] in ("P", "[int]", "[int: int]", "Spark")):
                    names.append((l.info["name"], l.info["of"]))
    names = [n for n in names if n[1] in CLOBBERS]
    lines = []
    for _ in range(rng.randint(1, 3)):
        name, type = rng.choice(names)
        lines.append(Node("raw", [rng.choice(CLOBBERS[type]).format(name)]))
    before(home, line, [Node("if", [f"if {NEVER} ", block(lines)])])
    return True


def unused(root, uid, rng):
    """Before a line, a value nothing reads, or a call that does nothing."""
    found = line_of(root, uid)
    if not found or found[1] is not found[2]:
        return False
    home, line = found[0], found[1]
    n = f"u{line.uid}"
    before(home, line, [Node("raw", [rng.choice([
        f"let {n} = g0 + 1",
        f"let {n} = gl.len()",
        f"let {n} = gp.a",
        f"let {n} = || gp.b",
        "let _ = hook()",
    ])])])  # fmt: skip
    return True


def once(root, uid, rng):
    """A line put in a block of its own that runs once."""
    found = line_of(root, uid)
    if not found or found[1] is not found[2]:
        return False
    home, line = found[0], found[1]
    if line.kind not in ("set", "do", "print", "if", "for", "range", "while") or leaves(line):
        return False
    way = rng.choice(["truth", "loop", "match", "fn"])
    if way == "fn" and waits(line):
        way = "truth"
    n = f"w{line.uid}"
    new = {
        "truth": lambda: [Node("if", [f"if {TRUTH} ", block([line])])],
        "loop": lambda: [Node("raw", ["for _ in 1..1 ", block([line])])],
        "match": lambda: [Node("raw", [f"match {TRUTH} ", cases([Node("raw", ["true => ", block([line])]), Node("raw", ["false => {}"])])])],
        "fn": lambda: [Node("raw", [f"fn {n}() ", block([line])]), Node("raw", [f"{n}()"])],
    }[way]()
    i = next(i for i, l in enumerate(home.parts) if l is line)
    home.parts[i : i + 1] = new
    return True


def swap(root, uid, rng):
    """Two `let`s next to each other whose values change nothing and can't stop."""
    found = line_of(root, uid)
    if not found or found[1] is not found[2] or found[1].kind != "let":
        return False
    home, line = found[0], found[1]
    i = next(i for i, l in enumerate(home.parts) if l is line)
    if i + 1 == len(home.parts) or home.parts[i + 1].kind != "let":
        return False
    other = home.parts[i + 1]
    for n in list(line.walk()) + list(other.walk()):
        if n.kind not in ("let", "var", "lit", "call") or n.kind == "call" and not n.info.get("pure"):
            return False
    if any(n.kind == "var" and n.parts[0] == line.info["name"] for n in other.walk()):
        return False
    home.parts[i], home.parts[i + 1] = other, line
    return True


def by_place(root, uid, rng):
    """`for x in list` as a `while` over the list's places."""
    found = line_of(root, uid)
    if not found or found[1] is not found[2] or found[1].kind != "for":
        return False
    home, line = found[0], found[1]
    xs, body = line.kids
    n, l, x = f"j{line.uid}", f"l{line.uid}", line.info["name"]
    lines = [let(x, "int", Node("call", [f"{l}[{n}]"], "int")), Node("raw", [f"{n} += 1"])]
    new = [let(l, "[int]", xs), Node("raw", [f"var {n} = 1"]), Node("while", [f"while {n} <= {l}.len() ", block(lines + body.parts)])]
    i = home.parts.index(line)
    home.parts[i : i + 1] = new
    return True


def by_count(root, uid, rng):
    """`for i in a..b` as a `while` that counts."""
    found = line_of(root, uid)
    if not found or found[1] is not found[2] or found[1].kind != "range":
        return False
    home, line = found[0], found[1]
    low, high, body = line.kids
    n, h, x = f"j{line.uid}", f"l{line.uid}", line.info["name"]
    lines = [let(x, "int", Node("var", [n], "int")), Node("raw", [f"{n} += 1"])]
    start = Node("let", [f"var {n}: int = ", low], name=n, of="int", mutable=True)
    new = [start, let(h, "int", high), Node("while", [f"while {n} <= {h} ", block(lines + body.parts)])]
    i = home.parts.index(line)
    home.parts[i : i + 1] = new
    return True


def in_full(root, uid, rng):
    """`x += value` as `let h = value` and `x = x + h`."""
    found = line_of(root, uid)
    if not found or found[1] is not found[2] or len(found[1].parts) != 3 or found[1].parts[1] not in (" += ", " -= "):
        return False
    home, line = found[0], found[1]
    place, value = line.parts[0], line.parts[2]
    if not isinstance(place, str) or value.type is None or leaves_here(value):
        return False
    # `chief` is read before the value is worked out, and what the value calls may name another struct so.
    if place.startswith("chief.") and re.search(r"\w\(", value.text()):
        return False
    n = f"h{line.uid}"
    op = line.parts[1].strip()[0]
    before(home, line, [let(n, value.type, value)])
    line.parts = [f"{place} = ", Node("call", [f"({place} {op} {n})"], "int")]
    return True


# On a value


def value_at(root, uid):
    """A value that its own line works out, not one inside a function value or an arm of a `match`."""
    found = line_of(root, uid)
    if not found or found[2].kind not in EXPRS or found[2].type is None:
        return None
    between = found[3]
    after = between + [found[2]]
    for outer, inner in zip(between, after[1:]):
        if outer.kind == "lambda" or outer.kind == "match" and inner is not outer.kids[0]:
            return None
    return found


def in_fn(root, uid, rng):
    """A value worked out by a function written just before the line."""
    found = value_at(root, uid)
    if not found or waits(found[2]) or found[2].kind == "lit" or leaves_here(found[2]):
        return False
    home, line, e, between = found
    n = f"w{e.uid}"
    parent = (between or [line])[-1]
    swap_in(parent, e, Node("call", [f"{n}()"], e.type))
    head = rng.choice([f"fn {n}() -> {e.type} ", f"let {n} = || -> {e.type} "])
    before(home, line, [Node("raw", [head, block([Node("tail", [e])])])])
    return True


def leaves_here(e):
    return any("?? return" in p or "?? continue" in p or "?? break" in p for n in e.walk() for p in n.parts if isinstance(p, str))


def replace(root, uid, make):
    path = path_to(root, uid)
    if not path or len(path) < 2 or path[-1].kind not in EXPRS or path[-1].type is None or leaves_here(path[-1]):
        return False
    new = make(path[-1])
    if new is None:
        return False
    swap_in(path[-2], path[-1], new)
    return True


def same(root, uid, rng):
    """A value given through a function that gives it back."""
    path = path_to(root, uid)
    if path and len(path) > 1 and any("math." in p for p in path[-2].parts if isinstance(p, str)):
        return False  # its type is then learned from `math.max`, a number
    return replace(root, uid, lambda e: None if "?" in e.type or e.text() == "[:]" else Node("call", ["same(", e, ")"], e.type))


AS_ANY = {"int": "any_int", "int?": "any_maybe", "bool": "any_bool", "string": "any_text", "[int]": "any_list", "P": "any_p"}


def as_any(root, uid, rng):
    """A value kept as an `any`, then used as what it is again; `let (a, b) = both(n)` too."""
    path = path_to(root, uid)
    line = path[-1] if path else None
    if line is not None and line.kind == "raw" and isinstance(line.parts[0], str) and line.parts[0].endswith(" = both("):
        names = line.parts[0].removesuffix(" = both(")
        if rng.random() < 0.5:
            line.parts[0] = f"{names}: (int, int) = two_as_any("
        else:
            line.parts[0] = f"{names} = any_two(both("
            line.parts[-1] += ")"
        return True
    return replace(root, uid, lambda e: Node("call", [f"{AS_ANY[e.type]}(", e, ")"], e.type) if e.type in AS_ANY and e.text() != "[:]" else None)


def if_truth(root, uid, rng):
    """`if truth { value } else { another }`."""

    def make(e):
        if e.type not in LITERALS:
            return None
        other = "[0]" if e.type == "[int]" else LITERALS[e.type]
        return Node("lazy", [f"(if {TRUTH} {{ ", e, f" }} else {{ {other} }})"], e.type)

    return replace(root, uid, make)


def spelled(root, uid, rng):
    """`a ?? b`, `a and b` and `a or b` as an `if`."""

    def make(e):
        if e.kind != "lazy" or len(e.kids) != 2 or len(e.parts) != 5 or isinstance(e.parts[2], Node):
            return None
        a, b = e.kids
        word = e.parts[2].strip()
        n = f"q{e.uid}"
        if word == "??" and e.parts[0] == "(" and a.type == "int?":
            return Node("lazy", [f"(if let {n} = ", a, f" {{ {n} }} else {{ ", b, " })"], e.type)
        if word == "and":
            return Node("lazy", ["(if ", a, " { ", b, " } else { false })"], e.type)
        if word == "or":
            return Node("lazy", ["(if ", a, " { true } else { ", b, " })"], e.type)
        return None

    return replace(root, uid, make)


def named(root, uid, rng):
    """A function value given to a call, given by name instead."""
    found = line_of(root, uid)
    if not found or found[2].kind != "lambda" or any(n.kind in ("lambda", "match") for n in found[3]):
        return False
    home, line, f, between = found
    n = f"w{f.uid}"
    params = ", ".join(f"{p}: {t}" for p, t in f.info["params"])
    swap_in((between or [line])[-1], f, Node("lit", [n]))
    body = f.kids[0] if f.kids[0].kind == "block" else block([Node("tail", f.kids)])
    before(home, line, [Node("raw", [f"fn {n}({params}) -> {f.info['result']} ", body])])
    return True


def written_out(root, uid, rng):
    """A call of a function that is one value, with the value written in its place."""

    def make(e):
        f = next((n for n in root.parts if n.kind == "fn" and n.info["name"] == e.info.get("calls")), None)
        if not f or not f.info["short"] or len(f.kids[0].parts) != 1 or waits(e):
            return None
        body = f.kids[0].parts[-1].kids[0].copy()
        new = {p: f"{p}_{e.uid}" for p, _ in f.info["params"]}
        lines = [let(new[p], t, v) for (p, t), v in zip(f.info["params"], e.kids)]
        for n in body.walk():
            n.uid = -n.uid
            if n.kind == "var" and n.parts[0] in new:
                n.parts[0] = new[n.parts[0]]
        lines.append(Node("tail", [body]))
        return Node("lazy", [f"(if {TRUTH} ", block(lines), " else { 0 })"], e.type)

    return replace(root, uid, make)


# Names a game may well use that Luau, its libraries or the Luau Rivet writes use too.
WORDS = """
end local function then do repeat elseif goto export typeof table select unpack rawget getmetatable
setmetatable value values items rest key index count list result error_ next_ pairs xs ys n_ total_ m1_ _1
_2 _3 _4 program module game_ script_ rivet sparks_at sparks_n P_poke P_score K_score V_add V_1_2
Scored_twice Box_swap xs_item gl_len rivet_sort rivet_past_end rivet_nonzero rivet_thread
rivet_value_up rivet_make_V rivet_make_Spark rivet_err rivet_top RivetSet rivet_
""".split()
# Names that a trait, a test or a printed line holds to.
KEEP = {"work", "ana", "next", "score", "twice", "bell", "deal", "trade", "foe", "hall", "tested", "back", "lot", "hits", "bid", "lamp", "seen", "first", "best", "rang", "hear", "ask", "shown", "side", "sees"}


def renamed(root, uid, rng):
    """A few names given words that Luau, or the Luau Rivet writes, uses too."""
    if uid != root.uid:
        return False
    text = root.text()
    taken = set(re.findall(r"\w+", text))
    names = {a or b for a, b in re.findall(r"\b(?:let|var|fn) (\w+)|\|(\w+)[:|]", text)}
    names = {n for n in names if len(n) > 2 and n not in KEEP} | taken & {"lit", "power", "note"}
    salt = rng.random()
    new = {}
    for n in sorted(names):
        own = random.Random(f"{salt} {n}")  # by the name alone, so the cutter can take others away
        word = own.choice(WORDS)
        if own.random() < 0.15 and word not in taken:
            new[n] = word
            taken.add(word)
    if not new:
        return False
    find = re.compile(r"\b(" + "|".join(new) + r")\b")
    for node in root.walk():
        node.parts = [find.sub(lambda m: new[m[1]], p) if isinstance(p, str) else p for p in node.parts]
    return True


MADE = re.compile(r"[a-z]+\d+")  # a name programs.py made, unlike every other in the program
BINDS = re.compile(r"\bif let (\w+) =|\bfor (\w+) in|\bfor \((\w+), (\w+)\) in|\|(\w+)(?:, (\w+))?[|:]|\b[A-Z]\w*\((\w+)(?:, (?:since: )?(\w+))?\)(?= if | =>)")


def hidden(root, uid, rng):
    """A name of a line's own given the name of something outside that its lines don't use: `if let d3 = d2` as `if let d2 = d2`."""
    path = path_to(root, uid)
    fn = next((n for n in path or [] if n.kind == "fn"), None)
    if fn is None:
        return False
    node = path[-1]
    own, value, region = [], "", []  # value: what is worked out before the name is there
    before_it = set()
    is_for = isinstance(node.parts[0], str) and re.match(r"(\w+: )?for .* in ", node.parts[0])
    for i, p in enumerate(node.parts):
        before = node.parts[i - 1] if i else ""
        if isinstance(p, str):
            own += [n for m in BINDS.findall(p) for n in m if MADE.fullmatch(n)]
            region.append(p)
        elif isinstance(before, str) and re.search(r"\bif let \w+ = $", before) or is_for and p is not node.parts[-1]:
            value += p.text() + " "
            before_it |= {id(n) for n in p.walk()}
        else:
            region.append(p.text())
    if len(path) > 1 and isinstance(node.parts[0], str) and node.parts[0].startswith("|"):
        value = " ".join(p if isinstance(p, str) else p.text() for p in path[-2].parts if p is not node)
    if not own:
        return False
    name = rng.choice(own)
    used = set(re.findall(r"\w+", " ".join(region)))
    whole = fn.text()
    names = {n for m in BINDS.findall(whole) for n in m if MADE.fullmatch(n)}
    names |= {n for n in re.findall(r"\b(?:let|var) (\w+)", whole) if MADE.fullmatch(n)}
    names |= {n for n, _ in GLOBALS}
    names -= used
    near = names & set(re.findall(r"\w+", value))
    if not names:
        return False
    new = rng.choice(sorted(near if near and rng.random() < 0.7 else names))
    find = re.compile(rf"\b{name}\b")
    for n in node.walk():
        if id(n) not in before_it:
            n.parts = [find.sub(new, p) if isinstance(p, str) else p for p in n.parts]
    return True


TYPE = re.compile(r"(?:value struct|struct|enum|trait|type) ")


def turned(root, uid, rng):
    """The program's types in another order: each is known everywhere, wherever it is written."""
    if uid != root.uid:
        return False
    at = [i for i, n in enumerate(root.parts) if TYPE.match(n.text())]
    made = {m[1]: i for i, n in enumerate(root.parts) if (m := re.match(r"(?:let|var) (\w+)", n.text()))}
    them = [root.parts[i] for i in at]
    # A method reads only the names made above it.
    after = {n.uid: max((made[w] for w in re.findall(r"\w+", n.text()) if w in made), default=-1) for n in them}
    for _ in range(50):
        rng.shuffle(them)
        if all(after[n.uid] < i for i, n in zip(at, them)):
            for i, n in zip(at, them):
                root.parts[i] = n
            return True
    return False


DECLARES = re.compile(r"(?:value struct|struct|enum|trait|type|event fn|fn|let|var) (\w+)")
SHARED = {DECLARES.match(n.text())[1] for n in from_text(COMMON)}
MAIN = "-- main.rivet"  # the line between a program's two files, the shared one first


def in_two(root, uid, rng):
    """What every program shares, in a file of its own that the rest uses."""
    if uid != root.uid:
        return False
    shared, names, rest = [], [], []
    for n in root.parts:
        declares = DECLARES.match(n.text())
        if declares and declares[1] in SHARED:
            names.append(declares[1])
            shared.append(Node("raw", ["pub ", n]))
        else:
            rest.append(n)
    text = "\n".join(n.text() for n in rest)
    used = [n for n in names if re.search(rf"\b{n}\b", text)]
    if not used:
        return False
    root.parts = [*shared, Node("raw", [MAIN]), Node("raw", [f"use shared.{{{', '.join(used)}}}"]), *rest]
    return True


TWINS = {
    f.__name__: f
    for f in (hoist, never_changed, unused, once, swap, by_place, by_count, in_full, in_fn, same, as_any, if_truth, spelled, named, written_out, hidden, turned, in_two, renamed)
}


def choose(root, rng, only=None):
    """A list of changes for one program's own functions, some of one kind and some of many."""
    names = list(only or TWINS)
    if rng.random() < 0.5:
        names = rng.sample(names, min(len(names), 2))
    share = rng.choice([0.1, 0.3, 0.8])
    out = []
    own = [n for f in root.parts if f.kind == "fn" for body in f.kids for n in body.walk()]
    for node in own:
        if node.kind in LINES | EXPRS and rng.random() < share:
            out.append((rng.choice(names), node.uid, rng.randrange(1 << 30)))
    rng.shuffle(out)
    # These last, since the others write names of their own.
    if "turned" in names and (only or rng.random() < 0.3):
        out.append(("turned", root.uid, rng.randrange(1 << 30)))
    if "in_two" in names and (only or rng.random() < 0.3):
        out.append(("in_two", root.uid, rng.randrange(1 << 30)))
    if "renamed" in names:
        out.append(("renamed", root.uid, rng.randrange(1 << 30)))
    return out


def twin(root, changes):
    """The program with the changes made, and the ones that fit."""
    out = root.copy()
    made = []
    for change in changes:
        name, uid, seed = change
        if TWINS[name](out, uid, random.Random(seed)):
            made.append(change)
    return out, made
