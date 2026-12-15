-- By hand: each shot a table, stepped on Heartbeat by the exact fall (speed * dt + g * dt^2 / 2),
-- a ray from where it was to where it is with the shooter left out; 300 studs at most.
return function(world, Packages)
	local RunService = game:GetService("RunService")
	local shots = {}
	RunService.Heartbeat:Connect(function(dt)
		local i = 1
		while i <= #shots do
			local shot = shots[i]
			local fall = Vector3.new(0, -shot.gravity, 0)
			local step = shot.speed * dt + fall * (dt * dt / 2)
			local result = workspace:Raycast(shot.at, step, shot.params)
			shot.at += step
			shot.speed += fall * dt
			shot.left -= step.Magnitude
			if result or shot.left <= 0 then
				shots[i] = shots[#shots]
				shots[#shots] = nil
				if result then
					shot.landed(result.Instance, result.Position, world.body_of(result.Instance))
				else
					shot.landed(nil, shot.at, nil)
				end
			else
				i += 1
			end
		end
	end)
	return {
		fire = function(from, speed, gravity, shooter, landed)
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = { shooter }
			table.insert(shots, { at = from, speed = speed, gravity = gravity, left = 300, params = params, landed = landed })
		end,
		ends = function()
			table.clear(shots)
		end,
	}
end
