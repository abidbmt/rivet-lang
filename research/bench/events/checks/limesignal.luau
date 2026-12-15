--!strict
-- LimeSignal 0.2.0: game 21's `gathered`, typed as far as its `Signal<T...>` type goes.
-- events-checks.py makes two slips in copies.
local Packages = game:GetService("ReplicatedStorage").Packages
local limesignal = require(Packages.Lime.src.lib)

local gathered: limesignal.Signal<Model, Part, number> = limesignal.Signal.new()
local total = 0

gathered:connect(function(bee, flower, nectar)
	total += nectar
end)

gathered:fire(Instance.new("Model"), Instance.new("Part"), 5)
