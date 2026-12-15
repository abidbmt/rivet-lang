-- EgoMoose's RotatedRegion3 (GJK), as OverHash/Roblox-TS-Libraries holds it (@rbxts/rotated-region3, ISC): a region from the part; each Heartbeat its parts found with
-- FindPartsInRegion3WithWhiteList over the bodies, each walked up to its body.
return function(world, Packages)
	local RotatedRegion3 = require(Packages.RotatedRegion3)
	local RunService = game:GetService("RunService")
	return {
		watch = function(part, bodies, came, went)
			local inside = {}
			local connection = RunService.Heartbeat:Connect(function()
				local region = RotatedRegion3.FromPart(part)
				local now = {}
				for _, hit in region:FindPartsInRegion3WithWhiteList(bodies) do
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
