-- Reads a place with luau-roblox on Zune, with its upgrades of old properties on, and writes it
-- back; prints the read and write times in ms and the number of Instances. Run by
-- research/bench/places.sh, beside a .luaurc that names luau-roblox's src as @roblox.
local roblox = require("@roblox")
roblox.manager.applyPatches()

local data = zune.fs.readFile(zune.process.args[2])
local t0 = os.clock()
local game = roblox.deserializePlace(data)
local t1 = os.clock()
local out = roblox.serializePlace(game)
local t2 = os.clock()
zune.fs.writeFile(zune.process.args[3], out)
print(string.format("%.0f\t%.0f\t%d", (t1 - t0) * 1000, (t2 - t1) * 1000, #game:GetDescendants()))
