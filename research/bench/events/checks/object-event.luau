--!strict
-- object-event: game 21's `gathered`, typed as far as it has no types.
-- events-checks.py makes two slips in copies.
local Packages = game:GetService("ReplicatedStorage").Packages
local ObjectEvent = require(Packages.ObjectEvent)

local gathered = ObjectEvent.new()
local total = 0

gathered:Connect(function(bee, flower, nectar)
	total += nectar
end)

gathered:Fire(Instance.new("Model"), Instance.new("Part"), 5)
