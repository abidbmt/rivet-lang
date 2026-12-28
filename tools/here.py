#!/usr/bin/env python3
"""Open what the key U kept in a game: rivet.here, "here, this is wrong".

    python3 tools/here.py <Studio's log, or a folder of them>             what lies in it
    python3 tools/here.py <log> --open 1797283441-1                       that moment: what the rules knew, what the
                                                                          screen showed, and a film of it
    python3 tools/here.py <log> --open last --no-film                     the same without the film, in half a minute
    python3 tools/here.py <log> --open last --today               the same with this checkout's code: does a fix help?
    python3 tools/here.py <log> --open last --test /tmp/farm-moment       a copy of the game with a test in it that plays
                                                                          the same moment: rivet test --only "the moment"

A test on the owner's PC keeps all of itself, so what one asks afterwards needs no new run:

    python3 tools/here.py 91-farm-things-6                                  that request's run: from which second to which
    python3 tools/here.py 91-farm-things-6 --at 72                          the ten seconds round second 72, and a still
    python3 tools/here.py 91-farm-things-6 --at 72 --eye "at 10 5 20 to 0 5 0"      from another place than the player's eye
    python3 tools/here.py 91-farm-things-6 --at 72 --eye "on Truck from 0 6 20"     beside a thing of that name

Its seconds are the request's own, from the words of its `From:` line on. What the film's screen says is the game's as it
opens: what stood on the player's screen then is in told.txt, with who shot whom, from where, and each error.

How a line in the log is made stands in framework/here.rivet, above `print_part`. A short one of another kind, such as a
number that was sent from the sliders, is listed as it is.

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
import argparse, atexit, base64, glob, json, os, re, shutil, subprocess, sys, tarfile, tempfile, time

sys.path.append(os.path.join(os.path.dirname(os.path.abspath(__file__)), "watch"))
import job as jobs  # noqa: E402
import watch  # noqa: E402
from copied import copy_game  # noqa: E402

LINE = re.compile(r"RIVET-HERE (\d+-\w+) (\w+) (\d+)/(\d+) ?(.*)")
UNZIP = """const z = require('zlib'), all = [];
process.stdin.on('data', d => all.push(d)).on('end', () => process.stdout.write(z.zstdDecompressSync(Buffer.concat(all))));"""

# The moment begins once the game has loaded: rivet.reopened's `starts`.
STARTS = 12

# rivet.here's `PART` and `PART_AFTER`: a part of a whole run is the seconds before it was asked for, and one more.
PART = 10
PART_AFTER = 1
CLOCK = re.compile(r"(?:\d{4}-\d\d-\d\dT)?(\d\d):(\d\d):(\d\d(?:\.\d+)?)")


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


def outputs(name):
    """The files that hold a request's kept run, and the words at which its second 0 is."""
    files = [f for f in jobs.results(name) if f.endswith((".txt", ".log")) and "RIVET-HERE" in open(f, errors="replace").read()]
    if not files:
        sys.exit(f"no file, and no result of a request of that name holds a kept run: {name}")
    pages = glob.glob(f"{jobs.MACHINE}/queue/{name}.md") + glob.glob(f"{jobs.MACHINE}/done/{name}.md") + glob.glob(f"{jobs.MACHINE}/done/{name}/*.md")
    return files, jobs.Job(pages[0]).starts if pages else ""


def runs(files, starts):
    """Each kept run in these files: its parts, each with the seconds it holds, counted from the words `starts`."""
    found, zero, last = [], None, None
    for file in files:
        for line in open(file, errors="replace"):
            clock = CLOCK.match(line)
            now = int(clock[1]) * 3600 + int(clock[2]) * 60 + float(clock[3]) if clock else None
            hit = LINE.search(line)
            if not hit:
                if starts and starts in line:
                    zero = now
                continue
            name, side, i, _, text = hit.groups()
            number = re.search(r"-run(\d+)$", name)
            if i != "0" or not number:
                continue
            if last is None or int(number[1]) < last:
                found.append({})
            last = int(number[1])
            part = found[-1].setdefault(name, {})
            if side == "screen" and now is not None and zero is not None:
                # It says how long ago it was asked for. The first builds say how long it took, after the second it waits.
                ago, took = re.search(r"\bago=([\d.]+)", text), re.search(r"took=([\d.]+)ms", text)
                since = float(ago[1]) if ago else float(took[1] if took else 0) / 1000 + PART_AFTER
                part["asked"] = (now - since - zero) % 86400
            elif side == "server" and (step := re.search(r"step=(\d+)", text)):
                part["step"] = int(step[1])
    for run in found:
        first = next((one["step"] for one in run.values() if "step" in one), 0)
        for one in run.values():
            # Without a clock in front of its lines, second 0 is where the first part begins.
            one.setdefault("asked", (one.get("step", first) - first) / 60 + PART)
    return found


def whole(part):
    """The bytes of a part, or what is missing of it."""
    gone = [i for i in range(1, part["many"] + 1) if i not in part["lines"]]
    if gone:
        raise ValueError(f"{len(gone)} of {part['many']} lines are missing, the first is {gone[0]}")
    packed = base64.b64decode("".join(part["lines"][i] for i in range(1, part["many"] + 1)))
    unzip = ["zstd", "-dc"] if shutil.which("zstd") else ["node", "-e", UNZIP]
    return subprocess.run(unzip, input=packed, capture_output=True, check=True).stdout


def spans(kept):
    """What the kept runs hold, in words."""
    said = []
    for i, run in enumerate(kept):
        asked = [one["asked"] for one in run.values()]
        said.append(f"run {i + 1} is kept from second {max(asked[0] - PART, 0):.0f} to {asked[-1] + PART_AFTER:.0f}")
    return "; ".join(said) + ": --at 72 opens second 72"


def list_them(found):
    tried = 0
    for name, parts in found.items():
        # A slider that was only tried is its player's own. Builds until 28 December 2026 printed those too.
        if "number" in parts and " sent=" not in parts["number"]["about"]:
            tried += 1
            continue
        when = time.strftime("%d %B, %H:%M:%S UTC", time.gmtime(int(name.split("-")[0])))
        says = [f"{kind}: {part['about']}" for kind, part in parts.items() if kind != "word"]
        if "word" in parts:
            says.append("in words: " + whole(parts["word"]).decode())
        print(f"{name}  {when}  " + "  ".join(says))
    if tried:
        print(f"{tried} lines are of sliders that were only tried and not sent. They are left out.")


def literal(name, data):
    text = base64.b64encode(data).decode()
    rows = "".join(f'    "{text[i:i + 4000]}",\n' for i in range(0, len(text), 4000))
    return f"pub let {name}: [string] = [\n{rows}]\n"


def about(parts):
    """What the server's first line says: place, version, shape."""
    return dict(word.split("=", 1) for word in parts["server"]["about"].split() if "=" in word)


def sent_code(request):
    """The code a request's place was built from, as `watch.py --send` kept it: main's, with what was other laid over it."""
    kept = f"{jobs.MACHINE}/code/{request}.tar.gz"
    if not os.path.exists(kept):
        return None
    with tarfile.open(kept) as packed:
        said = json.load(packed.extractfile("said.json"))
        root = os.path.join(watch.CACHE, "code")
        shutil.copytree(code_at(said["main"]), root, copy_function=os.link)
        game = os.path.join(root, "examples", said["game"])
        for where, _, files in os.walk(game):
            for file in files:
                if os.path.relpath(os.path.join(where, file), game) not in said["files"]:
                    os.remove(os.path.join(where, file))
        names = packed.getnames()
        for one in packed.getmembers():
            if one.name != "said.json" and one.isfile():
                path = os.path.join(root, one.name)
                os.makedirs(os.path.dirname(path), exist_ok=True)
                # What lies there is main's own, shared with every other copy.
                if os.path.exists(path):
                    os.remove(path)
                with open(path, "wb") as f:
                    f.write(packed.extractfile(one).read())
    # A program that played the game for the test would take the hands from those that were kept.
    code = {file: open(os.path.join(game, file)).read() for file in os.listdir(game) if file.endswith(".rivet")}
    ours = [one for one in code if f"examples/{said['game']}/{one}" in names and one not in said["main_has"]]
    for one in ours:
        used = any(re.search(rf"^use {one[:-len('.rivet')]}\.", text, re.M) for text in code.values())
        if not used and re.search(r"\bplayed = |\.read = ", code[one]):
            print(f"left out: {one}, which played the game for the test")
            os.remove(os.path.join(game, one))
    for name in ("rivet.toml", "rivet.lock"):
        path = os.path.join(game, name)
        if os.path.exists(path):
            text = open(path).read().replace(said["root"] + "/", root + "/")
            os.remove(path)
            open(path, "w").write(text)
    return root, game


# How a build of main is named: the pull request, and which private files lay over its code (copied.py).
BUILT = r"-(\d+)(?:-p([0-9a-f]{8}))?$"


def built_from(version):
    """The commit a build was made from, by the pull request in its name, or None."""
    number = re.search(BUILT, version)
    if not number:
        return None
    git = ["git", "-C", watch.ROOT]
    subprocess.run(git + ["fetch", "-q", "origin", "main"], check=False)
    said = subprocess.run(git + ["log", "origin/main", "--format=%H %s"], capture_output=True, text=True, check=True).stdout
    found = [line.split(" ", 1)[0] for line in said.splitlines() if line.endswith(f"(#{number[1]})")]
    if not found:
        sys.exit(f"no pull request {number[1]} in main, which {version} is named by: say --code <commit>, or --today")
    return found[0]


def code_at(commit):
    """The games, kits and framework as they were at a commit, in a folder of their own."""
    git = ["git", "-C", watch.ROOT]
    commit = subprocess.run(git + ["rev-parse", "--verify", commit + "^{commit}"], capture_output=True, text=True, check=True).stdout.strip()
    folder = os.path.expanduser(f"~/.cache/rivet-here/{commit[:12]}")
    if not os.path.exists(folder):
        os.makedirs(os.path.dirname(folder), exist_ok=True)
        # Two may open the same build at once: each unpacks its own, and the first to be done is taken.
        half = tempfile.mkdtemp(prefix=os.path.basename(folder) + ".", dir=os.path.dirname(folder))
        packed = subprocess.Popen(git + ["archive", commit, "examples", "kits", "framework", "tools/watch"], stdout=subprocess.PIPE)
        subprocess.run(["tar", "x", "-C", half], stdin=packed.stdout, check=True)
        if packed.wait():
            shutil.rmtree(half)
            sys.exit(f"git gave no files of {commit}")
        try:
            os.rename(half, folder)
        except OSError:
            shutil.rmtree(half)
            if not os.path.exists(folder):
                raise
    return folder


def lines_that_open(folder, parts, as_it_went=False):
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
let first_again = Reopened(host: {hosts[0]}, lines: SERVER, shape: SHAPE{", as_it_went: true" if as_it_went else ""})
{more}
on Players.entered |player| {{
{begins}    await first_again.begin(player)
}}

client {{
    let again = ReopenedScreen(screen: {screen}, server: SERVER, lines: SCREEN)
{leads}}}
"""
    return name, uses, body


def put_in(folder, parts, root, as_it_went=False):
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
    name, uses, body = lines_that_open(folder, parts, as_it_went)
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


def in_seconds_of(told, asked):
    """The lines of a part, their times those of the whole run."""
    def moved(hit):
        at = float(hit[2]) + asked
        return f"{hit[1]} {at:6.2f}" if "." in hit[2] else f"{hit[1]} {round(at):6d}"

    return [re.sub(r"^(at|me|again) +(-?\d+(?:\.\d+)?)(?=[: ])", moved, line) for line in told]


def earlier_presses(told):
    """A line for each time U was pressed before this moment was, since what it kept was written down two seconds later:
    in builds before 26 December 2026 the game stood still for it."""
    said, last = [], None
    for line in told:
        hit = re.match(r"at +(-[\d.]+) U down$", line)
        # The second press within a second is one for a word, and keeps nothing.
        if hit and float(hit[1]) < -0.05 and (last is None or float(hit[1]) - last >= 1):
            last = float(hit[1])
            said.append(f"at {last + 2:6.2f} what an earlier U kept, at {last:.2f}, is written down from here on: a long frame "
                        "right here is the key's, and no fault of the game")
    return said


def write_down(out, name, said, rules, asked=None, as_it_went=False):
    """What the replay printed, sorted into files. `rules` is None where there was nothing to play again. `asked` is the
    second of a whole run at which this part was asked for. Gives back how long before that it begins."""
    os.makedirs(out, exist_ok=True)
    told = [line.split("HERE ", 1)[1] for line in said.splitlines() if "HERE " in line and "RIVET-HERE" not in line]
    if not told:
        sys.exit("it didn't open:\n" + said[-3000:])
    if told[0].startswith("types:"):
        sys.exit("the game's types aren't the ones it was kept with, so its bytes can't be read: open it with --code <the "
                 "commit the build was made from>")
    begins = next((-float(line.split()[1]) for line in told if line.startswith("begins ")), PART)
    told = only_new([line for line in told if not line.startswith("begins ")])
    if asked is None:
        told += earlier_presses(told)
    if asked is not None:
        told = in_seconds_of(told, asked)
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
        f.write("\n".join([f"{name}, " + ("seconds before and after the press" if asked is None else "seconds of the whole run"), "", *events, "", *rest]
                          + (["", "As it went, whatever the rules say" if as_it_went else f"Played again with {rules} and the same hands", "", *again] if rules else [])) + "\n")
    print(os.path.join(out, "told.txt"))
    for line in again:
        print("  " + line)
    return begins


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
    ask.add_argument("log", help="a file, a folder of them, or the name of a request to the owner's PC")
    ask.add_argument("--open", help="a moment's name, or `last`")
    ask.add_argument("--game", help="the game's folder: the one of examples/ that the build is named by, else examples/farm")
    ask.add_argument("--at", type=float, help="a second of a run that was kept whole")
    ask.add_argument("--run", type=int, default=1, help="which one, where a request was run several times")
    ask.add_argument("--eye", help="where the camera stands, as a request says it: `at 10 5 20 to 0 5 0`, `on Truck from 0 6 20`")
    ask.add_argument("--code", metavar="COMMIT", help="the commit whose code opens it, instead of the build's own")
    ask.add_argument("--today", action="store_true", help="this checkout's code opens it")
    ask.add_argument("--no-film", action="store_true")
    ask.add_argument("--test", help="the folder the game with its test goes to, instead of a film")
    ask.add_argument("--out", help="the folder the film and the text go to: here/ beside the log by default")
    ask = ask.parse_args()
    request, starts, files = None, "", None
    if not os.path.exists(ask.log):
        request = ask.log
        files, starts = outputs(request)
    found = {}
    for file in files or [ask.log]:
        for name, parts in moments(file).items():
            found.setdefault(name, {}).update(parts)
    if not found:
        sys.exit("no moment is in it: a game prints one a few seconds after U was pressed")
    kept = runs(files or ([ask.log] if os.path.isfile(ask.log) else []), starts)
    asked = None
    if ask.at is not None:
        if not 1 <= ask.run <= len(kept):
            sys.exit(f"{len(kept)} runs were kept whole in it")
        # A second that two parts hold is taken from the later one, unless that has just begun.
        holds = [(name, one["asked"]) for name, one in kept[ask.run - 1].items() if one["asked"] - PART + 0.3 <= ask.at <= one["asked"] + PART_AFTER]
        if not holds:
            sys.exit(f"second {ask.at:g} isn't in it. " + spans(kept))
        ask.open, asked = holds[-1]
    if not ask.open:
        if kept:
            print(spans(kept))
        return list_them({name: parts for name, parts in found.items() if "-run" not in name})
    whole_ones = [name for name, parts in found.items() if ("server" in parts or "screen" in parts) and "-run" not in name]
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
    # Two may be opened at once, also of one game.
    watch.CACHE = os.path.join(watch.CACHE, f"here-{os.getpid()}")
    atexit.register(shutil.rmtree, watch.CACHE, ignore_errors=True)
    os.makedirs(watch.CACHE)
    # A build of main says in its name which code it is; any other place was sent with its own.
    built = re.search(BUILT, version)
    ours = not built
    sent = sent_code(request) if request and ours and not ask.today and not ask.code else None
    commit = None if ask.today or sent else ask.code or built_from(version)
    root = sent[0] if sent else code_at(commit) if commit else watch.ROOT
    if commit or sent:
        os.environ["RIVET_FRAMEWORK"] = os.path.join(root, "framework")
    called = re.match(r"\w+", version)[0]
    # A build has the private files of then, or none; this checkout has today's.
    private = (built[2] or "") if built and commit else "" if sent else None
    kind = called if os.path.isdir(os.path.join(root, "examples", called)) else "farm"
    game = os.path.abspath(ask.game or (sent[1] if sent else os.path.join(root, "examples", kind)))
    rules = f"the rules of {commit if ask.code else version}" if commit or sent else "this checkout's rules"
    print(f"opened with {rules}")
    seconds = STARTS + 19

    if ask.test:
        copy_game(game, ask.test, private=private)
        put_in(ask.test, parts, root)
        with open(os.path.join(ask.test, "the_moment.rivet"), "w") as f:
            f.write(TEST.replace("SECONDS", str(seconds)))
        print(f'{ask.test}: rivet test --ping 100 --only "the moment" {ask.test}')
        return

    folder = watch.copy_of(game, None, seconds, private=private)
    # A look back shows what happened. Only another code is asked where it ends otherwise.
    as_it_went = asked is not None and not ask.today and not ask.code
    put_in(folder, parts, root, as_it_went)
    record = folder + ".seen"
    if ask.no_film:
        with open(os.path.join(folder, "the_moment.rivet"), "w") as f:
            f.write(TEST.replace("SECONDS", str(seconds)))
        said = run_test(folder)
    else:
        if ask.eye:
            # A request's own words for it, so that one asks for a film and for a look back in the same way.
            place = jobs.Job.__new__(jobs.Job)
            place.wrong, place.fields, place.eye = [], {"Camera": ask.eye}, None
            place.read_camera()
            if place.wrong:
                sys.exit("--eye: " + " ".join(place.wrong))
            os.environ["WATCH_JOB"] = json.dumps({"eye": place.eye, "from": "", "bare": True})
        said = watch.play_it(folder, record)
    begins = write_down(out, name, said, rules, asked, as_it_went)
    if ask.no_film:
        return
    # The frames before the moment begins needn't be drawn: what they tell of the world still counts.
    shown = record + ".shown"
    with open(record, errors="replace") as lines, open(shown, "w") as f:
        f.writelines(line for line in lines if not (line.startswith("T\t") and float(line.split("\t")[1]) < STARTS))
    film = os.path.join(out, "film")
    with open(folder + ".json", "w") as f:
        json.dump({"record": shown, "models": watch.models(folder), "out": film, "zero": STARTS - (asked - begins) if asked is not None else 0}, f)
    subprocess.run(["node", os.path.join(watch.HERE, "draw.js"), folder + ".json"], check=True)
    from hear import mix  # numpy, for a film alone

    mix(record, glob.glob(watch.SOUNDS), record + ".m4a")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", film + ".mp4", "-ss", str(STARTS), "-i", record + ".m4a", "-map", "0:v",
                    "-map", "1:a", "-c", "copy", "-shortest", "-movflags", "+faststart", record + ".mp4"], check=True)
    shutil.move(record + ".mp4", film + ".mp4")
    if asked is None:
        watch.sheet(film, 17)
        return print(film + ".mp4, .jpg; U was pressed about 15 seconds into it")
    still = os.path.join(out, f"second-{ask.at:g}.jpg")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-ss", f"{max(ask.at - asked + begins, 0):.2f}", "-i", film + ".mp4", "-frames:v", "1", "-q:v", "2", still], check=True)
    print(f"{film}.mp4, from second {asked - begins:.1f} on\n{still}")


if __name__ == "__main__":
    main()
