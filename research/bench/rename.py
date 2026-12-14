#!/usr/bin/env python3
"""Pain 27: renaming and moving code, in every tool of the collection that does it, on one game.

    sh research/bench/fetch-tools.sh                  # luau-lsp, instar, lunaut, Alloy and rojo
    python3 research/bench/rename.py > research/bench/rename.out

The game is research/bench/rename/: an enemy, a tower, waves, a hud, a debug panel and a saved
profile, written four times, in Luau (a Rojo project), Alloy, roblox-ts and Rivet, the same in each.
Five jobs, each on a fresh copy, asked where an editor asks:

  field     rename the enemy's `health` to `hp` at its declaration; the tower has a `health` of its
            own, a comment says "health" and the hud sets an attribute named "health": those stay
  field@use the same, asked at its use in the hud
  function  rename the module function `damage` to `hurt` at its declaration; the tower has a
            field `damage`, which stays
  saved     rename the profile's `coins` to `gold`: the profile is saved to a data store, so saves
            written before the rename hold `coins`
  move      move the enemy's module into `units/`; every require or import of it must follow

Each language server runs with no network, started fresh for each job and each of RUNS runs, with
only the asked file open, as an editor opens it; it is asked once its diagnostics for that file are
in and it has been quiet for a second. A move asks `workspace/willRenameFiles` where the server
offers it; where it offers only `workspace/didRenameFiles`, the file moves, the server is told, and
the edit it sends back is applied (a question it asks first is answered "Update imports"). RePath
and Luix are VS Code extensions, run through a stand-in for the VS Code calls they make
(rename-vscode.js). TypeScript is asked through tsserver, with VS Code's default preferences. After each job the whole project is checked: luau-lsp
`analyze` for Luau, `alloy flux` for Alloy, `tsc` for TypeScript, `rivet build` for Rivet.
"""
import difflib
import json
import os
import re
import shutil
import statistics
import subprocess
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lsp import Client  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
TOOLS = os.environ.get("TOOLS", "/tmp/rc/tools")
BUILD = os.environ.get("BUILD", "/tmp/rc/build")
REPOS = os.environ.get("REPOS", "/tmp/rc/repos")
WORK = os.environ.get("WORK", "/tmp/rivet-bench/rename")
RUNS = int(os.environ.get("RUNS", "3"))  # ONLY=<part of a tool's name> runs that tool alone
LUAU_LSP = os.path.join(TOOLS, "luau-lsp", "luau-lsp")
DEFS = os.path.join(TOOLS, "defs", "globalTypes.d.luau")
ROJO = os.path.join(TOOLS, "rojo", "rojo")
RIVET = os.path.join(ROOT, "compiler", "target", "release", "rivet")
ALLOY = os.path.join(BUILD, "alloy", "release", "alloy")
NEW = {"health": "hp", "damage": "hurt", "coins": "gold"}
EXT = {"luau": ".luau", "alloy": ".aly", "ts": ".ts", "rivet": ".rivet"}

# Where each job is asked: (file, a pattern on the line, the name on it), and the move.
SPEC = {
    "luau": {
        "field": ("src/shared/Enemy.luau", r"^\thealth: number,", "health"),
        "field@use": ("src/server/Hud.luau", r"enemy\.health\)", "health"),
        "function": ("src/shared/Enemy.luau", r"^function Enemy\.damage", "damage"),
        "saved": ("src/server/Profile.luau", r"^\tcoins: number,", "coins"),
        "move": ("src/shared/Enemy.luau", "src/shared/units/Enemy.luau"),
    },
    "alloy": {
        "field": ("src/shared/enemy.aly", r"^  health: number", "health"),
        "field@use": ("src/server/hud.aly", r"enemy\.health\)", "health"),
        "function": ("src/shared/enemy.aly", r"^export function damage", "damage"),
        "saved": ("src/server/profile.aly", r"^  coins: number", "coins"),
        "move": ("src/shared/enemy.aly", "src/shared/units/enemy.aly"),
    },
    "ts": {
        "field": ("src/shared/enemy.ts", r"^\thealth: number;", "health"),
        "field@use": ("src/server/hud.ts", r"enemy\.health\)", "health"),
        "function": ("src/shared/enemy.ts", r"^export function damage", "damage"),
        "saved": ("src/server/profile.ts", r"^\tcoins: number;", "coins"),
        "move": ("src/shared/enemy.ts", "src/shared/units/enemy.ts"),
    },
    "rivet": {
        "field": ("shared/enemy.rivet", r"^    health: number", "health"),
        "field@use": ("hud.rivet", r"enemy\.health\)", "health"),
        "function": ("shared/enemy.rivet", r"^pub fn damage", "damage"),
        "saved": ("profile.rivet", r"^    coins: int", "coins"),
        "move": ("shared/enemy.rivet", "shared/units/enemy.rivet"),
    },
}
JOBS = ["field", "field@use", "function", "saved", "move"]


def is_use(job, path, line, at, name):
    """Whether the occurrence of `name` at column `at` of `line` in `path` is one the job must rename."""
    if job.startswith("field"):
        quoted = at > 0 and line[at - 1] in "'\""
        return not (os.path.basename(path).lower().startswith("tower") or line.lstrip().startswith(("--", "//"))
                    or (quoted and "SetAttribute" in line))
    if job == "function":
        return not (line[:at].endswith("tower.") or re.match(r"\s*[:=](?!=)", line[at + len(name):]))
    return True


def sources(root, lang):
    found = []
    for r, ds, fs in os.walk(root):
        ds[:] = [d for d in ds if d not in ("node_modules", "build", ".git")]
        found += [os.path.relpath(os.path.join(r, f), root) for f in fs if f.endswith(EXT[lang])]
    return sorted(found)


def read(root, rel):
    return open(os.path.join(root, rel), encoding="utf-8").read()


def position(root, rel, pattern, name):
    for i, line in enumerate(read(root, rel).split("\n")):
        m = re.search(pattern, line)
        if m:
            return i, line.index(name, m.start())
    raise ValueError(f"{rel}: no line matches {pattern}")


# ---------------------------------------------------------------- applying edits


def offset(text, line, character):
    lines = text.split("\n")
    return sum(len(x) + 1 for x in lines[:line]) + character


def apply_text_edits(root, uri, edits):
    path = uri[len("file://"):] if uri.startswith("file://") else uri
    text = open(path, encoding="utf-8").read()
    spans = [(offset(text, e["range"]["start"]["line"], e["range"]["start"]["character"]),
              offset(text, e["range"]["end"]["line"], e["range"]["end"]["character"]), e["newText"]) for e in edits]
    for a, b, t in sorted(spans, reverse=True):
        text = text[:a] + t + text[b:]
    open(path, "w", encoding="utf-8").write(text)


def apply_workspace_edit(root, edit):
    """Applies an LSP WorkspaceEdit; gives the files it touched."""
    touched = []
    if not edit:
        return touched
    for uri, edits in (edit.get("changes") or {}).items():
        apply_text_edits(root, uri, edits)
        touched.append(uri)
    for change in edit.get("documentChanges") or []:
        if "textDocument" in change:
            apply_text_edits(root, change["textDocument"]["uri"], change["edits"])
            touched.append(change["textDocument"]["uri"])
        elif change.get("kind") == "rename":
            old, new = change["oldUri"][7:], change["newUri"][7:]
            os.makedirs(os.path.dirname(new), exist_ok=True)
            os.rename(old, new)
            touched.append(change["newUri"])
    return [os.path.relpath(u[7:] if u.startswith("file://") else u, root) for u in touched]


# ---------------------------------------------------------------- what came out


def compare(job, lang, before_root, after_root, name):
    """Counts the uses renamed and missed, the other names renamed, and lines added or dropped."""
    new = NEW[name]
    right = missed = wrong = 0
    wrong_at, missed_at, added, dropped = [], [], [], []
    for rel in sources(before_root, lang):
        old_lines = read(before_root, rel).split("\n")
        path = os.path.join(after_root, rel)
        new_lines = open(path, encoding="utf-8").read().split("\n") if os.path.exists(path) else []
        sm = difflib.SequenceMatcher(a=old_lines, b=new_lines, autojunk=False)
        for tag, i1, i2, j1, j2 in sm.get_opcodes():
            # each old line pairs with the new line that is it with the name renamed; the rest of
            # the new lines were added, the rest of the old ones dropped
            pairs, free = [], list(new_lines[j1:j2])
            for x in old_lines[i1:i2]:
                y = next((y for y in free if re.sub(r"\b%s\b" % new, name, y) == x), None)
                if y is None:
                    dropped.append(f"{rel}: {x.strip()}")
                else:
                    free.remove(y)
                    pairs.append((x, y))
            added += [f"{rel}: {y.strip()}" for y in free]
            for a, b in pairs:
                olds = [m.start() for m in re.finditer(r"\b%s\b" % name, a)]
                got = re.findall(r"\b(%s|%s)\b" % (name, new), b)
                for at, g in zip(olds, got):
                    use = is_use(job, rel, a, at, name)
                    if use and g == new:
                        right += 1
                    elif use:
                        missed += 1
                        missed_at.append(f"{rel}: {a.strip()}")
                    elif g == new:
                        wrong += 1
                        wrong_at.append(f"{rel}: {a.strip()}")
    return {"right": right, "missed": missed, "wrong": wrong, "wrong_at": wrong_at, "missed_at": missed_at,
            "added": added, "dropped": dropped}


def uses(job, lang, root, name):
    n = 0
    for rel in sources(root, lang):
        for line in read(root, rel).split("\n"):
            n += sum(1 for m in re.finditer(r"\b%s\b" % name, line) if is_use(job, rel, line, m.start(), name))
    return n


def check(lang, root):
    """The project's errors after a job: (count, the first)."""
    env = dict(os.environ, PATH=f"{os.path.dirname(LUAU_LSP)}:{os.path.dirname(ROJO)}:{os.environ['PATH']}")
    if lang == "luau":
        subprocess.run(["unshare", "-n", ROJO, "sourcemap", "default.project.json", "-o", "sourcemap.json"],
                       cwd=root, capture_output=True)
        out = subprocess.run(["unshare", "-n", LUAU_LSP, "analyze", "--sourcemap=sourcemap.json",
                              f"--definitions:@roblox={DEFS}", "src"], cwd=root, capture_output=True, text=True)
        errors = [x for x in (out.stdout + out.stderr).split("\n") if re.search(r"\(\d+,\d+\): \w+", x)]
        errors = [re.sub(r"^\S*/src/", "src/", re.sub(r" \[[^\]]*\]", "", x)) for x in errors]
    elif lang == "alloy":
        out = subprocess.run(["unshare", "-n", ALLOY, "flux"], cwd=root, capture_output=True, text=True, env=env)
        errors = [x.replace(root + "/", "") for x in (out.stdout + out.stderr).split("\n") if " error(" in x]
    elif lang == "ts":
        out = subprocess.run(["unshare", "-n", "node", "node_modules/typescript/bin/tsc", "-p", "."], cwd=root,
                             capture_output=True, text=True)
        errors = [x for x in out.stdout.split("\n") if "error TS" in x]
    else:
        out = subprocess.run(["unshare", "-n", RIVET, "build", root], capture_output=True, text=True)
        errors = [x for x in (out.stdout + out.stderr).split("\n") if x.startswith("error")]
        errors = errors or ([] if out.returncode == 0 else [(out.stdout + out.stderr).strip().split("\n")[0]])
        shutil.rmtree(os.path.join(root, "build"), ignore_errors=True)
    return len(errors), (errors[0].strip()[:200] if errors else "")


# ---------------------------------------------------------------- the tools


def lsp_tools():
    env_path = f"{os.path.dirname(ROJO)}:{os.path.dirname(LUAU_LSP)}:{os.environ['PATH']}"
    tools = []
    if os.path.exists(LUAU_LSP):
        tools.append(("luau-lsp 1.71.0", "luau", [LUAU_LSP, "lsp", f"--definitions:@roblox={DEFS}"]))
    instar = os.path.join(TOOLS, "instar", "instar")
    if os.path.exists(instar):
        tools.append(("instar 0.2.8", "luau", ["env", f"PATH={env_path}", instar, "server"]))
    lunaut = os.path.join(BUILD, "lunaut", "lunaut")
    if os.path.exists(lunaut):
        tools.append(("lunaut at 12c5c96", "luau", [lunaut, "lsp"]))
    if os.path.exists(ALLOY):
        tools.append(("Alloy 0.3.0-rc.2 at 3e4db56", "alloy", [ALLOY, "lsp", "--luau-lsp", LUAU_LSP]))
    tools.append(("TypeScript 5.5.3 (tsserver, as roblox-ts code is edited)", "ts", None))
    tools.append(("Rivet (rivet lsp)", "rivet", [RIVET, "lsp"]))
    return tools


def fresh(lang):
    root = os.path.join(WORK, "run", lang)
    shutil.rmtree(root, ignore_errors=True)
    shutil.copytree(os.path.join(HERE, "rename", lang), root)
    if lang == "ts":
        os.symlink(os.path.join(WORK, "node", "node_modules"), os.path.join(root, "node_modules"))
    if lang == "alloy":
        shutil.copy(DEFS, os.path.join(root, "roblox.d.luau"))
    if lang == "luau":
        subprocess.run(["unshare", "-n", ROJO, "sourcemap", "default.project.json", "-o", "sourcemap.json"],
                       cwd=root, capture_output=True)
    return root


def quiet(c, seconds=1.0, limit=60.0):
    end = time.monotonic() + limit
    while time.monotonic() < end:
        msg = c.read(seconds)
        if msg is None:
            return
        c.handle(msg)


def lsp_job(cmd, lang, job):
    """One fresh server on one job: (ms, what it said or did, the root after)."""
    root = fresh(lang)
    c = Server(cmd, root)
    try:
        init = c.request("initialize", {
            "processId": os.getpid(), "rootUri": "file://" + root,
            "workspaceFolders": [{"uri": "file://" + root, "name": "game"}],
            "capabilities": {
                "textDocument": {"publishDiagnostics": {}, "rename": {"prepareSupport": True},
                                 "synchronization": {"didSave": True}},
                "workspace": {"configuration": True, "workspaceFolders": True, "applyEdit": True,
                              "workspaceEdit": {"documentChanges": True, "resourceOperations": ["create", "rename", "delete"]},
                              "fileOperations": {"willRename": True, "didRename": True}},
                "window": {"showMessage": {"messageActionItem": {"additionalPropertiesSupport": True}}}}}, timeout=120)
        c.notify("initialized", {})
        caps = (init or {}).get("capabilities", {})
        if job == "move":
            old, new = SPEC[lang]["move"]
            opened = old
        else:
            opened, pattern, name = SPEC[lang][job]
        uri = "file://" + os.path.join(root, opened)
        c.notify("textDocument/didOpen", {"textDocument": {"uri": uri, "languageId": "luau" if lang != "rivet" else "rivet",
                                                           "version": 1, "text": read(root, opened)}})
        c.wait_for(lambda: uri in c.diagnostics, timeout=120)
        quiet(c)
        if job == "move":
            ops = ((caps.get("workspace") or {}).get("fileOperations") or {})
            files = [{"oldUri": uri, "newUri": "file://" + os.path.join(root, new)}]
            if not ops.get("willRename") and ops.get("didRename"):
                # Moved first, then told: the server answers with `workspace/applyEdit`, perhaps
                # after asking through `window/showMessageRequest`, which gets "Update imports".
                os.makedirs(os.path.dirname(os.path.join(root, new)), exist_ok=True)
                os.rename(os.path.join(root, old), os.path.join(root, new))
                start = time.perf_counter()
                c.notify("workspace/didRenameFiles", {"files": files})
                c.wait_for(lambda: c.applied, timeout=60)
                ms = (time.perf_counter() - start) * 1000 if c.applied else None
                quiet(c)
                return ms, {"touched": c.applied, "said": c.asked, "after": True}, root
            if not ops.get("willRename"):
                return None, "no file moves", root
            start = time.perf_counter()
            try:
                edit = c.request("workspace/willRenameFiles", {"files": files})
            except Refused as e:
                return None, {"refused": str(e)}, root
            ms = (time.perf_counter() - start) * 1000
            touched = apply_workspace_edit(root, edit)
            os.makedirs(os.path.dirname(os.path.join(root, new)), exist_ok=True)
            os.rename(os.path.join(root, old), os.path.join(root, new))
            return ms, {"touched": touched}, root
        line, col = position(root, opened, pattern, name)
        at = {"textDocument": {"uri": uri}, "position": {"line": line, "character": col}}
        start = time.perf_counter()
        try:
            edit = c.request("textDocument/rename", dict(at, newName=NEW[name]))
        except Refused as e:
            return None, {"refused": str(e)}, root
        ms = (time.perf_counter() - start) * 1000
        if edit is None:
            return ms, {"refused": "nothing to rename here"}, root
        touched = apply_workspace_edit(root, edit)
        return ms, {"touched": touched}, root
    finally:
        c.close()


class Refused(Exception):
    pass


class Server(Client):
    """lsp.py's client, keeping the message of an error answer: that is how a server refuses.
    It applies an edit the server sends, and answers a question with the action that updates."""

    def __init__(self, cmd, root):
        super().__init__(cmd, root)
        self.root = root
        self.applied = []
        self.asked = []

    def handle(self, msg):
        method = msg.get("method")
        if method == "window/showMessageRequest" and "id" in msg:
            actions = msg["params"].get("actions") or []
            pick = next((a for a in actions if "update" in a["title"].lower()), actions[0] if actions else None)
            self.asked.append(msg["params"].get("message", ""))
            self.send({"jsonrpc": "2.0", "id": msg["id"], "result": pick})
        elif method == "workspace/applyEdit" and "id" in msg:
            self.applied += apply_workspace_edit(self.root, msg["params"]["edit"])
            self.send({"jsonrpc": "2.0", "id": msg["id"], "result": {"applied": True}})
        else:
            super().handle(msg)

    def request(self, method, params, timeout=180):
        self.next_id += 1
        mine = self.next_id
        self.send({"jsonrpc": "2.0", "id": mine, "method": method, "params": params})
        end = time.monotonic() + timeout
        while time.monotonic() < end:
            msg = self.read(end - time.monotonic())
            if msg is None:
                break
            if msg.get("id") == mine and "method" not in msg:
                if "error" in msg:
                    raise Refused(msg["error"].get("message", "error"))
                return msg.get("result")
            self.handle(msg)
        raise TimeoutError(method)


class TsServer:
    """tsserver's own protocol, as VS Code speaks it."""

    def __init__(self, root):
        self.p = subprocess.Popen(["unshare", "-n", "node", os.path.join(root, "node_modules/typescript/lib/tsserver.js"),
                                   "--disableAutomaticTypingAcquisition"], cwd=root, stdin=subprocess.PIPE,
                                  stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
        self.seq = 0
        self.buf = b""

    def send(self, command, arguments):
        self.seq += 1
        self.p.stdin.write((json.dumps({"seq": self.seq, "type": "request", "command": command, "arguments": arguments}) + "\n").encode())
        self.p.stdin.flush()
        return self.seq

    def open(self, path, root):
        self.send("open", {"file": path, "projectRootPath": root})  # tsserver answers no `open`

    def request(self, command, arguments):
        mine = self.send(command, arguments)
        while True:
            head = self.buf.find(b"\r\n\r\n")
            if head >= 0:
                size = int(re.search(rb"Content-Length: *(\d+)", self.buf[:head]).group(1))
                if len(self.buf) >= head + 4 + size:
                    msg = json.loads(self.buf[head + 4:head + 4 + size])
                    self.buf = self.buf[head + 4 + size:]
                    if msg.get("type") == "response" and msg.get("request_seq") == mine:
                        return msg
                    continue
            chunk = os.read(self.p.stdout.fileno(), 1 << 20)
            if not chunk:
                raise EOFError(command)
            self.buf += chunk

    def close(self):
        self.p.kill()


def ts_apply(root, file_edits):
    touched = []
    for fe in file_edits:
        path = fe["fileName"]
        text = open(path, encoding="utf-8").read()
        spans = [(offset(text, t["start"]["line"] - 1, t["start"]["offset"] - 1),
                  offset(text, t["end"]["line"] - 1, t["end"]["offset"] - 1), t["newText"]) for t in fe["textChanges"]]
        for a, b, t in sorted(spans, reverse=True):
            text = text[:a] + t + text[b:]
        open(path, "w", encoding="utf-8").write(text)
        touched.append(os.path.relpath(path, root))
    return touched


def ts_job(job):
    root = fresh("ts")
    s = TsServer(root)
    try:
        s.request("configure", {"preferences": {"providePrefixAndSuffixTextForRename": True,
                                                "allowRenameOfImportPath": True}})
        if job == "move":
            old, new = SPEC["ts"]["move"]
            s.open(os.path.join(root, old), root)
            s.request("quickinfo", {"file": os.path.join(root, old), "line": 1, "offset": 1})
            start = time.perf_counter()
            r = s.request("getEditsForFileRename", {"oldFilePath": os.path.join(root, old), "newFilePath": os.path.join(root, new)})
            ms = (time.perf_counter() - start) * 1000
            touched = ts_apply(root, r.get("body") or [])
            os.makedirs(os.path.dirname(os.path.join(root, new)), exist_ok=True)
            os.rename(os.path.join(root, old), os.path.join(root, new))
            return ms, {"touched": touched}, root
        opened, pattern, name = SPEC["ts"][job]
        path = os.path.join(root, opened)
        line, col = position(root, opened, pattern, name)
        s.open(path, root)
        s.request("quickinfo", {"file": path, "line": line + 1, "offset": col + 1})
        start = time.perf_counter()
        r = s.request("rename", {"file": path, "line": line + 1, "offset": col + 1,
                                 "findInStrings": False, "findInComments": False})
        ms = (time.perf_counter() - start) * 1000
        body = r.get("body") or {}
        if not body.get("info", {}).get("canRename"):
            return ms, {"refused": body.get("info", {}).get("localizedErrorMessage", "no")}, root
        edits = [{"fileName": g["file"], "textChanges": [{"start": l["start"], "end": l["end"],
                                                          "newText": l.get("prefixText", "") + NEW[name] + l.get("suffixText", "")}
                                                         for l in g["locs"]]} for g in body["locs"]]
        return ms, {"touched": ts_apply(root, edits)}, root
    finally:
        s.close()


def vscode_ext(args):
    env = dict(os.environ, NODE_PATH=os.path.join(WORK, "ext", "node_modules"))
    out = subprocess.run(["unshare", "-n", "node", os.path.join(HERE, "rename-vscode.js"), *args],
                         capture_output=True, text=True, env=env)
    return json.loads(out.stdout.strip().split("\n")[-1])


def repath_job():
    root = fresh("luau")
    old, new = SPEC["luau"]["move"]
    r = vscode_ext(["repath", os.path.join(REPOS, "SackBart_RePath-Roblox", "src"),
                    os.path.join(WORK, "ext", "node_modules", "typescript"), root, os.path.join(root, old), os.path.join(root, new)])
    return None, {"said": r.get("said") or r.get("failed")}, root  # its time is node's and the compile's


def luix_job(job):
    root = fresh("luau")
    opened, pattern, name = SPEC["luau"][job]
    line, col = position(root, opened, pattern, name)
    r = vscode_ext(["luix", os.path.join(REPOS, "ericplane_Luix", "src"), os.path.join(WORK, "ext", "node_modules", "typescript"),
                    os.path.join(root, opened), str(line), str(col), NEW[name]])
    return None, r, root


# ---------------------------------------------------------------- the report


def report(tool, lang, job, results):
    ms = [r[0] for r in results if r[0] is not None]
    t = f"{statistics.median(ms):.0f} ms" if ms else "–"
    _, did, root = results[-1]
    if isinstance(did, dict) and "refused" in did:
        print(f"rename | {tool} | {job} | refused: {did['refused'][:160]}")
        return
    if did == "no file moves":
        old, new = SPEC[lang]["move"]
        os.makedirs(os.path.dirname(os.path.join(root, new)), exist_ok=True)
        os.rename(os.path.join(root, old), os.path.join(root, new))
        errors, first = check(lang, root)
        print(f"rename | {tool} | {job} | no file moves: the server offers neither `workspace/willRenameFiles`"
              " nor `workspace/didRenameFiles`"
              f" | moved with no edits: {errors} errors" + (f", first: {first}" if first else ""))
        return
    errors, first = check(lang, root)
    after = f"{errors} errors after" + (f", first: {first}" if first else "")
    if job == "move":
        before = os.path.join(HERE, "rename", lang)
        old, new = SPEC[lang]["move"]
        changed = []
        for rel in sources(before, lang):
            if rel == old:
                continue
            a, b = read(before, rel).split("\n"), read(root, rel).split("\n")
            changed += [f"{rel}: {y.strip()}" for x, y in zip(a, b) if x != y]
        extra = f" | says {did['said']}" if isinstance(did, dict) and did.get("said") else ""
        if isinstance(did, dict) and did.get("after"):
            extra = " | moved first, then told (`workspace/didRenameFiles`)" + extra
        print(f"rename | {tool} | move | {t} | lines changed: {len(changed)} | {after}{extra}")
        for c in changed:
            print(f"rename-line | {tool} | move | {c}")
        return
    _, _, name = SPEC[lang][job]
    n = uses(job, lang, os.path.join(HERE, "rename", lang), name)
    c = compare(job, lang, os.path.join(HERE, "rename", lang), root, name)
    print(f"rename | {tool} | {job} | {t} | uses renamed: {c['right']} of {n} | missed: {c['missed']} | others renamed: {c['wrong']}"
          f" | lines added: {len(c['added'])} | {after}")
    for m in c["missed_at"]:
        print(f"rename-line | {tool} | {job} | missed: {m}")
    for w in c["wrong_at"]:
        print(f"rename-line | {tool} | {job} | renamed, and should not be: {w}")
    for a in c["added"]:
        print(f"rename-line | {tool} | {job} | added: {a}")
    for d in c["dropped"]:
        print(f"rename-line | {tool} | {job} | was: {d}")


def main():
    shutil.rmtree(WORK, ignore_errors=True)
    os.makedirs(os.path.join(WORK, "node"))
    shutil.copy(os.path.join(HERE, "rename", "ts", "package.json"), os.path.join(WORK, "node"))
    subprocess.run(["npm", "install", "--ignore-scripts", "--no-audit", "--no-fund", "--loglevel=error"],
                   cwd=os.path.join(WORK, "node"), check=True, capture_output=True)
    os.makedirs(os.path.join(WORK, "ext"))
    open(os.path.join(WORK, "ext", "package.json"), "w").write(
        '{"private": true, "dependencies": {"ignore": "7.0.5", "typescript": "5.5.3"}}\n')
    subprocess.run(["npm", "install", "--ignore-scripts", "--no-audit", "--no-fund", "--loglevel=error"],
                   cwd=os.path.join(WORK, "ext"), check=True, capture_output=True)
    subprocess.run(["cargo", "build", "--release", "-q"], cwd=os.path.join(ROOT, "compiler"), check=True)
    print(f"{time.strftime('%Y-%m-%d', time.gmtime())}, {os.cpu_count()} cores, a shared cloud machine")
    print(f"== the game in each language: research/bench/rename/; rename times are the median of {RUNS} fresh starts")
    for lang in EXT:
        before = os.path.join(HERE, "rename", lang)
        errors, first = check(lang, fresh(lang))
        print(f"start | {lang} | {len(sources(before, lang))} files | {errors} errors before" + (f", first: {first}" if first else ""))
    only = os.environ.get("ONLY", "")
    for tool, lang, cmd in lsp_tools():
        if only and only not in tool:
            continue
        for job in JOBS:
            results = []
            for _ in range(RUNS):
                try:
                    results.append(ts_job(job) if cmd is None else lsp_job(cmd, lang, job))
                except Exception as e:  # a tool that fails is reported, not timed
                    results.append((None, {"refused": f"failed: {type(e).__name__} {e}"}, None))
                    break
            report(tool, lang, job, results)
    if only and only not in "RePath Luix":
        return
    report("RePath 0.0.8 (VS Code)", "luau", "move", [repath_job()])
    for job in ("field", "function", "saved"):
        report("Luix 1.5.5 (VS Code)", "luau", job, [luix_job(job)])
    # what Luix does rename: a local, here the loop's `enemy` in Waves.step
    root = fresh("luau")
    line, col = position(root, "src/server/Waves.luau", r"for _, enemy in", "enemy")
    r = vscode_ext(["luix", os.path.join(REPOS, "ericplane_Luix", "src"), os.path.join(WORK, "ext", "node_modules", "typescript"),
                    os.path.join(root, "src/server/Waves.luau"), str(line), str(col), "foe"])
    print(f"rename | Luix 1.5.5 (VS Code) | a local, `enemy` in Waves.step | {r}")


if __name__ == "__main__":
    main()
