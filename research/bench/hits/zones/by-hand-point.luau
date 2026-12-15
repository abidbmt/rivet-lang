-- By hand, the root in the box: each Heartbeat, each body's root point in the part's own space,
-- inside its half size. The cheap way games write it.
return function(world, Packages)
	local RunService = game:GetService("RunService")
	return {
		watch = function(part, bodies, came, went)
			local inside = {}
			local connection = RunService.Heartbeat:Connect(function()
				local cframe, half = part.CFrame, part.Size / 2
				for _, body in bodies do
					local root = body:FindFirstChild("HumanoidRootPart")
					local now = false
					if root then
						local p = cframe:PointToObjectSpace(root.Position)
						now = math.abs(p.X) <= half.X and math.abs(p.Y) <= half.Y and math.abs(p.Z) <= half.Z
					end
					if now and not inside[body] then
						inside[body] = true
						came(body)
					elseif not now and inside[body] then
						inside[body] = nil
						went(body)
					end
				end
			end)
			return function()
				connection:Disconnect()
			end
		end,
	}
end
