#!/usr/bin/env python3
"""The same moment of a game on real Roblox and in our own drawer, so that what differs is the drawer's fault.

    python3 tools/still.py place examples/farm out.rbxl 1,2,5  a place that stops at views 1, 2 and 5 of the game's six, one
                                                             after the other, writes down everything that is there, and waits
                                                             for a picture of its window. `0 60` follows somebody who runs,
                                                             through 60 moments a twentieth of a second apart. With `screens`
                                                             at the end, what the game puts on the screen stays: the farm's
                                                             dark edges are frames of a screen. Ours doesn't draw them, so such
                                                             a picture is for looking at, and `page` isn't given it
    python3 tools/still.py app out farm crypt ...            the same in the real Roblox app: lays one game after the other into
                                                             the private place, with all six views, and fetches what each
                                                             wrote down, `out/farm.txt`. `out/now.txt` says which game lies
                                                             there, for whoever sits at the PC and takes the pictures. It
                                                             waits for the owner's yes, each time
    python3 tools/still.py draw examples/farm said.txt out   draws each moment that Studio's output tells of: `out/3.jpg`
    python3 tools/still.py page out farm:studio:real:ours ...  a page that lays the pictures beside each other: a divider to pull, a
                                                             blink, the difference dot by dot. `real` and `ours` are folders with
                                                             `1` to `6`, taken from `studio` or from the `app`
    python3 tools/still.py spots real ours out               marks where the pictures of two folders differ most and cuts each spot out
                                                             of both at full size, `out/1.jpg`. Look at every one, and write
                                                             why it differs into `look/causes.tsv`: `page` refuses a pair
                                                             with a spot that nobody has a cause for
    python3 tools/still.py off farm real ours [before]       how far off each view of a game is, dot by dot, and once more
                                                             without what only Roblox can have (`look/theirs.tsv`): a cloud,
                                                             the grain of its concrete. Ours are drawn with LOOK_WHOSE=1.
                                                             With a folder of ours from before, both counted alike, and it
                                                             fails if a view got further off
    python3 tools/still.py cards out.rbxl                    a place with known things in known light, from whose pictures
                                                             the numbers of `look/src/tune.rs` come. It shows the cards
                                                             that have no picture yet (`look/cards/cards.tsv`), or those
                                                             behind it, `96-99,104`. Beside it lie `out.md`, the whole
                                                             list for whoever sits at the PC, and `marks.png`
    python3 tools/still.py taken folder                      looks at the pictures that came back, `96.png` and so on beside
                                                             the output `cards.txt`: whether each shows its own card, in
                                                             the state that the output tells of, at the right size. With
                                                             `keep` at the end it writes the day of the right ones down
    python3 tools/still.py measure out                       draws those same cards here, lays each beside its picture from Studio
                                                             (`look/cards/`), and stops if one of them got worse. It needs no PC.
                                                             `measure out keep` writes down how far off they are now
    python3 tools/still.py try examples/farm out             the same with a moment of Rivet's stand-in server: a picture from
                                                             what `still.luau` wrote down beside one from what `seen.luau` did

On the PC: press Play. After `STILL PICTURE NOW 7` in the output the seventh picture is taken, and then the client's workspace
gets the attribute `Taken` with 7, or 20 seconds pass. `STILL OVER` says whether anything moved meanwhile. Our side gives the shapes that the game makes itself, since
they come from the same code; where each thing is, how large, in which color and with which pictures, the light, every lamp and
what the game does to the whole picture come from Roblox. A shape that the game made there and not here is printed: that is a difference too."""
import base64, collections, glob, gzip, io, json, os, re, shutil, subprocess, sys, time
from concurrent import futures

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


def place(game, out, which="1", row="1", key=None, screens=False):
    name, six = os.path.basename(os.path.normpath(game)), six_of(game)
    folder = os.path.join(places.CACHE, "still", name)
    shutil.rmtree(folder, ignore_errors=True)
    places.copy_game(os.path.abspath(game), folder)
    texts = {name: open(os.path.join(TOOLS, "watch", f"still{name}.luau")).read() for name in ("", ".client", ".server")}
    dump = texts[""].replace("\nreturn function(", "\nlocal dump = function(", 1)
    keep = f"local KEEP = {json.dumps(key) if key else 'nil'}\n"
    seconds = f"{keep}local SCREENS = {str(screens).lower()}\nlocal SECONDS = {{ {', '.join(f'{s:g}' for s in six.stills)} }}\nlocal views, row = {{ {which} }}, {int(row)}\n{six.eye}\n"
    for script, text in (("ReplicatedFirst/Still.client.luau", seconds + dump + texts[".client"]),
                         ("ServerScriptService/Still.server.luau", keep + texts[".server"])):
        script = os.path.join(folder, "place", script)
        os.makedirs(os.path.dirname(script), exist_ok=True)
        with open(script, "w") as f:
            f.write(text)
    os.environ["RIVET_STOPS"] = "1"
    places.place(os.environ.get("RIVET") or os.path.join(ROOT, "compiler/target/release/rivet"), folder, places.fresh_template(), True)
    shutil.copyfile(os.path.join(folder, "build/place.rbxl"), out)
    print(out)


def app(out, *names):
    """All six views of each game in the real app, in the private place."""
    import app as real
    if not real.private():
        sys.exit("The place isn't private. Nothing was put there.")
    os.makedirs(out, exist_ok=True)

    def now(what):
        with open(os.path.join(out, "now.txt"), "a") as f:
            f.write(f"{time.strftime('%H:%M:%S', time.gmtime())} UTC  {what}\n")
        print(what, flush=True)

    for n, name in enumerate(names, 1):
        file, key = os.path.join(out, f"{name}.rbxl"), f"{name} {int(time.time())}"
        place(os.path.join(ROOT, "examples", name), file, "1,2,3,4,5,6", key=key)
        now(f"{n} of {len(names)}: {name} lies in the place, version {real.lay(file)}. Open it now")
        since, said = time.time(), []
        while len(said) < 6:
            if time.time() - since > real.PATIENCE:
                sys.exit(f"{name} wasn't written down within {real.PATIENCE // 60} minutes.")
            time.sleep(20)
            said += real.stored("stopped in the app", [f"{key} {k}" for k in range(len(said) + 1, 7)])
            with open(os.path.join(out, f"{name}.txt"), "w") as f:
                f.write("".join(said))
        now(f"{name}: all six are written down. Leave the game")


NAMES = {"farm": "Farm", "evening": "Evening", "road": "Road", "flight": "F-16", "crypt": "Crypt", "depot": "Depot", "racer": "Racer"}
WITHOUT = ["Clouds, since they drift by a clock that nobody can read. The farm's clouds are part of its sky and are there.",
           "Flames, smoke, sparks, trails and glows that move. They run by a clock that nobody can stop, so they are switched off. The light of a flame stays.",
           "Whatever stands on a screen: buttons, numbers, names over heads, the F-16's own screens. Only Roblox's own button stands at the top left of the app's pictures, and it isn't counted."]


def how_far(real, ours, source):
    """How far off a picture is in the mean, and how many of its dots by more than a tenth, both in percent."""
    import numpy as np
    import spots
    off = np.abs(np.asarray(real, np.int16) - np.asarray(ours, np.int16)).mean(2) / 2.55
    spots.without_button(off, source)
    return round(float(off.mean()), 2), round(float((off > 10).mean() * 100), 2)


OTHERS = {"measured": "LOOK_MEASURED", "guessed": "LOOK_GUESSED"}


def beside_it(pair, out, real, folder):
    """A number of a pair that doesn't count, out of a folder `measured` or `guessed` that is drawn with that word of `OTHERS`."""
    from PIL import Image
    what = os.path.basename(os.path.normpath(folder))
    if what not in OTHERS:
        sys.exit(f"{folder}: name the folder after what is in it, {' or '.join(OTHERS)}")
    ours = Image.open(os.path.join(folder, f"{pair['view']}.png")).convert("RGB")
    name = f"{pair['game']}-{pair['from']}-{pair['view']}-{what}.jpg"
    ours.save(os.path.join(out, name), quality=92, subsampling=0)
    pair[what] = {"ours": name, **dict(zip(("off", "seen"), how_far(real, ours, pair["from"])))}


def said_of(pairs):
    """The page's first sentences: the number that counts first, what it stands on, and the ones beside it."""
    mean = lambda what=None: sum(p.get(what, p)["off"] for p in pairs) / len(pairs)
    said = f"In the mean they are {mean():.2f} % off."
    if any("guessed" in p for p in pairs):
        said += (" How the grass and the soil lie at each corner of the ground we read off Roblox's own pictures, for all of the farm's ground"
                 " and 98.6 % of the evening's. The ground of a game that nobody measured isn't drawn that near:"
                 f" without this table it is {mean('guessed'):.2f} %.")
    if any("measured" in p for p in pairs):
        said += (f" With the concrete and the slate of the other games laid where Roblox threw them it is {mean('measured'):.2f} %."
                 " That helps to find what else is off, and doesn't count, since Roblox throws them anew at each start.")
    return said


def page(out, *sets):
    """A folder with a page and its pictures, each pair with how far off it is. A set is `game:studio:real:ours`, and may name more folders, `measured` or `guessed` (`OTHERS`): numbers that don't count."""
    from PIL import Image
    import spots
    os.makedirs(out, exist_ok=True)
    pairs, games, causes, open_ones = [], [], spots.causes(), []
    for one in sets:
        game, source, *folders = one.split(":")
        folders, more = folders[:2], folders[2:]
        if all(g["id"] != game for g in games):
            with open(os.path.join(ROOT, "examples", game, "pictures.txt")) as f:
                views = [re.split(r"  +", line.strip(), maxsplit=2)[2] for line in f if line[:1].isdigit()]
            games.append({"id": game, "name": NAMES.get(game, game), "views": views})
        for view in range(1, 7):
            files = [next((os.path.join(folder, f"{view}.{end}") for end in ("png", "jpg") if os.path.exists(os.path.join(folder, f"{view}.{end}"))), None) for folder in folders]
            if None in files:
                continue
            both = [Image.open(file).convert("RGB") for file in files]
            if both[0].size != both[1].size:
                sys.exit(f"{files[0]} is {both[0].size}, {files[1]} is {both[1].size}")
            pair = {"game": game, "from": source, "view": view, **dict(zip(("off", "seen"), how_far(*both, source)))}
            for folder in more:
                beside_it(pair, out, both[0], folder)
            for what, picture in zip(("real", "ours"), both):
                pair[what] = f"{game}-{source}-{view}-{what}.jpg"
                picture.save(os.path.join(out, pair[what]), quality=92, subsampling=0)
            small = io.BytesIO()
            both[0].resize((320, 180)).save(small, "JPEG", quality=80)
            pair["small"] = "data:image/jpeg;base64," + base64.b64encode(small.getvalue()).decode()
            lacks = os.path.join(folders[1], "without.tsv")
            if os.path.exists(lacks):
                with open(lacks) as f:
                    pair["lacks"] = [reason for one, _, reason in (line.rstrip("\n").partition("\t") for line in f) if one == str(view)]
            pair["spots"] = []
            for spot in spots.find(*both, *spots.owners(files[1]), [spots.BUTTON] if source == "app" else []):
                cause = spots.cause(causes, f"{game} {view}", spot)
                if cause is None:
                    open_ones.append(f"{game} {source} {view}: {spot.said()}")
                pair["spots"].append([spot.x, spot.y, spot.wide, cause])
            pairs.append(pair)
            print(f"{game} {source} {view}: {pair['off']:.2f} % off, {pair['seen']:.1f} % of the dots by more than a tenth", flush=True)
    if open_ones:
        sys.exit("No page, since nobody has said yet why these spots differ. Look at each (`still.py spots`), and write its cause into tools/look/causes.tsv:\n" + "\n".join(open_ones))
    wide, tall = both[0].size
    sources = [{"id": id, "name": name} for id, name in (("studio", "Roblox Studio"), ("app", "the Roblox app")) if any(p["from"] == id for p in pairs)]
    said = f"Each pair is one stopped moment: Roblox on the left, our own drawing on the right, both {wide} x {tall}. Ours were drawn on {time.strftime('%-d %B %Y')}. {said_of(pairs)}"
    if len(sources) > 1:
        said += " Studio and the app are two runs of the game, so a soldier may stand elsewhere in the other one. Each is laid beside our drawing of its own moment."
    if look.brought():
        said += " The clouds of the road's and the evening's sky are Roblox's own picture, used for this comparison only."
        if any("measured" in p for p in pairs):
            said += " So are the concrete and the slate where they lie as Roblox threw them."
    with open(os.path.join(out, "pairs.json"), "w") as f:
        json.dump({"said": said, "wide": wide, "tall": tall, "from": sources, "without": WITHOUT, "games": games, "pairs": pairs}, f, indent=1)
    shutil.copyfile(os.path.join(TOOLS, "watch", "still.html"), os.path.join(out, "index.html"))


CARDS = """use war_kit.shapes.{Shapes}

-- No game: a place for `watch/cards.client.luau`, with the farm's materials, its sky and its shapes.
client {
    print("cards: {Shapes.kit.Name} {Shapes.house.Name} {Shapes.land.Name}")
}
"""


TABLE = os.path.join(TOOLS, "look/cards/cards.tsv")
GROUNDS = os.path.join(TOOLS, "look/cards/ground.tsv")
# Where Studio finds the numbered squares: a file of this computer's, so nothing is uploaded for them.
MARKS = "rivet/cards/marks.png"


def known_cards():
    """Each card's number: the day of its picture, its name, and what is read off it."""
    with open(TABLE) as f:
        rows = [line.rstrip("\n").split("\t") for line in f if line[:1].isdigit()]
    cards = {int(n): (day, name, why) for n, day, name, why in rows}
    for n, x, z, whose, new in grounds():
        cards[n] = ("", f"stone on the ground at {x} {z}", f"The places of {new} corners of the {whose}'s that no card before it has shown.")
    return cards


def grounds():
    """The cards that show the ground from above: number, x and z in cells, whose ground, and how many corners are new on it."""
    with open(GROUNDS) as f:
        rows = [line.rstrip("\n").split("\t") for line in f if line[:1].isdigit()]
    return [(int(n), *map(int, at.split()), whose, int(new)) for n, at, whose, new in rows]


def cards(out, which=None):
    known = known_cards()
    if which:
        only = [n for run in which.split(",") for first, _, last in [run.partition("-")] for n in range(int(first), int(last or first) + 1)]
    else:
        only = [n for n, (day, _, _) in known.items() if not day]
    if wrong := [n for n in only if n not in known]:
        sys.exit(f"No such card: {', '.join(map(str, wrong))}. {TABLE} has them all")
    if not only:
        sys.exit("Every card has its picture. Name those that you want again")
    if 104 in only and {55, 56, 57} & set(only):
        sys.exit("Card 104 lies on the ground of cards 55 to 57: build a place for each")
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
        with open(os.path.join(TOOLS, "watch", text)) as f, open(script, "w") as to:
            stones = ", ".join(f"[{n}] = Vector3.new({x * 4}, 0, {z * 4})" for n, x, z, _, _ in grounds())
            to.write(f"local ONLY: {{ [number]: boolean }} = {{ {', '.join(f'[{n}] = true' for n in only)} }}\nlocal STONES: {{ [number]: Vector3 }} = {{ {stones} }}\n" + f.read())
    # A slot of the ground needs a material of its own: of two with one material Roblox often shows neither.
    materials = os.path.join(folder, "place/MaterialService")
    os.makedirs(materials, exist_ok=True)
    kit = os.path.join(ROOT, "kits/war/place/MaterialService")

    def material(name, base, change=lambda text: text):
        with open(os.path.join(kit, base + ".rbxmx")) as f, open(os.path.join(materials, f"{name}.rbxmx"), "w") as to:
            to.write(change(re.sub(r'referent="\w+"', f'referent="{name}"', f.read()).replace(f">{base}<", f">{name}<")))

    for k, name in enumerate(re.findall(r'\{ "\w+", "(\w+)", rgb', texts), 1):
        material(f"{name}{k}", name)
    # The farm's grass with another picture: the same kind of ground, as large, laid the same way or plainly.
    turf = open(os.path.join(kit, "Turf.rbxmx")).read()
    stone = re.search(r'<Content name="ColorMap">.*?</Content>', open(os.path.join(kit, "Stone.rbxmx")).read())[0]
    squares = f'<Content name="ColorMap"><url>rbxasset://{MARKS}</url></Content>'
    for name, picture, pattern in (("MarksOrganic", squares, 1), ("StoneOrganic", stone, 1), ("MarksRegular", squares, 0)):
        text = re.sub(r'\s*<Content name="(Normal|Roughness)Map">.*?</Content>', "", turf)
        text = re.sub(r'<Content name="ColorMap">.*?</Content>', picture, text)
        text = re.sub(r'(name="MaterialPattern">)\d', rf"\g<1>{pattern}", text)
        with open(os.path.join(materials, f"{name}.rbxmx"), "w") as f:
            f.write(re.sub(r'referent="\w+"', f'referent="{name}"', text).replace(">Turf<", f">{name}<"))
    places.place(os.environ.get("RIVET") or os.path.join(ROOT, "compiler/target/release/rivet"), folder, places.fresh_template(), True)
    shutil.copyfile(os.path.join(folder, "build/place.rbxl"), out)
    marks = os.path.join(os.path.dirname(os.path.abspath(out)), "marks.png")
    if set(only) & {104, 105, 106, 107}:
        import corners
        from PIL import Image
        Image.fromarray(corners.marks()).save(marks)
    todo = os.path.splitext(out)[0] + ".md"
    with open(todo, "w") as f:
        f.write(round_of(os.path.basename(out), only, known))
    print(out, todo, sep="\n")


def round_of(place, only, known):
    """The list for whoever sits at the PC."""
    marks = set(only) & {104, 105, 106, 107}
    waits = {104: 6, 105: 6, 106: 6, 107: 6, 108: 5, 109: 5, 110: 5, 112: 6, 113: 6, 114: 6, 115: 6, 116: 6, 117: 5, 118: 5, 119: 5, 167: 4, 172: 5, 173: 3}
    # Two seconds for a picture beside the card's own wait: 34 cards took 124 s on 30 December 2026, by the times in their files.
    takes = sum(waits.get(n, 6 if n >= 120 else 1.8) + 2 for n in only) / 60
    copy = f"""5. Copy `marks.png`, which lies beside the place, to `content\\{MARKS.replace("/", chr(92))}` in the folder of the Studio that runs. It is a picture that `watch/corners.py` makes, 8 x 8 numbered squares. Nothing is uploaded.
""" if marks else ""
    return f"""# {len(only)} known cards, in Studio alone

One place, `{place}`. It shows {len(only)} cards one after the other, and each stands still until you say that its picture is taken. Nothing moves, nobody plays, no sound is needed.

**It takes about {10 + round(takes)} minutes.** The pictures themselves {takes:.1f}: 34 cards took 124 seconds on 30 December 2026 and 61 took 200 on the 29th, by the times in their files. Opening a place, playing and uploading took 3 minutes a game that same morning (five places, 05:29 to 05:41 UTC), and carrying the pictures over about one. How long the settings and the clearing away take was never written down: 6 is a guess. What made a round long before was a place that had to be built again: on the 29th 30 minutes lay between the first place (17:03 UTC) and the last picture (17:33), and three places were built, since the template's floor covered the ground in cards 55 to 57.

**It needs the owner's own yes,** for Studio on their PC. The Roblox app isn't opened, and nothing is saved, published or uploaded to Roblox.

## Before: look, write down, set

Write down what each was, and put it back at the end.

1. Studio is a normal window, not one without a window: that one draws no glow and no soft shadows. Write its version down.
2. `DFFlagDisableDPIScale` is True in `ClientSettings\\ClientAppSettings.json` of the newest version's folder. Each update of Studio drops it. If it was gone, set it and start Studio again. It stays on.
3. Graphics level 21 (Settings, Rendering: Quality Level and Edit Quality Level), frame rate manager Automatic. The beta features stay as they are: write down how many are on.
4. The view: the device emulator at 2560 x 1440 `ActualResolution`. Frame limit 240 and volume 100 % are only written down: no card depends on them.
{copy}
## The round

1. Open `{place}` from disk, no older copy, and press Play.
2. The client's output says `STILL ROUND {len(only)} cards: ...`, with the size of the view and the graphics level. **`STILL WRONG` anywhere: stop and mend that first.** `STILL LACKS` names a picture that didn't come: send me the line and go on, unless it names `marks.png`, which then lies in the wrong folder.
3. `STILL PICTURE NOW {only[0]}`: take the picture of the view alone, dot for dot, PNG, and save it as `{only[0]}.png`. Then on the client `workspace:SetAttribute("Taken", {only[0]})`, and the next card comes. It never goes on by itself.
4. Look at the first one before the second. At its lower left lies a row of 33 tiny squares, black and white: the card's number and its state. Without the row it was taken too early, and `workspace:SetAttribute("Again", {only[0]})` shows the card once more. That works for any card, also at the end.
5. `STILL OVER {only[0]} nothing changed` comes after each. Anything else: take that one again.
6. After `STILL DONE {len(only)} pictures` **leave the game running**, save the client's whole output as `cards.txt`, and send the pictures and the text.
7. I run `python3 tools/still.py taken <folder>`, a few seconds. It names every picture that is of another card, of another state, of another size or the same as another one. Those you take again, with `Again`. Then stop the game.

## The {len(only)} pictures

| Picture | It shows | What is read off it |
|---|---|---|
{"".join(f"| `{n}.png` | {known[n][1]} | {known[n][2]} |{chr(10)}" for n in only)}
{SHOWN if marks else ""}
## Afterwards

Close the place without saving. Put the settings back as you wrote them down, except the flag. Delete the place, the pictures{", the folder `content" + chr(92) + "rivet" + chr(92) + "cards`" if marks else ""} and the output on the PC, once I say that all are right. Say how large our folder there is.
"""


SHOWN = """**Look at the first card with marks yourself.** From north to south: a third of pale stone, a third of colored squares with two figures each, lying in patches, and a third of the same squares in straight rows. If the squares are missing, white or gravel, Studio doesn't show a file of its own computer on the ground: say so and go on. The stone tells the same, it only takes a program to read it.
"""


def taken(folder, keep=None):
    """Whether the pictures that came back are right: each of its own card, in the state that the output tells of."""
    from PIL import Image
    import numpy as np
    known, said, names, wanted, wrong = known_cards(), {}, {}, [], collections.defaultdict(list)
    for line in open(os.path.join(folder, "cards.txt"), errors="replace"):
        what, _, rest = line.rstrip("\n").partition("STILL ")[2].partition(" ")
        n, _, rest = rest.partition(" ")
        if what == "ROUND":
            wanted = [int(one) for one in rest.split(": ")[1].split(".")[0].split()]
        elif what == "CARD":
            names[int(n)] = rest
        elif what == "STATE":
            said[int(n)] = int(rest)
        elif what == "OVER" and rest.startswith("WRONG"):
            wrong[int(n)].append("something changed while it stood")
        elif what == "OVER":
            # Shown again, it came out right.
            wrong[int(n)] = [one for one in wrong[int(n)] if "changed" not in one]
        elif what in ("WRONG", "LACKS"):
            print(f"the output says: {what} {n} {rest}")
    if not wanted:
        sys.exit("cards.txt has no line `STILL ROUND`: it isn't the client's whole output")
    same = {}
    for n in wanted:
        path = os.path.join(folder, f"{n}.png")
        if n not in said:
            wrong[n].append("the output says nothing of it")
        elif names[n] != known[n][1]:
            wrong[n].append(f"the place calls it `{names[n]}`, our list `{known[n][1]}`")
        if not os.path.exists(path):
            wrong[n].append("no picture")
            continue
        seen = np.asarray(Image.open(path).convert("RGB")).mean(2)
        if seen.shape != (1440, 2560):
            wrong[n].append(f"{seen.shape[1]} x {seen.shape[0]} dots, not 2560 x 1440")
        number, state, large = number_in(seen)
        if number is None:
            wrong[n].append("no number at its lower left: taken before the card stood, or after it was gone")
        elif number != n:
            wrong[n].append(f"it shows card {number}")
        elif state != said.get(n):
            wrong[n].append("it is of another state than the output tells of")
        if large != 1:
            wrong[n].append(f"what lies on the screen is {large} times as large: `DFFlagDisableDPIScale` is off")
        # Without the row two cards may well be alike, but never with it.
        if (first := same.setdefault(seen.tobytes(), n)) != n:
            wrong[n].append(f"the very picture of {first}.png")
    good = [n for n in wanted if not wrong[n]]
    print(f"{len(good)} of {len(wanted)} are right")
    if keep:
        day = time.strftime("%Y-%m-%d", time.gmtime())
        with open(TABLE) as f:
            lines = [re.sub(r"^(\d+)\t[^\t]*", rf"\g<1>\t{day}", line) if line[:1].isdigit() and int(line.split("\t")[0]) in good else line for line in f]
        with open(TABLE, "w") as f:
            f.writelines(lines)
    if len(good) < len(wanted):
        sys.exit("\n".join(f"{n}.png: {'; '.join(why)}" for n, why in sorted(wrong.items()) if why))


def number_in(seen):
    """The card's number and its state, from the row of squares at the lower left (`watch/cards.client.luau`), and how large they are."""
    for large in (1, 1.25, 1.5, 1.75, 2):
        y, xs = int(seen.shape[0] - 2 * large), [int((4 * i + 2) * large) for i in range(33)]
        if y < 0 or xs[-1] >= seen.shape[1]:
            break
        row = [int(seen[y, x] > 127) if seen[y, x] < 30 or seen[y, x] > 225 else 2 for x in xs]
        if row[:8] == [1, 1, 1, 0, 0, 1, 0, 1] and row[-1] == 1 and 2 not in row:
            word = lambda bits: int("".join(map(str, bits)), 2)
            return word(row[8:16]), word(row[16:32]), large
    return None, None, 1


def measure(out, keep=None):
    """Our light against Studio's, on known cards: how many hundredths each picture is off, dot by dot."""
    from PIL import Image
    import numpy as np
    here, war = os.path.join(TOOLS, "look/cards"), os.path.join(ROOT, "kits/war")
    os.makedirs(out, exist_ok=True)
    limits = os.path.join(here, "off.json")
    cards = sorted(int(name[:-4]) for name in os.listdir(here) if name.endswith(".jpg"))
    # Studio wrote the first ones down, each in the second that is its number. The later ones our own test server wrote down, and
    # `here.views` and its like say when each stood.
    later = {name: dict(line.split() for line in open(os.path.join(here, name + ".views"))) for name in ("here", "puffs", "light", "leaves")}
    asked = [("cards", [f"{n} {n}" for n in cards if not any(str(n) in views for views in later.values())][part::3]) for part in range(3)]
    asked += [(name, [f"{n} {second}" for n, second in views.items()]) for name, views in later.items()]
    for name in ("cards", *later):
        record = os.path.join(out, name + ".seen")
        with gzip.open(os.path.join(here, name + ".seen.gz")) as f, open(record, "wb") as to:
            to.write(f.read())
        with open(record + ".files", "w") as f:
            f.write(look.files([war, *(os.path.join(ROOT, "examples", game) for game in ("farm", "flight", "road"))], watch.models(war)))

    def draws(one):
        part, (name, views) = one
        record, list_ = os.path.join(out, name + ".seen"), os.path.join(out, f"cards-{part}.views")
        with open(list_, "w") as f:
            f.write("\n".join(views) + "\n")
        return subprocess.run([look.program(), record + ".files", record, out, "1280", "720", list_], stdout=subprocess.PIPE, text=True)

    look.program()
    # Not all at once: six of them took more than 15 GB.
    with futures.ThreadPoolExecutor(4) as pool:
        drawn = list(pool.map(draws, enumerate(asked)))
    said = [d.stdout for d in drawn]
    if any(d.returncode for d in drawn):
        sys.exit("tools/look stopped")
    for one in look.read_past(look.missing_in("".join(said))):
        print(f"not on the cards, {one}")
    off = {}
    for n in cards:
        # The ground begins its pictures at another place at each corner, and nobody knows where: only its light can be right.
        size = (32, 18) if 55 <= n < 58 else (640, 360)
        own = next(os.path.join(out, f"{n}{end}") for end in (".png", ".jpg") if os.path.exists(os.path.join(out, f"{n}{end}")))
        real, mine = (Image.open(path).convert("RGB").resize(size, Image.BOX) for path in (os.path.join(here, f"{n}.jpg"), own))
        off[str(n)] = round(float(np.abs(np.asarray(real, float) - np.asarray(mine, float)).mean()) / 2.55, 2)
    # Cards 58 to 60 lay in a folder for a day and said that all smoke is twice as large. So whoever measures hears which wait.
    if waits := [n for n, (day, _, _) in known_cards().items() if day and n not in cards]:
        print(f"Taken in Studio and not held against ours here: cards {', '.join(map(str, waits))}")
    was = json.load(open(limits)) if os.path.exists(limits) else {}
    # Cards 50 and 51 show materials that lie scattered. Without Roblox's small picture of dice, which isn't in this repository, ours
    # let them repeat, so a machine without it (GitHub's) has a limit of its own for these two.
    without = was.pop("without dice", {})
    if not look.has_dice():
        was.update(without)
    print(" ".join(f"{n}:{v:.2f}" for n, v in off.items()))
    print(f"In the mean {sum(off.values()) / len(off):.2f} % off, before {sum(was.values()) / max(len(was), 1):.2f} %")
    if keep and not look.has_dice():
        sys.exit("Not kept: this machine has no pictures of Roblox's own")
    if keep:
        with open(limits, "w") as f:
            json.dump({**off, "without dice": without}, f, indent=0)
            f.write("\n")
    elif worse := [f"card {n}: {v:.2f} %, before {was[n]:.2f} %" for n, v in off.items() if v > was.get(n, 100) + 0.1]:
        sys.exit("Further from Studio than before:\n" + "\n".join(worse))


def ours(game):
    """Plays the game here through its six views: the record, with what `still.luau` says of each."""
    six = six_of(game)
    os.environ["WATCH_JOB"] = json.dumps({"eye": six.eye, "from": None, "looks": six.stills})
    os.environ["WATCH_STILL"] = "1"
    folder = watch.copy_of(os.path.abspath(game), None, max(six.stills) + 1)
    record = folder + ".seen"
    # A game that no longer ran was drawn from the record of the run before it, and nobody was told.
    if os.path.exists(record):
        os.remove(record)
    said = watch.play_it(folder, record)
    if not os.path.exists(record) or sum(line.startswith("A\t") for line in open(record, errors="replace")) < len(six.stills):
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
    """What Studio's output says: {which moment: its lines}, and {which moment: its view}. Each line stands there once, and has the
    next number."""
    out, lines, view, views = collections.defaultdict(list), [], 1, {}
    # The app's own file cuts what is longer. The racer was drawn without its warm tint for it, and nobody was told.
    if max((len(line.rstrip(b"\n")) for line in open(path, "rb")), default=0) == 1022:
        sys.exit(f"{path} has lines that were cut at 1022 characters: what they say behind that is lost. Take the record whole.")
    for line in open(path, errors="replace"):
        _, mark, said = line.rstrip("\n").partition("STILL ")
        what, _, rest = said.partition(" ")
        if what == "+":
            lines.append(rest)
        elif what == "VIEW":
            view = int(rest)
        elif what == "N":
            n, *runs = rest.split()
            views[int(n)] = view
            for run in runs:
                first, _, last = run.partition("-")
                out[int(n)] += lines[int(first) - 1:int(last or first)]
        elif mark and (what == "OVER" and not said.endswith(" 0") or what == "FIRST"):
            print("something moved while the picture was taken: " + said)
    return dict(out), views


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
    # An older output says nothing of the light and the lamps.
    sky, lamps, wires = None, [], []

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
        elif head == "Z":
            sky = f"Z\t{rest}\n"
        elif head == "Y":
            lamps.append(rest)
        elif head == "L":
            wires.append(rest)
        elif head == "B":
            i, bone = rest.split(" ", 1)
            bones[i].append(bone)
        elif head == "H":
            waits[-1].append(rest)
        elif head in ("P", "J"):
            f = rest.split()
            shape, mesh, material, name, casts, variant, mirrors, worn, paint, both = (kinds[f[0]] + ["", ""])[:10]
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
            # A record from before 30 December doesn't say whether one sees a face from behind: the game's own code does.
            both = both or str(int(any(f[4] == drawn and f[12:] == ["1"] for _, f in of_name[name])))
            made.append([at, size, color, clear, shape, drawn, material, name, casts, variant, wears, mirrors, paint, both])
    out.write(sky or mine["sky"])
    if sky:
        mine = {**mine, "Y": lamps, "L": wires, "l": []}
    for n, one in enumerate(made):
        out.write(f"+\t{n}\t" + "\t".join(one) + "\n")
    for n, (mesh, at, size, color, wears, casts, clear, on) in enumerate(waits):
        out.write(f"J\ts{n}\t{mesh}\t{at}\t{size}\t{color}\t{wears}\t{casts}\t{clear}\t{','.join(bones[on])}\n")
    out.writelines(f"{head}\t{one}\n" for head in ("Y", "L", "l") for one in mine[head])
    out.write(f"C\t{camera}\n")
    return len(made), camera.split()[-2:], alone


def too_coarse(lines):
    """Whether its poses are written down with four digits only, as before 30 December. They turn a man about the world's middle:
    90 metres away he was up to 4 dots off, and 700 metres away his arms and legs up to 12 cm."""
    return any(line.startswith("B ") and len(line.split()[6].partition(".")[2]) < 6 for line in lines)


def left_in(lines):
    """What the template of a new place brings and a game's own place takes away. On 30 December its ground lay in the F-16's sky."""
    return any(line.startswith("K ") and line.split("\t")[4:5] == ["Baseplate"] for line in lines)


def draw(stills, seen_from, record, out):
    """Each moment as `out/<its number>.jpg`, all from one record, `out/row.seen` with `out/row.views`: it has one look for
    each, at the second of its number. `seen_from` has the view of each, 0 being beside somebody."""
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
            mine = looks[seen_from[which] or min(looks)]
            f.write(f"T\t{which}.00\t\n")
            count, size, news = moment_of({**mine, "parts": every | mine["parts"]}, stills[which], pictures, f)
            f.writelines(f"-\t{n}\n" for n in range(count, had))
            had = count
            for what, often in sorted(news.items()):
                alone.setdefault(what + (f", {often} times" if often > 1 else ""), []).append(which)
        f.write(f"T\t{max(stills) + 1}.00\t\n")
    with open(views, "w") as f:
        f.writelines(f"{which} {which}\n" for which in sorted(stills))
    drew = subprocess.run([look.program(), record + ".files", row, out, *size, views], stdout=subprocess.PIPE, text=True)
    print(drew.stdout, end="")
    if drew.returncode:
        sys.exit("tools/look stopped")
    try:
        without = look.read_past(look.missing_in(drew.stdout) | {what.split(": ")[1].partition(",")[0] for what in alone})
    except SystemExit:
        for picture in glob.glob(os.path.join(out, "*.jpg")):
            os.remove(picture)
        raise
    for one in without:
        print(f"not in the picture, {one}")
    # Which picture lacks what, for the page.
    lacks = {which: {line for line in drew.stdout.splitlines() if line.startswith(f"missing\t{which}\t")} for which in stills}
    with open(os.path.join(out, "without.tsv"), "w") as f:
        for which, lines in sorted(lacks.items()):
            gone = look.missing_in("\n".join(lines)) | {what.split(": ")[1].partition(",")[0] for what, there in alone.items() if which in there}
            f.writelines(f"{which}\t{one.split(': ', 1)[1]}\n" for one in look.read_past(gone))
    for what, there in alone.items():
        print(f"{what}: in {'all' if len(there) == len(stills) else ', '.join(map(str, there))}")


def main():
    what, *rest = sys.argv[1:] or ["-h"]
    if what == "place" and 2 <= len(rest) <= 5:
        with_screens = rest[-1] == "screens"
        place(*rest[:-1] if with_screens else rest, screens=with_screens)
    elif what == "page" and len(rest) >= 2:
        page(*rest)
    elif what == "off" and 3 <= len(rest) <= 4:
        import spots
        # Two numbers are only the same comparison if both were drawn with these or both without.
        print(f"{'With' if look.brought() else 'Without'} Roblox's own pictures ({look.THEIRS})")
        for name, dots, fair in (told := spots.off(*rest[:3])):
            print(f"{rest[0]} {name}: {dots:.2f} % off, {fair:.2f} % without what only Roblox can have")
        print(f"{rest[0]}: {sum(t[1] for t in told) / len(told):.3f} % and {sum(t[2] for t in told) / len(told):.3f} % in the mean")
        # The two counts were once taken for one another: 1.96 before and 1.87 now, while the evening had got further off.
        if len(rest) == 4:
            was = {name: dots for name, dots, _ in spots.off(rest[0], rest[1], rest[3])}
            both = [(name, was[name], dots) for name, dots, _ in told if name in was]
            print("before > now, dot by dot:", ", ".join(f"{name} {a:.2f} > {b:.2f}" for name, a, b in both))
            if worse := [name for name, a, b in both if b > a + 0.01]:
                sys.exit(f"Further off than before: {', '.join(map(str, worse))}")
    elif what == "spots" and len(rest) == 3:
        import spots
        spots.folder(*rest)
    elif what == "app" and len(rest) >= 2:
        app(*rest)
    elif what == "cards" and 1 <= len(rest) <= 2:
        cards(*rest)
    elif what == "taken" and (len(rest) == 1 or rest[1:] == ["keep"]):
        taken(*rest)
    elif what == "measure" and (len(rest) == 1 or rest[1:] == ["keep"]):
        measure(*rest)
    elif what == "draw" and len(rest) == 3:
        stills, seen_from = told(rest[1])
        if without := [n for n, lines in stills.items() if not any(line.startswith("Z ") for line in lines)]:
            sys.exit(f"Moment {', '.join(map(str, without))} says nothing of its light, so the two wouldn't be of one state: build the place again.")
        if any(map(too_coarse, stills.values())):
            sys.exit("An older place wrote its poses down too roughly, so nobody would stand as he stood there: build the place again.")
        if any(map(left_in, stills.values())):
            sys.exit("The template's Baseplate lies in it, which the game itself takes away: build the place again.")
        draw(stills, seen_from, ours(rest[0]), rest[2])
    elif what == "try" and len(rest) == 2:
        record = ours(rest[0])
        stills = moments(record)[1]
        draw(stills, {which: which for which in stills}, record, rest[1])
    else:
        sys.exit(__doc__)


if __name__ == "__main__":
    main()
