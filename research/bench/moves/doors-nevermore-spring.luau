-- Nevermore's Spring: a spring from 0 to 1 a door, critically damped, moved by hand on Heartbeat,
-- each door put between closed and open where its spring is. Its clock is the frames'.
local RunService = game:GetService("RunService")

return function(ctx)
	local Spring = require(ctx.Packages.Nevermore.spring.Shared.Spring)
	local now = 0
	local moving = {}
	RunService.Heartbeat:Connect(function(dt)
		now += dt
		for door, m in moving do
			local at = m.spring.Position
			door.CFrame = m.closed:Lerp(m.open, at)
			if math.abs(1 - at) < 1e-3 and math.abs(m.spring.Velocity) < 1e-3 then
				door.CFrame = m.open
				moving[door] = nil
			end
		end
	end)

	return function(doors, goals)
		for i, door in doors do
			local spring = Spring.new(0, function()
				return now
			end)
			spring.Damper = 1
			spring.Speed = 2 * math.pi
			spring.Target = 1
			moving[door] = { spring = spring, closed = door.CFrame, open = goals[i] }
		end
	end
end
