--!strict
-- SignalPlus 3.7.2: game 21's `gathered`, typed as far as its `Signal<Parameters...>` type goes.
-- events-checks.py makes two slips in copies.
local Packages = game:GetService("ReplicatedStorage").Packages
local SignalPlus = require(Packages.SignalPlus)

local gathered: SignalPlus.Signal<Model, Part, number> = SignalPlus()
local total = 0

gathered:Connect(function(bee, flower, nectar)
	total += nectar
end)

gathered:Fire(Instance.new("Model"), Instance.new("Part"), 5)
