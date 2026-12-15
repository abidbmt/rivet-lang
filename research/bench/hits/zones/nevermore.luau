-- Nevermore's PartTouchingCalculator (Quenty/NevermoreEngine, MIT): each Heartbeat,
-- `GetTouching(part)` (a clone of the part, 2 studs bigger, asked GetTouchingParts) and
-- `GetTouchingHumanoids`, each humanoid's character a body in it.
return function(world, Packages)
	local require = require(Packages.Nevermore.loader).load(Packages.Nevermore.loader)
	local PartTouchingCalculator = require("PartTouchingCalculator")
	local RunService = game:GetService("RunService")
	return {
		watch = function(part, bodies, came, went)
			local calculator = PartTouchingCalculator.new()
			local inside = {}
			local connection = RunService.Heartbeat:Connect(function()
				local now = {}
				for _, data in calculator:GetTouchingHumanoids(calculator:GetTouching(part)) do
					local body = data.Humanoid.Parent
					if body then
						now[body] = true
					end
				end
				for body in now do
					if not inside[body] then
						came(body)
					end
				end
				for body in inside do
					if not now[body] then
						went(body)
					end
				end
				inside = now
			end)
			return function()
				connection:Disconnect()
			end
		end,
	}
end
