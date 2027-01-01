#!/usr/bin/env python3
"""Plays a game in a window, without Roblox: it runs on our test server, and our own drawer shows it (`look/src/live.rs`).

    python3 tools/window.py examples/farm                       on this machine, on the whole screen
    python3 tools/window.py examples/farm --size 1280 720       in a window of that size
    python3 tools/window.py examples/farm --hands file.txt      without a window, by what stands in a file
    python3 tools/window.py examples/farm --pack farm.exe       one file that somebody else can start
    python3 tools/window.py examples/farm --smooth              where the picture would stand still: 90 seconds of wild hands
    python3 tools/window.py --tries                             whether the window shows what the picture tool draws, and sounds like a film

`--pack` wants the drawer and our Luau as the other machine runs them: `--with look.exe luau.exe`. For Windows `$(sh
tools/look/windows.sh)` prints both, as GitHub's own Windows built them and a game came up there. Send it as a zip: some programs
let no `.exe` through. What goes into the file is ours or free in a game; some of its sounds may not be handed on as files, so give
it to nobody but who plays the game. Roblox's own pictures stay out, also where this machine has them: its sky and its smoke then
look plainer than in Roblox.

It is no Roblox. What a game leaves to Roblox's physics stands still here: the farm leaves nothing to it, and its people, cases and
bullets fall by its own code. What the test server doesn't know ends only what asked for it, and the window says so. Who plays is the
place's maker, so the farm takes their wishes (Enter), and U keeps what was wrong. The sliders (I) aren't in it. In the window Escape
gives the mouse back, F2 shows how fast it runs, and F11 makes the window large or small. Three files lie beside the program:
`<name>.start.txt` says how far it came, also when it crashed (`look/src/start.rs`), `<name>.times.txt` has the numbers of F2 for each
second, and `<name>.said.txt` what the game said and what U kept, which `tools/here.py <file>` plays again."""
import argparse, glob, hashlib, os, random, re, shutil, struct, subprocess, sys, tempfile, zlib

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
    # Today, so that what U keeps in two evenings has two names.
    watch.put("server.luau", "local epoch = 1797283421 ", "local epoch = os.time() ")
    shutil.copytree(".", os.environ["WINDOW_TO"])


def prepare(game, to, ping):
    """The game's folder and what the drawer needs of it, in `to`."""
    import hear, look, places, watch

    watch.CACHE = tempfile.mkdtemp(prefix="rivet-window-")
    try:
        folder = watch.copy_of(os.path.abspath(game), None, 360000, mouse=True)
        # What goes wrong under somebody's own hands is kept when they press U, and `tools/here.py` plays it again with the code of
        # the version that it names.
        version = f"{os.path.basename(os.path.normpath(game))}-{places.pull_request('HEAD')}"
        with open(os.path.join(folder, "watched.rivet")) as f:
            code = f.read()
        keeps = f'workspace.SetAttribute("KeepsMoments", true)\n    workspace.SetAttribute("Version", "{version}")\n    let ana ='
        with open(os.path.join(folder, "watched.rivet"), "w") as f:
            f.write(code.replace("let ana =", keeps, 1))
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


def whole(folder):
    """Names the files of a prepared game from the root, for a program that runs elsewhere."""
    for name in ("files.txt", "sounds.txt"):
        with open(os.path.join(folder, name)) as f:
            text = f.read().replace("\tdrawn/", f"\t{folder}/drawn/")
        with open(os.path.join(folder, name), "w") as f:
            f.write(text)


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
    os.makedirs(os.path.dirname(os.path.abspath(out)), exist_ok=True)
    with open(out, "wb") as f:
        f.write(exe + data + id + struct.pack("<Q", len(data)) + LAST)
    os.chmod(out, 0o755)
    print(f"{out}: {os.path.getsize(out) / 1e6:.0f} MB")


def tries():
    """`--tries`: a small game, played by a few keys, in two pictures: the window's, and the picture tool's of the same looks.
    The window lets the graphics card bend skins and lay words over the picture, and keeps its buffers from picture to picture;
    the picture tool does none of it. So both are the same but for what the rounding makes of it. And what one hears in the
    window, beside what `watch/hear.py` lays under a film of the same looks."""
    import hear, look, watch
    import numpy as np
    from PIL import Image

    game = os.path.join(ROOT, "tools/watch/small")
    with tempfile.TemporaryDirectory() as at:
        # A hum that differs between the ears, for the sound that the small game plays.
        watch.SOUNDS = os.path.join(at, "own")
        os.makedirs(watch.SOUNDS)
        subprocess.run(["ffmpeg", "-v", "error", "-f", "lavfi", "-i", "sine=300:d=9", "-f", "lavfi", "-i", "sine=470:d=9",
                        "-filter_complex", "amerge", os.path.join(watch.SOUNDS, "hum.wav")], check=True)
        with open(os.path.join(watch.SOUNDS, "assets.lock.json"), "w") as f:
            f.write('{"hum.wav": {"id": 100000001}}')
        luau = prepare(game, at, PING)
        whole(at)
        hands = [""] * 60 + ["shot before\tk E 1", "k E 0", "m 40 0", "k T 1", "k T 0", ""]
        # Two letters, the last one wrong, a third, and the key that jumps, which a line of text keeps for itself.
        hands += ["t 104", "t 120", "k Backspace 1", "k Backspace 0", "t 233", "k E 1\tt 101", "k E 0", "k Return 1", "k Return 0"]
        # Over the button, which the top bar moves down by 58, and beside it.
        hands += ["p 350 178", "k MouseLeftButton 1", "k MouseLeftButton 0", "p 350 90", "k MouseLeftButton 1", "k MouseLeftButton 0"] + [""] * 80 + ["shot after", ""]
        open(os.path.join(at, "hands.txt"), "w").write("\n".join(hands) + "\n")
        size, program = ["640", "360"], look.program()
        subprocess.run([program, "live", "files.txt", "game", *size, luau, *WAYS, "./task1.luau"], cwd=at, check=True,
                       env={**os.environ, "LOOK_HANDS": "hands.txt"}, stdout=subprocess.DEVNULL)
        subprocess.run([program, "files.txt", "shots.seen", "tool", *size], cwd=at, check=True, stdin=subprocess.DEVNULL,
                       env={**os.environ, "LOOK_EXACT": "1"}, stdout=subprocess.DEVNULL)
        dots = [np.asarray(Image.open(os.path.join(at, name)).convert("RGB")).astype(int)
                for name in ("before.png", "tool/1.png", "after.png", "tool/2.png")]
        wrong = [f"{name}: {(off > 1).mean():.2%} of the dots are off by more than 1, the most by {off.max()}"
                 for name, off in (("before", abs(dots[0] - dots[1])), ("after", abs(dots[2] - dots[3]))) if (off > 1).mean() > 0.0002]
        if (dots[0] == dots[2]).all():
            wrong.append("the key and the mouse changed nothing")
        film = hear.mixed(os.path.join(at, "shots.seen"), [watch.SOUNDS])[0]
        ours = np.fromfile(os.path.join(at, "heard.f32"), np.float32).reshape(-1, 2)
        # Both end with the last look, which the window plays to its end.
        ours = ours[: -(hear.RATE // 60)]
        long = min(len(film), len(ours)) // 4410 * 4410
        film, ours = (np.sqrt((one[-long:].reshape(-1, 4410, 2) ** 2).mean(axis=1)) for one in (film, ours))
        # A tenth of a second in which a sound begins may be louder in one of them.
        off = (abs(film - ours) > 0.05 * film.max()).any(axis=1).sum()
        if film.max() < 0.05 or off > 2:
            wrong.append(f"what one hears is as loud as {film.max():.2f} in a film and {ours.max():.2f} in the window, and {off} of {len(film)} tenths of a second differ")
        with open(os.path.join(at, "game/said.txt"), encoding="utf-8") as f:
            said = f.read()
        wrong += [line for line in said.split("\n") if "can't be written down" in line]
        if "wrote hée, true" not in said:
            wrong.append("what was typed into the box came out as: " + "; ".join(line for line in said.split("\n") if "wrote" in line))
        if (times := said.count("pressed")) != 1:
            wrong.append(f"one click on a button was heard {times} times")
        # Each side by itself: in a second, by a tween that takes one, 60 frames. With two of the player's in one of the server's it
        # has 120, and as many fewer as are left out, and a wait and a frame say how long they took. It goes on until the game does
        # other things while it waits for the window (`told.swap`).
        shutil.copy(os.path.join(at, "game/said.txt"), os.path.join(at, "first.txt"))
        open(os.path.join(at, "fast.txt"), "w").write("\n" * 30 + "z 1\n\nz 3\n\n\n" * 10 + "\n" * 700)
        open(os.path.join(at, "game/said.txt"), "w").close()
        subprocess.run([program, "live", "files.txt", "game", *size, luau, *WAYS, "./task1.luau"], cwd=at, check=True,
                       env={**os.environ, "LOOK_HANDS": "fast.txt", "LOOK_BEATS": "2"}, stdout=subprocess.DEVNULL)
        for name, player in (("first.txt", 60), ("game/said.txt", 80)):
            told = open(os.path.join(at, name), encoding="utf-8").read()
            for side, many in (("server", 60), ("player", player)):
                of = re.search(rf"{side}: (\d+) frames of (\d+) hundredths, waited (\d+)", told)
                if of is None or abs(int(of[1]) - many) > 1 or any(abs(int(n) - 100) > 3 for n in of.groups()[1:]):
                    wrong.append(f"{name}: the {side} should have {many} frames in a second, and says: {of and of[0]}")
        if wrong:
            sys.exit("tools/window.py --tries:\n" + "\n".join(wrong))


def wild(seconds):
    """Hands that go everywhere and press everything that one fights with, the same each time: a line for each of 120 frames a second."""
    luck, held, lines = random.Random(5), [], [""] * 240
    for k in range(seconds * 60):
        did = []
        if k % 90 == 0:
            did += [f"k {key} 0" for key in held]
            held = luck.choice([["W"], ["W", "LeftShift"], ["W", "A"], ["W", "D"], ["S"]])
            did += [f"k {key} 1" for key in held]
        did.append(f"m {luck.gauss(6 * (k // 200 % 3 - 1), 3):.1f} {luck.gauss(0, 1.2):.1f}")
        for key, every, at, long in (("MouseRightButton", 240, 100, 90), ("MouseLeftButton", 240, 120, 4), ("MouseLeftButton", 240, 135, 30),
                                     ("R", 700, 300, 5), ("G", 900, 500, 40), ("C", 1100, 800, 6), ("Space", 1300, 600, 6)):
            did += [f"k {key} {1 if k % every == at else 0}"] if k % every in (at, at + long) else []
        lines += ["\t".join([*did, "paint"]), "paint"]
    return "\n".join(lines) + "\n"


def smooth(folder, luau, program, seconds=90):
    """Plays it with wild hands and without a card, and says how long our own part of each picture took and how long the game's
    steps did, above all the longest. In four seconds of standing still a mean said 9 ms, and in the owner's hands the window stood
    still six times in four minutes: each time something was seen for the first time."""
    with open(os.path.join(folder, "wild.txt"), "w") as f:
        f.write(wild(seconds))
    env = {**os.environ, "LOOK_HANDS": "wild.txt", "LOOK_NOOP": "1", "LOOK_CLOCK": "1", "LOOK_BEATS": "2"}
    said = subprocess.run([program, "live", "files.txt", "game", "2560", "1440", luau, *WAYS, "./task1.luau"], cwd=folder, env=env,
                          capture_output=True, text=True, errors="replace")
    pictures, steps, game = [], {}, []
    for row in said.stderr.splitlines():
        words = row.split("\t")
        if words[0] == "game":
            game.append(float(words[1]))
        if words[0] == "step":
            steps[words[1]] = steps.get(words[1], 0) + float(words[2])
            if words[1] == "submit":
                pictures.append(steps)
                steps = {}
    # With the first one comes all that is seen from where one begins.
    pictures = pictures[1:]
    if said.returncode or not pictures:
        sys.exit(said.stdout + said.stderr[-2000:])
    took = [sum(one.values()) for one in pictures]
    print(f"{len(took)} pictures, our own part of each {sum(took) / len(took):.1f} ms, 99 of 100 under {sorted(took)[len(took) * 99 // 100]:.1f}")
    for long, k in sorted(((long, k) for k, long in enumerate(took)), reverse=True)[:6]:
        most = sorted(pictures[k].items(), key=lambda one: -one[1])[:2]
        print(f"  {long:5.1f} ms at second {k / 120 + 2:.0f}, most of it " + ", ".join(f"{name} {ms:.1f}" for name, ms in most))
    # After the first 6 seconds, in which most of the game becomes machine code (`watch/live.luau`).
    game = game[720:]
    print(f"{len(game)} steps of the game, each {sum(game) / len(game):.1f} ms, 99 of 100 under {sorted(game)[len(game) * 99 // 100]:.1f}, "
          f"{sum(ms > 20 for ms in game)} over 20; the longest "
          + ", ".join(f"{ms:.1f} at second {k / 120 + 6:.0f}" for ms, k in sorted(((ms, k) for k, ms in enumerate(game)), reverse=True)[:6]))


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
    ask.add_argument("--smooth", action="store_true", help="90 seconds of wild hands: how long our own part of each picture takes and how long the game's steps do, and the longest")
    ask.add_argument("--pack", metavar="OUT")
    ask.add_argument("--folder", metavar="OUT", help="only makes the folder that `--pack` takes in place of a game, on another machine too")
    ask.add_argument("--with", dest="tools", nargs=2, metavar=("LOOK", "LUAU"))
    ask = ask.parse_args()
    if ask.pack or not os.environ.get("LOOK_THEIRS"):
        os.environ["LOOK_THEIRS"] = "nowhere"
    import look

    if os.path.exists(os.path.join(ask.game, "files.txt")):
        return pack(ask.game, "The game", *ask.tools, ask.pack)
    to = tempfile.mkdtemp(prefix="rivet-window-")
    try:
        luau = prepare(ask.game, to, ask.ping)
        if ask.folder:
            return shutil.copytree(to, ask.folder)
        program = ask.tools[0] if ask.tools else look.program()
        if ask.pack:
            name = os.path.basename(os.path.normpath(ask.game))
            return pack(to, f"The {name}", program, ask.tools[1] if ask.tools else luau, ask.pack)
        if ask.smooth:
            return smooth(to, luau, program)
        env = dict(os.environ)
        if ask.hands:
            env["LOOK_HANDS"] = os.path.abspath(ask.hands)
        elif not ask.size:
            env["LOOK_WHOLE"] = "1"
        size = [str(n) for n in ask.size or (1280, 720)]
        # It runs where somebody called it from, so that what it draws comes to lie there.
        whole(to)
        sys.exit(subprocess.run([program, "live", f"{to}/files.txt", f"{to}/game", *size, luau, *WAYS, "./task1.luau"], env=env).returncode)
    finally:
        shutil.rmtree(to)


if __name__ == "__main__":
    main()
