--!strict
-- Wire: game 21's `gathered`, typed as far as its types go: a signal is a number, its values
-- `...any`.
-- events-checks.py makes two slips in copies.
local Packages = game:GetService("ReplicatedStorage").Packages
local Wire = require(Packages.Wire)

local gathered = Wire.signal()
local total = 0

Wire.connect(gathered, function(bee, flower, nectar)
	total += nectar
end)

Wire.fire(gathered, Instance.new("Model"), Instance.new("Part"), 5)
