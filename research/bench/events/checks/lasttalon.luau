--!strict
-- LastTalon's signal: game 21's `gathered`, typed as far as its types go: a callback takes
-- `...unknown`.
-- events-checks.py makes two slips in copies.
local Packages = game:GetService("ReplicatedStorage").Packages
local Signal = require(Packages.LastTalon.Signal)

local gathered = Signal.new()
local total = 0

gathered:Connect(function(bee, flower, nectar)
	total += nectar
end)

gathered:Fire(Instance.new("Model"), Instance.new("Part"), 5)
