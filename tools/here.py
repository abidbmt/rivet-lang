#!/usr/bin/env python3
"""Open what the key U kept in a game: rivet.here, "here, this is wrong".

    python3 tools/here.py <Studio's log, or a folder of them>             what lies in it
    python3 tools/here.py <log> --open 1797283441-1                       that moment: what the rules knew, what the
                                                                          screen showed, and a film of it
    python3 tools/here.py <log> --open last --no-film                     the same without the film, in half a minute
    python3 tools/here.py <log> --open last --today               the same with this checkout's code: does a fix help?
    python3 tools/here.py <log> --open last --test /tmp/farm-moment       a copy of the game with a test in it that plays
                                                                          the same moment: rivet test --only "the moment"

How a line in the log is made stands in framework/here.rivet, above `print_part`. A short one of another kind, such as a
number that was moved, is listed as it is.

It needs no Studio: the game's own code runs on Rivet's stand-in server. Everybody goes where they went, the player's own
soldier is led by the hands it had, through the rules, and the camera stands where it stood. The lines that begin with
"again" say where the rules end elsewhere now. Light, materials and Roblox's own effects aren't in it.

It opens with the code the build was made from, `farm-904` with main as pull request 904 left it. A build without a
number, and `--today`, take this checkout. What is kept can be read only by code whose types are the same: when a field
was added to them since, `--today` says so and stops.

The build's name says which game it is, or `--game` does. Its own lines for the key say how it opens, so a game needs
nothing for this tool.
What is kept is the owner's own play: it never goes into the repository, which is public.
"""
import argparse, atexit, base64, glob, json, os, re, shutil, subprocess, sys, tempfile, time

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


def about(parts):
    """What the server's first line says: place, version, shape."""
    return dict(word.split("=", 1) for word in parts["server"]["about"].split() if "=" in word)


def built_from(version):
    """The commit a build was made from, by the pull request in its name, or None."""
    number = re.search(r"-(\d+)$", version)
    if not number:
        return None
    git = ["git", "-C", watch.ROOT]
    subprocess.run(git + ["fetch", "-q", "origin", "main"], check=False)
    said = subprocess.run(git + ["log", "origin/main", "--format=%H %s"], capture_output=True, text=True, check=True).stdout
    found = [line.split(" ", 1)[0] for line in said.splitlines() if line.endswith(f"(#{number[1]})")]
    if not found:
        sys.exit(f"no pull request {number[1]} in main, which {version} is named by: say --at <commit>, or --today")
    return found[0]


def code_at(commit):
    """The games, kits and framework as they were at a commit, in a folder of their own."""
    git = ["git", "-C", watch.ROOT]
    commit = subprocess.run(git + ["rev-parse", "--verify", commit + "^{commit}"], capture_output=True, text=True, check=True).stdout.strip()
    folder = os.path.expanduser(f"~/.cache/rivet-here/{commit[:12]}")
    if not os.path.exists(folder):
        half = folder + ".half"
        shutil.rmtree(half, ignore_errors=True)
        os.makedirs(half)
        packed = subprocess.Popen(git + ["archive", commit, "examples", "kits", "framework", "tools/watch"], stdout=subprocess.PIPE)
        subprocess.run(["tar", "x", "-C", half], stdin=packed.stdout, check=True)
        if packed.wait():
            sys.exit(f"git gave no files of {commit}")
        os.rename(half, folder)
    return folder


def lines_that_open(folder, parts):
    """The few lines that play a moment in this game: which arenas and which screen, its own use of the key says."""
    files = [(name, open(os.path.join(folder, name)).read()) for name in sorted(os.listdir(folder)) if name.endswith(".rivet")]
    found = [(name, code) for name, code in files if re.search(r"^ *moment_key\((\w+)", code, re.M)]
    if not found:
        sys.exit("this game has no `moment_key(screen)`, so nothing says how it opens")
    name, code = found[0]
    screen = re.search(r"^ *moment_key\((\w+)", code, re.M)[1]
    hosts = re.findall(r"^ *Moments\(host: (\w+)", code, re.M)
    others = [kind for kind in parts if kind.startswith("server_")]
    uses = []
    if name != "main.rivet":
        for line in re.findall(r"^use (?!rivet\.)\w+\.\{[^}]*\}", code, re.M):
            module, names = re.match(r"use (\w+)\.\{([^}]*)\}", line).groups()
            wanted = [one.strip() for one in names.split(",") if one.strip().split(" as ")[-1] in hosts + [screen]]
            if wanted:
                uses.append(f"use {module}.{{{', '.join(wanted)}}}")
        # What it doesn't read from another file is its own.
        own = [one for one in hosts + [screen] if not any(re.search(rf"\b{one}\b", line) for line in uses)]
        if own:
            uses.append(f"use {name[:-len('.rivet')]}.{{{', '.join(own)}}}")
    values = ["SCREEN", "SERVER", "SHAPE"] + [kind.upper() for kind in others]
    uses = ["use rivet.reopened.{Reopened, ReopenedScreen}", *uses, f"use kept_moment.{{{', '.join(values)}}}"]
    # The first is the one that the player's hands lead.
    more = "".join(f"let {kind}_again = Reopened(host: {host}, lines: {kind.upper()}, beside: first_again.leads())\n"
                   for kind, host in zip(others, hosts[1:]))
    # Where a script can play the game in place of the keys, it turns the game's own eye too.
    leads = "    again.begin()\n"
    for file, text in files:
        plays = re.search(r"^pub client var played: \(fn\(Hands(, number)?\)\)\?", text, re.M)
        if plays:
            uses.append(f"use {file[:-len('.rivet')]}.{{played}}")
            leads = f"    played = |hands{', _' if plays[1] else ''}| again.wear(hands, {screen}.at.tick)\n    again.begin(leads: true)\n"
    begins = "".join(f"    spawn {{ await {kind}_again.begin(player) }}\n" for kind, _ in zip(others, hosts[1:]))
    body = f"""
let first_again = Reopened(host: {hosts[0]}, lines: SERVER, shape: SHAPE)
{more}
on Players.entered |player| {{
{begins}    await first_again.begin(player)
}}

client {{
    let again = ReopenedScreen(screen: {screen}, server: SERVER, lines: SCREEN)
{leads}}}
"""
    return name, uses, body


def put_in(folder, parts, root):
    """The moment and the lines that play it, into a copy of the game."""
    with open(os.path.join(folder, "kept_moment.rivet"), "w") as f:
        # A build of an older commit has lines that don't ask for it.
        f.write(f'pub let SHAPE = {about(parts).get("shape", 0)}\n\n')
        for kind in parts:
            if kind == "screen" or kind.startswith("server"):
                f.write(literal(kind.upper(), whole(parts[kind])) + "\n")
    # The first builds with the key, of 25 December 2026, have their lines in a file.
    first = os.path.join(root, "tools/watch/farm-here.rivet")
    if os.path.exists(first):
        shutil.copyfile(first, os.path.join(folder, "reopens.rivet"))
        return
    name, uses, body = lines_that_open(folder, parts)
    if name == "main.rivet":
        # Nothing can `use` main.rivet, so its own names are only there.
        path = os.path.join(folder, name)
        code = open(path).read()
        open(path, "w").write("\n".join(uses) + "\n" + code + body)
    else:
        with open(os.path.join(folder, "reopens.rivet"), "w") as f:
            f.write("\n".join(uses) + "\n" + body)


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


def write_down(out, name, said, rules):
    """What the replay printed, sorted into files. `rules` is None where there was nothing to play again."""
    os.makedirs(out, exist_ok=True)
    told = [line.split("HERE ", 1)[1] for line in said.splitlines() if "HERE " in line and "RIVET-HERE" not in line]
    if not told:
        sys.exit("it didn't open:\n" + said[-3000:])
    if told[0].startswith("types:"):
        sys.exit("the game's types aren't the ones it was kept with, so its bytes can't be read: open it with --at <the "
                 "commit the build was made from>")
    told = only_new(told)
    # What is about a moment stands in the order it happened.
    timed = lambda line: re.match(r"at +(-?[\d.]+) ", line)  # noqa: E731
    rest = [line for line in told if not timed(line) and not line.startswith(("again", "me "))]
    events = sorted((line for line in told if timed(line)), key=lambda line: float(timed(line)[1]))
    # Hundreds of steps and shots: they'd bury all else.
    heard = [line for line in events if re.match(r"at +-?[\d.]+ heard ", line)]
    events = [line for line in events if line not in set(heard)]
    with open(os.path.join(out, "heard.txt"), "w") as f:
        f.write("\n".join(heard) + "\n")
    rest.append(f"{len(heard)} sounds are in heard.txt" + (", and all that the player was and asked for, four times a second, in me.txt" if rules else ""))
    mine = sorted((line[3:] for line in told if line.startswith("me ")), key=lambda line: float(line.split()[0]))
    if mine:
        with open(os.path.join(out, "me.txt"), "w") as f:
            f.write("\n".join(mine) + "\n")
    again = [line for line in told if line.startswith("again")]
    with open(os.path.join(out, "told.txt"), "w") as f:
        f.write("\n".join([f"{name}, seconds before and after the press", "", *events, "", *rest]
                          + (["", f"Played again with {rules} and the same hands", "", *again] if rules else [])) + "\n")
    print(os.path.join(out, "told.txt"))
    for line in again:
        print("  " + line)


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


SCREEN_ALONE = """use rivet.reopened.{tell_screen}
use kept_moment.{SCREEN}

test("the moment") {
    tell_screen(SCREEN)
}
"""


def main():
    ask = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ask.add_argument("log")
    ask.add_argument("--open", help="a moment's name, or `last`")
    ask.add_argument("--game", help="the game's folder: the one of examples/ that the build is named by, else examples/farm")
    ask.add_argument("--at", help="the commit whose code opens it, instead of the build's own")
    ask.add_argument("--today", action="store_true", help="this checkout's code opens it")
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
    if "screen" not in parts:
        sys.exit(f"the screen's part of {name} isn't in this log")
    list_them({name: parts})
    out = os.path.abspath(ask.out or os.path.join(ask.log if os.path.isdir(ask.log) else os.path.dirname(os.path.abspath(ask.log)), "here", name))
    if "server" not in parts:
        print("only the screen was kept, as in a game without an arena: there is nothing to film or to play again")
        with tempfile.TemporaryDirectory() as folder:
            with open(os.path.join(folder, "kept_moment.rivet"), "w") as f:
                f.write(literal("SCREEN", whole(parts["screen"])))
            with open(os.path.join(folder, "main.rivet"), "w") as f:
                f.write(SCREEN_ALONE)
            return write_down(out, name, run_test(folder), None)
    version = about(parts).get("version", "none")
    commit = None if ask.today else ask.at or built_from(version)
    root = code_at(commit) if commit else watch.ROOT
    if commit:
        os.environ["RIVET_FRAMEWORK"] = os.path.join(root, "framework")
    called = re.match(r"\w+", version)[0]
    kind = called if os.path.isdir(os.path.join(root, "examples", called)) else "farm"
    game = os.path.abspath(ask.game or os.path.join(root, "examples", kind))
    rules = f"the rules of {version if not ask.at else commit}" if commit else "this checkout's rules"
    print(f"opened with {rules}")
    seconds = STARTS + 19

    if ask.test:
        copy_game(game, ask.test)
        put_in(ask.test, parts, root)
        with open(os.path.join(ask.test, "the_moment.rivet"), "w") as f:
            f.write(TEST.replace("SECONDS", str(seconds)))
        print(f'{ask.test}: rivet test --ping 100 --only "the moment" {ask.test}')
        return

    # Two may be opened at once, also of one game.
    watch.CACHE = os.path.join(watch.CACHE, f"here-{os.getpid()}")
    atexit.register(shutil.rmtree, watch.CACHE, ignore_errors=True)
    os.makedirs(watch.CACHE)
    folder = watch.copy_of(game, None, seconds)
    put_in(folder, parts, root)
    record = folder + ".seen"
    if ask.no_film:
        with open(os.path.join(folder, "the_moment.rivet"), "w") as f:
            f.write(TEST.replace("SECONDS", str(seconds)))
        said = run_test(folder)
    else:
        said = watch.play_it(folder, record)
    write_down(out, name, said, rules)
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
