-- ShapecastHitbox (TeamSwordphin/ShapecastHitbox, MIT; OphidieDev's is the same with roblox-ts
-- types), the successor to RaycastHitbox: `ShapecastHitbox.new(sword, params)` finds the DmgPoint
-- attachments, `OnHit` gives each RaycastResult, walked up to its body here, `HitStart` and
-- `HitStop`. It steps on PostSimulation (frames.luau).
return function(world, Packages)
	local ShapecastHitbox = require(Packages.ShapecastHitbox)
	return {
		swing = function(blade, swinger, hit)
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = { swinger }
			local hitbox = ShapecastHitbox.new(blade.Parent, params)
			hitbox:OnHit(function(result)
				local body = result.Instance:FindFirstAncestorOfClass("Model")
				if body and body:FindFirstChildOfClass("Humanoid") then
					hit(body)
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
