local Debounce = true
script.Parent.Pad.Touched:connect(function(hit)
	if Debounce then
		local Human = hit.Parent:FindFirstChild("Humanoid")
		if Human and hit.Parent:FindFirstChild("Infusion") == nil then
			Debounce = false
			local tag = Instance.new("StringValue",hit.Parent)
			tag.Name = "Infusion"
			tag.Value = "Speed +10; Jump + 27"
			Human.WalkSpeed = Human.WalkSpeed + 10
			Human.JumpPower = Human.JumpPower + 27
			script.Parent.Pad.Sound:Play()
			script.Parent.Pad.Boom.Enabled = true
			wait(0.1)
			script.Parent.Pad.Boom.Enabled = false
			wait(0.9)
			Debounce = true
		end
	end
end)