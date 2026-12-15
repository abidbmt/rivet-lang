--!strict
-- AcidSignal: game 21's `gathered`, typed as far as its `Signal<A...>` type goes.
-- events-checks.py makes two slips in copies.
local Packages = game:GetService("ReplicatedStorage").Packages
local AcidSignal = require(Packages.AcidSignal)

local gathered: AcidSignal.Signal<Model, Part, number> = AcidSignal.new()
local total = 0

gathered:Connect(function(bee, flower, nectar)
	total += nectar
end)

gathered:Fire(Instance.new("Model"), Instance.new("Part"), 5)
