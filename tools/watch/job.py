"""A request to the owner's PC: what it has to say, and whether the same was asked before. `watch.py --job` reads it,
plays it here and lets it go out."""
import concurrent.futures, datetime, glob, hashlib, os, re

TOP = "/mnt/project-files"
MACHINE = f"{TOP}/rivet/overhaul/trials/play-machine"
EXAMPLES = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../examples")
THREADS = f"{TOP}/rivet/overhaul/briefs/threads.md"

FORM = '''A request is a file named <task>-<name>-<number>.md. It begins with these lines, and free text may follow them:

    # 91: are the farm's mended things right from close by

    For: Finish the farm's first corner
    Place: /mnt/project-files/rivet/overhaul/trials/farm-look/places/farm-things-5.rbxl
    Plays: nobody
    Camera: the game's
    From: "THING: bale"
    Film: 0 to 40 s
    Stills: 2, 5.5, 9, 12.5
    Question: does the basket in the yard have a woven floor?

For      the thread that reads the result: its title in overhaul/briefs/threads.md, or its id, `cmsg_...`. A result that
         nobody has taken up after an hour is listed under it, until somebody runs, in the project's folder,
         `python3 rivet/overhaul/trials/play-machine/unread.py --taken 91-farm-things-6 "<what came of it>"`.
Place    one place. If there is no such file yet, it is built from the game's folder.
Plays    `nobody`, `a program` (the game's folder holds it, or `--play` names it), or `the keys`, with the steps in a
         block of code below: `wait 0.5`, `down W`, `up W`, `press R`, `mouse click left`, `mouse down right`.
Camera   `the game's`, also when the test's own code moves it; `at 10 5 20 to 0 5 0`, in studs; or `on Truck from 0 6 20`,
         which goes with the thing of that name: to its right, up, and behind it. It looks at the thing's middle, which for a
         soldier is at his feet: `on soldier from 5 4 -8 up 4` looks 4 studs higher. `the six of farm` are the game's fixed
         pictures (`pictures.txt` in its folder); `watch.py examples/farm --six 1075` writes that request itself.
From     the words of the output at which second 0 is, for the film and for the keys. Without this line it is when the
         player joins. What a real computer loads takes longer than here, so let the test say when it begins. For a
         game with `rivet.loading`, a file `film.rivet` beside the others is enough:

             use rivet.loading.{loaded}

             client {
                 spawn {
                     await loaded()
                     print("SEEN")
                 }
             }
Film     from when to when, in seconds.
Stills   at which seconds. The check here draws them, and more up to six.
Question one line, one question. What else to look at goes into the text below.
         The run keeps itself, if the game has the key U (`rivet.here`): a question that comes later needs no new film.
         `python3 tools/here.py 91-farm-things-6 --at 12` opens second 12 of it here, `--eye` from anywhere.
Run      in place of Film, Camera and Stills when only numbers or the output are wanted: `Run: 0 to 80 s`. It doesn't keep
         itself, since keeping costs time.
Again    only for a place that was filmed already: why the film that is there doesn't answer.'''

FIELDS = ("For", "Place", "Plays", "Camera", "From", "Film", "Stills", "Question", "Run", "Again", "Checked")
LINE = re.compile(rf"^\**({'|'.join(FIELDS)}):\**[ \t]*(.*?)[ \t]*$", re.M)
NUMBER = r"-?\d+(?:\.\d+)?"
SPAN = re.compile(rf"({NUMBER}) to ({NUMBER}) s")
AT = re.compile(rf"at ({NUMBER}) ({NUMBER}) ({NUMBER}) to ({NUMBER}) ({NUMBER}) ({NUMBER})")
ON = re.compile(rf"on (.+?) from ({NUMBER}) ({NUMBER}) ({NUMBER})(?: up ({NUMBER}))?")

DIGITS = "Zero One Two Three Four Five Six Seven Eight Nine".split()
KEYS = {"Shift": "LeftShift", "Ctrl": "LeftControl", "Control": "LeftControl", "Alt": "LeftAlt", "Enter": "Return",
        "Esc": "Escape", **{str(n): name for n, name in enumerate(DIGITS)}}
BUTTONS = {"left": "MouseLeftButton", "right": "MouseRightButton", "middle": "MouseMiddleButton"}

# Where the camera of a request stands, here and on the PC: the same lines of Luau. `workspace` is the player's own.
EYE = """local function eye(workspace, CFrame, Vector3, now)
{}
end
"""
STANDS = "\treturn CFrame.lookAt(Vector3.new({}, {}, {}), Vector3.new({}, {}, {}))"
GOES = """	local thing = workspace:FindFirstChild("{}", true)
	if thing == nil then
		return nil
	end
	local at = if thing:IsA("Model") then thing:GetPivot() else thing.CFrame
	local ahead = Vector3.new(at.LookVector.X, 0, at.LookVector.Z)
	if math.abs(ahead.X) + math.abs(ahead.Z) < 0.01 then
		ahead = Vector3.new(0, 0, -1)
	end
	local from = CFrame.lookAt(at.Position, at.Position + ahead) * Vector3.new({}, {}, {})
	return CFrame.lookAt(from, at.Position + Vector3.new(0, {}, 0))"""
# Six cameras, one after the other: each stands from halfway between the picture before and its own. `false` leaves the
# camera to the game.
SIX = """	local at = 0
	for i, from in {{ {} }} do
		if now >= from then
			at = i
		end
	end
	return if at == 0 then false else ({{
{}
	}})[at]()"""
# The game may set its camera last in a frame, so this one stands after it, and again before the picture is drawn and as
# soon as anything moves it. Found on the PC on 25 December 2026: at step 2001 all twelve pictures of the farm showed the player's own view.
ON_THE_PC = """
## The camera, for the PC

A LocalScript in ReplicatedFirst, put there before play begins. Every five seconds its `CAMERA held` line in the output says
in how many frames the camera stood where it should: a picture counts only if that is all of them.

```lua
{}
local Run = game:GetService("RunService")
local want, camera, watch = nil, nil, nil
local frames, held, said = 0, 0, 0
-- Worked out again each time: a game moves its things while it draws, and what goes with one must not lag behind it.
local function look()
	return eye(workspace, CFrame, Vector3, time()) or nil
end
local function hold()
	want = look()
	if want and camera then
		if camera.CFrame ~= want then
			camera.CFrame = want
		end
		if camera.FieldOfView ~= 70 then
			camera.FieldOfView = 70
		end
	end
end
Run:BindToRenderStep("RivetFilm", 10000, function()
	if workspace.CurrentCamera ~= camera then
		camera = workspace.CurrentCamera
		if watch then
			watch:Disconnect()
		end
		watch = camera and camera.Changed:Connect(hold)
	end
	hold()
end)
Run.PreRender:Connect(hold)
Run.PreAnimation:Connect(function()
	want = look()
	if want and camera then
		frames += 1
		local at = camera.CFrame
		if (at.Position - want.Position).Magnitude < 0.05 and at.LookVector:Dot(want.LookVector) > 0.99999 then
			held += 1
		end
	end
	if frames > 0 and time() - said >= 5 then
		print(string.format("CAMERA held %d of %d frames until %.0f s", held, frames, time()))
		frames, held, said = 0, 0, time()
	end
end)
```
"""

KEEPS = """
## It keeps itself

In the copy of the place, before play begins:

```lua
workspace:SetAttribute("KeepsRun", true)
```

Bring the whole output of both sides as `{0}-output.txt`, each line with its time, and every line with `RIVET-HERE` whole: about 0.9 MB a minute. A later question to this run is answered from them: `python3 tools/here.py {0} --at 12`.
"""


class Job:
    def __init__(self, path, given=True):
        """`given`: somebody gets it. What is only drawn here is for nobody, and to look up whom takes up to a second."""
        self.given = given
        self.path = os.path.abspath(path)
        self.name = os.path.basename(path).removesuffix(".md")
        self.text = open(path, encoding="utf-8").read()
        self.fields = {}
        self.wrong = []
        for name, value in LINE.findall(self.text):
            if name in self.fields:
                self.wrong.append(f"`{name}:` stands there twice. One request asks one thing of one place.")
            self.fields[name] = value
        self.place = self.fields.get("Place", "").strip("`")
        self.question = self.fields.get("Question", "")
        self.starts = self.fields.get("From", "").strip("`").strip('"')
        self.runs = "Run" in self.fields
        self.steps, self.stills, self.eye, self.on = [], [], None, None
        # The words of each of a game's six pictures, when it asks for those.
        self.six_of = []
        # How far the camera is from the thing it goes with, in studs.
        self.far = 0.0
        self.since = self.until = 0.0
        self.read()

    def read(self):
        lacks = self.wrong.append
        if not re.fullmatch(r"\d+-[\w-]+-\d+", self.name):
            lacks(f"The file is called {self.name}.md, and has to be <task>-<name>-<number>.md.")
        six = self.fields.get("Camera", "").startswith("the six of ")
        needs = ["For", "Place", "Plays", "Question"] + (["Run"] if self.runs else ["Camera"] if six else ["Camera", "Film", "Stills"])
        if six and {"Film", "Stills", "From"} & set(self.fields):
            lacks("The six pictures say themselves when each is taken: no `Film:`, `Stills:` or `From:`.")
        for name in needs:
            if not self.fields.get(name):
                lacks(f"No `{name}:` line.")
        for name in ("Film", "Camera", "Stills"):
            if self.runs and name in self.fields:
                lacks(f"`Run:` is for numbers alone, and `{name}:` is there too.")
        if self.given and (said := self.fields.get("For")) and not known_thread(said):
            lacks(f"`For:` names no thread: {said!r} is no title in {THREADS}, and no id.")
        if self.place and not re.fullmatch(rf"{TOP}/\S+\.rbxlx?", self.place):
            lacks(f"`Place:` is one path under {TOP}/ that ends in .rbxl, and nothing else on its line.")
        if self.question and (self.question.count("?") != 1 or not self.question.endswith("?")):
            lacks("`Question:` is one question on one line, with one question mark at its end.")
        if "From" in self.fields and not self.starts:
            lacks("`From:` names no words of the output.")
        self.read_time()
        self.read_camera()
        self.read_plays()

    def read_time(self):
        name = "Run" if self.runs else "Film"
        said = self.fields.get(name)
        if not said:
            return
        span = SPAN.fullmatch(said)
        if not span or not 0 <= float(span[1]) < float(span[2]):
            self.wrong.append(f"`{name}:` says from when to when, as `{name}: 0 to 40 s`.")
            return
        self.since, self.until = float(span[1]), float(span[2])
        said = self.fields.get("Stills")
        if self.runs or not said:
            return
        numbers = re.split(r",\s*", said.removesuffix(" s"))
        if not all(re.fullmatch(NUMBER, n) for n in numbers):
            self.wrong.append("`Stills:` are seconds with commas between them, as `Stills: 2, 5.5, 9`.")
            return
        self.stills = sorted(set(map(float, numbers)))
        for at in self.stills:
            if not self.since <= at <= self.until:
                self.wrong.append(f"The still at {at:g} s is outside the film, {self.since:g} to {self.until:g} s.")

    def read_camera(self):
        said = self.fields.get("Camera")
        if not said or said == "the game's":
            return
        if said.startswith("the six of "):
            self.read_six(said.removeprefix("the six of "))
        elif at := AT.fullmatch(said):
            self.eye = EYE.format(self.stands(at))
        elif on := ON.fullmatch(said):
            self.on, self.far = on[1].strip("`\""), sum(float(v) ** 2 for v in on.group(2, 3, 4)) ** 0.5
            self.eye = EYE.format(self.goes(on))
        else:
            self.wrong.append("`Camera:` is `the game's`, `at 10 5 20 to 0 5 0`, `on Truck from 0 6 20` or "
                              "`the six of farm`.")

    def stands(self, at):
        if at.group(1, 2, 3) == at.group(4, 5, 6):
            self.wrong.append("The camera looks at the point where it stands.")
        return STANDS.format(*at.groups())

    def goes(self, on):
        name = on[1].strip("`\"")
        if '"' in name or "\\" in name or not any(map(float, on.group(2, 3, 4))):
            self.wrong.append("`Camera: on` takes a name, and a point that isn't the thing itself.")
        return GOES.format(name, *on.group(2, 3, 4), on[5] or 0)

    def read_six(self, game):
        """`pictures.txt` in a game's folder: a line each with its second, its camera, and what one sees there."""
        path = os.path.normpath(os.path.join(EXAMPLES, game, "pictures.txt"))
        if not os.path.exists(path):
            return self.wrong.append(f"No {path}.")
        cameras = []
        for line in open(path, encoding="utf-8"):
            if line.startswith("#") or not line.strip():
                continue
            parts = re.split(r"\s{2,}", line.strip(), maxsplit=2)
            if len(parts) != 3 or not re.fullmatch(NUMBER, parts[0]):
                self.wrong.append(f"{path}: `{line.strip()}` isn't a second, a camera and what one sees, with two spaces between them.")
                continue
            second, camera, sees = parts
            self.stills.append(float(second))
            self.six_of.append(sees)
            if at := AT.fullmatch(camera):
                cameras.append(self.stands(at))
            elif on := ON.fullmatch(camera):
                cameras.append(self.goes(on))
            elif camera == "the game's" and not any(c != "\treturn false" for c in cameras):
                cameras.append("\treturn false")
            else:
                self.wrong.append(f"{path}: `{camera}` is no camera, or a `the game's` that comes after others: "
                                  "the first ones are the game's, since ours change its field of view.")
        gaps = [b - a for a, b in zip(self.stills, self.stills[1:])]
        if len(self.stills) != 6 or min(gaps) < 4:
            self.wrong.append(f"{path} has {len(self.stills)} pictures. It takes six, in their order, 4 seconds apart or more.")
        begins = [0, *(b - gap / 2 for b, gap in zip(self.stills[1:], gaps))]
        ways = "\n".join(f"\t\tfunction()\n{camera}\n\t\tend," for camera in cameras)
        self.until = self.stills[-1] + 1 if self.stills else 0.0
        self.eye = EYE.format(SIX.format(", ".join(f"{b:g}" for b in begins), ways))

    def read_plays(self):
        said = self.fields.get("Plays")
        block = re.search(r"^```\w*\n(.*?)^```", self.text, re.M | re.S)
        if said not in (None, "", "nobody", "a program", "the keys"):
            self.wrong.append("`Plays:` is `nobody`, `a program` or `the keys`.")
        if said != "the keys":
            return
        if not block:
            self.wrong.append("`Plays: the keys`, and no block of code says which.")
            return
        for line in block[1].splitlines():
            for one in re.sub(r"\(.*|\s{2,}\S.*", "", line.strip()).split(","):
                if one.strip():
                    self.read_step(one.strip())
        ends = sum(value for verb, value in self.steps if verb == "wait")
        if self.until and ends > self.until:
            self.wrong.append(f"The keys go on until {ends:g} s, and the film ends at {self.until:g} s.")
        if not any(verb != "wait" for verb, _ in self.steps):
            self.wrong.append("The keys press nothing.")

    def read_step(self, said):
        if m := re.fullmatch(r"wait (\d+(?:\.\d+)?)", said):
            self.steps.append(("wait", float(m[1])))
        elif m := re.fullmatch(r"mouse (click|down|up) (left|right|middle)", said):
            self.steps.append(({"click": "press", "down": "hold", "up": "release"}[m[1]], BUTTONS[m[2]]))
        elif m := re.fullmatch(r"(press|down|up) (\w+)", said):
            key = KEYS.get(m[2], m[2][:1].upper() + m[2][1:])
            if key == "One":
                self.wrong.append("The 1 key can't be sent: Studio keeps it for itself.")
            self.steps.append(({"press": "press", "down": "hold", "up": "release"}[m[1]], key))
        else:
            self.wrong.append(f"No step `{said}`: there are wait, down, up, press, and mouse click, down and up.")

    def six(self):
        """The stills it asks for, and between them so many more that there are six."""
        out = list(self.stills)
        while len(out) < 6:
            edges = sorted({self.since, *out, self.until})
            a, b = max(zip(edges, edges[1:]), key=lambda two: two[1] - two[0])
            out.append(round((a + b) / 2, 1))
            if b - a < 0.4:
                break
        return sorted(set(out))


def known_thread(said):
    if re.fullmatch(r"cmsg_\w{20,}", said) or not os.path.exists(THREADS):
        return True
    with open(THREADS, encoding="utf-8") as f:
        titles = [line.split("|")[2] for line in f if line.count("|") >= 4]
    # A row may say after its title that the thread is done.
    return any(title.split(", done")[0].strip().lower() == said.strip("\"").lower() for title in titles)


def digest(path):
    sums = hashlib.sha256()
    with open(path, "rb") as f:
        while part := f.read(1 << 20):
            sums.update(part)
    return sums.hexdigest()[:8]


def digest_of(game):
    """What a game's folder is, without what was built from it."""
    sums = hashlib.sha256()
    for where, folders, files in os.walk(game):
        folders[:] = sorted(f for f in folders if f != "build")
        for file in sorted(files):
            path = os.path.join(where, file)
            sums.update(f"{os.path.relpath(path, game)} {digest(path)}\n".encode())
    return sums.hexdigest()


def results(name):
    """What the PC brought for a request, wherever it lies now."""
    found = [f for f in glob.glob(f"{MACHINE}/done/{name}/*") if not f.endswith(".md")]
    found += glob.glob(f"{TOP}/{name}-*") + glob.glob(f"{TOP}/rivet/overhaul/films/*/*/{name}*")
    # `farm-look-1` is no result of `farm-look`.
    return sorted(f for f in found if not re.match(r"-\d", os.path.basename(f)[len(name):]) or f.startswith(MACHINE))


def drew(files):
    """The first line of a result that says whether Roblox drew."""
    for file in files:
        if file.endswith(".txt"):
            with open(file, encoding="utf-8", errors="replace") as f:
                if said := re.search(r"^DREW: .*", f.read(4000), re.M):
                    return said[0]
    return None


def asked_before(job, build):
    """Every request for this place that waits, or whose results show this build of it: its name, its question, its
    results."""
    built = os.path.getmtime(job.place)

    def pages_in(folder):
        return [one.path for one in os.scandir(folder) if one.name.endswith(".md") and one.name not in ("README.md", job.name + ".md")]

    def same(page):
        with open(page, encoding="utf-8", errors="replace") as f:
            text = f.read()
        if job.place not in text:
            return None
        name = os.path.basename(page).removesuffix(".md")
        files = results(name)
        known = re.search(r"^Checked: .*\bplace ([0-9a-f]{8})\b", text, re.M)
        # The page may be older than its place, so the results' own time says which build they show.
        if files and (known[1] != build if known else min(map(os.path.getmtime, files)) < built):
            return None
        if not files and "/queue/" not in page:
            return None
        asked = re.search(r"^\**Questions?:\**\s*(.*)", text, re.M)
        return name, asked[1] if asked else "?", files

    # The project's folder is a network's, where each question takes a while.
    with concurrent.futures.ThreadPoolExecutor(48) as pool:
        folders = [f"{MACHINE}/queue", f"{MACHINE}/done", *(one.path for one in os.scandir(f"{MACHINE}/done") if one.is_dir())]
        pages = sorted(sum(pool.map(pages_in, folders), []))
        return [one for one in pool.map(same, pages) if one]


def refused(job, build):
    """Why it needn't go out: the film is there, or the request waits already."""
    if job.fields.get("Again"):
        return []
    out = []
    for name, asked, files in asked_before(job, build):
        line = drew(files)
        if not files:
            out.append(f"{name} waits, and is of the same place. It asks: {asked}")
        elif not (line and line.startswith("DREW: NO")):
            out.append(f"{name} has filmed this build already. It asked: {asked}\n"
                       + "\n".join(f"      {f}" for f in [*files[:8], *([line] if line else [])]))
    if out:
        out.append("Answer from what is there, or say in an `Again:` line why it doesn't answer.")
    return out


def send(job, build, sees, keeps=False):
    """Puts it into the PC's row, with what was seen here, the camera for the PC, and whether the run keeps itself."""
    to = f"{MACHINE}/queue/{job.name}.md"
    for there in (to, f"{MACHINE}/done/{job.name}", f"{MACHINE}/done/{job.name}.md"):
        if os.path.exists(there):
            return None, f"{there} is there already. Give yours the next number."
    now = datetime.datetime.now(datetime.timezone.utc)
    text = LINE.sub(lambda m: "" if m[1] == "Checked" else m[0], job.text).rstrip()
    said = f"Checked: {now.day} {now:%B %H:%M} UTC, without Studio, place {build}: {sees}"
    # After the last of its lines, so that they stay together.
    last = max(m.end() for m in LINE.finditer(text))
    with open(to, "w", encoding="utf-8") as f:
        f.write(text[:last] + "\n" + said + text[last:] + "\n" + (ON_THE_PC.format(job.eye) if job.eye else "")
                + (KEEPS.format(job.name) if keeps else ""))
    return to, None


def of_six(game, version):
    """The request for a build's six pictures, which are the same for every build of the game."""
    said = Job.__new__(Job)
    said.stills, said.six_of, said.wrong = [], [], []
    said.read_six(game)
    listed = "\n".join(f"{i}. at {at:g} s: {sees}" for i, (at, sees) in enumerate(zip(said.stills, said.six_of), 1))
    return f"""# 135: the six pictures of {game}-{version}

For: Check every place before play
Place: {TOP}/rivet/games/{game}-{version}.rbxl
Plays: nobody
Camera: the six of {game}
Question: do the six pictures show what the list says?
Again: every build gets the same six pictures, to lie beside the last build's.

No film, and no key or mouse. Normal Studio with its window open, never the headless one, which draws otherwise. Its view
2560 by 1440, as large as the owner's app (`anvil/app/app-3.md`, "Before every round"), graphics level 21, one player, no
delay, nothing saved, nothing published. It may run beside others. Say which Studio it was, and its version.

Six pictures of the whole view of the game, as sharp as the PC gives them, named `135-{game}-{version}-1.jpg` to `-6.jpg`.
The seconds count from when the player joined, as `time()` says on the client. Each camera stands from two seconds before
until two after, so take each picture as near to its second as you can. If the game is still dark at the first, say so.

{listed}
"""
