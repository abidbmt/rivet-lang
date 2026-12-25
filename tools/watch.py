#!/usr/bin/env python3
"""Watch a game being played, here, without Studio or anybody's computer.

    python3 tools/watch.py examples/farm --play first --seconds 180
    python3 tools/watch.py /tmp/my-farm --play /tmp/my-farm-first.rivet --out /tmp/films

The game runs on Rivet's stand-in server, as its tests do, with one player whose hands a program moves. What that
player's side holds is written down ten times a second (`watch/seen.luau`) and drawn (`watch/draw.js`): farm.mp4 is the
film, farm.jpg one picture every five seconds, and farm.txt what the screen said and when.

`--play first` is `tools/watch/<game>-first.rivet`: a file of the game's own that plays it as somebody new does, and
reads only what the screen says. It begins by itself, in a `client` block, and may `use` any name of the game's files,
`pub` or not. Without `--play` the player stands where the game puts them. `--play walls` is for a game with its camera
behind the player: the player walks backwards into whatever is there and looks round, again and again.

It names what games got wrong three times and more (`watch/faults.py`): a camera that jumps, stone between it and the
player, something right before the lens. `--no-film` says only that, in half the time.

It draws the game's parts, the shapes of its own `.glb` files, beams, signs and every screen, under one sun with
shadows. Under it lie the sounds of the game's `AudioPlayer`s (`watch/hear.py`), where the uploaded file is at
hand. A model from Roblox (`.rbxm`) has no shape here: a skeleton is drawn as its bones, anything else as a box.
"""
import argparse, glob, json, os, re, shutil, subprocess, sys, time

from copied import copy_game

sys.path.append(os.path.join(os.path.dirname(os.path.abspath(__file__)), "watch"))

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
HERE = os.path.join(ROOT, "tools/watch")
STANDIN = os.path.join(ROOT, "compiler/src/standin")
SOUNDS = "/mnt/project-files/rivet/overhaul/trials/*/sound"
CACHE = os.path.expanduser(os.environ.get("WATCH_CACHE", "~/.cache/rivet-watch"))
FIRST_LINE = ("Not Roblox: its light, materials, effects, frame rate and feel are not here. Skeletons are drawn as bones, "
              "Roblox's own meshes as boxes. What stands where, what moves and what the screen says is the game's own.")


# What the stand-in writes down of a sound as it begins, since the same player soon plays another.
HEARD = """S.heard = {}
class_methods.AudioPlayer = {
	Play = function(i, at)
		local p = rec[i].props
		table.insert(S.heard, {
			i = i, side = current, at = at or frame * FRAME - 4294967296, asset = tostring(p.Asset or ""),
			region = p.PlaybackRegion or S.NumberRange.new(0, 1), from = p.TimePosition or 0, back = p.LoopRegion and p.LoopRegion.Min or 0, speed = p.PlaybackSpeed or 1, volume = p.Volume or 1, loops = p.Looping == true,
		})
	end,
	Stop = function(i)
		table.insert(S.heard, { i = i, side = current, at = frame * FRAME - 4294967296, stops = true })
	end,
"""


# `--play walls`: so many seconds backwards, and then once round.
WALKS = 3
WALLS = """    await task.wait(5)

    for _ in 1..{times} {{
        hold(ana, .S)
        await task.wait({walks})
        release(ana, .S)
        await task.wait(5)
    }}
"""


def put(path, old, new):
    text = open(path).read()
    if text.count(old) != 1:
        sys.exit(f"tools/watch.py doesn't know this {os.path.basename(path)} any more: it looks for\n{old}")
    open(path, "w").write(text.replace(old, new))


def luau(args):
    """In place of Luau while `rivet test` runs: the same, with what the player's side holds written down beside it."""
    real = os.environ["WATCH_LUAU"]
    if not (args and re.fullmatch(r"\./task\d+\.luau", args[-1]) and os.path.exists("client.luau")):
        os.execv(real, [real, *args])
    for name in ("screen", "letters", "shown"):
        shutil.copy(os.path.join(STANDIN, name + ".luau"), ".")
    shutil.copy(os.path.join(HERE, os.environ.get("WATCH_BY", "seen.luau")), "seen.luau")
    put("players.luau", "local sides_api = {}\n", "local sides_api = { all = sides }\n")
    put("server.luau", "\t\t\tS.sides.frame()\n",
        '\t\t\tS.sides.frame()\n\t\t\tS.watch = S.watch or require("./seen")(S, S.sides)\n\t\t\tS.watch()\n')
    put("server.luau", "class_methods.AudioPlayer = {\n\tPlay = function() end,\n\tStop = function() end,\n", HEARD)
    if os.environ.get("WATCH_WALLS"):
        shutil.copy(os.path.join(HERE, "walls.luau"), ".")
        put("server.luau", "\t\t\tS.sides.frame()\n",
            f'\t\t\tS.walls = S.walls or require("./walls")(S, S.sides, {WALKS})\n\t\t\tS.walls()\n\t\t\tS.sides.frame()\n')
    # Every mesh of the game's files says which shape it is: Rivet leaves the ids out.
    put("server.luau", "\treturn kept\nend\n", '\trequire("./seen-files")(rec, kept)\n\treturn kept\nend\n')
    shutil.copy(os.path.join(HERE, "seen-files.luau"), ".")
    put(args[-1], "os.clock() - started < 240", "os.clock() - started < 7200")
    run = subprocess.Popen([real, "--codegen", args[-1]], stdout=subprocess.PIPE, text=True, errors="replace")
    with open(os.environ["WATCH_RECORD"], "w") as record:
        for line in run.stdout:
            (record if line[0] == "\1" else sys.stdout).write(line.removeprefix("\1"))
    sys.exit(run.wait())


def without_tests(code):
    return re.sub(r"\n(@\w+[^\n]*\n)*(test|bench|story)(\(| fn )[^\n]*\{\n.*?\n\}(?=\n|$)", "\n", code, flags=re.S)


def copy_of(game, play, seconds, walls=False):
    folder = os.path.join(CACHE, os.path.basename(game))
    shutil.rmtree(folder, ignore_errors=True)
    copy_game(game, folder)
    for name in os.listdir(folder):
        if name.endswith(".rivet"):
            path = os.path.join(folder, name)
            code = without_tests(open(path).read())
            # The stand-in has no mouse.
            open(path, "w").write(code.replace("UserInputService.GetMouseDelta()", "Vector2(0, 0)"))
    if play:
        code = without_tests(open(play).read())
        open(os.path.join(folder, "watched_play.rivet"), "w").write(code)
        for module, names in re.findall(r"^use (\w+)\.\{([^}]*)\}", code, re.M):
            path = os.path.join(folder, module + ".rivet")
            if os.path.exists(path):
                text = open(path).read()
                for name in re.findall(r"\w+", names):
                    text = re.sub(rf"^((?:(?:client|server|remote|async|unreliable|asset|input|synced|saved) )*"
                                  rf"(?:fn|let|var|enum|struct|entity) {name}\b)", r"pub \1", text, flags=re.M)
                open(path, "w").write(text)
    # Naming what a screen is laid out from is what puts it in the stand-in's data.
    rust = open(os.path.join(ROOT, "compiler/src/standin.rs")).read()
    screens = re.search(r'const ON_A_SCREEN: &str = "(.*?)";', rust, re.S)[1].replace("\\\n", " ")
    screens = re.sub(r"\s+", " ", screens) + " Enum.UserInputType Enum.UserInputState"
    with open(os.path.join(folder, "watched.rivet"), "w") as f:
        plays = f"    await task.wait({seconds})\n"
        if walls:
            plays = WALLS.format(times=max(1, (seconds - 5) // (WALKS + 5)), walks=WALKS)
        f.write(f'test("watched") {{\n    let names = "{screens}"\n    let ana = await join("Ana")\n'
                f'{plays}    expect(names != "" and ana.Name != "")\n}}\n')
    return folder


def faults_in(record, folder):
    # Here, since `here.py` runs without numpy.
    import faults

    return faults.find(record, models(folder))


def models(folder):
    """The .glb behind each model an asset struct names, by where Rivet keeps it: the game's own, and its kits'."""
    out, wears = {}, os.path.join(folder, "rivet.toml")
    kits = re.findall(r'"(/[^"]*)"', open(wears).read()) if os.path.exists(wears) else []
    for home in [*filter(os.path.isdir, kits), folder]:
        for name in sorted(os.listdir(home)):
            if name.endswith(".rivet"):
                code = open(os.path.join(home, name)).read()
                for struct, body in re.findall(r"asset struct (\w+) \{\n(.*?)\n\}", code, re.S):
                    for file, field in re.findall(r'@file\("([^"]+\.glb)"[^)]*\)\s+(\w+):', body):
                        out[f"{struct}/{field}"] = os.path.join(home, file)
    return out


def play_it(folder, record):
    env = dict(os.environ)
    env["WATCH_LUAU"] = env.get("RIVET_LUAU") or next(iter(sorted(glob.glob(os.path.expanduser(
        "~/.cache/rivet-luau/*/build/luau")))), None) or sys.exit('no Luau: run eval "$(sh tools/build-luau.sh)" first')
    env["WATCH_RECORD"] = record
    stand = os.path.join(CACHE, "luau")
    with open(stand, "w") as f:
        f.write(f'#!/bin/sh\nexec {sys.executable} {os.path.abspath(__file__)} --as-luau "$@"\n')
    os.chmod(stand, 0o755)
    env["RIVET_LUAU"] = stand
    rivet = os.environ.get("RIVET") or os.path.join(ROOT, "compiler/target/release/rivet")
    if not os.path.exists(rivet):
        subprocess.run(["cargo", "build", "-q", "--release"], cwd=os.path.join(ROOT, "compiler"), check=True)
    out = subprocess.run([rivet, "test", "--verbose", "--ping", "100", "--only", "watched", folder],
                         capture_output=True, text=True, env=env)
    return out.stdout + out.stderr


def spans(times, bad, least):
    """Where something went on for so many seconds: (from, to) each."""
    out, since = [], None
    for t, is_bad in [*zip(times, bad), (times[-1], False)] if times else []:
        if is_bad and since is None:
            since = t
        elif not is_bad and since is not None:
            if t - since >= least:
                out.append((since, t))
            since = None
    return out


def said_on_screen(record):
    """Each text of the screen, a number in it left out: when it came first, how often and how long it stood, where."""
    seen, stands, now = {}, {}, 0.0
    size = (1280, 720)
    for line in open(record, errors="replace"):
        if line.startswith("T\t"):
            now = float(line.split("\t")[1])
        elif line.startswith("C\t"):
            size = tuple(int(v) for v in line.split()[-2:])
        elif line.startswith("W\t"):
            here = {}
            for one in line[2:].rstrip("\n").split(" ~~ "):
                if one:
                    x, y, wide, high, kind, words = one.split(" ", 5)
                    here.setdefault(re.sub(r"\d+", "0", words), (float(x) + float(wide) / 2, float(y) + float(high) / 2, kind, words))
            for plain in [p for p in stands if p not in here]:
                seen[plain]["long"].append(now - stands.pop(plain))
            for plain, (x, y, kind, words) in here.items():
                if plain not in stands:
                    stands[plain] = now
                    across = ("left", "middle", "right")[min(2, max(0, int(x / size[0] * 3)))]
                    down = ("top", "middle", "bottom")[min(2, max(0, int(y / size[1] * 3)))]
                    seen.setdefault(plain, dict(first=now, words=words, kind=kind, where=f"{down} {across}", long=[]))
    for plain, since in stands.items():
        seen[plain]["long"].append(now - since)
        seen[plain]["stays"] = True
    return sorted(seen.values(), key=lambda s: s["first"])


def with_sound(record, film, folders):
    """Lays the mix under the film."""
    # Only a film with sound needs numpy, which hear.py does its sums with.
    from hear import mix

    heard = mix(record, folders, record + ".m4a")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", film + ".mp4", "-i", record + ".m4a", "-map", "0:v", "-map", "1:a",
                    "-c", "copy", "-movflags", "+faststart", record + ".mp4"], check=True)
    shutil.move(record + ".mp4", film + ".mp4")
    return heard


def tell(record, out, said, seconds, heard, wrong):
    light = json.load(open(record + ".light"))
    times = [f["t"] for f in light]
    lines = [FIRST_LINE, ""]
    for a, b in spans(times, [f["light"] < 0.02 for f in light], 3):
        wrong.append(f"The screen is black from {a:.1f} to {b:.1f} s.")
    for a, b in spans(times, [f["moved"] < 0.0004 for f in light], 5):
        wrong.append(f"Nothing moves from {a:.1f} to {b:.1f} s.")
    level = heard["level"]
    for a, b in spans([i / 10 for i in range(len(level))], [v < 0.001 for v in level], 3):
        wrong.append(f"Nothing is heard from {a:.1f} to {b:.1f} s.")
    if heard["limited"] > 0.1:
        wrong.append(f"Too loud for {heard['limited'] * 100:.0f}% of the time: Roblox would turn it down there.")
    for asset, often in heard["missing"].items():
        wrong.append(f"No file here for the sound {asset}, played {often} times: `--sounds` names the folder with its assets.lock.json.")
    words = said_on_screen(record)
    if not words:
        wrong.append("No text is on the screen from beginning to end.")
    elif words[0]["first"] > 5:
        wrong.append(f"The first text comes after {words[0]['first']:.1f} s.")
    if times and times[-1] < seconds - 1:
        wrong.append(f"The film ends at {times[-1]:.1f} s of {seconds}: the game stopped, see below.")
    for one in words:
        needs = 0.6 + len(one["words"].split()) * 0.25
        if len(one["words"].split()) >= 4 and not one.get("stays") and max(one["long"]) < needs:
            wrong.append(f"\"{one['words']}\" is gone after {max(one['long']):.1f} s at {one['first']:.1f} s: too soon to be read.")
    stopped = {}
    for line in open(record, errors="replace"):
        if line.startswith("T\t"):
            t, why = line.rstrip("\n").split("\t")[1:3]
            if why.strip():
                stopped.setdefault(why.strip(), t)
        elif line.startswith("!\t"):
            wrong.append("Not drawn: " + line[2:].strip().replace("\t", ", "))
        elif line.startswith("R\t"):
            wrong.append(f"\"{line[2:].strip()}\" is made anew all the time, so Roblox may never show it.")
    for why, t in stopped.items():
        wrong.append(f"The player's side stopped at {t} s: {why}")
    lines += wrong or ["Nothing was black, frozen, silent or without a word."]
    lines += ["", f"{heard['sounds']} sounds began, {heard['sounds'] / seconds:.1f} a second."]
    lines += ["", "What the screen said, a number in it left out", ""]
    for one in words:
        total, often = sum(one["long"]), len(one["long"])
        lines.append(f"{one['first']:6.1f} s  {one['where']:14} {total:5.0f} s{f' in {often} times' if often > 1 else ''}  "
                     f"{'[button] ' if one['kind'] == 'button' else ''}{one['words']}")
    printed = said.split("FAIL  watched")[-1].split("ok    watched")[-1].strip()
    lines += ["", "What the game printed", "", printed]
    open(out + ".txt", "w").write("\n".join(lines) + "\n")
    return wrong


def sheet(out, seconds):
    """One picture every five seconds, side by side, six in a row."""
    many = max(1, -(-seconds // 5))
    across = min(6, many)
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", out + ".mp4", "-vf",
                    f"fps=1/5:start_time=0:round=down,scale=480:-1,tile={across}x{-(-many // across)}:padding=4",
                    "-frames:v", "1", "-q:v", "4", out + ".jpg"], check=True)


def main():
    if sys.argv[1:2] == ["--as-luau"]:
        luau(sys.argv[2:])
    ask = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ask.add_argument("game")
    ask.add_argument("--play", help="`first`, `walls`, or a file")
    ask.add_argument("--seconds", type=int, default=180)
    ask.add_argument("--no-film", action="store_true", help="only what went wrong, in words")
    ask.add_argument("--out", help="the folder the film goes to: the game's build/ by default")
    ask.add_argument("--sounds", nargs="*", default=glob.glob(SOUNDS), help="folders with the files of uploaded sounds, "
                     "each with its assets.lock.json: those of the project's trials by default")
    ask = ask.parse_args()
    game = os.path.abspath(ask.game)
    name = os.path.basename(game)
    play = ask.play
    walls = play == "walls"
    if walls:
        play, os.environ["WATCH_WALLS"] = None, "1"
    if play and not os.path.exists(play):
        play = os.path.join(HERE, f"{name}-{ask.play}.rivet")
        if not os.path.exists(play):
            sys.exit(f"no {os.path.relpath(play, ROOT)}: write one, or name a file")
    out = os.path.abspath(ask.out or os.path.join(game, "build"))
    os.makedirs(CACHE, exist_ok=True)
    os.makedirs(out, exist_ok=True)
    folder = copy_of(game, play, ask.seconds, walls)
    record = folder + ".seen"
    if os.path.exists(record):
        os.remove(record)
    began = time.time()
    said = play_it(folder, record)
    if not os.path.exists(record) or os.path.getsize(record) == 0:
        sys.exit("the player's side didn't run:\n" + "\n".join(
            line for line in said.splitlines() if "warning" not in line and not re.match(r" *(\d* *\||help:)", line))[-3000:])
    print(f"played in {time.time() - began:.0f} s")
    if ask.no_film:
        found = faults_in(record, folder) + ([said[said.rfind("FAIL  watched"):]] if "FAIL  watched" in said else [])
        print("\n".join(found or ["Nothing went wrong that it knows."]))
        return
    began = time.time()
    with open(folder + ".json", "w") as f:
        json.dump({"record": record, "models": models(folder), "out": os.path.join(out, name)}, f)
    subprocess.run(["node", os.path.join(HERE, "draw.js"), folder + ".json"], check=True)
    print(f"drawn in {time.time() - began:.0f} s")
    film = os.path.join(out, name)
    sheet(film, ask.seconds)
    heard = with_sound(record, film, ask.sounds)
    for one in tell(record, film, said, ask.seconds, heard, faults_in(record, folder)):
        print("  " + one)
    print(f"{film}.mp4, .jpg and .txt")


if __name__ == "__main__":
    main()
