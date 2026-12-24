"""Runs the fight's behaviours on a real Roblox server: `rivet test --roblox` starts a server for each
test, and the place allows five a minute, so this puts them into a few tests.

  on_roblox.py [--perfect] [--cost] [--here]
      at 150 ms with 2% lost, or on a perfect network; --cost runs only what 200 fighters cost;
      --here runs the same on this machine"""
import os, re, shutil, subprocess, sys, tempfile

here = os.path.join(os.path.dirname(os.path.abspath(__file__)), "fight")
main = open(os.path.join(here, "main.rivet"), encoding="utf-8").read()
parts = re.split(r'^test\("(.*)"\) \{\n', main, flags=re.M)
helpers, tests, middle = parts[0], list(zip(parts[1::2], parts[2::2])), ""
calls, late = [], ""
for i, (name, body) in enumerate(tests):
    end = body.index("\n}\n") + 3
    body, rest = body[:end], body[end:]
    if name.startswith("what 200"):
        cost = f'test("{name}") {{\n{body}'
        continue
    if 'let cy = await join("Cy")' in body:
        late = f'test("{name}") {{\n{body}'
        middle += rest
        continue
    body, n = re.subn(r"    let (?:_|all) = Three\(.*\)\n    await task\.wait\(3\)\n", "", body)
    assert n == 1, name
    calls.append(f'    if all.ana.Name == "Ana" {{\n{body[:-2]}\n    print("ok {name}")\n    }}\n\n')
    middle += rest
joined = '    let all = Three(ana: await join("Ana"), bo: await join("Bo"), cy: await join("Cy"))\n    await task.wait(3)\n'
folder = tempfile.mkdtemp()
try:
    game = os.path.join(folder, "fight")
    shutil.copytree(here, game)
    with open(os.path.join(game, "main.rivet"), "w", encoding="utf-8") as f:
        some = [f'test("behaviours, part {at // 7 + 1}") {{\n{joined}{"".join(calls[at:at + 7])}}}\n\n' for at in range(0, len(calls), 7)]
        f.write(helpers + cost if "--cost" in sys.argv else helpers + middle + "\n" + "".join(some) + late)
    scene = open(os.path.join(game, "scene.rivet"), encoding="utf-8").read()
    if "--perfect" in sys.argv:
        assert "ping: 0.15, loss: 2" in scene
        scene = scene.replace("ping: 0.15, loss: 2", "ping: 0, loss: 0")
    if "--here" in sys.argv:
        scene = scene.replace("let REAL = game.PlaceId != 1", "let REAL = true")
    open(os.path.join(game, "scene.rivet"), "w", encoding="utf-8").write(scene)
    args = ["rivet", "test", game, "--verbose"] + ([] if "--here" in sys.argv else ["--roblox"])
    done = subprocess.run(args, capture_output=True, text=True)
    said = [l for l in (done.stdout + done.stderr).splitlines() if re.match(r"\s*(ok |FAIL|200 fighters:|15 steps|\d+ tests?:|main\.rivet:\d+: expect|stopped|left|right|.*error)", l) and "|" not in l]
    print("\n".join(said))
    sys.exit(done.returncode)
finally:
    shutil.rmtree(folder)
