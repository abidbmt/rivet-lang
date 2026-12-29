#!/usr/bin/env python3
"""The same moment of a game on real Roblox and in our own drawer, so that what differs is the drawer's fault.

    python3 tools/still.py place examples/farm out.rbxl 2 60 a place that stops at view 2 of the game's six (0: beside somebody
                                                             who runs) for 60 moments, a
                                                             twentieth of a second apart, writes down everything that is
                                                             there, and waits for a picture of its window
    python3 tools/still.py draw examples/farm said.txt out   draws each moment that Studio's output tells of: `out/3.jpg`
    python3 tools/still.py cards out.rbxl                    a place with known things in known light, from whose pictures
                                                             the numbers of `look/src/tune.rs` come
    python3 tools/still.py measure out                       draws those same cards here, lays each beside its picture from Studio
                                                             (`look/cards/`), and stops if one of them got worse. It needs no PC.
                                                             `measure out keep` writes down how far off they are now
    python3 tools/still.py try examples/farm out             the same with a moment of Rivet's stand-in server: a picture from
                                                             what `still.luau` wrote down beside one from what `seen.luau` did

On the PC: press Play. After `STILL PICTURE NOW 7` in the output the seventh picture is taken, and then the client's workspace
gets the attribute `Taken` with 7, or 20 seconds pass. `STILL OVER` says whether anything moved meanwhile. Our side gives the shapes that the game makes itself, the sky and the light,
since they come from the same code; where each thing is, how large, in which color and with which pictures comes from
Roblox. A shape that the game made there and not here is printed: that is a difference too."""
import collections, gzip, json, os, re, shutil, subprocess, sys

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


CARDS = """use war_kit.shapes.{Shapes}

-- No game: a place for `watch/cards.client.luau`, with the farm's materials, its sky and its shapes.
client {
    print("cards: {Shapes.kit.Name} {Shapes.house.Name} {Shapes.land.Name}")
}
"""


def cards(out):
    folder = os.path.join(places.CACHE, "still", "cards")
    shutil.rmtree(folder, ignore_errors=True)
    places.copy_game(os.path.join(ROOT, "examples/farm"), folder)
    for file in os.listdir(folder):
        if file.endswith((".rivet", ".story")) or file in ("music", "build", "saves.lock"):
            path = os.path.join(folder, file)
            shutil.rmtree(path) if os.path.isdir(path) else os.remove(path)
    with open(os.path.join(folder, "main.rivet"), "w") as f:
        f.write(CARDS)
    toml = os.path.join(folder, "rivet.toml")
    text = open(toml).read()
    with open(toml, "w") as f:
        f.write(text[text.index("[packages]"):])
    texts = open(os.path.join(TOOLS, "watch", "cards.server.luau")).read()
    for script, text in (("ReplicatedFirst/Cards.client.luau", "cards.client.luau"), ("ServerScriptService/Cards.server.luau", "cards.server.luau")):
        script = os.path.join(folder, "place", script)
        os.makedirs(os.path.dirname(script), exist_ok=True)
        shutil.copyfile(os.path.join(TOOLS, "watch", text), script)
    # A slot of the ground needs a material of its own: of two with one material Roblox often shows neither.
    materials = os.path.join(folder, "place/MaterialService")
    os.makedirs(materials, exist_ok=True)
    for k, name in enumerate(re.findall(r'\{ "\w+", "(\w+)", rgb', texts), 1):
        with open(os.path.join(ROOT, "kits/war/place/MaterialService", name + ".rbxmx")) as f, open(os.path.join(materials, f"{name}{k}.rbxmx"), "w") as to:
            to.write(re.sub(r'referent="\w+"', f'referent="{name}{k}"', f.read()).replace(f">{name}<", f">{name}{k}<"))
    places.place(os.environ.get("RIVET") or os.path.join(ROOT, "compiler/target/release/rivet"), folder, places.fresh_template(), True)
    shutil.copyfile(os.path.join(folder, "build/place.rbxl"), out)
    print(out)


def measure(out, keep=None):
    """Our light against Studio's, on known cards: how many hundredths each picture is off, dot by dot."""
    from PIL import Image
    import numpy as np
    here, war = os.path.join(TOOLS, "look/cards"), os.path.join(ROOT, "kits/war")
    os.makedirs(out, exist_ok=True)
    record, limits = os.path.join(out, "cards.seen"), os.path.join(here, "off.json")
    with gzip.open(os.path.join(here, "cards.seen.gz")) as f, open(record, "wb") as to:
        to.write(f.read())
    with open(record + ".files", "w") as f:
        f.write(look.files([war, os.path.join(ROOT, "examples/farm")], watch.models(war)))
    cards = sorted(int(name[:-4]) for name in os.listdir(here) if name.endswith(".jpg"))
    drawing = []
    for part in range(3):
        views = os.path.join(out, f"cards-{part}.views")
        with open(views, "w") as f:
            f.writelines(f"{n} {n}\n" for n in cards[part::3])
        drawing.append(subprocess.Popen([look.program(), record + ".files", record, out, "1280", "720", views], stdout=subprocess.DEVNULL))
    if any([d.wait() for d in drawing]):
        sys.exit("tools/look stopped")
    off = {}
    for n in cards:
        # The ground begins its pictures at another place at each corner, and nobody knows where: only its light can be right.
        size = (32, 18) if n >= 55 else (640, 360)
        real, mine = (Image.open(os.path.join(folder, f"{n}.jpg")).convert("RGB").resize(size, Image.BOX) for folder in (here, out))
        off[str(n)] = round(float(np.abs(np.asarray(real, float) - np.asarray(mine, float)).mean()) / 2.55, 2)
    was = json.load(open(limits)) if os.path.exists(limits) else {}
    print(" ".join(f"{n}:{v:.2f}" for n, v in off.items()))
    print(f"In the mean {sum(off.values()) / len(off):.2f} % off, before {sum(was.values()) / max(len(was), 1):.2f} %")
    if keep:
        with open(limits, "w") as f:
            json.dump(off, f, indent=0)
            f.write("\n")
    elif worse := [f"card {n}: {v:.2f} %, before {was[n]:.2f} %" for n, v in off.items() if v > was[n] + 0.1]:
        sys.exit("Further from Studio than before:\n" + "\n".join(worse))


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
            now, said = {"J": [], "Y": [], "L": [], "l": [], "second": float(rest.split("\t")[0])}, []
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
        elif letter in ("J", "Y", "L", "l", "C") and now:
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


def moment_of(mine, lines, pictures, out):
    """Writes one look into a record, from what was written down there and, for what only we know, from our own look. Tells
    how many parts it has, and what is there alone."""
    kinds, of_name = {}, collections.defaultdict(list)
    for id, (at, about) in mine["parts"].items():
        f = about.split("\t")
        of_name[f[6]].append((at, f))
    made, bones, waits, alone = [], collections.defaultdict(list), [], collections.Counter()

    def dressed(ids):
        """The number of the pictures it wears there. One without any id wears those of its own file."""
        ids = ids.replace(",", "\t")
        if ids and ids.strip() and ids not in pictures:
            pictures[ids] = str(1000 + len(pictures))
            out.write(f"U\t{pictures[ids]}\t{ids}\n")
        return "" if not ids else pictures[ids] if ids.strip() else "own"

    for line in lines:
        head, _, rest = line.partition(" ")
        if head == "K":
            n, *kind = rest.split("\t")
            kinds[n] = kind
        elif head == "C":
            camera = rest.strip()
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
    out.write(mine["sky"])
    for n, one in enumerate(made):
        out.write(f"+\t{n}\t" + "\t".join(one) + "\n")
    for n, (mesh, at, size, color, wears, casts, clear, on) in enumerate(waits):
        out.write(f"J\ts{n}\t{mesh}\t{at}\t{size}\t{color}\t{wears}\t{casts}\t{clear}\t{','.join(bones[on])}\n")
    out.writelines(f"{head}\t{one}\n" for head in ("Y", "L", "l") for one in mine[head])
    out.write(f"C\t{camera}\n")
    return len(made), camera.split()[-2:], alone


def draw(stills, view, record, out):
    """Each moment as `out/<its number>.jpg`, all from one record, `out/row.seen` with `out/row.views`: it has one look for
    each, at the second of its number. They were seen from one view, 0 being beside somebody, or each from its number's."""
    os.makedirs(out, exist_ok=True)
    looks, _ = moments(record)
    stays = looks[max(looks)]["stays"]
    # What the game makes itself lies at one place in whichever view one sees it.
    every = {id: part for one in looks.values() for id, part in one["parts"].items()}
    pictures = {rest: n for n, _, rest in (line.rstrip("\n")[2:].partition("\t") for line in stays if line[0] == "U")}
    row, views, alone, had = os.path.join(out, "row.seen"), os.path.join(out, "row.views"), {}, 0
    with open(row, "w") as f:
        f.writelines(stays)
        for which in sorted(stills):
            mine = looks[which if view is None else view or min(looks)]
            f.write(f"T\t{which}.00\t\n")
            count, size, news = moment_of({**mine, "parts": every | mine["parts"]}, stills[which], pictures, f)
            f.writelines(f"-\t{n}\n" for n in range(count, had))
            had = count
            for what, often in sorted(news.items()):
                alone.setdefault(what + (f", {often} times" if often > 1 else ""), []).append(which)
        f.write(f"T\t{max(stills) + 1}.00\t\n")
    with open(views, "w") as f:
        f.writelines(f"{which} {which}\n" for which in sorted(stills))
    subprocess.run([look.program(), record + ".files", row, out, *size, views], check=True)
    for what, there in alone.items():
        print(f"{what}: in {'all' if len(there) == len(stills) else ', '.join(map(str, there))}")


def main():
    what, *rest = sys.argv[1:] or ["-h"]
    if what == "place" and 2 <= len(rest) <= 4:
        place(*rest)
    elif what == "cards" and len(rest) == 1:
        cards(*rest)
    elif what == "measure" and (len(rest) == 1 or rest[1:] == ["keep"]):
        measure(*rest)
    elif what == "draw" and len(rest) == 3:
        draw(*told(rest[1]), ours(rest[0]), rest[2])
    elif what == "try" and len(rest) == 2:
        record = ours(rest[0])
        draw(moments(record)[1], None, record, rest[1])
    else:
        sys.exit(__doc__)


if __name__ == "__main__":
    main()
