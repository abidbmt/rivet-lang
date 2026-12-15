-- Lunox Hitbox System (LunarDevloper, MIT), as its README: an ObjectValue SimulatedHitBoxFolder
-- inside the module, a "Box" hitbox the blade's size attached to the blade, humanoids only, its
-- own Touched (GetPartBoundsInBox on Heartbeat), each part and body once a swing
-- (`StartHitBox(true)`), `EndHitBox` after. A new hitbox each swing, since `EndHitBox` ends it.
return function(world, Packages)
	local folder = Instance.new("Folder")
	folder.Name = "HitboxDebugFolder"
	folder.Parent = workspace
	local value = Instance.new("ObjectValue")
	value.Name = "SimulatedHitBoxFolder"
	value.Value = folder
	value.Parent = Packages.Lunox
	local Lunox = require(Packages.Lunox)
	return {
		swing = function(blade, swinger, hit)
			local hitbox
			return {
				start = function()
					local params = OverlapParams.new()
					params.FilterType = Enum.RaycastFilterType.Exclude
					params.FilterDescendantsInstances = { swinger }
					hitbox = Lunox.new("Box", blade.Size, blade.CFrame, 0, true, params)
					hitbox:AttachInstance(blade)
					hitbox.Touched:Connect(function(humanoid, body)
						if body then
							hit(body)
						end
					end)
					hitbox:StartHitBox(true)
				end,
				stop = function()
					if hitbox then
						hitbox:EndHitBox()
					end
				end,
			}
		end,
	}
end
