-- By hand, Roblox's query: each Heartbeat, GetPartBoundsInBox over the part's box with the bodies
-- included, and each part found walked up to its body. The way games write it since Touched.
return function(world, Packages)
	local RunService = game:GetService("RunService")
	return {
		watch = function(part, bodies, came, went)
			local params = OverlapParams.new()
			params.FilterType = Enum.RaycastFilterType.Include
			params.FilterDescendantsInstances = bodies
			local inside = {}
			local connection = RunService.Heartbeat:Connect(function()
				local now = {}
				for _, hit in workspace:GetPartBoundsInBox(part.CFrame, part.Size, params) do
					local body = hit:FindFirstAncestorOfClass("Model")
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
