--!strict
-- Javelin: game 21's `gathered`, typed as far as its types go: events are names.
-- events-checks.py makes two slips in copies.
local Packages = game:GetService("ReplicatedStorage").Packages
local Javelin = require(Packages.Javelin)

local hive = Javelin.new()
local total = 0

hive:On("gathered", function(bee, flower, nectar)
	total += nectar
end)

hive:Emit("gathered", Instance.new("Model"), Instance.new("Part"), 5)
