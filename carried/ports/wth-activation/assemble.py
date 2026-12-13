"""Writes Welcome To Hell's activation as one Luau program on the stand-in, to stdout: roblox.luau, then each file
of original/ unchanged inside a function, as `require` finds it by the path the file names, then button.luau, the
game's side, and play.luau. Trove and t are the packages the original names (@rbxts/trove 1.3.0 and @rbxts/t
3.2.1, from npm), in original/packages/ unchanged; the kit's own packages/trove.luau and packages/t.luau only fetch
them from ReplicatedStorage, so `require` gives what they give: trove's module, and t's `.t`.

    python3 tests/ports/wth-activation/assemble.py > /tmp/original.luau && luau /tmp/original.luau
"""
import pathlib
import sys

here = pathlib.Path(__file__).parent
original = here / "original"

# The name each file is required by, and its file.
MODULES = {
    "packages/t": "packages/t.lua",
    "packages/trove": "packages/trove.lua",
    "types": None,  # types.luau holds only types: an empty table
    "attributes/Attribute": "attributes/Attribute.luau",
    "attributes/AttributeGroup": "attributes/AttributeGroup.luau",
    "attributes": "attributes/init.luau",
    "character": "character.luau",
    "touch": "touch.luau",
    "activation": "activation.luau",
}

out = [(here / "roblox.luau").read_text()]
out.append("""local script = {}
local modules, loaded = {}, {}
local function require(path)
\tlocal name = path:gsub("^@self/", "attributes/"):gsub("^%.%./", ""):gsub("^%./", "")
\tif loaded[name] == nil then
\t\tloaded[name] = modules[name]()
\t\tif name == "packages/t" then loaded[name] = loaded[name].t end
\tend
\treturn loaded[name]
end""")
for name, file in MODULES.items():
    if file is None:
        out.append(f'modules["{name}"] = function() return {{}} end')
    else:
        out.append(f'modules["{name}"] = function()\n{(original / file).read_text()}\nend')
out.append('local activation = require("activation")\nlocal trove = require("packages/trove")')
out.append("do\n" + (here / "button.luau").read_text() + "end")
out.append((here / "play.luau").read_text())
sys.stdout.write("\n".join(out))
