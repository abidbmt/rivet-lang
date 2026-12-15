local Owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
local Debounce = true
if Owner then
	script.Parent.Door.Touched:connect(function(hit)
		local Human = hit.Parent:FindFirstChild("Humanoid")
		if Human and Debounce then
			Debounce = false
			local Player = game.Players:GetPlayerFromCharacter(hit.Parent)
			if Player and Owner then
				if not (Player == Owner or Player:IsFriendsWith(Owner.userId)) then -- Completely incapacitate any imposters.
					Human.Health = 1
					local BodyParts = {"Left Leg","Right Leg","Left Arm","Right Arm"}
					for i,v in pairs(BodyParts) do
						local Part = Human.Parent:FindFirstChild(v) -- Reference Human instead of hit as hit may be nil
						if Part then
							Part:Destroy()
						end
					end
					Human.WalkSpeed = Human.WalkSpeed * 0.1
					script.Parent.Door.Hit:Play() 
				end
			end
			wait(0.1)
			Debounce = true
		end
	end)
end