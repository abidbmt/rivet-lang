-- Two IntValues of minershaven.rbxl as the reader gives them to a script: a badge id and its
-- difficulty. Run by research/bench/places.sh, with Lune or with luau-roblox on Zune.
local data, roblox
if zune then
	roblox = require("@roblox")
	roblox.manager.applyPatches()
	data = zune.fs.readFile(zune.process.args[2])
else
	roblox = require("@lune/roblox")
	data = require("@lune/fs").readFile(require("@lune/process").args[1])
end
local game = roblox.deserializePlace(data)
local blitz = game:FindFirstChild("ReplicatedStorage"):FindFirstChild("Badges"):FindFirstChild("Blitz")
local difficulty = blitz:FindFirstChild("Difficulty")
local function show(v)
	return if type(v) == "buffer" then `a buffer, {buffer.len(v)} bytes, {buffer.readu32(v, 0)} {buffer.readu32(v, 4)}` else `{typeof(v)} {v}`
end
print(`Blitz: {show(blitz.Value)}; Difficulty: {show(difficulty.Value)}; the same value: {rawequal(blitz.Value, difficulty.Value)}`)
