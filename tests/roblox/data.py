#!/usr/bin/env python3
"""`rivet data` on real Roblox: a save the garden wrote, read back and changed.

    python3 tests/roblox/data.py

It runs `tests/roblox/run.py garden`, where a test player, 9101, plays game 5
and leaves with 7 coins and a pumpkin at (-8, 0, 0), saved in the test game's
`Garden` data store. Then `rivet data` reads that save back through "Rivet
publish check", a place of the same game, changes `coins`, and reads the
change. Last, a Luau task locks player 9102's save as a server does while a
player is in it, and `rivet data` must leave it alone; the task's key is taken
out after. Then `rivet data --studio` writes 9101's save in Studio's scope,
which leaves the live one as it was, and a task takes it out. Nothing but
those keys changes. Exits 1 if a check failed.
"""
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
PLACE = "126266032320624"
GARDEN = os.path.join(ROOT, "examples", "garden")
failed = 0


def check(what, ok, said=""):
    global failed
    if not ok:
        failed += 1
    print(("ok    " if ok else "FAIL  ") + what)
    if not ok and said:
        print(said)


def rivet(*args):
    out = subprocess.run(
        ["cargo", "run", "-q", "--", *args],
        cwd=os.path.join(ROOT, "compiler"), capture_output=True, text=True,
    )
    return out.returncode == 0, out.stdout + out.stderr


def task(script):
    path = "/tmp/rivet-data-task.luau"
    with open(path, "w") as f:
        f.write(script)
    out = subprocess.run(
        [sys.executable, os.path.join(ROOT, "tools", "roblox-run.py"), path],
        capture_output=True, text=True,
    )
    return out.returncode == 0, out.stdout + out.stderr


played = subprocess.run(
    [sys.executable, os.path.join(HERE, "run.py"), "garden"], capture_output=True, text=True,
)
check("the garden is played and saved", played.returncode == 0, played.stdout + played.stderr)

ok, said = rivet("data", GARDEN, PLACE, "Garden", "9101")
print(said)
check("rivet data reads the garden's save", ok and "-- player 9101's Garden, saved" in said, said)
check("its coins", "    coins: 7\n" in said, said)
check("its pumpkin where it was", "Plant(seed: .Pumpkin, spot: Vector3(-8, 0, 0)" in said, said)
check("not held: Dee left", "in a server" not in said, said)

ok, said = rivet("data", GARDEN, PLACE, "Garden", "9101", "coins", "=", "12")
check("a change is written", ok and "    coins: 12\n" in said, said)
ok, said = rivet("data", GARDEN, PLACE, "Garden", "9101")
check("and reads back", ok and "    coins: 12\n" in said and ".Pumpkin" in said, said)

ok, said = rivet("data", GARDEN, PLACE, "Garden", "9101", "coins", "=", "2.5")
check("a value of the wrong type is refused before any request", not ok and "`coins: int`" in said, said)

ok, said = task("""local store = game:GetService("DataStoreService"):GetDataStore("Garden")
store:UpdateAsync("player_9102", function(_, info)
	return { coins = 40 }, { 9102 }, { rivet_lock = "a-server" }
end)
print("locked")
""")
check("a server's lock is put on player 9102's save", ok and "locked" in said, said)
ok, said = rivet("data", GARDEN, PLACE, "Garden", "9102", "coins", "=", "1")
print(said)
check("a save a server holds is not changed", not ok and said.startswith("not changed: player 9102 is in a server")
      and "    coins: 40\n" in said, said)
ok, said = task("""game:GetService("DataStoreService"):GetDataStore("Garden"):RemoveAsync("player_9102")
print("removed")
""")
check("player 9102's save is taken out", ok and "removed" in said, said)
ok, said = rivet("data", GARDEN, PLACE, "Garden", "9102")
check("and has none", ok and "player 9102 has no saved Garden" in said, said)

# Studio's playtests keep their saves under the scope "studio", apart.
ok, said = rivet("data", GARDEN, PLACE, "Garden", "9101", "--studio")
check("Studio has no save of player 9101's", ok and "player 9101 has no saved Garden in Studio" in said, said)
ok, said = rivet("data", GARDEN, PLACE, "Garden", "9101", "coins", "=", "5", "--studio")
check("a change in Studio's is written", ok and "-- player 9101's Garden in Studio" in said
      and "    coins: 5\n" in said, said)
ok, said = rivet("data", GARDEN, PLACE, "Garden", "9101")
check("and the live save is as it was", ok and "    coins: 12\n" in said, said)
ok, said = task("""game:GetService("DataStoreService"):GetDataStore("Garden", "studio"):RemoveAsync("player_9101")
print("removed")
""")
check("Studio's save of player 9101 is taken out", ok and "removed" in said, said)

print("all passed" if failed == 0 else f"{failed} failed")
sys.exit(1 if failed else 0)
