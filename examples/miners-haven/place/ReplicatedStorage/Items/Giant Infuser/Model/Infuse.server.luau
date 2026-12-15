local Debounce = true
script.Parent.Pad.Touched:connect(function(hit)
	if Debounce then
		local Human = hit.Parent:FindFirstChild("Humanoid")
		if Human and hit.Parent:FindFirstChild("Infusion") == nil then
			Debounce = false
			local tag = Instance.new("StringValue",hit.Parent)
			tag.Name = "Infusion"
			tag.Value = "BigBoye"
			Human.WalkSpeed = Human.WalkSpeed + 5
			Human.JumpPower = Human.JumpPower + 25
			
			if Human:FindFirstChild("BodyDepthScale") then
				Human.BodyDepthScale.Value = Human.BodyDepthScale.Value * 2.5
			else
				script.Parent.BodyDepthScale:Clone().Parent = Human
			end
			
			if Human:FindFirstChild("BodyHeightScale") then
				Human.BodyHeightScale.Value = Human.BodyHeightScale.Value * 2.5
			else
				script.Parent.BodyHeightScale:Clone().Parent = Human
			end
			
			if Human:FindFirstChild("BodyWidthScale") then
				Human.BodyWidthScale.Value = Human.BodyWidthScale.Value * 2.5
			else
				script.Parent.BodyWidthScale:Clone().Parent = Human
			end
									
			script.Parent.Pad.Sound:Play()
			script.Parent.Pad.Boom.Enabled = true
			wait(0.1)
			script.Parent.Pad.Boom.Enabled = false
			wait(0.9)
			Debounce = true
		end
	end
end)