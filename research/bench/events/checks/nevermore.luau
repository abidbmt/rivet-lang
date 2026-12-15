--!strict
-- Nevermore's Signal: game 21's `gathered`, typed as far as its `Signal<T...>` type goes; required
-- by path, for its types.
-- events-checks.py makes two slips in copies.
local Packages = game:GetService("ReplicatedStorage").Packages
local Signal = require(Packages.Nevermore.signal.Shared.Signal)

local gathered: Signal.Signal<Model, Part, number> = Signal.new()
local total = 0

gathered:Connect(function(bee, flower, nectar)
	total += nectar
end)

gathered:Fire(Instance.new("Model"), Instance.new("Part"), 5)
