#!/usr/bin/env python3
"""Times the Luau language servers of pain 32 on the same project, as an editor would use them.

    sh research/bench/fetch-tools.sh                  # the servers, into $TOOLS (default /tmp/rc/tools)
    python3 research/bench/lsp.py > research/bench/lsp.out

The project is XoifaiI/Ledger at the commit the census read (214 files, 49,000 lines of strict
Luau that require each other by path), copied to $WORK. Each server runs with no network
(`unshare -n`), in its own process, five times; each time it is started fresh and asked, in order:

  open    open src/Api/Store.luau and at once hover the first use of a required module; time until
          the hover is answered (first hover), and until the file's first diagnostics arrive (open)
  hover   the same hover again; time, and whether it says anything
  members complete after that module's name and a dot; time, and how many items
  define  go to the definition of the member used there; time, and whether it lands in the module
  error   type `local probe: number = "text"` below the requires; time until an error names that line

and its peak memory is read from /proc before it is shut down. The median of the five is printed.
"""
import json
import os
import re
import select
import shutil
import statistics
import subprocess
import sys
import time

TOOLS = os.environ.get("TOOLS", "/tmp/rc/tools")
BUILD = os.environ.get("BUILD", "/tmp/rc/build")
REPOS = os.environ.get("REPOS", "/tmp/rc/repos")
WORK = os.environ.get("WORK", "/tmp/anvil-bench/lsp")
PROJECT = "XoifaiI_Ledger"
FILE = "src/Api/Store.luau"
RUNS = int(os.environ.get("RUNS", "5"))
WAIT = 180.0


def servers():
    found = {}
    lsp = os.path.join(TOOLS, "luau-lsp", "luau-lsp")
    defs = os.path.join(TOOLS, "defs", "globalTypes.d.luau")
    if os.path.exists(lsp):
        found["luau-lsp 1.71.0"] = [lsp, "lsp", f"--definitions:@roblox={defs}"]
    instar = os.path.join(TOOLS, "instar", "instar")
    if os.path.exists(instar):
        found["instar 0.2.8"] = [instar, "server"]
    lunaut = os.path.join(BUILD, "lunaut", "lunaut")
    if os.path.exists(lunaut):
        found["lunaut at 12c5c96"] = [lunaut, "lsp"]
    return found


class Client:
    def __init__(self, cmd, root):
        self.p = subprocess.Popen(["unshare", "-n", *cmd], cwd=root, stdin=subprocess.PIPE,
                                  stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
        self.buf = b""
        self.next_id = 0
        self.diagnostics = {}
        self.first_diagnostics = {}

    def send(self, msg):
        body = json.dumps(msg).encode()
        self.p.stdin.write(b"Content-Length: %d\r\n\r\n" % len(body) + body)
        self.p.stdin.flush()

    def notify(self, method, params):
        self.send({"jsonrpc": "2.0", "method": method, "params": params})

    def read(self, timeout):
        """One message from the server, or None when the time is up."""
        end = time.monotonic() + timeout
        while True:
            head = self.buf.find(b"\r\n\r\n")
            if head >= 0:
                size = int(re.search(rb"Content-Length: *(\d+)", self.buf[:head], re.I).group(1))
                if len(self.buf) >= head + 4 + size:
                    body = self.buf[head + 4:head + 4 + size]
                    self.buf = self.buf[head + 4 + size:]
                    return json.loads(body)
            left = end - time.monotonic()
            if left <= 0 or not select.select([self.p.stdout], [], [], left)[0]:
                return None
            chunk = os.read(self.p.stdout.fileno(), 1 << 20)
            if not chunk:
                return None
            self.buf += chunk

    def handle(self, msg):
        """Answers what the server asks of the client, and keeps the diagnostics it pushes."""
        if "method" in msg and "id" in msg:
            result = None
            if msg["method"] == "workspace/configuration":
                result = [None for _ in msg["params"]["items"]]
            self.send({"jsonrpc": "2.0", "id": msg["id"], "result": result})
        elif msg.get("method") == "textDocument/publishDiagnostics":
            self.diagnostics[msg["params"]["uri"]] = msg["params"]["diagnostics"]
            self.first_diagnostics.setdefault(msg["params"]["uri"], time.perf_counter())

    def request(self, method, params, timeout=WAIT):
        self.next_id += 1
        mine = self.next_id
        self.send({"jsonrpc": "2.0", "id": mine, "method": method, "params": params})
        end = time.monotonic() + timeout
        while time.monotonic() < end:
            msg = self.read(end - time.monotonic())
            if msg is None:
                break
            if msg.get("id") == mine and "method" not in msg:
                return msg.get("result")
            self.handle(msg)
        raise TimeoutError(method)

    def wait_for(self, test, timeout=WAIT):
        end = time.monotonic() + timeout
        while time.monotonic() < end:
            if test():
                return True
            msg = self.read(end - time.monotonic())
            if msg is None:
                break
            self.handle(msg)
        return test()

    def peak_mb(self):
        """The server's peak resident memory; `unshare` runs it as its only child."""
        try:
            child = open(f"/proc/{self.p.pid}/task/{self.p.pid}/children").read().split()
            pid = child[0] if child else self.p.pid
            for line in open(f"/proc/{pid}/status"):
                if line.startswith("VmHWM:"):
                    return int(line.split()[1]) / 1024
        except OSError:
            return None

    def close(self):
        try:
            self.request("shutdown", None, timeout=10)
            self.notify("exit", None)
            self.p.wait(timeout=10)
        except Exception:
            self.p.kill()


def targets(text):
    """Where to ask: the first required module's name at its first use, and the line after the requires."""
    lines = text.split("\n")
    requires = [(i, m.group(1)) for i, l in enumerate(lines) if (m := re.match(r"local (\w+) = require\(", l))]
    last = requires[-1][0]
    for i in range(last + 1, len(lines)):
        for _, name in requires:
            m = re.search(r"\b%s\.(\w+)" % name, lines[i])
            if m and not lines[i].lstrip().startswith("--"):
                return {"line": i, "name_at": m.start(), "dot_at": m.start() + len(name) + 1,
                        "member": m.group(1), "module": name, "probe_line": last + 1}
    raise ValueError("no use of a required module")


def one_run(cmd, root):
    path = os.path.join(root, FILE)
    uri = "file://" + path
    text = open(path, encoding="utf-8").read()
    t = targets(text)
    out = {}
    c = Client(cmd, root)
    try:
        c.request("initialize", {"processId": os.getpid(), "rootUri": "file://" + root,
                                 "workspaceFolders": [{"uri": "file://" + root, "name": "ledger"}],
                                 "capabilities": {"textDocument": {"publishDiagnostics": {},
                                                                   "hover": {"contentFormat": ["markdown", "plaintext"]},
                                                                   "completion": {"completionItem": {}}},
                                                  "workspace": {"configuration": True, "workspaceFolders": True}}})
        c.notify("initialized", {})
        doc = {"uri": uri}
        at = {"textDocument": doc, "position": {"line": t["line"], "character": t["name_at"] + 1}}
        opened = time.perf_counter()
        c.notify("textDocument/didOpen", {"textDocument": {"uri": uri, "languageId": "luau", "version": 1, "text": text}})
        hover = c.request("textDocument/hover", at)
        out["first hover"] = (time.perf_counter() - opened) * 1000
        got = c.wait_for(lambda: uri in c.diagnostics)
        out["open"] = (c.first_diagnostics[uri] - opened) * 1000 if got else None
        start = time.perf_counter()
        hover = c.request("textDocument/hover", at)
        out["hover"] = (time.perf_counter() - start) * 1000
        out["hover says"] = bool(hover and hover.get("contents"))
        start = time.perf_counter()
        items = c.request("textDocument/completion", {"textDocument": doc, "position": {"line": t["line"], "character": t["dot_at"]},
                                                      "context": {"triggerKind": 2, "triggerCharacter": "."}})
        out["members"] = (time.perf_counter() - start) * 1000
        items = items.get("items", []) if isinstance(items, dict) else (items or [])
        out["items"] = len(items)
        out["member listed"] = any(i.get("label") == t["member"] for i in items)
        start = time.perf_counter()
        where = c.request("textDocument/definition", {"textDocument": doc, "position": {"line": t["line"], "character": t["dot_at"] + 1}})
        out["define"] = (time.perf_counter() - start) * 1000
        where = where if isinstance(where, list) else [where] if where else []
        out["lands"] = bool(where) and all((w.get("uri") or w.get("targetUri", "")) != uri for w in where)
        c.diagnostics.pop(uri, None)
        probe = t["probe_line"]
        lines = text.split("\n")
        lines.insert(probe, 'local probe: number = "text"')
        start = time.perf_counter()
        c.notify("textDocument/didChange", {"textDocument": {"uri": uri, "version": 2}, "contentChanges": [{"text": "\n".join(lines)}]})
        got = c.wait_for(lambda: any(d["range"]["start"]["line"] == probe and d.get("severity", 1) == 1
                                     for d in c.diagnostics.get(uri, [])))
        out["error"] = (time.perf_counter() - start) * 1000 if got else None
        out["memory"] = c.peak_mb()
    finally:
        c.close()
    return out, t


def main():
    root = os.path.join(WORK, PROJECT)
    shutil.rmtree(WORK, ignore_errors=True)
    shutil.copytree(os.path.join(REPOS, PROJECT), root, ignore=shutil.ignore_patterns(".git"))
    files = [os.path.join(r, f) for r, _, fs in os.walk(os.path.join(root, "src")) for f in fs if f.endswith((".lua", ".luau"))]
    lines = sum(open(f, "rb").read().count(b"\n") for f in files)
    print(f"{time.strftime('%Y-%m-%d', time.gmtime())}, {os.cpu_count()} cores, a shared cloud machine")
    print(f"== {PROJECT}: {len(files)} files, {lines} lines; {FILE}; median of {RUNS} fresh starts")
    for name, cmd in servers().items():
        runs, t = [], None
        for _ in range(RUNS):
            try:
                r, t = one_run(cmd, root)
            except Exception as e:  # a server that fails is reported, not timed
                print(f"lsp | {name} | failed: {type(e).__name__} {e}")
                break
            runs.append(r)
        if len(runs) < RUNS:
            continue
        med = lambda k: statistics.median([r[k] for r in runs]) if all(r[k] is not None for r in runs) else None
        ms = lambda k: "none" if med(k) is None else f"{med(k):.0f} ms"
        last = runs[-1]
        print(f"lsp | {name} | first hover {ms('first hover')} | open {ms('open')} | hover {ms('hover')} ({'says' if last['hover says'] else 'empty'})"
              f" | members {ms('members')} ({last['items']} items, `{t['member']}` {'listed' if last['member listed'] else 'missing'})"
              f" | define {ms('define')} ({'in the module' if last['lands'] else 'not found'})"
              f" | error {ms('error')} | memory {med('memory') or 0:.0f} MB")


if __name__ == "__main__":
    main()
