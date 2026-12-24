"""Cuts a failing program down to a short one that still fails."""

from programs import LITERALS
from tree import EXPRS, Node


def cut(root, changes, fails):
    """The program and its changes, as short as single steps make them, while `fails(root, changes)` holds."""
    changes = fewer(changes, lambda left: fails(root, left))
    size = None
    while size != (size := len(root.text())):
        for step in (without_lines, opened, simpler):
            root = step(root, lambda r: fails(r, changes))
        changes = fewer(changes, lambda left: fails(root, left))
    return root, changes


def fewer(items, holds):
    """The items left once no run of them can go."""
    items = list(items)
    size = len(items)
    while size:
        i = 0
        while i < len(items):
            left = items[:i] + items[i + size :]
            if holds(left):
                items = left
            else:
                i += size
        size //= 2
    return items


def without_lines(root, holds):
    """Lines taken out, whole blocks of them first."""
    seen = set()
    while home := next((n for n in root.walk() if n.kind in ("program", "block", "cases") and n.uid not in seen), None):
        seen.add(home.uid)
        lines = home.parts

        def left(some):
            home.parts = some
            return holds(root)

        home.parts = lines
        home.parts = fewer(lines, left)
    return root


def tries(node):
    """Shorter values to stand where `node` does."""
    if node.kind not in EXPRS or node.type is None or node.kind == "lit":
        return
    for kid in sorted((n for n in node.walk() if n is not node and n.type == node.type), key=lambda n: len(n.text())):
        yield kid
    if node.type in LITERALS:
        yield Node("lit", [LITERALS[node.type]], node.type)


def simpler(root, holds):
    """Values put in place of longer ones."""
    todo = [root]
    while todo:
        parent = todo.pop(0)
        for i, kid in enumerate(parent.parts):
            if not isinstance(kid, Node):
                continue
            for new in tries(kid):
                parent.parts[i] = new
                if holds(root):
                    break
                parent.parts[i] = kid
        todo += parent.kids
    return root


def opened(root, holds):
    """The lines of a block put in place of the `if` or loop around it."""
    seen = set()
    again = True
    while again:
        again = False
        for home in [n for n in root.walk() if n.kind == "block"]:
            for i, line in enumerate(home.parts):
                for inner in [k for k in line.kids if k.kind == "block"]:
                    if inner.uid in seen:
                        continue
                    seen.add(inner.uid)
                    whole = home.parts
                    home.parts = whole[:i] + inner.parts + whole[i + 1 :]
                    if holds(root):
                        again = True
                        break
                    home.parts = whole
                if again:
                    break
            if again:
                break
    return root
