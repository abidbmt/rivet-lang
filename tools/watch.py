#!/usr/bin/env python3
"""Watch a game being played, here, without Studio or anybody's computer.

    python3 tools/watch.py examples/farm --play first --seconds 180
    python3 tools/watch.py /tmp/my-farm --play /tmp/my-farm-first.rivet --out /tmp/films

The game runs on Rivet's stand-in server, as its tests do, with one player whose hands a program moves. What that
player's side holds is written down ten times a second (`watch/seen.luau`) and drawn (`watch/draw.js`): farm.mp4 is the
film, farm.jpg one picture every five seconds, and farm.txt what the screen said and when. Single pictures (`--six`,
`--job`) are drawn by our own drawer (`look/`), larger and nearer to Roblox's.

`--play first` is `tools/watch/<game>-first.rivet`: a file of the game's own that plays it as somebody new does, and
reads only what the screen says. It begins by itself, in a `client` block, and may `use` any name of the game's files,
`pub` or not. Without `--play` the player stands where the game puts them. `--play walls` is for a game with its camera
behind the player: the player walks backwards into whatever is there and looks round, again and again.

It names what games got wrong three times and more (`watch/faults.py`): a camera that jumps, stone between it and the
player, something right before the lens. And what nobody would do (`watch/lives.py`): a truck that drives to and fro, a man
who lies down and gets up again and again, a light that outlasts its fire. `--no-film` says only that, in half the time.

It draws the game's parts, the shapes of its own `.glb` files and those it makes itself, beams, signs and every
screen, under one sun with shadows. Under it lie the sounds of the game's `AudioPlayer`s (`watch/hear.py`), where the uploaded file is at
hand. A model from Roblox (`.rbxm`) has no shape here: a skeleton is drawn as its bones, anything else as a box.

Before a film on the owner's PC:

    python3 tools/watch.py --job                                    # how a request is written
    python3 tools/watch.py /tmp/my-farm --job 91-farm-things-6.md   # the same camera and keys here, and six stills
    python3 tools/watch.py /tmp/my-farm --job 91-farm-things-6.md --send "the basket fills the third still"

The folder is the game as the place was built from it. A request that lacks something, that was answered already, or whose
stills are black or in a wall is refused. `--send` puts one into the PC's row once somebody has looked at its stills, and
says what they show (`watch/job.py`).
"""
import argparse, atexit, glob, json, os, re, shutil, subprocess, sys, tarfile, tempfile, time

from copied import copy_game

sys.path.append(os.path.join(os.path.dirname(os.path.abspath(__file__)), "watch"))

import job as jobs
from look import Drawing, card_takes, from_roblox

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
HERE = os.path.join(ROOT, "tools/watch")
STANDIN = os.path.join(ROOT, "compiler/src/standin")
SOUNDS = "/mnt/project-files/rivet/overhaul/trials/*/sound"
CACHE = os.path.expanduser(os.environ.get("WATCH_CACHE", "~/.cache/rivet-watch"))
KEPT = os.path.join(CACHE, "jobs")
FIRST_LINE = ("Not Roblox: its light, materials, effects, frame rate and feel are not here. Skeletons are drawn as bones, "
              "Roblox's own meshes as boxes. What stands where, what moves and what the screen says is the game's own.")


# What the stand-in writes down of a sound as it begins, since the same player soon plays another, and as it is stopped.
HEARD = """S.heard = {}
S.noted = function(i, name: string, at: number?)
	local p = rec[i].props
	at = at or frame * FRAME - 4294967296
	table.insert(S.heard, if name == "Stop" then { i = i, side = current, at = at, stops = true } else {
		i = i, side = current, at = at, asset = tostring(p.Asset or ""),
		region = p.PlaybackRegion or S.NumberRange.new(0, 1), from = p.TimePosition or 0, back = p.LoopRegion and p.LoopRegion.Min or 0, speed = p.PlaybackSpeed or 1, volume = p.Volume or 1, loops = p.Looping == true,
	})
end
"""
NOTED = """			if class_name == "AudioPlayer" then
				S.noted(i, name, at)
			end
"""


# And how many particles an emitter lets go at once.
FUMES = """S.fumes = {}
methods.Emit = function(i, count)
	table.insert(S.fumes, { i = i, side = current, at = frame * FRAME - 4294967296, count = count or 16 })
end
"""


# And which trails there are.
TRAILS = """	if class_name == "Trail" then
		S.trails[i] = true
	end
	if parent ~= nil then
		set_parent(i, parent)
	end
	return i
"""


# And what changes in a world, or comes and goes: most of it stands still, and is gone past (`S.stir`, `S.moves_to` in `seen.luau`).
STIRS = "if S.stir ~= nil then\n\t\t\tS.stir(r)\n\t\tend\n"
TELLS = [
    ("server.luau", "\tr.props[key] = if v == nil then NIL elseif rule.odd then UNSURE else v\n",
     "\tr.props[key] = if v == nil then NIL elseif rule.odd then UNSURE else v\n\tif old ~= v and S.stir ~= nil then\n\t\tS.stir(r)\n\tend\n"),
    ("server.luau", "\t\tif other then\n\t\t\tprops[key] = v\n", "\t\tif other then\n\t\t\tprops[key] = v\n\t\t\t" + STIRS),
    ("server.luau", "\t\tif old ~= v then\n\t\t\tprops[key] = v\n", "\t\tif old ~= v then\n\t\t\tprops[key] = v\n\t\t\t" + STIRS),
    ("together.luau", "\t\tr.props.CFrame = to\n\t\tstamps += 1\n", "\t\tr.props.CFrame = to\n\t\tstamps += 1\n\t\t" + STIRS),
    ("players.luau", "\t\t\t\tr.props[key] = v\n\t\t\t\tS.values.clear(r, key)\n", "\t\t\t\tr.props[key] = v\n\t\t\t\tS.values.clear(r, key)\n\t\t\t\t" + STIRS),
    ("server.luau", "function S.inside.keep(i, r, key: string, v: any)\n", "function S.inside.keep(i, r, key: string, v: any)\n\t\t" + STIRS),
    ("players.luau", "\t\tfor key, v in op.props do\n\t\t\tr.props[key] = v\n\t\tend\n",
     "\t\tfor key, v in op.props do\n\t\t\tr.props[key] = v\n\t\tend\n\t\t" + STIRS),
    ("server.luau", "\t\tr.parent = parent\n\t\tif parent ~= nil then\n\t\t\ttable.insert(rec[parent].kids, i)\n",
     "\t\tr.parent = parent\n\t\tif S.moves_to ~= nil then\n\t\t\tS.moves_to(i, r, old, parent)\n\t\tend\n"
     "\t\tif parent ~= nil then\n\t\t\ttable.insert(rec[parent].kids, i)\n"),
]


# For a window (`live.luau`): before each frame of the player's what the hands did, and after it what there is to see.
LIVE = ["""			if S.feel == nil then
				require("./watch-hands")(S, S.sides)
				S.feel, S.shows = require("./watch-live")(S, S.sides, S.hands_do)
			end
			if S.left_out > 0 then
				S.left_out -= 1
				for _, side in S.sides.all do
					S.sides.leaves_out(side)
				end
				continue
			end
			S.feel()
""", "\t\t\tS.shows()\n"]


# For `timed.py`: which function each thread began with.
TIMED = """S.began = setmetatable({}, { __mode = "k" })
function S.born(f)
	local thread = coroutine.create(f)
	S.began[thread] = f
	return thread
end
function S.born_as(f, really)
	local thread = coroutine.create(really)
	S.began[thread] = f
	return thread
end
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


# What a shape is made of that the game makes itself: the stand-in keeps only its corners. Old, new, in `players.luau`.
MADE = [
    ("\t\tshape.counts[attr] = count\n\t\treturn id\n", """\t\tshape.counts[attr] = count
		if attr == S.Enum.MeshAttribute.Face then
			shape.faces = shape.faces or {}
			shape.faces[id] = value
		elseif attr == S.Enum.MeshAttribute.Color then
			shape.tints = shape.tints or {}
			shape.tints[id] = value
		elseif attr == S.Enum.MeshAttribute.UV then
			shape.uvs = shape.uvs or {}
			shape.uvs[id] = value
		elseif attr == S.Enum.MeshAttribute.Normal then
			shape.ups = shape.ups or {}
			shape.ups[id] = value
		end
		return id
"""),
    ("BatchSetFaceAttributes = nothing, ", """BatchSetFaceAttributes = function(i, faces, lists)
			for n, face in faces do
				tint_face(rec[i].shape, face, lists[n])
			end
		end,
		"""),
    ("SetFaceColors = nothing,", """SetFaceColors = function(i, face, list)
			tint_face(rec[i].shape, face, list)
		end,"""),
    ("\tlocal MESH = {\n", """	local function tint_face(shape, face, list)
		if shape.tints ~= nil and shape.tints[list[1]] ~= nil then
			shape.face_tints = shape.face_tints or {}
			shape.face_tints[face] = list
		elseif shape.uvs ~= nil and shape.uvs[list[1]] ~= nil then
			shape.face_uvs = shape.face_uvs or {}
			shape.face_uvs[face] = list
		elseif shape.ups ~= nil and shape.ups[list[1]] ~= nil then
			shape.face_ups = shape.face_ups or {}
			shape.face_ups[face] = list
		end
	end
	local MESH = {
"""),
    ("\t\t\t\tlocal part = make(\"MeshPart\", nil, true)\n", "\t\t\t\tlocal part = make(\"MeshPart\", nil, true)\n\t\t\t\trec[part].drawn_as = shape\n"),
]


# In front of all that is printed while a request is played: the record has each line in its moment, and the words of its
# `From:` line tell the test that second 0 is now.
SAID = """local function say(line: string)
	print(`\\1O\\t{(string.gsub(line, "%s+", " "))}`)
	if S.from ~= nil and string.find(line, S.from, 1, true) ~= nil then
		S.from = nil
		S.from_now = true
	end
"""
BEGINS = """			if S.from_now then
				S.from_now = nil
				S.workspace:SetAttribute("WatchedFrom", true)
			end
"""
# How long a test may take until it says the words of `From:`.
PATIENCE = 180


def luau_list(numbers):
    return "nil" if numbers is None else "{ " + ", ".join(f"{n:g}" for n in numbers) + " }"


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
    timed, playing = change()
    put("task.luau", "os.clock() - started < 240", "os.clock() - started < 7200")
    # What the compiler asks of this Luau, which is the quickest way for a test, or machine code for all of it.
    ways = [] if timed else args[:-1] or ["--codegen"]
    if os.environ.get("WATCH_LIVE"):
        # Only for `--tries`: `window.py` starts a game in its window by itself. Somebody presses a key, and looks on.
        hands = [""] * 100 + ["k E 1\tm 10 0", "k E 0"] + [""] * 2000
        with open(os.environ["WATCH_RECORD"], "w") as record:
            sys.exit(subprocess.run([real, *ways, args[-1]], input="\n".join(hands) + "\n", stderr=record, text=True).returncode)
    run = subprocess.Popen([real, *ways, args[-1]], stdout=subprocess.PIPE, text=True, errors="replace")
    places = set()
    with open(os.environ["WATCH_RECORD"], "w") as record:
        for line in run.stdout:
            if playing and line.startswith("\1>"):
                record.flush()
                wait_for_hands(playing, int(line.split("\t")[1]))
                continue
            if playing and line.startswith("\1 "):
                continue
            if playing and (told := re.search(r"\bplay: (.*)", line)):
                record.write(f"h\t{told[1]}\n")
            (record if line[0] == "\1" else sys.stdout).write(line.removeprefix("\1"))
            if line.startswith("\1A"):
                record.flush()
            if timed and line.startswith("\1w"):
                # `rivet test` turns the second of each into a line of the game's own files.
                for place in set(re.findall(r"\./\w+\.luau:\d+", line)) - places:
                    places.add(place)
                    print(f"line {place.replace(':', ' ')} = {place}: here")
    sys.exit(run.wait())


def change():
    """The test server in this folder also writes down what is asked for: whether it is timed, and the folder of whoever plays."""
    for name in ("screen", "letters", "shown"):
        shutil.copy(os.path.join(STANDIN, name + ".luau"), ".")
    by = os.environ.get("WATCH_BY", "seen.luau")
    timed = by == "timed.luau"
    shutil.copy(os.path.join(HERE, by), "seen.luau")
    put("players.luau", "local sides_api = {}\n", "local sides_api = { all = sides }\n")
    for old, new in MADE:
        put("players.luau", old, new)
    put("server.luau", "\t\t\tS.sides.frame()\n",
        '\t\t\tS.sides.frame()\n\t\t\tS.watch = S.watch or require("./seen")(S, S.sides)\n\t\t\tS.watch()\n')
    put("server.luau", "class_methods.AudioPlayer, class_methods.AudioTextToSpeech = {}, {\n", HEARD + "class_methods.AudioPlayer, class_methods.AudioTextToSpeech = {}, {\n")
    plays = '\t\t\tif name == "Play" then\n\t\t\t\tr.starts, r.stops = at, nil\n'
    put("server.luau", plays, NOTED + plays)
    put("server.luau", "methods.Emit = nothing\n", FUMES)
    put("server.luau", "\tif parent ~= nil then\n\t\tset_parent(i, parent)\n\tend\n\treturn i\n", TRAILS)
    put("server.luau", "local made_count = 0\n", "local made_count = 0\nS.trails = {}\n")
    for name, old, new in TELLS:
        put(name, old, new)
    if timed:
        # Whose turn it is: each thread is known by the function that it began with.
        for name in ("server.luau", "players.luau"):
            text = open(name).read()
            open(name, "w").write(text.replace("coroutine.create(", "S.born(") if name == "players.luau" else
                                  re.sub(r"(?<!return )coroutine\.create\(", "S.born(", text).replace(
                                      "local function resume_on(", TIMED + "local function resume_on(", 1))
        put("server.luau", "\t\t\t\ttable.insert(deferred, { S.born(function(...)", "\t\t\t\ttable.insert(deferred, { S.born_as(c[\"\\0f\"], function(...)")
        put("server.luau", "S.on_resume and S.on_resume()", "S.on_resume and S.on_resume(thread)")
        # Before the game's first line, since it keeps some of what it calls.
        put("server.luau", 'table.freeze(Enum)\n\nreturn S\n', """table.freeze(Enum)
S.timed = require("./timed")(S, {
	instance_meta = instance_meta, signal_methods = signal_methods, connection_methods = connection_methods,
	current = function()
		return current
	end,
})

return S
""")
        shutil.copy("seen.luau", "timed.luau")
        with open("seen.luau", "w") as f:
            f.write("return function(S, sides)\n\treturn function()\n\t\tS.timed(sides)\n\tend\nend\n")
    if os.environ.get("WATCH_WALLS"):
        shutil.copy(os.path.join(HERE, "walls.luau"), ".")
        put("server.luau", "\t\t\tS.sides.frame()\n",
            f'\t\t\tS.walls = S.walls or require("./walls")(S, S.sides, {WALKS})\n\t\t\tS.walls()\n\t\t\tS.sides.frame()\n')
    if asked := os.environ.get("WATCH_JOB"):
        asked = json.loads(asked)
        put("server.luau", "local function say(line: string)\n", SAID)
        put("server.luau", "\t\t\tS.sides.frame()\n", BEGINS + "\t\t\tS.sides.frame()\n")
        with open("job.luau", "w") as f:
            f.write(f"{asked['eye'] or 'local eye = nil'}\nreturn {{ eye = eye, from = {json.dumps(asked['from'] or None) if asked['from'] else 'nil'}, bare = {str(bool(asked.get('bare'))).lower()}, asked = {luau_list(asked.get('looks'))} }}\n")
        put("server.luau", "S.print = roblox_print\n", 'S.print = roblox_print\nlocal job = require("./job")\nS.eye, S.from, S.watch_bare, S.asked = job.eye, job.from, job.bare, job.asked\n')
    if os.environ.get("WATCH_STILL"):
        shutil.copy(os.path.join(HERE, "still.luau"), ".")
        put("server.luau", "S.print = roblox_print\n", 'S.print = roblox_print\nS.still = require("./still")\n')
    if alone := os.environ.get("WATCH_ALONE"):
        alone = json.loads(alone)
        name = json.dumps(alone["name"]) if alone["name"] else "nil"
        # A flash lives for two or three frames.
        put("seen.luau", "local EVERY = 6 --", f"local EVERY = {1 if alone['name'] == 'flies' else 3} --")
        shutil.copy(os.path.join(HERE, "alone.luau"), ".")
        put("server.luau", "S.print = roblox_print\n", "S.print = roblox_print\nS.watch_bare = true\n"
            f'S.alone = require("./alone")(S, {{ name = {name}, which = {alone["which"]}, count = {alone["count"]}, from = {alone["from"]} }})\n')
    playing = os.environ.get("WATCH_HANDS")
    if playing:
        # A film shows twenty moments a second, each one as the game had it.
        put("seen.luau", "local EVERY = 6 --", "local EVERY = 3 --")
        shutil.copy(os.path.join(HERE, "hands.luau"), "watch-hands.luau")
        put("server.luau", "\t\t\tS.sides.frame()\n",
            '\t\t\tS.watch_hands = S.watch_hands or require("./watch-hands")(S, S.sides)\n\t\t\tS.watch_hands()\n\t\t\tS.sides.frame()\n')
    if live := os.environ.get("WATCH_LIVE"):
        # Somebody plays it in a window (`window.py`), as wide and high as it says.
        put("seen.luau", "local EVERY = 6 --", "local EVERY = 1 --")
        for name in ("hands", "live"):
            shutil.copy(os.path.join(HERE, name + ".luau"), f"watch-{name}.luau")
        with open("watch-size.luau", "w") as f:
            f.write("return { 1280, 720 }\n")
        # So many frames a player's side has in one of the server's, as the window says when it begins.
        with open("watch-beats.luau", "w") as f:
            f.write("return 1\n")
        put("server.luau", "local OF_SERVER = 1\n", 'local OF_SERVER = require("./watch-beats")\n')
        put("server.luau", "S.print = roblox_print\n", 'S.print = roblox_print\nS.machine = { screen = require("./watch-size") }\n')
        put("server.luau", "\t\t\tS.sides.frame()\n", LIVE[0] + "\t\t\tS.sides.frame()\n")
        put("server.luau", "\t\t\tS.watch()\n", "\t\t\tS.watch()\n" + LIVE[1])
    # Every mesh of the game's files says which shape it is: Rivet leaves the ids out.
    put("server.luau", "\treturn kept\nend\n", '\tS.shapes_of_files = require("./seen-files")(rec, kept)\n\treturn kept\nend\n')
    shutil.copy(os.path.join(HERE, "seen-files.luau"), ".")
    return timed, playing


# Each way of watching, by what `change` reads.
WAYS = {
    "": "", "WATCH_BY": "timed.luau", "WATCH_WALLS": "1", "WATCH_STILL": "1", "WATCH_HANDS": ".", "WATCH_LIVE": "1",
    "WATCH_ALONE": '{"name": "Lamp", "which": 1, "count": 1, "from": 0}',
    "WATCH_JOB": '{"eye": "local function eye(_, CFrame) return CFrame.new(0, 5, 0) end", "from": "from here on", "bare": true, "looks": [0.5]}',
}


def watch_by(way, value=None):
    for other in filter(None, WAYS):
        os.environ.pop(other, None)
    if way:
        os.environ[way] = value or WAYS[way]


def tries():
    """`--tries`: a small game with one of each kind of thing, played for two seconds in each way of watching. `--fits`
    sees only whether the texts are there: on 30 December 2026 two changes that fitted broke every picture together."""
    global CACHE
    try:
        import lives

        wrong = lives.tries()
    except ModuleNotFoundError as why:
        # GitHub's machines have no numpy here. Whoever changes the record has it.
        print(f"The watch over a while (watch/lives.py) wasn't tried: {why}")
        wrong = []
    for way in WAYS:
        with tempfile.TemporaryDirectory() as CACHE:
            hands = None
            if way == "WATCH_HANDS":
                hands = os.path.join(CACHE, "hands")
                os.mkdir(hands)
                for n in range(1, 60):
                    with open(os.path.join(hands, f"{n}.json"), "w") as f:
                        json.dump([["wait", 0.5], ["press", "E"], ["mouse", 10, 0, 0.1]], f)
            watch_by(way, hands)
            folder = copy_of(os.path.join(HERE, "small"), None, 2, way == "WATCH_WALLS")
            record = folder + ".seen"
            said = play_it(folder, record)
            seen = open(record, errors="replace").read().split("\n") if os.path.exists(record) else []
        words = "\n".join(line for line in seen if line.startswith(("W\t", "G\t")))
        wants = {
            "it plays to its end": "ok    watched" in said,
            "nothing stops while it is written down": not any(line.startswith("!") for line in seen),
        }
        if way == "WATCH_BY":
            wants["times"] = any(line.startswith("w\t") for line in seen)
        else:
            for sign, what in {"T": "a look", "+": "a part", "Y": "a light", "f": "particles"}.items():
                wants[what] = any(line.startswith(sign + "\t") for line in seen)
            wants["the sign on the lamp"] = "a sign" in words
            wants["the screen, where one looks through the player's eyes"] = ("jumps: " in words) == (way not in ("WATCH_ALONE", "WATCH_JOB"))
            wants["a key"] = way not in ("WATCH_HANDS", "WATCH_LIVE") or "jumps: 1" in words
        for what, there in wants.items():
            if not there:
                wrong.append(f"{way or 'a film'}: {what}? No.")
        if not all(wants.values()):
            wrong += [line for line in seen if line.startswith("!")][:3] + [said[-1500:]]
    if wrong:
        sys.exit("tools/watch.py --tries, a small game played in each way of watching:\n" + "\n".join(wrong))


def fits():
    """`--fits`: whether every text that this file changes in the test server is still there, in each way of watching.
    The test server's own checks don't run this file, and once it was found broken by whoever wanted a picture."""
    for way in WAYS:
        watch_by(way)
        with tempfile.TemporaryDirectory() as folder:
            for file in glob.glob(os.path.join(STANDIN, "*.luau")):
                shutil.copy(file, folder)
            os.chdir(folder)
            change()
            os.chdir(ROOT)
    # The test server's own fields are named `"\0list"`, so that no game can read them. Who reads one here has its name.
    theirs = "".join(open(file).read() for file in glob.glob(os.path.join(STANDIN, "*.luau")))
    for file in [__file__, *glob.glob(os.path.join(HERE, "*.luau"))]:
        for name in re.findall(r'"\\\\?0(\w+)\\?"', open(file).read()):
            if f'["\\0{name}"]' not in theirs:
                sys.exit(f"{file}: the test server has no field {name} any more")


def wait_for_hands(folder, n):
    """The game stands still, since nobody reads what it prints. The next line of whoever plays (`play.py`) lets it go on."""
    said = os.path.join(folder, f"{n}.json")
    while not os.path.exists(said):
        time.sleep(0.02)
    steps = ", ".join("{ " + ", ".join(json.dumps(word) for word in step) + " }" for step in json.load(open(said)))
    with open(f"hand-{n}.luau", "w") as f:
        f.write(f"return {{ {steps} }}\n")


def without_tests(code):
    # A `test fn` stays: another file may name it.
    return re.sub(r"\n(@\w+[^\n]*\n)*(test|bench|story)\([^\n]*\{\n.*?\n\}(?=\n|$)", "\n", code, flags=re.S)


def hands(job, skip):
    """A request's keys, as a test plays them."""
    lines = []
    if job.starts:
        lines += ["var waited = 0.0", f'while workspace.GetAttribute("WatchedFrom") == nil and waited < {PATIENCE} {{',
                  "    waited += await task.wait()", "}"]
    left = job.until
    for verb, value in job.steps:
        if verb == "wait":
            left -= value
            lines.append(f"await task.wait({value})")
        elif value not in skip:
            lines.append(f"{verb}(ana, .{value})")
    lines.append(f"await task.wait({left + 0.3:.2f})")
    return "".join(f"    {line}\n" for line in lines)


def copy_of(game, play, seconds, walls=False, job=None, skip=(), private=None, mouse=False):
    folder = os.path.join(CACHE, os.path.basename(game))
    shutil.rmtree(folder, ignore_errors=True)
    copy_game(game, folder, private=private)
    for name in os.listdir(folder):
        if name.endswith(".rivet"):
            path = os.path.join(folder, name)
            code = without_tests(open(path).read())
            # Nobody moves the mouse of a game that is only watched.
            open(path, "w").write(code if mouse else code.replace("UserInputService.GetMouseDelta()", "Vector2(0, 0)"))
    if play:
        code = without_tests(open(play).read())
        open(os.path.join(folder, "watched_play.rivet"), "w").write(code)
        for module, names in re.findall(r"^use (\w+)\.\{([^}]*)\}", code, re.M):
            path = os.path.join(folder, module + ".rivet")
            if os.path.exists(path):
                text = open(path).read()
                for name in re.findall(r"\w+", names):
                    text = re.sub(rf"^((?:(?:client|server|remote|async|unreliable|asset|input|synced|saved) )*"
                                  rf"(?:fn|let|var|enum|struct) {name}\b)", r"pub \1", text, flags=re.M)
                open(path, "w").write(text)
    # Naming what a screen is laid out from is what puts it in the stand-in's data.
    rust = open(os.path.join(ROOT, "compiler/src/standin.rs")).read()
    screens = re.search(r'const ON_A_SCREEN: &str = "(.*?)";', rust, re.S)[1].replace("\\\n", " ")
    screens = re.sub(r"\s+", " ", screens) + " Enum.UserInputType Enum.UserInputState"
    # Whoever plays before the first one's eyes: a play names them after `joins:`.
    others = re.findall(r"^-- .*\bjoins: (.+)", code, re.M) if play else []
    others = "".join(f'    let _ = await join("{name}")\n' for line in others for name in line.split(", "))
    with open(os.path.join(folder, "watched.rivet"), "w") as f:
        plays = f"{others}    await task.wait({seconds})\n"
        if walls:
            plays = WALLS.format(times=max(1, (seconds - 5) // (WALKS + 5)), walks=WALKS)
        if job:
            plays = hands(job, skip)
        f.write(f'test("watched") {{\n    let names = "{screens}"\n    let ana = await join("Ana")\n'
                f'{plays}    expect(names != "" and ana.Name != "")\n}}\n')
    return folder


def faults_in(record, folder):
    # Here, since `here.py` runs without numpy.
    import faults, lives

    return faults.find(record, models(folder)) + lives.find(record)


def homes(folder):
    """Where the files of a game lie: its kits' folders, and its own."""
    wears = os.path.join(folder, "rivet.toml")
    kits = re.findall(r'"(/[^"]*)"', open(wears).read()) if os.path.exists(wears) else []
    return [*filter(os.path.isdir, kits), folder]


def models(folder):
    """The .glb behind each model an asset struct names, by where Rivet keeps it: the game's own, and its kits'."""
    out = dict(from_roblox(homes(folder)))
    for home in homes(folder):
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
    # Written beside it and moved there: a program that is being written can't be started, and another film may start it just now.
    with open(f"{stand}-{os.getpid()}", "w") as f:
        f.write(f'#!/bin/sh\nexec {sys.executable} {os.path.abspath(__file__)} --as-luau "$@"\n')
    os.chmod(f.name, 0o755)
    os.replace(f.name, stand)
    env["RIVET_LUAU"] = stand
    rivet = os.environ.get("RIVET") or os.path.join(ROOT, "compiler/target/release/rivet")
    if not os.path.exists(rivet):
        subprocess.run(["cargo", "build", "-q", "--release"], cwd=os.path.join(ROOT, "compiler"), check=True)
    out = subprocess.run([rivet, "test", "--verbose", "--ping", "100", "--only", "watched", folder],
                         capture_output=True, text=True, env=env)
    return out.stdout + out.stderr


def moments(record, starts):
    """When each look was, in which the thing the camera goes with was missing, and at which second 0 of a request is:
    None if its words never came. And which look each asked one is."""
    times, missing, zero, asked = [], set(), None if starts else 0.0, {}
    for line in open(record, errors="replace"):
        if line.startswith("T\t"):
            times.append(float(line.split("\t")[1]))
        elif line.startswith("N"):
            missing.add(len(times) - 1)
        elif line.startswith("A\t"):
            asked[int(line.split("\t")[1])] = len(times) - 1
        elif zero is None and line.startswith("O\t") and starts in line:
            zero = times[-1] if times else 0.0
    return times, missing, zero, asked


def in_the_way(job, record, folder):
    """What hides each asked look of a record, and what is drawn as a box there."""
    import faults

    times, _, _, asked = moments(record, job.starts)
    return faults.stills(record, models(folder), {times[i] for i in asked.values()}, job.on, job.far) if asked else ({}, set())


def stills(job, record, out, times, missing, zero, asked, drawn, seen, boxes):
    """A request's six moments in one picture, and which of them show nothing: those it asks for, and those between them."""
    shots = [os.path.join(record + ".shots", f"{one['n']}.jpg") for one in drawn]
    # Each of them as it was drawn, beside the picture of all.
    apart = os.path.splitext(out)[0]
    shutil.rmtree(apart, ignore_errors=True)
    shutil.copytree(record + ".shots", apart, ignore=shutil.ignore_patterns("*.count"))
    lay = "".join(f"[{k}]scale=640:-1[a{k}];" for k in range(len(shots)))
    lay += "".join(f"[a{k}]" for k in range(len(shots))) + f"xstack=inputs={len(shots)}:fill=black:layout="
    lay += "|".join(f"{k % 3 * 644}_{k // 3 * 364}" for k in range(len(shots)))
    subprocess.run(["ffmpeg", "-v", "error", "-y", *[a for s in shots for a in ("-i", s)], "-filter_complex", lay,
                    "-frames:v", "1", "-q:v", "3", out], check=True)
    zeroed = {i: f"{times[i] - zero:.1f}" for i in asked.values()}
    wrong, more = [], []
    if gone := [zeroed[i] for i in asked.values() if i in missing]:
        wrong.append(f"No `{job.on}` is on the player's side at {', '.join(gone)} s: the camera stays with the game.")
    more += [f"`{one}` is drawn as a box, since its shape isn't here: what it hides may be seen on the PC." for one in sorted(boxes)]
    for look in drawn:
        said = seen.get(look["t"], [])
        if look["light"] < 0.02:
            said = ["it is black."]
        elif look["spread"] < 0.004:
            said = ["nothing but one flat colour is before the camera."]
        # What nobody asked for may be black: a film of a start is, at first.
        where = wrong if any(abs(look["t"] - zero - at) < 0.06 for at in job.stills) else more
        where += [f"The still at {zeroed[asked[look['n']]]} s: {one}" for one in said]
    return wrong, more


def check(job, game, play, out):
    """Plays a request here and draws its stills. What is wrong with it, and what whoever sends it should know."""
    skip, notes = set(), []
    looks = None if job.runs else job.six()
    # As large as the owner's PC takes them, so that two pictures of one moment can be held against each other dot by dot.
    os.environ.setdefault("RIVET_PLAYER", "screen=2560x1440")
    size = re.search(r"screen=(\d+)x(\d+)", os.environ["RIVET_PLAYER"])
    size = size.groups() if size else (1280, 720)
    os.environ["WATCH_JOB"] = json.dumps({"eye": job.eye, "from": job.starts, "looks": looks})
    while True:
        folder = copy_of(game, play, 0, job=job, skip=skip)
        record = folder + ".seen"
        if os.path.exists(record):
            os.remove(record)
        # The drawing begins with the game: each look is drawn while the game goes on to the next.
        drawing = Drawing(record, homes(folder), models(folder), record + ".shots", size) if looks else None
        said = play_it(folder, record)
        # The last pictures are still being drawn, so this costs no time.
        seen, boxes = in_the_way(job, record, folder) if drawing else ({}, set())
        drawn, unknown = drawing.end() if drawing else ([], [])
        unbound = set(re.findall(r"no action is bound to `\.(\w+)`", said)) - skip
        if not unbound:
            break
        skip |= unbound
        code = "".join(open(f).read() for f in glob.glob(os.path.join(folder, "*.rivet")) + glob.glob(os.path.join(ROOT, "framework/*.rivet")) if not f.endswith("/watched.rivet"))
        for key in sorted(unbound):
            if not re.search(rf"\.{key}\b", code):
                return [f"Nothing in the game reads the key {key}."], notes
            notes.append(f"The key {key} was not pressed here: no `input struct` names it, so the game reads it by hand.")
    if not os.path.exists(record) or os.path.getsize(record) == 0:
        return ["The player's side didn't run:\n" + ran_not(said)], notes
    times, missing, zero, asked = moments(record, job.starts)
    if zero is None:
        return [f"The output never says \"{job.starts}\" within {PATIENCE} s."], notes
    wrong = []
    for line in open(record, errors="replace"):
        if line.startswith("T\t") and (why := line.rstrip("\n").split("\t")[2].strip()):
            wrong.append(f"The player's side stopped here, {float(line.split(chr(9))[1]) - zero:.1f} s in: {why}")
            break
    for line in open(record, errors="replace"):
        if line.startswith("!\tthe request's camera"):
            return ["The camera couldn't be put there: " + line.split("\t")[2].strip()], notes
    if "FAIL  watched" in said:
        notes.append("It said here: " + said[said.rfind("FAIL  watched"):].strip()[:600])
    if times[-1] - zero < job.until - 0.5:
        wrong.append(f"The game stopped at {times[-1] - zero:.1f} s, before {job.until:g} s:\n" + ran_not(said))
    elif not job.runs:
        dark, more = stills(job, record, out, times, missing, zero, asked, drawn, seen, boxes)
        more += [f"Not in the picture, {one}." for one in unknown]
        takes = card_takes([os.path.join(record + ".shots", f"{look['n']}.count") for look in drawn])
        more.append(f"The graphics card of the owner's PC would take about {', '.join(f'{ms:.1f}' for ms in takes)} ms for these: "
                    "a guess, 15 % off in the mean and 49 % at worst.")
        # What `seen.luau` couldn't write down.
        with open(record, errors="replace") as lines:
            lost = dict.fromkeys(line[2:].strip().replace("\t", ": ", 1) for line in lines if line.startswith("!\t"))
        wrong += dark + [f"Not written down, so not drawn: {one}" for one in lost]
        more += passed_over(record)
        notes += more
    if job.starts:
        notes.append(f"\"{job.starts}\" came {zero:.1f} s after the player joined.")
    return wrong, notes


def passed_over(record):
    """Which classes have a picture in Roblox and none in ours, as `seen.luau` met them."""
    with open(record, errors="replace") as lines:
        rows = [line.rstrip("\n").split("\t") for line in lines if line.startswith("Q\t")]
    return [f"Not in the picture, {kind}: {count} of them, such as `{name}`." for _, kind, count, name in sorted(rows)]


def kept_place(place):
    """Where it is kept what the game was as the check built this place."""
    return os.path.join(KEPT, os.path.basename(place) + ".from")


def keep_code(game, request):
    """What a request's place was built from, beside the request: `here.py` opens its run with it when this branch is
    long gone. Main's commit, and what is other than there."""
    git = lambda *args: subprocess.run(["git", "-C", ROOT, *args], capture_output=True, text=True, check=True).stdout  # noqa: E731
    main = git("merge-base", "HEAD", "origin/main").strip()
    called = os.path.basename(game)
    there = {}
    for line in git("ls-tree", "-r", main, "--", f"examples/{called}").splitlines():
        about, path = line.split("\t", 1)
        there[os.path.relpath(path, f"examples/{called}")] = about.split()[2]
    files = [os.path.relpath(os.path.join(where, file), game) for where, _, names in os.walk(game) for file in names]
    files = sorted(file for file in files if file.split(os.sep)[0] != "build")
    now = dict(zip(files, git("hash-object", "--", *(os.path.join(game, file) for file in files)).split()))
    others = git("diff", "--name-only", "--diff-filter=d", main, "--", "framework", "kits").splitlines()
    others += git("ls-files", "-o", "--exclude-standard", "framework", "kits").splitlines()
    os.makedirs(f"{jobs.MACHINE}/code", exist_ok=True)
    with tempfile.TemporaryDirectory() as folder:
        said = os.path.join(folder, "said.json")
        with open(said, "w") as f:
            json.dump({"main": main, "game": called, "root": ROOT, "files": files, "main_has": sorted(there)}, f)
        packed = os.path.join(folder, "code.tar.gz")
        with tarfile.open(packed, "w:gz") as into:
            into.add(said, "said.json")
            for file in files:
                if there.get(file) != now[file]:
                    into.add(os.path.join(game, file), f"examples/{called}/{file}")
            for path in others:
                into.add(os.path.join(ROOT, path), path)
        shutil.copyfile(packed, f"{jobs.MACHINE}/code/{request}.tar.gz")


def six(ask, game):
    """`--six`: the game's six pictures drawn here, and with a version the request for them, checked and sent."""
    name = os.path.basename(game)
    ask.job = os.path.join(KEPT, f"135-{name}-{ask.six or 0}.md")
    os.makedirs(KEPT, exist_ok=True)
    with open(ask.job, "w") as f:
        f.write(jobs.of_six(name, ask.six or 0))
    if ask.six:
        ask_the_pc(ask, game, None)
        ask.send = f"the six of examples/{name}/pictures.txt"
        return ask_the_pc(ask, game, None)
    job = jobs.Job(ask.job, given=False)
    if job.wrong:
        sys.exit("\n".join(job.wrong))
    out = os.path.join(os.path.abspath(ask.out or os.path.join(game, "build")), "six.jpg")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    wrong, notes = check(job, game, None, out)
    print("".join(f"  {one}\n" for one in notes), end="")
    sys.exit("\n".join(wrong)) if wrong else print(out)


def ask_the_pc(ask, game, play):
    """`--job`: refuses a request, or shows its stills, or sends it."""
    job = jobs.Job(ask.job)
    if job.wrong:
        sys.exit("Refused:\n" + "".join(f"  {one}\n" for one in job.wrong) + "\n`--job` alone shows how one is written.")
    out = os.path.join(os.path.abspath(ask.out or os.path.join(game, "build")), job.name + "-check.jpg")
    kept = os.path.join(KEPT, job.name + ".json")
    os.makedirs(os.path.dirname(kept), exist_ok=True)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    if not os.path.exists(job.place):
        if ask.send or "/rivet/games/" in job.place:
            sys.exit(f"Refused: no {job.place}")
        os.makedirs(os.path.dirname(job.place), exist_ok=True)
        print(f"No such place yet: built from {game}", flush=True)
        subprocess.run([sys.executable, os.path.join(ROOT, "tools/places.py"), "try", game, job.place], check=True)
        with open(kept_place(job.place), "w") as f:
            f.write(jobs.digest_of(game))
    build = jobs.digest(job.place)
    if os.path.exists(kept_place(job.place)) and open(kept_place(job.place)).read() != jobs.digest_of(game):
        sys.exit("Refused: the game has changed since the place was built from it. Give the place a new name in the request, "
                 "and it is built again.")
    if again := jobs.refused(job, build):
        sys.exit("Refused:\n" + "".join(f"  {one}\n" for one in again))
    now = {"text": job.text, "place": build}
    if ask.send:
        if not os.path.exists(kept) or json.load(open(kept)) != now:
            sys.exit("Refused: this request with this place wasn't checked. Run it without `--send` and look at its stills.")
        # A time that is measured while the run keeps itself is no time of the game's.
        keeps = not job.runs and any(re.search(r"^ *moment_key(_alone)?\(", open(f).read(), re.M) for f in glob.glob(f"{game}/*.rivet"))
        to, why = jobs.send(job, build, " ".join(ask.send.split()), keeps)
        if to:
            keep_code(game, job.name)
        sys.exit(f"Refused: {why}" if why else print(f"{to}\nTell the coordinator its name: the PC doesn't see new files by itself."))
    if os.path.exists(kept):
        os.remove(kept)
    began = time.time()
    wrong, notes = check(job, game, play, out)
    if not os.path.exists(kept_place(job.place)):
        notes.append("The place wasn't built by this check. Only if it was built from this folder as it is now do the stills say anything of it.")
    print("".join(f"  {one}\n" for one in notes), end="")
    if not job.runs and os.path.exists(out) and os.path.getmtime(out) >= began:
        print(out)
    if wrong:
        sys.exit("Refused:\n" + "".join(f"  {one}\n" for one in wrong))
    with open(kept, "w") as f:
        json.dump(now, f)
    print(f"Checked in {time.time() - began:.0f} s. " + ("It ran to its end. To send it: the same command with "
          "--send \"<what it did here>\"" if job.runs else f"Look at the stills: do they show what it asks?\n  {job.question}\n"
          "If so: the same command with --send \"<what one sees there>\""))


def ran_not(said):
    """The lines that say why a game didn't run."""
    return "\n".join(line for line in said.splitlines() if "warning" not in line and not re.match(r" *(\d* *\||help:)", line))[-3000:]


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
    if sys.argv[1:2] == ["--fits"]:
        return fits()
    if sys.argv[1:2] == ["--tries"]:
        return tries()
    ask = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ask.add_argument("game", nargs="?")
    ask.add_argument("--play", help="`first`, `walls`, or a file")
    ask.add_argument("--seconds", type=int, default=180)
    ask.add_argument("--no-film", action="store_true", help="only what went wrong, in words")
    ask.add_argument("--out", help="the folder the film goes to: the game's build/ by default")
    ask.add_argument("--sounds", nargs="*", help="folders with the files of uploaded sounds, "
                     "each with its assets.lock.json: those of the project's trials by default")
    ask.add_argument("--job", nargs="?", const="", help="a request to the owner's PC: checks it here. Alone: how one is written")
    ask.add_argument("--six", nargs="?", const="", metavar="VERSION", help="the game's six fixed pictures (its pictures.txt), "
                     "drawn here; with a build's version they are asked of the owner's PC")
    ask.add_argument("--send", metavar="WHAT ONE SEES", help="puts the checked request into the PC's row")
    usage = ask.error
    ask = ask.parse_args()
    if ask.job == "" and not ask.game:
        return print(jobs.FORM)
    if not ask.game or ask.job == "" or ask.send is not None and not (ask.job and ask.send.strip()):
        usage("a game's folder, and with --send the --job and what its stills show")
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
    # Two may run at once, also of one game.
    global CACHE
    CACHE = os.path.join(CACHE, f"run-{os.getpid()}")
    if not os.environ.get("WATCH_KEEP"):
        atexit.register(shutil.rmtree, CACHE, ignore_errors=True)
    os.makedirs(CACHE)
    if ask.six is not None:
        return six(ask, game)
    if ask.job:
        return ask_the_pc(ask, game, play)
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
        sys.exit("the player's side didn't run:\n" + ran_not(said))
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
    # Looked for here, since it takes the project's folder 7 seconds to say, and only a film has sound.
    heard = with_sound(record, film, glob.glob(SOUNDS) if ask.sounds is None else ask.sounds)
    for one in tell(record, film, said, ask.seconds, heard, faults_in(record, folder)):
        print("  " + one)
    print(f"{film}.mp4, .jpg and .txt")


if __name__ == "__main__":
    main()
