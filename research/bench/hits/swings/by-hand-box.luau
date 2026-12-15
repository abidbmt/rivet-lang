-- By hand, Roblox's query once: when the swing starts, GetPartBoundsInBox over a box in front of
-- the swinger (6 wide, 5 tall, 4 deep, 3 studs ahead), the swinger left out, each part found
-- walked up to a body with a Humanoid. The way most games write a punch or a sword.
return function(world, Packages)
	return {
		swing = function(blade, swinger, hit)
			return {
				start = function()
					local root = swinger:FindFirstChild("HumanoidRootPart") :: BasePart
					local params = OverlapParams.new()
					params.FilterType = Enum.RaycastFilterType.Exclude
					params.FilterDescendantsInstances = { swinger }
					local seen = {}
					for _, part in workspace:GetPartBoundsInBox(root.CFrame * CFrame.new(0, 0, -3), Vector3.new(6, 5, 4), params) do
						local body = part:FindFirstAncestorOfClass("Model")
						if body and not seen[body] and body:FindFirstChildOfClass("Humanoid") then
							seen[body] = true
							hit(body)
						end
					end
				end,
				stop = function() end,
			}
		end,
	}
end
