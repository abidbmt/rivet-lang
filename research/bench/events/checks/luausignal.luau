--!strict
-- LuauSignal: game 21's `gathered`, typed as far as its `Identity<T...>` type goes.
-- events-checks.py makes two slips in copies.
local Packages = game:GetService("ReplicatedStorage").Packages
local signal = require(Packages.LuauSignal)

local gathered: signal.Identity<Model, Part, number> = signal()
local total = 0

gathered:connect(function(bee, flower, nectar)
	total += nectar
end)

gathered:fire(Instance.new("Model"), Instance.new("Part"), 5)
