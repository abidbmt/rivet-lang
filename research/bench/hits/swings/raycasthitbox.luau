-- RaycastHitbox 4.01 (Swordphin123's, as @rbxts/raycast-hitbox holds it: Mixu78/RaycastHitboxTypings,
-- ISC), as its quick start: `RaycastHitbox.new(sword)` finds the DmgPoint attachments, the
-- swinger left out by its RaycastParams, `OnHit` gives each humanoid once a swing, `HitStart` and
-- `HitStop`. The typings package hands it as `default`, for roblox-ts.
return function(world, Packages)
	local RaycastHitbox = require(Packages.RaycastHitbox).default
	return {
		swing = function(blade, swinger, hit)
			local hitbox = RaycastHitbox.new(blade.Parent)
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = { swinger }
			hitbox.RaycastParams = params
			hitbox.OnHit:Connect(function(part, humanoid)
				if humanoid then
					hit(humanoid.Parent)
				end
			end)
			return {
				start = function()
					hitbox:HitStart()
				end,
				stop = function()
					hitbox:HitStop()
				end,
			}
		end,
	}
end
