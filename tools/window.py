#!/usr/bin/env python3
"""Plays a game in a window, without Roblox: it runs on our test server, and our own drawer shows it (`look/src/live.rs`).

    python3 tools/window.py examples/farm                       on this machine, on the whole screen
    python3 tools/window.py examples/farm --size 1280 720       in a window of that size
    python3 tools/window.py examples/farm --hands file.txt      without a window, by what stands in a file
    python3 tools/window.py examples/farm --pack farm.exe       one file that somebody else can start
    python3 tools/window.py --tries                             whether the window shows what the picture tool draws

`--pack` wants the drawer and our Luau as the other machine runs them: `--with look.exe luau.exe`. For Windows `windows.sh` beside
the drawer builds both. What goes into the file is ours or free to hand on with a game. Roblox's own pictures stay out, also where
this machine has them: its sky and its smoke then look plainer than in Roblox.

It is no Roblox. Nothing falls or collides here as there, and what the test server doesn't know stops the game with a line that
says so. In the window Escape gives the mouse back, F2 shows how fast it runs, and F11 makes the window large or small. Afterwards
a file beside the program (`<name>.times.txt`) holds the same numbers for each second."""
import argparse, glob, hashlib, os, re, shutil, struct, subprocess, sys, tempfile, zlib

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path[:0] = [os.path.join(ROOT, "tools"), os.path.join(ROOT, "tools/watch")]

# As a player in Germany has it to a server in Europe.
PING = 50
# The quickest way to run a game, and the one that the compiler takes for one test.
WAYS = ["--codegen-lazy", "--jit-inliner"]
LAST = b"ANVILONE"


def prepared(args):
    """In place of Luau while `rivet test` runs: the folder of the test, changed for a window, goes where somebody wants it."""
    import watch

    if not args or not args[-1].startswith("./task") or not os.path.exists("client.luau"):
        os.execv(os.environ["WINDOW_LUAU"], [os.environ["WINDOW_LUAU"], *args])
    watch.change()
    watch.put("task.luau", "os.clock() - started < 240", "true")
    shutil.copytree(".", os.environ["WINDOW_TO"])


def prepare(game, to, ping):
    """The game's folder and what the drawer needs of it, in `to`."""
    import hear, look, watch

    watch.CACHE = tempfile.mkdtemp(prefix="rivet-window-")
    try:
        folder = watch.copy_of(os.path.abspath(game), None, 360000, mouse=True)
        luau = os.environ.get("RIVET_LUAU") or next(iter(sorted(glob.glob(os.path.expanduser("~/.cache/rivet-luau/*/build/luau")))), None)
        stand = os.path.join(watch.CACHE, "luau")
        with open(stand, "w") as f:
            f.write(f'#!/bin/sh\nexec {sys.executable} {os.path.abspath(__file__)} --as-luau "$@"\n')
        os.chmod(stand, 0o755)
        env = {**os.environ, "RIVET_LUAU": stand, "WINDOW_LUAU": luau or sys.exit('no Luau: run eval "$(sh tools/build-luau.sh)" first'),
               "WINDOW_TO": os.path.join(to, "game"), "WATCH_LIVE": "1"}
        rivet = os.environ.get("RIVET") or os.path.join(ROOT, "compiler/target/release/rivet")
        out = subprocess.run([rivet, "test", "--ping", str(ping), "--only", "watched", folder], capture_output=True, text=True, env=env)
        if not os.path.exists(os.path.join(to, "game/task1.luau")):
            sys.exit(out.stdout + out.stderr)
        # Its pictures, each beside the game, by names that say nothing of this machine.
        os.makedirs(os.path.join(to, "drawn"))
        rows, names = [], {}
        for row in look.files(watch.homes(folder), watch.models(folder)).splitlines():
            words = row.split("\t")
            for k, word in enumerate(words):
                if word.startswith("/"):
                    if word not in names:
                        names[word] = f"drawn/{len(names)}{os.path.splitext(word)[1]}"
                        shutil.copy(word, os.path.join(to, names[word]))
                    words[k] = names[word]
            rows.append("\t".join(words) + "\n")
        with open(os.path.join(to, "files.txt"), "w") as f:
            f.writelines(rows)
        # Its sounds as plain numbers, so that the window needs nothing to read a file with. Some are free for a game and not to be
        # handed on, so this folder and a packed file go to nobody but who plays the game.
        rows = []
        code = "".join(open(path, errors="replace").read() for path in glob.glob(os.path.join(to, "game/*.luau")))
        ids = set(re.findall(r"\b\d{6,}\b", code))
        for n, (id, path) in enumerate(sorted(hear.files_of(glob.glob(watch.SOUNDS) + watch.homes(folder)).items())):
            if id not in ids or not path.endswith((".ogg", ".mp3", ".wav", ".flac")) or not os.path.exists(path):
                continue
            plain = f"drawn/{n}.pcm"
            subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-ac", "2", "-ar", str(hear.RATE), "-f", "s16le", os.path.join(to, plain)], check=True)
            rows.append(f"{id}\t{plain}\n")
        with open(os.path.join(to, "sounds.txt"), "w") as f:
            f.writelines(rows)
    finally:
        shutil.rmtree(watch.CACHE)
    return luau


def pack(folder, name, program, luau, out):
    """One program that carries the folder behind its last byte, as `look/src/pack.rs` reads it."""
    shutil.copy(luau, os.path.join(folder, os.path.basename(luau)))
    with open(os.path.join(folder, "start.txt"), "w") as f:
        f.write("\n".join([name, os.path.basename(luau), *WAYS, "./task1.luau"]) + "\n")
    squeeze, known, parts = zlib.compressobj(6), hashlib.sha256(), []
    for path in sorted(glob.glob(os.path.join(folder, "**"), recursive=True)):
        if os.path.isfile(path):
            inside, data = os.path.relpath(path, folder).replace(os.sep, "/").encode(), open(path, "rb").read()
            for part in (struct.pack("<I", len(inside)), inside, struct.pack("<Q", len(data)), data):
                known.update(part)
                parts.append(squeeze.compress(part))
    data = b"".join(parts) + squeeze.flush()
    id = (os.path.splitext(os.path.basename(out))[0][:7] + "-" + known.hexdigest())[:16].encode()
    exe = bytearray(open(program, "rb").read())
    if exe[:2] == b"MZ":
        # A program with a window of its own and no black one beside it.
        header = struct.unpack_from("<I", exe, 0x3C)[0]
        struct.pack_into("<H", exe, header + 24 + 68, 2)
    with open(out, "wb") as f:
        f.write(exe + data + id + struct.pack("<Q", len(data)) + LAST)
    os.chmod(out, 0o755)
    print(f"{out}: {os.path.getsize(out) / 1e6:.0f} MB")


def tries():
    """`--tries`: a small game, played by a few keys, in two pictures: the window's, and the picture tool's of the same looks.
    The window lets the graphics card bend skins and lay words over the picture, and keeps its buffers from picture to picture;
    the picture tool does none of it. So both are the same but for what the rounding makes of it."""
    import look
    import numpy as np
    from PIL import Image

    game = os.path.join(ROOT, "tools/watch/small")
    with tempfile.TemporaryDirectory() as at:
        luau = prepare(game, at, PING)
        text = open(os.path.join(at, "files.txt")).read().replace("\tdrawn/", f"\t{at}/drawn/")
        open(os.path.join(at, "files.txt"), "w").write(text)
        hands = [""] * 60 + ["shot before\tk E 1", "k E 0", "m 40 0"] + [""] * 20 + ["shot after", ""]
        open(os.path.join(at, "hands.txt"), "w").write("\n".join(hands) + "\n")
        size, program = ["640", "360"], look.program()
        subprocess.run([program, "live", "files.txt", "game", *size, luau, *WAYS, "./task1.luau"], cwd=at, check=True,
                       env={**os.environ, "LOOK_HANDS": "hands.txt"}, stdout=subprocess.DEVNULL)
        subprocess.run([program, "files.txt", "shots.seen", "tool", *size], cwd=at, check=True, stdin=subprocess.DEVNULL,
                       env={**os.environ, "LOOK_EXACT": "1"}, stdout=subprocess.DEVNULL)
        dots = [np.asarray(Image.open(os.path.join(at, name)).convert("RGB")).astype(int)
                for name in ("before.png", "tool/1.png", "after.png", "tool/2.png")]
        wrong = [f"{name}: {(off > 1).mean():.2%} of the dots are off by more than 1, the most by {off.max()}"
                 for name, off in (("before", abs(dots[0] - dots[1])), ("after", abs(dots[2] - dots[3]))) if (off > 1).mean() > 0.001]
        if (dots[0] == dots[2]).all():
            wrong.append("the key and the mouse changed nothing")
        if wrong:
            sys.exit("tools/window.py --tries:\n" + "\n".join(wrong))


def main():
    if sys.argv[1:2] == ["--as-luau"]:
        return prepared(sys.argv[2:])
    if sys.argv[1:2] == ["--tries"]:
        return tries()
    ask = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ask.add_argument("game")
    ask.add_argument("--size", nargs=2, type=int, metavar=("WIDE", "HIGH"))
    ask.add_argument("--ping", type=int, default=PING)
    ask.add_argument("--hands", metavar="FILE", help="plays by its lines and draws what they ask for (`look/src/live.rs`)")
    ask.add_argument("--pack", metavar="OUT")
    ask.add_argument("--with", dest="tools", nargs=2, metavar=("LOOK", "LUAU"))
    ask = ask.parse_args()
    if ask.pack or not os.environ.get("LOOK_THEIRS"):
        os.environ["LOOK_THEIRS"] = "nowhere"
    import look

    to = tempfile.mkdtemp(prefix="rivet-window-")
    try:
        luau = prepare(ask.game, to, ask.ping)
        program = ask.tools[0] if ask.tools else look.program()
        if ask.pack:
            name = os.path.basename(os.path.normpath(ask.game))
            return pack(to, f"The {name}", program, ask.tools[1] if ask.tools else luau, ask.pack)
        env = dict(os.environ)
        if ask.hands:
            env["LOOK_HANDS"] = os.path.abspath(ask.hands)
        elif not ask.size:
            env["LOOK_WHOLE"] = "1"
        size = [str(n) for n in ask.size or (1280, 720)]
        # Where somebody called it from, so that what it draws comes to lie there. The files of the game are named from its folder.
        with open(os.path.join(to, "files.txt")) as f:
            text = f.read().replace("\tdrawn/", f"\t{to}/drawn/")
        with open(os.path.join(to, "files.txt"), "w") as f:
            f.write(text)
        sys.exit(subprocess.run([program, "live", f"{to}/files.txt", f"{to}/game", *size, luau, *WAYS, "./task1.luau"], env=env).returncode)
    finally:
        shutil.rmtree(to)


if __name__ == "__main__":
    main()
