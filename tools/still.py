#!/usr/bin/env python3
"""The same moment of a game on real Roblox and in our own drawer, so that what differs is the drawer's fault.

    python3 tools/still.py place examples/farm out.rbxl 2 60 a place that stops at view 2 of the game's six (0: beside somebody
                                                             who runs) for 60 moments, a
                                                             twentieth of a second apart, writes down everything that is
                                                             there, and waits for a picture of its window
    python3 tools/still.py draw examples/farm said.txt out   draws each moment that Studio's output tells of: `out/3.jpg`
    python3 tools/still.py try examples/farm out             the same with a moment of Rivet's stand-in server: a picture from
                                                             what `still.luau` wrote down beside one from what `seen.luau` did

On the PC: press Play. After `STILL PICTURE NOW 7` in the output the seventh picture is taken, and then the client's workspace
gets the attribute `Taken` with 7, or 20 seconds pass. `STILL OVER` says whether anything moved meanwhile. Our side gives the shapes that the game makes itself, the sky and the light,
since they come from the same code; where each thing is, how large, in which color and with which pictures comes from
Roblox. A shape that the game made there and not here is printed: that is a difference too."""
import collections, json, os, re, shutil, subprocess, sys

TOOLS = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(TOOLS)
sys.path[:0] = [TOOLS, os.path.join(TOOLS, "watch")]
import job as jobs, look, places, watch  # noqa: E402


def six_of(game):
    six = jobs.Job.__new__(jobs.Job)
    six.stills, six.six_of, six.wrong = [], [], []
    six.read_six(os.path.basename(os.path.normpath(game)))
    if six.wrong:
        sys.exit("\n".join(six.wrong))
    return six


def place(game, out, which="1", row="1"):
    name, six = os.path.basename(os.path.normpath(game)), six_of(game)
    folder = os.path.join(places.CACHE, "still", name)
    shutil.rmtree(folder, ignore_errors=True)
    places.copy_game(os.path.abspath(game), folder)
    texts = {name: open(os.path.join(TOOLS, "watch", f"still{name}.luau")).read() for name in ("", ".client", ".server")}
    dump = texts[""].replace("\nreturn function(", "\nlocal dump = function(", 1)
    seconds = f"local SECONDS = {{ {', '.join(f'{s:g}' for s in six.stills)} }}\nlocal which, row = {int(which)}, {int(row)}\n{six.eye}\n"
    for script, text in (("ReplicatedFirst/Still.client.luau", seconds + dump + texts[".client"]),
                         ("ServerScriptService/Still.server.luau", texts[".server"])):
        script = os.path.join(folder, "place", script)
        os.makedirs(os.path.dirname(script), exist_ok=True)
        with open(script, "w") as f:
            f.write(text)
    os.environ["RIVET_STOPS"] = "1"
    places.place(os.environ.get("RIVET") or os.path.join(ROOT, "compiler/target/release/rivet"), folder, places.fresh_template(), True)
    shutil.copyfile(os.path.join(folder, "build/place.rbxl"), out)
    print(out)


def ours(game):
    """Plays the game here through its six views: the record, with what `still.luau` says of each."""
    six = six_of(game)
    os.environ["WATCH_JOB"] = json.dumps({"eye": six.eye, "from": None, "looks": six.stills})
    os.environ["WATCH_STILL"] = "1"
    folder = watch.copy_of(os.path.abspath(game), None, max(six.stills) + 1)
    record = folder + ".seen"
    said = watch.play_it(folder, record)
    if sum(line.startswith("A\t") for line in open(record, errors="replace")) < len(six.stills):
        sys.exit("The game didn't run here to its last view:\n" + "\n".join(line for line in said.splitlines() if re.search(r"luau:|error|FAIL|attempt", line))[-3000:])
    with open(record + ".files", "w") as f:
        f.write(look.files(watch.homes(folder), watch.models(folder)))
    return record


def moments(record):
    """Each look that was asked for: what stays the same all the time, what is there then, and what `still.luau` said."""
    parts, stays, now, out, stills, said = {}, [], {}, {}, {}, []
    for line in open(record, errors="replace"):
        letter, _, rest = line.rstrip("\n").partition("\t")
        if letter == "T":
            now, said = {"J": [], "Y": [], "second": float(rest.split("\t")[0])}, []
        elif letter == "+":
            id, at, about = rest.split("\t", 2)
            parts[id] = [at, about]
        elif letter == "@":
            id, at = rest.split("\t")
            parts[id][0] = at
        elif letter == "-":
            parts.pop(rest, None)
        elif letter in ("M", "U", "H"):
            stays.append(line)
        elif letter == "Z":
            sky = line
        elif letter in ("J", "Y", "C") and now:
            now.setdefault(letter, []).append(rest)
        elif letter == "A":
            which = int(rest.split("\t")[0])
            stills[which] = said
            out[which] = {"parts": {k: list(v) for k, v in parts.items()}, "sky": sky, **now, "stays": list(stays)}
        elif letter == "still":
            said.append(rest)
    return out, stills


def told(path):
    """What Studio's output says: {which moment: its lines}, and from which view. Each line stands there once, and has the next number."""
    out, lines, view = collections.defaultdict(list), [], 1
    for line in open(path, errors="replace"):
        _, mark, said = line.rstrip("\n").partition("STILL ")
        what, _, rest = said.partition(" ")
        if what == "+":
            lines.append(rest)
        elif what == "VIEW":
            view = int(rest)
        elif what == "N":
            n, *runs = rest.split()
            for run in runs:
                first, _, last = run.partition("-")
                out[int(n)] += lines[int(first) - 1:int(last or first)]
        elif mark and (what == "OVER" and not said.endswith(" 0") or what == "FIRST"):
            print("something moved while the picture was taken: " + said)
    return dict(out), view


def near(a, b):
    return sum((float(p) - float(q)) ** 2 for p, q in zip(a.split()[:3], b.split()[:3])) ** 0.5


def record_of(mine, lines, out):
    """A record of one look, from what was written down there and, for what only we know, from our own look."""
    kinds, of_name = {}, collections.defaultdict(list)
    for id, (at, about) in mine["parts"].items():
        f = about.split("\t")
        of_name[f[6]].append((at, f))
    made, bones, waits, alone = [], collections.defaultdict(list), [], collections.Counter()
    pictures = {rest: n for n, _, rest in (line.rstrip("\n")[2:].partition("\t") for line in mine["stays"] if line[0] == "U")}

    def dressed(ids):
        """The number of the pictures it wears there. One without any id wears those of its own file."""
        return "" if not ids else "own" if ids == ",,," else pictures.setdefault(ids.replace(",", "\t"), str(1000 + len(pictures)))

    for line in lines:
        head, _, rest = line.partition(" ")
        if head == "K":
            n, *kind = rest.split("\t")
            kinds[n] = kind
        elif head == "C":
            at = rest.split()
            camera = " ".join(at)
        elif head == "B":
            i, bone = rest.split(" ", 1)
            bones[i].append(bone)
        elif head == "H":
            waits[-1].append(rest)
        elif head in ("P", "J"):
            f = rest.split()
            shape, mesh, material, name, casts, variant, mirrors, worn = kinds[f[0]]
            at, size, color, clear = " ".join(f[1:10]), " ".join(f[10:13]), " ".join(f[13:16]), f[16]
            if head == "J":
                waits.append([mesh, at, size, color, dressed(worn), casts, clear])
                continue
            wears, drawn = dressed(worn), mesh
            if "|" not in mesh and shape == "Mesh":
                best = min(of_name[name], key=lambda one: near(one[0], at), default=None)
                if best is None or near(best[0], at) > 0.5:
                    alone[f"there alone: {name}, made by the game"] += 1
                    continue
                wears, drawn = best[1][9], best[1][4]
            made.append([at, size, color, clear, shape, drawn, material, name, casts, variant, wears, mirrors])
    with open(out, "w") as f:
        f.writelines(line for line in mine["stays"] if line[0] != "U")
        f.writelines(f"U\t{n}\t{ids}\n" for ids, n in pictures.items())
        f.write(f"T\t{mine['second']:.2f}\t\n{mine['sky']}")
        for n, one in enumerate(made):
            f.write(f"+\t{n}\t" + "\t".join(one) + "\n")
        for n, (mesh, at, size, color, wears, casts, clear, on) in enumerate(waits):
            f.write(f"J\ts{n}\t{mesh}\t{at}\t{size}\t{color}\t{wears}\t{casts}\t{clear}\t{','.join(bones[on])}\n")
        f.writelines(f"Y\t{one}\n" for one in mine["Y"])
        f.write(f"C\t{camera}\nT\t{mine['second'] + 1:.2f}\t\n")
    return alone


def draw(stills, view, record, out):
    """Each moment as `out/<its number>.jpg`. It was seen from one view, or each from the view of its number."""
    os.makedirs(out, exist_ok=True)
    looks, _ = moments(record)
    # What the game makes itself lies at one place in whichever view one sees it.
    every = {id: part for one in looks.values() for id, part in one["parts"].items()}
    alone = {}
    for which, lines in stills.items():
        one, mine = os.path.join(out, f"{which}.seen"), looks[view or which]
        for what, often in sorted(record_of({**mine, "parts": every | mine["parts"]}, lines, one).items()):
            alone.setdefault(what + (f", {often} times" if often > 1 else ""), []).append(which)
        wide, high = next(line for line in lines if line.startswith("C ")).split()[-2:]
        views = os.path.join(out, f"{which}.views")
        with open(views, "w") as f:
            f.write(f"{which} {mine['second']}\n")
        subprocess.run([look.program(), record + ".files", one, out, wide, high, views], check=True, stdout=subprocess.DEVNULL)
        os.remove(one)
        print(os.path.join(out, f"{which}.jpg"))
    for what, there in alone.items():
        print(f"{what}: in {'all' if len(there) == len(stills) else ', '.join(map(str, there))}")


def main():
    what, *rest = sys.argv[1:] or ["-h"]
    if what == "place" and 2 <= len(rest) <= 4:
        place(*rest)
    elif what == "draw" and len(rest) == 3:
        draw(*told(rest[1]), ours(rest[0]), rest[2])
    elif what == "try" and len(rest) == 2:
        record = ours(rest[0])
        draw(moments(record)[1], None, record, rest[1])
    else:
        sys.exit(__doc__)


if __name__ == "__main__":
    main()
