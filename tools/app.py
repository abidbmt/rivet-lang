#!/usr/bin/env python3
"""How fast each game runs in the real Roblox app, and how its six views look there.

    python3 tools/app.py build <out folder> [farm crypt ...]     a place of each, which turns its own camera to the views
                                                                 of the game's pictures.txt, then plays itself as
                                                                 watch/plays/ says, and measures both
    python3 tools/app.py build <out folder> --more [farm ...]    the same, and after the six views each game is overloaded:
                                                                 loose crates, soldiers, meshes, sounds, lights, smoke
    python3 tools/app.py go <out folder>                         puts them one after the other into the private place, the
                                                                 next as soon as one was measured, and writes numbers.json
    python3 tools/app.py say <out folder or output.txt ...>      the numbers as a table; also from what Studio's output said
    python3 tools/app.py cost <off.txt,off.txt> <on.txt,on.txt>  what a setting costs each game: rounds without it beside
                                                                 rounds with it, and how far two rounds alike lie apart
    python3 tools/app.py graph <folder or output.txt> <game> <out.png>
                                                                 every frame of a game while it played itself, one after the
                                                                 other, and those that anybody would feel as a stutter;
                                                                 `all` in place of a game lays all of them below each other

Whoever sits at the app opens the private place once and takes a picture of the window at each `PICTURE NOW`, and one of
the table at the end of each game. Nobody presses a key. A line in the app's own log that begins with `Failed to load` means
that players see something else than Studio shows: the numbers of that game don't count until it is gone. The places are
`$RIVET_SCRATCH_PLACE_ID`'s, or the one named `scratch` in tools/roblox-test-place.json: private, and never a game that
anybody else plays.

**It starts Roblox with the owner's account, so it waits for their yes, each time.**
"""
import concurrent.futures
import datetime
import importlib.util
import json
import os
import shutil
import subprocess
import sys
import time

TOOLS = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(TOOLS)
sys.path[:0] = [TOOLS, os.path.join(TOOLS, "watch")]
import job as jobs  # noqa: E402
import places  # noqa: E402

spec = importlib.util.spec_from_file_location("roblox_run", os.path.join(TOOLS, "roblox-run.py"))
cloud = importlib.util.module_from_spec(spec)
spec.loader.exec_module(cloud)

HERE = os.path.join(TOOLS, "watch")
# How long a game may take from when it lies in the place until its numbers are there.
PATIENCE = 1500


# What a game is overloaded with after its views (`--more`), in steps. The normal game stands beside it: one that slows
# down here only shows where it breaks.
MORE = {"crates": [250, 1000, 2500], "meshes": [2000, 8000, 25000], "sounds": [200, 800], "lights": [20, 80, 240],
        "smoke": [20, 80, 240]}
# What only one game can have more of: its own lines, which hear of it by an attribute.
OF_ITS_OWN = {"farm": ({"soldiers": [40, 100, 200]}, """
use numbers.{numbers}

on workspace.GetAttributeChangedSignal("Soldiers") {
    numbers.fighting.a_side = math.round(((workspace.GetAttribute("Soldiers") as? number) ?? 16) / 2)
}
""")}


def ids():
    with open(os.path.join(TOOLS, "roblox-test-place.json")) as f:
        known = json.load(f)
    return known["universe"], int(os.environ.get("RIVET_SCRATCH_PLACE_ID") or known["scratch"])


def loads(name):
    """The steps of a game's overload, as Luau."""
    own = OF_ITS_OWN.get(name, ({}, ""))[0]
    return "{ " + ", ".join(f'{{ what = "{what}", counts = {{ {", ".join(map(str, counts))} }} }}'
                            for what, counts in {**own, **MORE}.items()) + " }"


def one(name, number, count, key, template, out, more):
    """A game's place, with the two scripts that measure it."""
    folder = os.path.join(places.CACHE, "app", name)
    shutil.rmtree(folder, ignore_errors=True)
    places.copy_game(os.path.join(ROOT, "examples", name), folder)
    six = jobs.Job.__new__(jobs.Job)
    six.stills, six.six_of, six.wrong = [], [], []
    six.read_six(name)
    if six.wrong:
        sys.exit("\n".join(six.wrong))
    before = (f"local GAME, NUMBER, ALL = {json.dumps(name)}, {number}, {count}\n"
              f"local SECONDS = {{ {', '.join(f'{s:g}' for s in six.stills)} }}\n"
              f"local PLAYS, MORE = true, {loads(name) if more else 'nil'}\n{six.eye}\n")
    for where, script, first in (("ReplicatedFirst/Measured.client.luau", "measured.client.luau", before),
                                 ("ServerScriptService/Measured.server.luau", "measured.server.luau", f"local KEY = {json.dumps(key)}\n")):
        path = os.path.join(folder, "place", where)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(os.path.join(HERE, script)) as f, open(path, "w") as to:
            to.write(first + f.read())
    played = "".join(open(os.path.join(HERE, "plays", f"{one}.rivet")).read() + "\n" for one in (name, "play"))
    with open(os.path.join(folder, "app_plays.rivet"), "w") as f:
        f.write(played)
    commit = places.run("git", "rev-parse", "--short", "HEAD").strip()
    with open(os.path.join(folder, "app_version.rivet"), "w") as f:
        f.write(f'{places.NO_BASEPLATE}workspace.SetAttribute("Version", "{name}-app-g{commit}")\n')
    if more and name in OF_ITS_OWN:
        with open(os.path.join(folder, "app_more.server.rivet"), "w") as f:
            f.write(OF_ITS_OWN[name][1].lstrip())
    places.place(os.environ.get("RIVET") or os.path.join(ROOT, "compiler/target/release/rivet"), folder, template, True)
    shutil.copyfile(os.path.join(folder, "build/place.rbxl"), os.path.join(out, f"{number}-{name}.rbxl"))


def build(out, names, more=False):
    os.makedirs(out, exist_ok=True)
    template = places.fresh_template()
    run = f"{datetime.datetime.now(datetime.timezone.utc):%m%d-%H%M}"
    plan = [{"game": name, "number": i, "key": f"{run} {name}", "place": f"{i}-{name}.rbxl"} for i, name in enumerate(names, 1)]
    with concurrent.futures.ThreadPoolExecutor(3) as pool:
        list(pool.map(lambda p: one(p["game"], p["number"], len(plan), p["key"], template, out, more), plan))
    with open(os.path.join(out, "plan.json"), "w") as f:
        json.dump(plan, f, indent=1)
    print("\n".join(os.path.join(out, p["place"]) for p in plan))


def lay(path):
    """Publishes a place file into the private place, and closes the servers that still run the one before."""
    universe, place = ids()
    with open(path, "rb") as f:
        answer = cloud.request("POST", f"{cloud.API}/universes/v1/{universe}/places/{place}/versions?versionType=Published",
                               f.read(), "application/octet-stream")
    cloud.request("POST", f"{cloud.API}/server-management/v1/universes/{universe}/restarts",
                  json.dumps({"places": {str(place): {"excludeCurrentVersion": True}}}).encode(), "application/json")
    return answer.get("versionNumber")


def private():
    """Whether nobody but the owner can enter: asked each time, since a place is made public with one click."""
    universe, _ = ids()
    return cloud.request("GET", f"{cloud.API}/cloud/v2/universes/{universe}").get("visibility") == "PRIVATE"


def written(key):
    """What the game's server wrote down, or None."""
    task = os.path.join(places.CACHE, "app", "read.luau")
    # A task prints 100,000 letters in one line and leaves out the rest, and a game's every frame is more than that.
    with open(task, "w") as f:
        f.write('local all = game:GetService("DataStoreService"):GetDataStore("measured in the app"):GetAsync('
                f'{json.dumps(key)})\nif all then\n\tfor at = 1, #all, 50000 do\n'
                '\t\tprint("MEASURED " .. string.sub(all, at, at + 49999) .. "|")\n\tend\nend\n')
    ran = subprocess.run([sys.executable, os.path.join(TOOLS, "roblox-run.py"), task], capture_output=True, text=True)
    pieces = [line.removeprefix("MEASURED ")[:-1] for line in ran.stdout.splitlines() if line.startswith("MEASURED ")]
    return json.loads("".join(pieces)) if pieces else None


def stored(store, keys):
    """What the place's server wrote under these names, as far as it is there without a gap. A task gives back four million
    letters, and prints far less."""
    task = os.path.join(places.CACHE, "app", "stored.luau")
    os.makedirs(os.path.dirname(task), exist_ok=True)
    with open(task, "w") as f:
        f.write(f'local store = game:GetService("DataStoreService"):GetDataStore({json.dumps(store)})\nlocal all, size = {{}}, 0\n'
                f'for _, key in {{ {", ".join(map(json.dumps, keys))} }} do\n\tlocal one = store:GetAsync(key)\n'
                '\tsize += if one then #one * 1.1 else 0\n\tif one == nil or size > 3500000 then\n\t\tbreak\n\tend\n'
                '\ttable.insert(all, one)\nend\nreturn all\n')
    ran = subprocess.run([sys.executable, os.path.join(TOOLS, "roblox-run.py"), task], capture_output=True, text=True)
    back = [line for line in ran.stdout.splitlines() if line.startswith("returned: ")]
    if not back:
        sys.exit(ran.stdout[-2000:] + ran.stderr[-2000:])
    return list((json.loads(back[-1].removeprefix("returned: ")) or [[]])[0])


def go(out):
    if not private():
        sys.exit("The place isn't private. Nothing was put there.")
    plan = json.load(open(os.path.join(out, "plan.json")))
    path = os.path.join(out, "numbers.json")
    numbers = json.load(open(path)) if os.path.exists(path) else {}
    for p in plan:
        if p["game"] in numbers:
            continue
        version = lay(os.path.join(out, p["place"]))
        print(f"{p['number']} of {len(plan)}: {p['game']} lies in the place, version {version}", flush=True)
        since = time.time()
        while (all_ := written(p["key"])) is None:
            if time.time() - since > PATIENCE:
                sys.exit(f"{p['game']} wasn't measured within {PATIENCE // 60} minutes.")
            time.sleep(20)
        numbers[p["game"]] = all_
        with open(path, "w") as f:
            json.dump(numbers, f, indent=1)
        print(f"   measured after {time.time() - since:.0f} s", flush=True)
    print("all measured", flush=True)


def heard(path):
    """The games that an output of Studio's tells of: {name: what `measured.server.luau` would have written down}."""
    games, last = {}, None
    for line in open(path, errors="replace"):
        what, brace, rest = line.partition("{")
        if "MEASURED" not in what or not brace:
            continue
        one, _ = json.JSONDecoder().raw_decode(brace + rest)
        if "MISSED" in what:
            last["missed"] = one["what"]
        elif "FRAMES" in what:
            last["frames"].setdefault(one["what"], []).append(one)
        elif "VIEW" in what:
            last["rows"].append(one)
        elif "PLAY" in what:
            last["plays"].append(one)
        elif "LOAD" in what:
            last["loads"].append(one)
        else:
            last = {"quality": one.get("set", {}).get("SavedQualityLevel", "?"), "studio": True, **one, "rows": [], "plays": [], "loads": [], "frames": {}}
            games[one["game"]] = last
    return games


def numbers_of(path):
    if os.path.isdir(path):
        return json.load(open(os.path.join(path, "numbers.json")))
    return heard(path)


def wrong_in(all_):
    """Why a game's numbers can't stand beside others."""
    out = []
    if (all_["wide"], all_["high"]) != (2560, 1440):
        out.append(f"the view was {all_['wide']:.0f} x {all_['high']:.0f}, not 2560 x 1440")
    if all_.get("sizes", 1) != 1:
        out.append(f"the view had {all_['sizes']:.0f} sizes while it was measured")
    if not (all_.get("server") or {}).get("new_sender", True):
        out.append("NextGenerationReplication wasn't at work")
    if len(all_["rows"]) != 6:
        out.append(f"{len(all_['rows'])} views instead of 6")
    if all_.get("missed"):
        out.append(f"while it played itself, this didn't happen: {all_['missed']}")
    out += [f"the camera was {r.get('slip', 0):.2f} studs off in {(1 - r['held']) * 100:.0f} % of view {r['view']}"
            for r in all_["rows"] if r["held"] <= 0.98]
    return out


def by_name(rows, name):
    """A server's row: a list's numbers become words on the way through JSON, or stay."""
    if isinstance(rows, list):
        return rows[name - 1] if isinstance(name, int) and name <= len(rows) else {}
    return (rows or {}).get(str(name), {})


def say(paths):
    for path in paths:
        for game, all_ in numbers_of(path).items():
            server = all_.get("server") or {}
            print(f"\n{all_['place']}, Roblox {all_['version']}{' in Studio' if all_['studio'] else ''}, "
                  f"{all_['wide']:.0f} x {all_['high']:.0f}, {all_['quality']}, loaded in {all_['loaded']:.0f} s")
            for one in wrong_in(all_):
                print(f"  NOT COUNTED: {one}")
            if "marked" in server:
                print(f"  machine code on the server: {'on' if server['marked'] < server['plain'] * 0.7 else 'OFF'}, "
                      f"a loop takes {server['marked']:.2f} ms with the mark and {server['plain']:.2f} without")
            print("view  frames/s  mean ms  95%   worst   cpu    gpu   draws  triangles  memory MB  server ms")
            for r in all_["rows"]:
                there = by_name(server.get("rows"), int(r["view"]))
                print(f"{r['view']:4}  {1000 / r['mean']:8.0f}  {r['mean']:7.2f}  {r['late']:4.1f}  {r['worst']:6.1f}  {r['cpu']:5.2f}  "
                      f"{r['gpu']:5.2f}  {r['draws']:5.0f}  {r['threes']:9.0f}  {r['memory']:9.0f}  {there.get('heartbeat', 0):9.2f}")
            for r in all_.get("plays") or []:
                there = by_name(server.get("loads"), f"plays: {r['what']}")
                print(f"{r['what']:<32} {r['mean']:6.2f} ms  {r['late']:5.1f}  {r['worst']:6.1f} after {r['worst_at']:.1f} s of {r['seconds']:.1f}   "
                      f"over 16.7 ms: {r['over_60']:.0f} of {r['frames']:.0f}, over 33: {r['over_30']:.0f}   server {there.get('heartbeat', 0):.2f} ms")
            for r in all_.get("loads") or []:
                there = by_name(server.get("loads"), f"{r['what']} {r['count']:.0f}")
                print(f"{r['count']:6.0f} {r['what']:<9} {r['mean']:7.2f} ms  {r['late']:5.1f}  {r['worst']:6.1f}   "
                      f"server {there.get('step', 0):6.1f} ms, physics {there.get('physics', 0):5.1f}")


def told(all_):
    """A game's numbers that are laid beside another round's: the middle over its views, and each load's."""
    rows, server = all_["rows"], all_.get("server") or {}
    mean = lambda name: sum(r[name] for r in rows) / len(rows)  # noqa: E731
    out = {"a frame, ms": mean("mean"), "95% of them, ms": mean("late"), "the worst, ms": max(r["worst"] for r in rows),
           "processor, ms": mean("cpu"), "graphics card, ms": mean("gpu"), "memory, MB": mean("memory"),
           "loading, s": all_["loaded"], "server's frame, ms": sum(by_name(server.get("rows"), int(r["view"])).get("heartbeat", 0) for r in rows) / len(rows)}
    if plays := all_.get("plays"):
        out["playing, ms"] = sum(r["mean"] * r["frames"] for r in plays) / sum(r["frames"] for r in plays)
        out["over 16.7 ms, %"] = 100 * sum(r["over_60"] for r in plays) / sum(r["frames"] for r in plays)
        out["over 33 ms, frames"] = sum(r["over_30"] for r in plays)
    for r in plays or []:
        out[r["what"] + ", ms"] = r["mean"]
        out[r["what"] + ", worst"] = r["worst"]
    for r in all_.get("loads") or []:
        out[f"{r['count']:.0f} {r['what']}, ms"] = r["mean"]
    return out


def cost(off, on):
    """Each number of each game without a setting and with it. It counts when the two lie farther apart than rounds alike."""
    sides = [[{g: told(a) for g, a in numbers_of(p).items() if not wrong_in(a)} for p in side] for side in (off, on)]
    for game in sides[0][0]:
        print(f"\n{game:<38} {'without':>9} {'with':>9} {'change':>8}   rounds alike differ by")
        for name in sides[0][0][game]:
            a, b = ([one[game][name] for one in side if name in one.get(game, {})] for side in sides)
            if not a or not b:
                continue
            was, now = sum(a) / len(a), sum(b) / len(b)
            apart = max(max(a) - min(a), max(b) - min(b))
            counts = abs(now - was) > 1.5 * apart and abs(now - was) > 0.02 * max(was, now)
            print(f"  {name:<36} {was:9.2f} {now:9.2f} {(now / was - 1) * 100 if was else 0:+7.0f}%   {apart:.2f}{'   <- ' + ('worse' if now > was else 'better') if counts else ''}")


# A frame that took so many times as long as the ones around it is felt as a stutter, even at 120 a second.
STUTTERS = 1.8


def stutters(ms):
    """Which frames of a list are felt: (number, ms), against the middle of the 60 around each."""
    out = []
    for i, one in enumerate(ms):
        around = sorted(ms[max(i - 30, 0) : i + 31])
        if one > STUTTERS * around[len(around) // 2]:
            out.append((i, one))
    return out


def beside(path, out):
    """All games below each other, each with every frame of the minute it played: from its shortest to its longest, a dot wide."""
    from PIL import Image, ImageDraw, ImageFont

    every = {name.split("-app-")[0]: [v / 100 for r in a["plays"] for v in r["each"]["ms"]] for name, a in numbers_of(path).items()}
    wide, high, left, right, tall = 1600, 118, 200, 230, 20.0
    picture = Image.new("RGB", (wide, high * len(every) + 78), "#fcfcfb")
    draw = ImageDraw.Draw(picture)
    font = lambda size: ImageFont.load_default(size)  # noqa: E731
    draw.text((20, 12), "Every frame while each game played itself, in milliseconds. Lower is better.", fill="#0b0b0b", font=font(22))
    for n, (game, ms) in enumerate(every.items()):
        y0 = 48 + n * high + high - 12
        up = lambda v: y0 - min(v, tall) / tall * (high - 24)  # noqa: E731,B023
        for line, said in ((1000 / 60, "60/s"), (1000 / 120, "120/s")):
            draw.line((left, up(line), wide - right, up(line)), fill="#e1e0d9")
            draw.text((left - 46, up(line) - 8), said, fill="#898781", font=font(14))
        columns, at, long = {}, 0.0, sum(ms)
        for one in ms:
            columns.setdefault(int(at / long * (wide - left - right)), []).append(one)
            at += one
        for x, some in columns.items():
            draw.line((left + x, up(max(some)), left + x, up(min(some))), fill="#86b6ef")
            middle = up(sum(some) / len(some))
            draw.line((left + x, middle - 1, left + x, middle + 1), fill="#184f95")
        draw.line((left, y0, wide - right, y0), fill="#c3c2b7")
        draw.text((20, y0 - 62), game, fill="#0b0b0b", font=font(22))
        draw.text((wide - right + 16, y0 - 74), f"{1000 * len(ms) / long:.0f} a second", fill="#0b0b0b", font=font(20))
        draw.text((wide - right + 16, y0 - 48), f"longest {max(ms):.1f} ms", fill="#52514e", font=font(17))
        draw.text((wide - right + 16, y0 - 26), f"{sum(v > 1000 / 60 for v in ms)} of {len(ms)} over 16.7 ms", fill="#52514e", font=font(15))
    draw.text((20, high * len(every) + 54), "Dark: the mean. Light: from the shortest to the longest frame at that moment.", fill="#52514e", font=font(15))
    picture.save(out)
    print(out)


def graph(path, game, out):
    """One strip for each thing the game did: a bar for each frame, as high as it took, and the graphics card's part of it."""
    from PIL import Image, ImageDraw, ImageFont

    all_ = next(a for name, a in numbers_of(path).items() if game in name)
    strips = {}
    for r in (r for r in [*all_["rows"], *all_["plays"]] if "each" in r):
        strips[r.get("what") or f"view {r['view']:.0f}"] = {name: [v / 100 for v in r["each"][name]] for name in ("ms", "gpu")}
    for what, some in all_.get("frames", {}).items():
        some.sort(key=lambda s: s["from"])
        strips[what] = {name: [v / 100 for s in some for v in s[name]] for name in ("ms", "gpu")}
    wide, high, left, top = 1600, 190, 90, 34
    picture = Image.new("RGB", (wide, high * len(strips) + 34), "white")
    draw = ImageDraw.Draw(picture)
    font = lambda size: ImageFont.load_default(size)  # noqa: E731
    for n, (what, of) in enumerate(strips.items()):
        ms, y0 = of["ms"], n * high + high - 10
        tall = max(25.0, max(ms) * 1.05)
        up = lambda v: y0 - v / tall * (high - top - 14)  # noqa: E731,B023
        long, felt = sum(ms), stutters(ms)
        draw.text((left, n * high + 8), f"{what}: {1000 * len(ms) / long:.0f} frames a second, longest {max(ms):.1f} ms, "
                  f"{len(felt)} {'stutter' if len(felt) == 1 else 'stutters'}", fill="#222222", font=font(18))
        for line in (8.33, 16.67, 33.33):
            if line < tall:
                draw.line((left, up(line), wide - 10, up(line)), fill="#d8d8d8")
                draw.text((6, up(line) - 9), f"{1000 / line:.0f}/s", fill="#777777", font=font(15))
        at, marked = 0.0, dict(felt)
        for i, one in enumerate(ms):
            a, b = (left + t / long * (wide - left - 10) for t in (at, at + one))
            draw.rectangle((a, up(one), max(b - 1, a), y0), fill="#d1495b" if i in marked else "#8fb8de")
            draw.rectangle((a, up(min(of["gpu"][i], one)), max(b - 1, a), y0), fill="#a63446" if i in marked else "#3b73a8")
            at += one
        draw.line((left, y0, wide - 10, y0), fill="#888888")
    draw.text((left, high * len(strips) + 6), "Each bar is a frame, as high as it took, so lower is better. Dark: the graphics card's part. "
              f"Red: a stutter, a frame that took {STUTTERS} times as long as those around it. The lines: what a frame may take at 60 and at 120 a second.", fill="#777777", font=font(15))
    picture.save(out)
    print(out)


if __name__ == "__main__":
    what, *rest = sys.argv[1:] or ["-h"]
    if what == "build" and rest:
        names = [r for r in rest[1:] if r != "--more"]
        build(rest[0], names or list(places.GAMES), "--more" in rest)
    elif what == "go" and len(rest) == 1:
        go(rest[0])
    elif what == "say" and rest:
        say(rest)
    elif what == "graph" and rest[1:2] == ["all"]:
        beside(rest[0], rest[2])
    elif what == "graph" and len(rest) == 3:
        graph(*rest)
    elif what == "cost" and len(rest) == 2:
        cost(*(side.split(",") for side in rest))
    else:
        sys.exit(__doc__)
