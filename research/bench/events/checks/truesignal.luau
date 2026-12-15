--!strict
-- TrueSignal 1.0.2: game 21's `gathered`, typed as far as it goes: it has no types.
-- events-checks.py makes two slips in copies.
local Packages = game:GetService("ReplicatedStorage").Packages
local TrueSignal = require(Packages.TrueSignal.TrueSignal)

local gathered = TrueSignal.new()
local total = 0

gathered:connect(function(bee, flower, nectar)
	total += nectar
end)

gathered:fire(Instance.new("Model"), Instance.new("Part"), 5)
