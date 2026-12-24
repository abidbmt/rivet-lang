"""The tree a random program is made, changed and cut down as.

A node is a whole program, a block of lines, the cases or members between other
braces (`cases`), a line or an expression. Its parts are text
and other nodes, in the order they are written, so writing one out is joining
its parts. Its kind says what the twins (twins.py) and the cutter (cut.py) may
do with it.

Lines: `let` (info: name, of (its type), mutable), `set`, `do`, `print`, `if`, `for`,
`range`, `while`, `return`, `leave` (a `break` or `continue`), `tail` (a block's
value), `fn` (info: name, params, result), `raw` (anything else).

Expressions: `lit`, `var`, `call` (every part is worked out, left to right),
`lazy` (its first part always is, the others may not be), `lambda` and `match`
(they name values of their own).
"""

import itertools

LINES = {"let", "set", "do", "print", "if", "for", "range", "while", "return", "leave", "tail", "fn", "raw"}
EXPRS = {"lit", "var", "call", "lazy", "lambda", "match"}

_uids = itertools.count(1)


class Node:
    __slots__ = ("kind", "type", "parts", "uid", "info")

    def __init__(self, kind, parts, type=None, uid=None, **info):
        self.kind = kind
        self.parts = list(parts)
        self.type = type
        self.uid = uid if uid is not None else next(_uids)
        self.info = info

    @property
    def kids(self):
        return [p for p in self.parts if isinstance(p, Node)]

    def copy(self, anew=False):
        """The same node, or with `anew` another that is written the same."""
        parts = [p.copy(anew) if isinstance(p, Node) else p for p in self.parts]
        return Node(self.kind, parts, self.type, None if anew else self.uid, **self.info)

    def walk(self):
        yield self
        for kid in self.kids:
            yield from kid.walk()

    def text(self, indent=0):
        """The node as Rivet, its blocks indented under `indent` levels."""
        if self.kind in ("block", "cases", "program"):
            inner = indent if self.kind == "program" else indent + 1
            lines = "".join("    " * inner + line.text(inner) + "\n" for line in self.parts)
            return lines if self.kind == "program" else "{\n" + lines + "    " * indent + "}"

        return "".join(p.text(indent) if isinstance(p, Node) else p for p in self.parts)


def block(lines):
    return Node("block", lines)


def cases(lines):
    return Node("cases", lines)


def path_to(root, uid):
    """The nodes from `root` to the node numbered `uid`, both included, or nothing if it is gone."""
    if root.uid == uid:
        return [root]
    for kid in root.kids:
        if below := path_to(kid, uid):
            return [root] + below
    return None


def swap_in(parent, old, new):
    parent.parts[next(i for i, p in enumerate(parent.parts) if p is old)] = new


def from_text(text):
    """Lines of a program from hand-written Rivet, a node a line and a block for each `{ }` of several lines."""
    out = [[]]
    heads = []
    for line in text.splitlines():
        line = line.strip()
        if not line:
            continue
        if line in ("}", "})"):
            head = heads.pop()
            made = block if head.split()[0] in ("fn", "if", "for", "while", "loop") or head.endswith("| ") else cases
            body = made(out.pop())
            out[-1].append(Node("raw", [head, body, line[1:]]))
        elif line.endswith("{"):
            heads.append(line[:-1])
            out.append([])
        else:
            out[-1].append(Node("raw", [line]))
    return out[0]
