#!/usr/bin/env python3
"""How long a game's own code takes in each frame, on the server and beside a player, without Studio or anybody's computer.

    python3 tools/timed.py examples/farm                  # plays itself as in the real app (watch/plays/)
    python3 tools/timed.py examples/farm --out farm.png   # and draws every frame as a bar

The game runs on Rivet's stand-in with one player. The time of its own code is taken from the clock. What it asks of the
engine is counted by name and gets the price that Roblox took for it (`watch/asked.tsv`, from `watch/asked.luau` on a real
server), and this machine's speed is set against the real server's, by the same piece of work on both.

From both comes how many pictures a second the owner's PC shows at most: the engine's own part of a frame (physics,
animation, sending) is taken as the same for each game, and what the graphics card needs says `watch.py --six`. A stutter
from our own code shows here, with its line. One that the engine makes, as when a picture loads, shows only in the app.
"""
import argparse, atexit, collections, concurrent.futures, os, re, shutil, sys

import watch

HERE = os.path.dirname(os.path.abspath(__file__))
# What the piece of work in `watch/timed.luau` takes at its shortest, in ms, on the machine that is meant: a Roblox server
# that was fast (another took 3.11). With it the guess for the owner's PC came out best (29 December 2026).
MEANT = 2.76
# What was never priced and isn't a value that is set, in microseconds.
UNKNOWN = 0.3
# What else the main thread does in a frame of the app, and the least that a frame takes there, at 240 a second, in ms. With
# these two, and with what the graphics card was guessed to take (`watch/look.py`), 79 views and plays of seven games were
# 4.5 % off in the mean. Each game was guessed from the others; the farm was the furthest, 11 % (29 December 2026).
ENGINE, LIMIT = 1.6, 1000 / 240
# From how long on a frame of our scripts can be felt, in ms.
FELT = 6.0


def prices():
    """What Roblox takes for each thing asked, in ms, as on the machine that is meant."""
    with open(os.path.join(HERE, "watch/asked.tsv")) as f:
        of = {name: float(cost) / 1000 for name, cost in (line.rstrip("\n").split("\t") for line in f)}
    there = MEANT / of.pop("a piece of work")
    return {name: cost * there for name, cost in of.items()}


def price(of, name):
    """Of one thing asked. A value that was never priced costs as much as another does."""
    return of.get(name) or of.get(re.match("=*", name)[0] + "a value", UNKNOWN / 1000)


class Frame:
    def __init__(self, own, asked):
        self.own, self.asked, self.at = own, asked, {}

    @property
    def ms(self):
        return self.own + sum(self.asked.values())


def read(record):
    """Each side's frames by their number, and from which frame on the play does what."""
    of, speed = prices(), 1.0
    sides, does = collections.defaultdict(dict), []
    for line in open(record):
        word = line.rstrip("\n").split("\t")
        if word[0] == "m":
            speed = MEANT / float(word[2])
        elif word[0] == "d":
            does.append((int(word[1]), word[2] if word[2] != "nil" else ""))
        elif word[0] == "f":
            asked = {}
            for one in filter(None, word[4].split(",")):
                name, _, many = one.rpartition(" ")
                asked[name] = int(many) * price(of, name)
            sides[word[2]][int(word[1])] = Frame(float(word[3]) * speed, asked)
        elif word[0] == "w" and int(word[1]) in sides[word[2]]:
            for one in filter(None, word[3].split(",")):
                place, _, ms = one.rpartition(" ")
                at = sides[word[2]][int(word[1])].at
                at[place] = at.get(place, 0) + float(ms) * speed  # a function may be there many times over
    return sides, does


def parts(frames, does, until):
    """The frames of each thing the play did, by its name."""
    out = {}
    for (since, what), (then, _) in zip(does, [*does[1:], (until, "")]):
        if some := {n: frames[n] for n in range(since, then) if n in frames}:
            out[what] = some
    return out


def play(game, seconds, cache):
    name, watch.CACHE = os.path.basename(game), cache
    os.makedirs(watch.CACHE, exist_ok=True)
    folder = watch.copy_of(game, None, seconds)
    played = "".join(open(os.path.join(watch.HERE, "plays", f"{one}.rivet")).read() + "\n" for one in (name, "play"))
    with open(os.path.join(folder, "app_plays.rivet"), "w") as f:
        f.write(played + '\nclient {\n    spawn {\n        await task.wait(12)\n        doing("stands still")\n        await task.wait(4)\n        workspace.SetAttribute("Play", true)\n    }\n}\n')
    record = folder + ".timed"
    os.environ["WATCH_BY"] = "timed.luau"
    said = watch.play_it(folder, record)
    if not os.path.exists(record) or os.path.getsize(record) == 0:
        sys.exit("the game didn't run:\n" + said[-3000:])
    lines = dict(re.findall(r"line (\./\w+\.luau \d+) = (.*): here", said))
    return record, {place.replace(" ", ":"): line for place, line in lines.items()}


def twice(game, seconds):
    """Two plays at the same time are the same to the last frame. So what took longer in one of them is this machine's own."""
    with concurrent.futures.ProcessPoolExecutor(2) as pool:
        (one, lines), (other, _) = pool.map(play, [game] * 2, [seconds] * 2, [f"{watch.CACHE}/{n}" for n in (1, 2)])
    (sides, does), (again, _) = read(one), read(other)
    for side, frames in sides.items():
        del frames[max(frames)]  # the test ends in it, with all that comes then
        for n, frame in frames.items():
            if (more := again[side].get(n)) and more.own < frame.own:
                frames[n] = more
    return sides, does, lines


def named(place, lines):
    """`./client.luau:10186 Body_paint` in the game's own words: `soldier.rivet:88 Body_paint`."""
    where, _, called = place.partition(" ")
    where = lines.get(where, where)
    return "Rivet's own code" if "Rivet's own" in where else f"{where} {called}".strip()


def most(frames, of, count, least=0.02):
    """What took the longest in all of these frames together, in ms a frame."""
    total = collections.Counter()
    for frame in frames:
        for name, ms in of(frame):
            total[name] += ms / len(frames)
    return [f"{name} {ms:.2f}" for name, ms in total.most_common(count) if ms >= least]


def stutters(frames):
    """Those that took far longer than the 60 around them, and at least so long that somebody could feel it."""
    ms = [f.ms for f in frames.values()]
    for k, (n, frame) in enumerate(frames.items()):
        around = sorted(ms[max(k - 30, 0) : k + 31])
        if frame.ms > max(2.5 * around[len(around) // 2], FELT):
            yield n, frame


def show(sides, does, lines):
    in_words = lambda frame: ((named(place, lines), ms) for place, ms in frame.at.items())  # noqa: E731
    for side, frames in sides.items():
        print("The server" if side == "the server" else "Beside the player")
        shown = parts(frames, does, max(frames) + 1)
        for what, some in shown.items():
            ms = sorted(f.ms for f in some.values())
            mean = sum(ms) / len(ms)
            rate = "" if side == "the server" else f", so at most {1000 / max(mean + ENGINE, LIMIT):.0f} pictures a second on the owner's PC"
            print(f"  {what}: {mean:.2f} ms a frame, {sum(f.own for f in some.values()) / len(ms):.2f} of it in our own code; "
                  f"99 of 100 under {ms[int(len(ms) * 0.99)]:.1f}, the longest {ms[-1]:.1f}{rate}")
        all_ = [f for some in shown.values() for f in some.values()]
        print("  longest in: " + ", ".join(most(all_, in_words, 10)))
        print("  asked of the engine: " + ", ".join(most(all_, lambda f: f.asked.items(), 6, 0.005)))
        for what, some in shown.items():
            for n, frame in list(stutters(some))[:4]:
                print(f"  a stutter, {what}, second {n / 60:.1f}: {frame.ms:.1f} ms, most in {', '.join(most([frame], in_words, 2))}")


def draw(sides, does, lines, out):
    """A strip for each thing that the play does: a bar for each frame beside the player, as high as our scripts took."""
    from PIL import Image, ImageDraw, ImageFont

    frames = next(f for side, f in sides.items() if side != "the server")
    strips = parts(frames, does, max(frames) + 1)
    wide, high, left, top = 1600, 170, 90, 34
    picture = Image.new("RGB", (wide, high * len(strips) + 40), "white")
    pen, font = ImageDraw.Draw(picture), lambda size: ImageFont.load_default(size)
    for k, (what, some) in enumerate(strips.items()):
        ms, felt, y0 = [f.ms for f in some.values()], dict(stutters(some)), k * high + high - 8
        tall = max(10.0, max(ms) * 1.05)
        up = lambda v: y0 - v / tall * (high - top - 12)  # noqa: E731,B023
        pen.text((left, k * high + 8), f"{what}: {sum(ms) / len(ms):.1f} ms a frame, longest {max(ms):.1f} ms, "
                 f"{len(felt)} {'stutter' if len(felt) == 1 else 'stutters'}", fill="#222222", font=font(18))
        for line in (4, 8, 16):
            if line < tall:
                pen.line((left, up(line), wide - 10, up(line)), fill="#d8d8d8")
                pen.text((30, up(line) - 9), f"{line} ms", fill="#777777", font=font(15))
        each = (wide - left - 10) / len(ms)
        for i, (n, frame) in enumerate(some.items()):
            pen.rectangle((left + i * each, up(frame.ms), max(left + (i + 1) * each - 1, left + i * each), y0),
                          fill="#d1495b" if n in felt else "#3b73a8")
        for n, frame in list(felt.items())[:3]:
            x = left + list(some).index(n) * each
            most_in = ", ".join(most([frame], lambda f: ((named(p, lines), m) for p, m in f.at.items()), 1))
            pen.text((min(x + 6, wide - 380), up(frame.ms) + 2), most_in[:46], fill="#a63446", font=font(14))
    pen.text((left, high * len(strips) + 10), "Each bar is one frame, as high as our own scripts beside the player took. Red: a stutter, with "
             "the code that took the longest. The engine's own part and the graphics card come on top.", fill="#777777", font=font(15))
    picture.save(out)
    print(out)


def main():
    ask = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ask.add_argument("game")
    ask.add_argument("--seconds", type=int, default=62)
    ask.add_argument("--out", help="a picture of every frame")
    ask = ask.parse_args()
    watch.CACHE = os.path.join(watch.CACHE, f"timed-{os.getpid()}")
    atexit.register(shutil.rmtree, watch.CACHE, ignore_errors=True)
    sides, does, lines = twice(os.path.abspath(ask.game), ask.seconds)
    if not does:
        sys.exit("the game never began to play itself")
    show(sides, does, lines)
    if ask.out:
        draw(sides, does, lines, ask.out)


if __name__ == "__main__":
    main()
