"""Writes the original server of Simple Roblox Game as one Luau program on the stand-in, to stdout: roblox.luau,
then each file of original/ unchanged inside a function that is given its `script`, then play.luau. The modules
CoinManager and GameLogic are ModuleScripts in ServerScriptService.Modules beside the stand-in's two; the two
server scripts run in the order the port runs them, GameLogic.server.lua first.

    python3 tests/ports/simple-game/assemble.py > /tmp/original.luau && luau /tmp/original.luau
"""
import pathlib
import sys

here = pathlib.Path(__file__).parent
original = here / "original"


def body(name):
    return f"function(script)\n{(original / name).read_text()}\nend"


out = [(here / "roblox.luau").read_text()]
out.append(f'module(Modules, "CoinManager", {body("CoinManager.lua")})')
out.append(f'module(Modules, "GameLogic", {body("GameLogic.lua")})')
for name in ["GameLogic.server.lua", "GlobalLeaderboard.server.lua"]:
    out.append(f'do\n\tlocal script = make("Script", "{name.removesuffix(".server.lua")}")\n'
               f'\tinstances[script].Parent = ServerScriptService\n\tlocal run = {body(name)}\n\trun(script)\nend')
out.append((here / "play.luau").read_text())
sys.stdout.write("\n".join(out))
