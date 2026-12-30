#!/usr/bin/env python3
"""Plays a game here, without Studio or the owner's PC: you see the picture, then say what your hands do.

    python3 tools/play.py begin examples/farm
    python3 tools/play.py "hold W, hold LeftShift, wait 3, release LeftShift, mouse 400 0 0.5, press R"
    python3 tools/play.py film 150 178 run.mp4 [large]
    python3 tools/play.py end

After each line the game stands still, however long you look, and a quarter of a second passes before your hands move, as a
person needs. The line prints where the picture lies, the second of the game, what is written on the screen, what was heard
since the last line (the file, from where, how loud) and what went wrong. Of a game with a `watch/<game>-tells.rivet`, as the
farm, it also prints what no screen shows: which of your shots the server counted, and what hit you. What hands do, one after the other:

    hold W, release W      a key or a mouse button goes down, or up: the names are Roblox's (LeftShift, MouseLeftButton)
    press R                down for a tenth of a second
    mouse 400 -50 0.5      so far to the right and down, in pixels, over so many seconds
    click Play             the button on the screen that says so
    wait 2                 so many seconds pass, with whatever is held

`film` draws what was played from one second to another, as fast as it went and with its sound, 960 x 540 large, and with
`large` behind it 1920 x 1080. A second of the farm takes about 45 seconds to draw, and two thirds more if it is large. It stops where a soldier is pulled apart, and lays all its
pictures on sheets beside it, for you to look at. `lines` prints all that your hands did, and `begin examples/farm lines.txt` does it again: the same game goes the
same way, and one whose code you changed shows what became of it. `end` stops the game. What was played stays for
both until the next `begin`.

The game runs on Rivet's stand-in server with 100 ms of ping, as `watch.py` plays it, and `look/` draws it, smoke, flashes and
beams too: what it leaves out stands at `look/` in tools/CLAUDE.md. Nothing falls or collides here as in Roblox. Each game you
begin plays by itself: `RIVET_HANDS=b` before a line means a second one."""
import glob, json, os, re, shutil, signal, subprocess, sys, tempfile, threading, time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path[:0] = [os.path.join(ROOT, "tools"), os.path.join(ROOT, "tools/watch")]
import look, watch  # noqa: E402
from PIL import Image  # noqa: E402

HOME = os.path.join(tempfile.gettempdir(), "rivet-hands-" + os.environ.get("RIVET_HANDS", "a"))
# Seconds until whoever plays hears that no picture came.
PATIENCE = 90
# Seconds of the game between what a person sees and what their hands do about it.
REACTS = 0.25
# Pictures a second of a film: each is a look of the record, and `watch.py` has the game played by hands written down as often.
FILMED = 20
WIDE, SMALL = (1920, 1080), (960, 540)
# So many sounds are named after a line, the loudest ones.
HEARS = 8
VERBS = {"hold": 1, "release": 1, "press": 1, "wait": 1, "click": 1, "mouse": 3}


def steps(line):
    out = []
    for one in filter(None, (part.strip() for part in line.split(","))):
        verb, _, rest = one.partition(" ")
        if verb not in VERBS:
            sys.exit(f"{one!r}: hands can {', '.join(VERBS)}")
        words = [rest.strip()] if verb == "click" else rest.split()
        if verb == "mouse" and len(words) == 2:
            words.append("0.3")
        if len(words) != VERBS[verb] or words == [""]:
            sys.exit(f"{one!r}: see `python3 tools/play.py --help`")
        out.append([verb, *(float(w) if verb in ("wait", "mouse") else w for w in words)])
    return out


def begins(game):
    """The game itself, in a process that stays until `end`."""
    watch.CACHE = os.path.join(HOME, "game")
    os.makedirs(watch.CACHE)
    tells = os.path.join(ROOT, "tools/watch", os.path.basename(os.path.normpath(game)) + "-tells.rivet")
    folder = watch.copy_of(os.path.abspath(game), tells if os.path.exists(tells) else None, 36000)
    record = folder + ".seen"
    drawing = look.Drawing(record, watch.homes(folder), watch.models(folder), os.path.join(HOME, "pictures"))
    drawn = open(os.path.join(HOME, "drawn"), "w")

    def tells():
        for line in drawing.run.stdout:
            drawn.write(line)
            drawn.flush()

    threading.Thread(target=tells, daemon=True).start()
    os.environ["WATCH_HANDS"] = HOME
    # The game stands still while somebody looks, and that is no loop without an end.
    os.environ["RIVET_PATIENCE"] = "36000"
    with open(os.path.join(HOME, "record"), "w") as f:
        f.write(record)
    said = watch.play_it(folder, record)
    with open(os.path.join(HOME, "over"), "w") as f:
        f.write(said)


def read(name):
    path = os.path.join(HOME, name)
    return open(path, errors="replace").read() if os.path.exists(path) else ""


def does(n, line):
    """Hands line n to the game, whole or not at all."""
    said = [["wait", REACTS], *steps(line)]
    with open(os.path.join(HOME, "lines"), "a") as f:
        f.write(line + "\n")
    with open(os.path.join(HOME, "next"), "w") as f:
        json.dump(said, f)
    os.replace(os.path.join(HOME, "next"), os.path.join(HOME, f"{n}.json"))


def waits(n):
    """Until the picture after line n is drawn: the second of the game it shows."""
    until = time.time() + PATIENCE
    while not (found := re.search(rf"^drawn\t{n}\t([\d.]+)", read("drawn"), re.M)):
        if over := read("over"):
            # What stopped it stands above the compiler's warnings.
            sys.exit("The game is over:\n" + over[:1500])
        if time.time() > until:
            sys.exit(f"no picture after {PATIENCE} s: {HOME}/log says why")
        time.sleep(0.05)
    return found[1]


def shows(n):
    """What there is to see after line n."""
    second = waits(n)
    # What is far away is small in it, and a person looks closer.
    whole = Image.open(f"{HOME}/pictures/{n}.jpg")
    (w, h), x, y = whole.size, 3, 8
    near = whole.crop((w // x, h * 3 // y, w - w // x, h * 5 // y))
    near.resize((near.width * 3, near.height * 3), Image.Resampling.BICUBIC).save(f"{HOME}/pictures/{n}-near.jpg")
    print(f"{HOME}/pictures/{n}.jpg  second {second}, and its middle three times as large: {n}-near.jpg")
    words, wrong, told, began, now = "", {}, [], 0.0, 0.0
    with open(read("record"), errors="replace") as f:
        for line in f:
            if line.startswith("A\t"):
                if int(line.split("\t")[1]) == n:
                    break
                wrong, told, began = {}, [], now
            elif line.startswith("W\t"):
                words = line[2:].strip()
            elif line.startswith("h\t"):
                told.append(line[2:].strip())
            elif line.startswith("T\t"):
                now = float(line.split("\t")[1])
                if why := line.rstrip("\n").split("\t")[2].strip():
                    wrong[f"the player's side stopped: {why}"] = True
            elif line[:2] in ("~\t", "!\t"):
                wrong[line[2:].strip().replace("\t", ": ")] = True
    print("on the screen: " + words.replace(" ~~ ", " | "))
    from hear import heard

    sounds = heard(read("record"), homes(), began, float(second))
    print("heard: " + ("; ".join(sounds[:HEARS]) or "nothing") + (f"; and {len(sounds) - HEARS} quieter ones" if len(sounds) > HEARS else ""))
    for one in [*told, *wrong]:
        print("  " + one)


def homes():
    """Where the files of the sounds lie."""
    return [*watch.homes(read("record").removesuffix(".seen")), *sorted(glob.glob(watch.SOUNDS))]


def sheets(pictures, out):
    """Every picture small on sheets of 40: whoever sends a film looks at all of it first."""
    (w, h), across = (384, 216), 5
    for n in range(0, len(pictures), 40):
        some = pictures[n:n + 40]
        sheet = Image.new("RGB", (w * across, h * -(-len(some) // across)))
        for i, path in enumerate(some):
            sheet.paste(Image.open(path).resize((w, h)), (i % across * w, i // across * h))
        path = f"{os.path.splitext(out)[0]}-{n // 40 + 1}.jpg"
        sheet.save(path, quality=88)
        print(f"{path}: pictures {n + 1} to {n + len(some)}. Look at it")


def film(start, stop, out, large=None):
    record = read("record")
    with tempfile.TemporaryDirectory() as made:
        drew = subprocess.run([look.program(), record + ".files", record, made, *map(str, WIDE if large else SMALL), start, stop, str(FILMED)],
                              stdout=subprocess.PIPE, text=True)
        without = look.read_past(look.missing_in(drew.stdout))
        sheets(sorted(glob.glob(made + "/*.jpg")), out)
        torn = [line.split("\t")[1:] for line in drew.stdout.splitlines() if line.startswith("torn")]
        for picture, studs, who in torn[:20]:
            print(f"picture {int(picture)}: the skin {who} is pulled apart by {studs} studs")
        if torn or drew.returncode:
            sys.exit("no film")
        whole = os.path.join(made, "film")
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-framerate", str(FILMED), "-i", os.path.join(made, "%06d.jpg"),
                        "-c:v", "libx264", "-crf", "20", "-pix_fmt", "yuv420p", whole + ".mp4"], check=True)
        from hear import mix

        heard = mix(record, homes(), whole + ".m4a")
        without += look.read_past({f"the sound {asset}" for asset in heard["missing"]})
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", whole + ".mp4", "-ss", start, "-i", whole + ".m4a", "-map", "0:v", "-map", "1:a",
                        "-c:v", "copy", "-c:a", "aac", "-shortest", "-movflags", "+faststart", out], check=True)
    print(out + "".join(f"\nnot in the film, {one}" for one in without))


def main():
    args = sys.argv[1:]
    if not args or args[0] in ("-h", "--help"):
        return print(__doc__)
    if args[0] == "--game":
        return begins(args[1])
    pid = read("pid")
    if args[0] == "lines":
        return print(read("lines"), end="")
    if args[0] == "film":
        return film(*args[1:])
    if args[0] in ("begin", "end"):
        if pid:
            try:
                os.killpg(int(pid), signal.SIGTERM)
            except ProcessLookupError:
                pass
        if args[0] == "end":
            return os.remove(os.path.join(HOME, "pid")) if pid else None
        shutil.rmtree(HOME, ignore_errors=True)
        os.makedirs(HOME)
        with open(os.path.join(HOME, "log"), "w") as log:
            run = subprocess.Popen([sys.executable, __file__, "--game", args[1]], stdout=log, stderr=log, stdin=subprocess.DEVNULL, start_new_session=True)
        with open(os.path.join(HOME, "pid"), "w") as f:
            f.write(str(run.pid))
        again = open(args[2]).read().splitlines() if len(args) > 2 else []
        for n, line in enumerate(again, 1):
            does(n, line)
        for n in range(len(again)):
            waits(n)
        return shows(len(again))
    if not pid:
        sys.exit("No game runs: `python3 tools/play.py begin examples/farm`")
    n = 1
    while os.path.exists(os.path.join(HOME, f"{n}.json")):
        n += 1
    does(n, ",".join(args))
    shows(n)


if __name__ == "__main__":
    main()
