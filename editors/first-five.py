#!/usr/bin/env python3
"""How often the word a person wants is among the first five the editor offers.

    python3 editors/first-five.py path/to/rivet examples/farm [--part 0/20] [--new] [--open] [--miss]

It takes a game's own code and cuts it at each word, as if the line were being
written: what stands before the word stays, the rest of its statement is gone, and
the brackets still open are closed, as VS Code closes them (`--open` leaves them
open, as Neovim does). The lines after it stay; with `--new` they are gone too, to
the file's end, as when the file is being written from its top. Then it asks `rivet lsp` what fits,
with none, one and two letters of the word typed, sorts the answer as VS Code does,
and looks for the word. Names being declared, comments, text and numbers don't
count: no editor can know them.

`--part 0/20` takes every 20th word, from the first. `--miss` prints what was missed.
"""
import collections
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile

TOKEN = re.compile(r'--[^\n]*|"(?:\\.|[^"\\\n])*"|[A-Za-z_]\w*|\d[\w.]*|\n|[^\w\s]')
PAIRS = {"(": ")", "[": "]", "{": "}"}


def tokens(text):
    return [(m.start(), m.group()) for m in TOKEN.finditer(text)]


def declared(toks, i):
    """Whether the word at `i` is a name being made up here."""
    before = toks[i - 1][1] if i else "\n"
    after = toks[i + 1][1] if i + 1 < len(toks) else "\n"
    if before in ("let", "var", "fn", "struct", "enum", "trait", "type", "for", "|"):
        return True
    # A field, a case or a parameter where it is declared: walk out to the bracket.
    depth, j = 0, i - 1
    while j >= 0:
        t = toks[j][1]
        if t in ")]}":
            depth += 1
        elif t in "([{" and len(t) == 1:
            if depth == 0:
                break
            depth -= 1
        elif t == "|" and depth == 0:
            # `|dt: number, x|`: a function's own values.
            k = i
            while k < len(toks) and toks[k][1] not in ("|", "\n"):
                k += 1
            return k < len(toks) and toks[k][1] == "|" and before in ("|", ",")
        j -= 1
    if j < 0:
        return False
    opened = toks[j][1]
    head = []
    k = j - 1
    while k >= 0 and toks[k][1] != "\n":
        head.append(toks[k][1])
        k -= 1
    if opened == "(" and ("fn" in head[:2] or "fn" in head[:4]) and before in ("(", ","):
        return after == ":"
    if opened == "{" and before in ("\n", "{", ",", "pub"):
        if "struct" in head and after == ":":
            return True
        if "enum" in head:
            return True
    if opened == "(" and before in ("(", ",") and after != ":":
        # What a pattern takes out of a case: `Shot(of, number) =>`.
        d, k = 1, j + 1
        while k < len(toks) and d:
            d += toks[k][1] in ("(",)
            d -= toks[k][1] in (")",)
            k += 1
        if k < len(toks) and toks[k][1] == "=>":
            return True
        # `let (a, b) = ...`
        if head[:1] in (["let"], ["for"]):
            return True
    return False


def cut(text, toks, i, letters, close, new):
    """The text with the word at `i` half typed, and where the cursor is."""
    at, word = toks[i]
    # What is open on this statement, and where the statement ends.
    line = 0 if new else text.rfind("\n", 0, at) + 1
    opened = []
    for s, t in toks:
        if s >= at:
            break
        if s < line:
            continue
        if t in PAIRS:
            opened.append(t)
        elif opened and t in (")", "]", "}"):
            opened.pop()
    depth, k = 0, i
    while k < len(toks):
        t = toks[k][1]
        if t in PAIRS:
            depth += 1
        elif t in (")", "]", "}"):
            depth -= 1
        elif t == "\n" and depth <= -len(opened):
            break
        k += 1
        if t in (")", "]", "}") and depth < -len(opened):
            # The end of a block opened on an earlier line: it stays.
            k -= 1
            break
    end = toks[k][0] if k < len(toks) and not new else len(text)
    tail = "".join(PAIRS[t] for t in reversed(opened)) if close else ""
    head = text[:at] + word[:letters]
    return head + tail + text[end:], len(head)


class Server:
    def __init__(self, rivet, root):
        self.p = subprocess.Popen([rivet, "lsp"], stdin=subprocess.PIPE, stdout=subprocess.PIPE)
        self.id = 0
        self.ask("initialize", {"processId": None, "rootUri": "file://" + root, "capabilities": {}})
        self.tell("initialized", {})

    def write(self, m):
        body = json.dumps({"jsonrpc": "2.0", **m}).encode()
        self.p.stdin.write(b"Content-Length: %d\r\n\r\n" % len(body) + body)
        self.p.stdin.flush()

    def tell(self, method, params):
        self.write({"method": method, "params": params})

    def ask(self, method, params):
        self.id += 1
        self.write({"id": self.id, "method": method, "params": params})
        while True:
            n = 0
            while (line := self.p.stdout.readline().strip()):
                if line.lower().startswith(b"content-length:"):
                    n = int(line.split(b":")[1])
            if not n:
                raise SystemExit("rivet lsp stopped")
            m = json.loads(self.p.stdout.read(n))
            if m.get("id") == self.id:
                return m.get("result")


def shown(items, typed):
    """The labels in the order VS Code shows them once `typed` stands there."""
    low = typed.lower()
    out = []
    for it in items:
        label = it.get("filterText") or it["label"]
        l = label.lstrip(".").lower()
        if l.startswith(low):
            rank = 0 if label.lstrip(".").startswith(typed) else 1
        else:
            j = 0
            for c in l:
                if j < len(low) and c == low[j]:
                    j += 1
            if j < len(low) or l[:1] != low[:1]:
                continue
            rank = 2
        out.append((rank, it.get("sortText") or it["label"], it["label"]))
    out.sort()
    return [re.split(r"[(: ]", o[2].lstrip("."))[0] or o[2] for o in out]


def place(toks, i):
    """What kind of spot the word is in, to say where the misses are."""
    before = toks[i - 1][1] if i else "\n"
    after = toks[i + 1][1] if i + 1 < len(toks) else "\n"
    if before == ".":
        return "after a dot" if i > 1 and re.match(r"[\w)\]]", toks[i - 2][1]) and toks[i - 2][1] not in ("is", "return", "in", "and", "or", "not", "else") else "a case"
    if before == "@":
        return "after @"
    if before in ("(", ",") and after == ":":
        return "a value's name"
    k = i
    while k >= 0 and toks[k][1] != "\n":
        k -= 1
    if k + 1 < len(toks) and toks[k + 1][1] == "use":
        return "in a use"
    if before in ("\n", "{"):
        return "a line's start"
    if before == ":" or before == "->":
        return "after a colon"
    return "in a value"


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    flags = [a for a in sys.argv[1:] if a.startswith("--")]
    part = "0/20"
    if "--part" in flags:
        part = args.pop(-1)
    rivet, game = args
    first, every = (int(x) for x in part.split("/"))
    rivet = os.path.abspath(rivet)
    root = tempfile.mkdtemp()
    dst = os.path.join(root, "game")
    shutil.copytree(game, dst, ignore=shutil.ignore_patterns("build", "place"))
    files = sorted(
        os.path.join(d, f) for d, _, fs in os.walk(dst) for f in fs if f.endswith(".rivet"))
    s = Server(rivet, dst)
    count = collections.Counter()
    hit = collections.Counter()
    misses = []
    offered = []
    n = -1
    for path in files:
        text = open(path, encoding="utf-8").read()
        uri = "file://" + path
        s.tell("textDocument/didOpen", {"textDocument": {"uri": uri, "languageId": "rivet", "version": 1, "text": text}})
        toks = tokens(text)
        for i, (at, word) in enumerate(toks):
            if not re.match(r"[A-Za-z_]", word) or len(word) < 2 or declared(toks, i):
                continue
            n += 1
            if n % every != first:
                continue
            where = place(toks, i)
            for letters in (0, 1, 2):
                now, cursor = cut(text, toks, i, letters, "--open" not in flags, "--new" in flags)
                s.tell("textDocument/didChange", {"textDocument": {"uri": uri, "version": 2}, "contentChanges": [{"text": now}]})
                line = now.count("\n", 0, cursor)
                col = cursor - (now.rfind("\n", 0, cursor) + 1)
                r = s.ask("textDocument/completion", {"textDocument": {"uri": uri}, "position": {"line": line, "character": col}})
                items = r["items"] if isinstance(r, dict) else (r or [])
                names = shown(items, word[:letters])
                offered.append(len(items))
                for kind in (where, "all"):
                    count[kind, letters] += 1
                    hit[kind, letters] += word in names[:5]
                if letters == 1 and word not in names[:5]:
                    misses.append((where, word, os.path.basename(path), line + 1, now[:cursor].split("\n")[-1].strip(), names.index(word) + 1 if word in names else 0, names[:5]))
        s.tell("textDocument/didClose", {"textDocument": {"uri": uri}})
    s.p.kill()
    shutil.rmtree(root)
    print(f"{'':16}{'words':>7}{'0 letters':>11}{'1 letter':>10}{'2 letters':>11}")
    for kind in sorted({k for k, _ in count} - {"all"}, key=lambda k: -count[k, 0]) + ["all"]:
        print(f"{kind:16}{count[kind, 0]:7}" + "".join(
            f"{100 * hit[kind, l] / count[kind, l]:{w}.0f}%" for l, w in ((0, 10), (1, 9), (2, 10))))
    print(f"offered: {sum(offered) / len(offered):.0f} names on average")
    if "--miss" in flags:
        for m in misses:
            print(*m, sep=" | ")


main()
