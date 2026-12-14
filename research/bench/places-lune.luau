-- Reads a place with Lune's roblox library and writes it back; prints the read and write times
-- in ms and the number of Instances. Run by research/bench/places.sh.
local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local data = fs.readFile(process.args[1])
local t0 = os.clock()
local game = roblox.deserializePlace(data)
local t1 = os.clock()
local out = roblox.serializePlace(game)
local t2 = os.clock()
fs.writeFile(process.args[2], out)
print(string.format("%.0f\t%.0f\t%d", (t1 - t0) * 1000, (t2 - t1) * 1000, #game:GetDescendants()))
