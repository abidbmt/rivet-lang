#!/usr/bin/env python3
"""Rivet's Studio plugin on a real Roblox server, with what `rivet dev` sends.

    python3 tests/roblox/sync.py

It runs `rivet dev` on a copy of tests/cases/kits, given a client and a
package holding two models and a text file, and takes four builds from it as
the plugin does: the first; one where main changed; one where a model and the
text changed and no script did; one with no client; one where the Map the
game keeps in place/ changed on disk. Then one build of
Beacons, the biggest game. tests/roblox/sync.luau runs the plugin's own code
(compiler/src/sync/plugin.luau) on a server of the test place, puts each build
into that server's place as the plugin puts it into Studio's, and checks what
each kept, changed, replaced and took out, and how long it took. The task
moves the kept Map's Floor, as a person would in Studio, and prints what the
plugin would send of it; a second `rivet dev` writes that to the Map's file.
Nothing is saved on Roblox. Exits 1 if a check failed.
"""
import json
import os
import queue
import re
import shutil
import subprocess
import sys
import tempfile
import threading
import time
import urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
RIVET = os.path.join(ROOT, "compiler", "target", "release", "rivet")
SIGNAL = os.path.join("packages", "_Index", "sleitnick_signal@2.0.3")
CLIENT = '\nclient {\n    print("a client")\n}\n'


def kept_map(x):
    """The Map a game keeps in place/Workspace/Map.rbxmx: a Model holding
    one Part, Floor, at `x`."""
    return (
        '<roblox version="4"><Item class="Model" referent="A"><Properties>'
        '<string name="Name">Map</string></Properties>'
        '<Item class="Part" referent="B"><Properties><string name="Name">Floor</string>'
        '<bool name="Anchored">true</bool>'
        f'<CoordinateFrame name="CFrame"><X>{x}</X><Y>0.5</Y><Z>0</Z><R00>1</R00><R01>0</R01><R02>0</R02>'
        "<R10>0</R10><R11>1</R11><R12>0</R12><R20>0</R20><R21>0</R21><R22>1</R22></CoordinateFrame>"
        '<Vector3 name="size"><X>16</X><Y>1</Y><Z>16</Z></Vector3>'
        "</Properties></Item></Item></roblox>"
    )


def part(name, size):
    return (
        '<roblox version="4"><Item class="Part" referent="A"><Properties>'
        f'<string name="Name">{name}</string><bool name="Anchored">true</bool>'
        f'<Vector3 name="size"><X>{size[0]}</X><Y>{size[1]}</Y><Z>{size[2]}</Z></Vector3>'
        "</Properties></Item></roblox>"
    )


class Dev:
    """`rivet dev` on a game, with its lines as they come."""

    def __init__(self, game, plugins):
        env = dict(os.environ, RIVET_PLUGINS_DIR=plugins)
        self.proc = subprocess.Popen(
            [RIVET, "dev", game],
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
            env=env,
        )
        self.lines = queue.Queue()
        threading.Thread(target=self.read, daemon=True).start()
        self.port = int(self.wait(r"syncing with Studio on 127\.0\.0\.1:(\d+)").group(1))
        self.game = game

    def read(self):
        for line in self.proc.stdout:
            print("  rivet dev: " + line.rstrip(), flush=True)
            self.lines.put(line)

    def wait(self, pattern, seconds=120):
        end = time.time() + seconds
        while time.time() < end:
            try:
                line = self.lines.get(timeout=1)
            except queue.Empty:
                continue
            found = re.search(pattern, line)
            if found:
                return found
        sys.exit(f"rivet dev never printed {pattern!r}")

    def sync(self, after, good):
        """The next build after `after`, as the plugin that has build `good`
        gets it, beside the main.luau and client.luau it built."""
        url = f"http://127.0.0.1:{self.port}/sync?after={after}&good={good}&place=check"
        for _ in range(8):
            with urllib.request.urlopen(url, timeout=30) as resp:
                if resp.status == 200:
                    body = resp.read()
                    break
        else:
            sys.exit("rivet dev sent no new build")
        build = json.loads(body)
        if build.get("error"):
            sys.exit(f"build {build['version']} failed:\n{build['error']}")
        luau = os.path.join(self.game, "build", "luau")
        texts = []
        for name in ["main.luau", "client.luau"]:
            path = os.path.join(luau, name)
            texts.append(open(path, "rb").read() if os.path.exists(path) else b"")
        return build["version"], [body, *texts]

    def stop(self):
        self.proc.terminate()
        self.proc.wait()


def main():
    subprocess.run(
        ["cargo", "build", "--release", "--quiet"],
        cwd=os.path.join(ROOT, "compiler"),
        check=True,
    )
    work = tempfile.mkdtemp(prefix="rivet-sync-")
    plugins = os.path.join(work, "plugins")
    os.makedirs(plugins)
    game = os.path.join(work, "cases", "kits")
    shutil.copytree(os.path.join(ROOT, "tests", "cases", "kits"), game)
    shutil.copytree(
        os.path.join(ROOT, "tests", "packages", "tally"),
        os.path.join(work, "packages", "tally"),
    )
    signal = os.path.join(game, SIGNAL)

    def write(path, text):
        with open(path, "w", encoding="utf-8") as f:
            f.write(text)

    write(os.path.join(signal, "notes.txt"), "one\n")
    write(os.path.join(signal, "lamp.rbxmx"), part("Lamp", (1, 1, 1)))
    write(os.path.join(signal, "sign.rbxmx"), part("Sign", (4, 1, 1)))
    main_rivet = os.path.join(game, "main.rivet")
    original = open(main_rivet, encoding="utf-8").read()
    write(main_rivet, original + CLIENT)

    map_file = os.path.join(game, "place", "Workspace", "Map.rbxmx")
    os.makedirs(os.path.dirname(map_file))
    write(map_file, kept_map(0))

    sent = []
    dev = Dev(game, plugins)

    def after_save(version, change):
        # A save well after the last, as a person makes one: the build
        # before it has finished its tests.
        time.sleep(2)
        saved = time.time()
        change()
        version, texts = dev.sync(version, version)
        print(f"build {version} reached the plugin {(time.time() - saved) * 1000:.0f} ms after the save")
        sent.extend(texts)
        return version

    def models():
        write(os.path.join(signal, "notes.txt"), "two\n")
        write(os.path.join(signal, "lamp.rbxmx"), part("Lamp", (2, 3, 4)))
        # main.rivet's time moves, so it builds: rivet dev watches .rivet files
        later = time.time() + 5
        os.utime(main_rivet, (later, later))

    try:
        version, texts = dev.sync(0, 0)
        sent += texts
        # main changes
        version = after_save(version, lambda: write(main_rivet, 'print("two")\n\n' + original + CLIENT))
        # a model and the text change
        version = after_save(version, models)
        # no client
        version = after_save(version, lambda: write(main_rivet, 'print("two")\n\n' + original))
        # the kept Map's file changed on disk: its Floor moved to x = 8
        version = after_save(version, lambda: write(map_file, kept_map(8)))
    finally:
        dev.stop()

    beacons = os.path.join(work, "beacons")
    shutil.copytree(os.path.join(ROOT, "examples", "beacons"), beacons)
    shutil.rmtree(os.path.join(beacons, "build"), ignore_errors=True)
    dev = Dev(beacons, plugins)
    try:
        _, texts = dev.sync(0, 0)
        sent += texts
        # a save to Beacons' arena, for how long its build takes to arrive
        arena = os.path.join(beacons, "arena.rivet")
        text = open(arena, encoding="utf-8").read()
        time.sleep(2)
        saved = time.time()
        write(arena, text.replace("let BASE_X = 130", "let BASE_X = 131"))
        dev.sync(1, 1)
        print(f"beacons' build 2 reached the plugin {(time.time() - saved) * 1000:.0f} ms after the save")
    finally:
        dev.stop()

    with open(os.path.join(HERE, "sync.luau"), encoding="utf-8") as f:
        task = f.read()
    with open(os.path.join(ROOT, "compiler", "src", "sync", "plugin.luau"), encoding="utf-8") as f:
        task = task.replace("{{PLUGIN}}", f.read())
    task_path = os.path.join(work, "sync.luau")
    write(task_path, task)
    input_path = os.path.join(work, "input")
    with open(input_path, "wb") as f:
        f.write(b"\0".join(sent))

    run = subprocess.run(
        [sys.executable, os.path.join(ROOT, "tools", "roblox-run.py"), task_path],
        env=dict(os.environ, RIVET_TASK_INPUT=input_path),
        capture_output=True,
        text=True,
    )
    print(run.stdout, end="")
    print(run.stderr, end="", file=sys.stderr)
    failed = run.returncode != 0 or "FAIL" in run.stdout or '"passed"' not in run.stdout

    # What Roblox serialized of the Map after its Floor moved, as the plugin
    # sends it: `rivet dev` writes it to the Map's file, one line changed.
    kept = re.search(r"KEPT:([A-Za-z0-9+/=]+)", run.stdout)
    if kept:
        before = open(map_file, encoding="utf-8").read()
        dev = Dev(game, plugins)
        try:
            body = json.dumps({"key": "Workspace/Map", "model": kept.group(1), "keep": False}).encode()
            req = urllib.request.Request(f"http://127.0.0.1:{dev.port}/kept", data=body, method="POST")
            # The first build must be in before the Map is a kept path.
            dev.sync(0, 0)
            with urllib.request.urlopen(req, timeout=30) as resp:
                answer = json.loads(resp.read())
            dev.wait(r"Studio changed Workspace\.Map: wrote")
        finally:
            dev.stop()
        after = open(map_file, encoding="utf-8").read()
        print(after)
        moved = "<X>12</X><Y>0.5</Y><Z>0</Z>" in after
        print(("ok" if moved else "FAIL") + " Roblox's serialized Map is written to its file, the Floor at x = 12")
        print(("ok" if answer.get("hash") else "FAIL") + f" rivet dev answers the hash it sends next: {answer}")
        failed = failed or not moved or not answer.get("hash")
    else:
        print("FAIL the task printed no KEPT line")
        failed = True
    shutil.rmtree(work, ignore_errors=True)
    if failed:
        print("the plugin's check failed")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
