#!/usr/bin/env python3
"""Open what the key U kept in a game: rivet.here, "here, this is wrong".

    python3 tools/here.py <Studio's log, or a folder of them>             what lies in it
    python3 tools/here.py <log> --open 1797283441-1                       that moment: what the rules knew, what the
                                                                          screen showed, and a film of it
    python3 tools/here.py <log> --open last --no-film                     the same without the film, in half a minute
    python3 tools/here.py <log> --open last --test /tmp/farm-moment       a copy of the game with a test in it that plays
                                                                          the same moment: rivet test --only "the moment"

How a line in the log is made stands in framework/here.rivet, above `print_part`. A short one of another kind, such as a
number that was moved, is listed as it is.

It needs no Studio: the game's own code runs on Rivet's stand-in server. Everybody goes where they went, the player's own
soldier is led by the hands it had, through the rules as they are in this checkout, and the camera stands where it stood.
So the film shows the moment as the code of today draws it, and the lines that begin with "again" say where today's
rules end elsewhere. Light, materials and Roblox's own effects aren't in it.

Which game it is, `--game` says: examples/farm unless you do. Each has its few lines in tools/watch/<game>-here.rivet.
What is kept is the owner's own play: it never goes into the repository, which is public.
"""
import argparse, base64, glob, json, os, re, shutil, subprocess, sys, time

sys.path.append(os.path.join(os.path.dirname(os.path.abspath(__file__)), "watch"))
import watch  # noqa: E402
from copied import copy_game  # noqa: E402

LINE = re.compile(r"RIVET-HERE (\d+-\w+) (\w+) (\d+)/(\d+) ?(.*)")
UNZIP = """const z = require('zlib'), all = [];
process.stdin.on('data', d => all.push(d)).on('end', () => process.stdout.write(z.zstdDecompressSync(Buffer.concat(all))));"""

# The moment begins once the game has loaded: rivet.reopened's `starts`.
STARTS = 12


def moments(path):
    """Every moment in a log, by its name: each part's lines and what its first line says."""
    files = sorted(glob.glob(os.path.join(path, "*.log")), key=os.path.getmtime) if os.path.isdir(path) else [path]
    found = {}
    for file in files:
        with open(file, errors="replace") as lines:
            for line in lines:
                hit = LINE.search(line)
                if hit:
                    name, side, i, many, text = hit.groups()
                    part = found.setdefault(name, {}).setdefault(side, {"many": int(many), "lines": {}, "about": ""})
                    if i == "0":
                        part["about"] = text.strip()
                    else:
                        part["lines"][int(i)] = text.strip()
    return found


def whole(part):
    """The bytes of a part, or what is missing of it."""
    gone = [i for i in range(1, part["many"] + 1) if i not in part["lines"]]
    if gone:
        raise ValueError(f"{len(gone)} of {part['many']} lines are missing, the first is {gone[0]}")
    packed = base64.b64decode("".join(part["lines"][i] for i in range(1, part["many"] + 1)))
    unzip = ["zstd", "-dc"] if shutil.which("zstd") else ["node", "-e", UNZIP]
    return subprocess.run(unzip, input=packed, capture_output=True, check=True).stdout


def list_them(found):
    for name, parts in found.items():
        when = time.strftime("%d %B, %H:%M:%S UTC", time.gmtime(int(name.split("-")[0])))
        says = [f"{kind}: {part['about']}" for kind, part in parts.items() if kind != "word"]
        if "word" in parts:
            says.append("in words: " + whole(parts["word"]).decode())
        print(f"{name}  {when}  " + "  ".join(says))


def literal(name, data):
    text = base64.b64encode(data).decode()
    rows = "".join(f'    "{text[i:i + 4000]}",\n' for i in range(0, len(text), 4000))
    return f"pub let {name}: [string] = [\n{rows}]\n"


def put_in(folder, game, parts, by=None):
    """The moment and the lines that play it, into a copy of the game."""
    name = os.path.basename(game)
    glue = by or os.path.join(watch.HERE, f"{name}-here.rivet")
    if not os.path.exists(glue):
        sys.exit(f"no tools/watch/{name}-here.rivet: write one after farm-here.rivet")
    with open(os.path.join(folder, "kept_moment.rivet"), "w") as f:
        f.write(literal("SERVER", whole(parts["server"])) + "\n" + literal("SCREEN", whole(parts["screen"])))
    with open(os.path.join(folder, "reopens.rivet"), "w") as f:
        f.write(open(glue).read())


def only_new(told):
    """What only the server knows of the player's soldier is told each quarter of a second: here, what changed in it, and
    once at the end what changes all the time."""
    out, before, often, many = [], {}, {}, 0
    for line in told:
        hit = re.match(r"(at +-?[\d.]+ kept) \{ (.*) \}$", line)
        if not hit:
            out.append(line)
            continue
        fields, deep, one = {}, 0, ""
        for letter in hit[2] + ",":
            deep += (letter in "{[(") - (letter in "}])")
            if letter == "," and deep == 0:
                key, _, value = one.strip().partition(": ")
                fields[key], one = value, ""
            else:
                one += letter
        changed = {key: value for key, value in fields.items() if before.get(key) != value}
        for key in changed:
            often[key] = often.get(key, 0) + 1
        many += 1
        before = fields
        out.append((hit[1], changed))
    restless = {key for key, times in often.items() if times > 8 and times > many / 2}
    said = []
    for one in out:
        if isinstance(one, str):
            said.append(one)
        elif left := {key: value for key, value in one[1].items() if key not in restless}:
            said.append(one[0] + " " + ", ".join(f"{key}: {value}" for key, value in left.items()))
    if restless:
        said.append("of what is kept, this changes all the time: " + ", ".join(f"{key}: {before.get(key)}" for key in sorted(restless)))
    return said


def run_test(folder):
    rivet = os.environ.get("RIVET") or os.path.join(watch.ROOT, "compiler/target/release/rivet")
    out = subprocess.run([rivet, "test", "--verbose", "--ping", "100", "--only", "the moment", folder], capture_output=True, text=True)
    return out.stdout + out.stderr


TEST = """use kept_moment.{SERVER}

test("the moment") {
    let _ = await join("Ana")
    await task.wait(SECONDS)
    expect(SERVER.len() > 0)
}
"""


def main():
    ask = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ask.add_argument("log")
    ask.add_argument("--open", help="a moment's name, or `last`")
    ask.add_argument("--game", default=os.path.join(watch.ROOT, "examples/farm"))
    ask.add_argument("--by", help="the lines that open it in that game, where they aren't in tools/watch/")
    ask.add_argument("--no-film", action="store_true")
    ask.add_argument("--test", help="the folder the game with its test goes to, instead of a film")
    ask.add_argument("--out", help="the folder the film and the text go to: here/ beside the log by default")
    ask = ask.parse_args()
    found = moments(ask.log)
    if not found:
        sys.exit("no moment is in it: a game prints one a few seconds after U was pressed")
    if not ask.open:
        return list_them(found)
    whole_ones = [name for name, parts in found.items() if "server" in parts or "screen" in parts]
    name = whole_ones[-1] if ask.open == "last" and whole_ones else ask.open
    if name not in found:
        sys.exit(f"no {name} in it: " + ", ".join(found))
    parts = found[name]
    for side in ("server", "screen"):
        if side not in parts:
            sys.exit(f"the {side}'s part of {name} isn't in this log")
    game = os.path.abspath(ask.game)
    list_them({name: parts})
    seconds = STARTS + 19

    if ask.test:
        copy_game(game, ask.test)
        put_in(ask.test, game, parts, ask.by)
        with open(os.path.join(ask.test, "the_moment.rivet"), "w") as f:
            f.write(TEST.replace("SECONDS", str(seconds)))
        print(f'{ask.test}: rivet test --ping 100 --only "the moment" {ask.test}')
        return

    out = os.path.abspath(ask.out or os.path.join(ask.log if os.path.isdir(ask.log) else os.path.dirname(os.path.abspath(ask.log)), "here", name))
    os.makedirs(out, exist_ok=True)
    os.makedirs(watch.CACHE, exist_ok=True)
    folder = watch.copy_of(game, None, seconds)
    put_in(folder, game, parts, ask.by)
    record = folder + ".seen"
    if ask.no_film:
        with open(os.path.join(folder, "the_moment.rivet"), "w") as f:
            f.write(TEST.replace("SECONDS", str(seconds)))
        said = run_test(folder)
    else:
        said = watch.play_it(folder, record)
    told = [line.split("HERE ", 1)[1] for line in said.splitlines() if "HERE " in line and "RIVET-HERE" not in line]
    if not told:
        sys.exit("it didn't open:\n" + said[-3000:])
    told = only_new(told)
    # What is about a moment stands in the order it happened.
    timed = lambda line: re.match(r"at +(-?[\d.]+) ", line)  # noqa: E731
    rest = [line for line in told if not timed(line) and not line.startswith("again")]
    events = sorted((line for line in told if timed(line)), key=lambda line: float(timed(line)[1]))
    again = [line for line in told if line.startswith("again")]
    with open(os.path.join(out, "told.txt"), "w") as f:
        f.write("\n".join([f"{name}, seconds before and after the press", "", *events, "", *rest, "",
                           "Played again with today's rules and the same hands", "", *again]) + "\n")
    print(os.path.join(out, "told.txt"))
    for line in again:
        print("  " + line)
    if ask.no_film:
        return
    # The frames before the moment begins needn't be drawn: what they tell of the world still counts.
    shown = record + ".shown"
    with open(record, errors="replace") as lines, open(shown, "w") as f:
        f.writelines(line for line in lines if not (line.startswith("T\t") and float(line.split("\t")[1]) < STARTS))
    film = os.path.join(out, "film")
    with open(folder + ".json", "w") as f:
        json.dump({"record": shown, "models": watch.models(folder), "out": film}, f)
    subprocess.run(["node", os.path.join(watch.HERE, "draw.js"), folder + ".json"], check=True)
    from hear import mix  # numpy, for a film alone

    mix(record, glob.glob(watch.SOUNDS), record + ".m4a")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", film + ".mp4", "-ss", str(STARTS), "-i", record + ".m4a", "-map", "0:v",
                    "-map", "1:a", "-c", "copy", "-shortest", "-movflags", "+faststart", record + ".mp4"], check=True)
    shutil.move(record + ".mp4", film + ".mp4")
    watch.sheet(film, 17)
    print(film + ".mp4, .jpg; U was pressed about 15 seconds into it")


if __name__ == "__main__":
    main()
