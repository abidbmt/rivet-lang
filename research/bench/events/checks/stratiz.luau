--!strict
-- stratiz's Signal 1.1.1: game 21's `gathered`, typed as far as its `Signal<T...>` type goes.
-- events-checks.py makes two slips in copies.
local Packages = game:GetService("ReplicatedStorage").Packages
local Signal = require(Packages.StratizSignal)

local gathered: Signal.Signal<Model, Part, number> = Signal.new()
local total = 0

gathered:Connect(function(bee, flower, nectar)
	total += nectar
end)

gathered:Fire(Instance.new("Model"), Instance.new("Part"), 5)
