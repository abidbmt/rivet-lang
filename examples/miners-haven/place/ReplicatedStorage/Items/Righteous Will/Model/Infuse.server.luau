function tagHumanoid(humanoid, player)
	local creator_tag = Instance.new("ObjectValue")
	creator_tag.Value = player
	creator_tag.Name = "creator"
	creator_tag.Parent = humanoid
end

function untagHumanoid(humanoid)
	if humanoid ~= nil then
		local tag = humanoid:findFirstChild("creator")
		if tag ~= nil then
			tag.Parent = nil
		end
	end
end

local Debounce = true
script.Parent.Pad.Touched:connect(function(hit)
	if Debounce then
		local Human = hit.Parent:FindFirstChild("Humanoid")
		if Human and hit.Parent:FindFirstChild("Infusion") == nil then
			Debounce = false
			local tag = Instance.new("StringValue",hit.Parent)
			tag.Name = "Infusion"
			tag.Value = "Righteous Will"
			Human.WalkSpeed = Human.WalkSpeed + 12
			Human.JumpPower = Human.JumpPower + 25
			Human.MaxHealth = Human.MaxHealth + 50
			
			
--[[
				tag.Value = "Speed +9; Jump + 27"
			Human.WalkSpeed = Human.WalkSpeed + 9
			Human.JumpPower = Human.JumpPower + 27
--]]			
			
			script.Parent.Pad.Sound:Play()
			script.Parent.Pad.Boom.Enabled = true
			wait(0.1)
			script.Parent.Pad.Boom.Enabled = false
			wait(0.9)
			Debounce = true
		end
	end
end)