local Debounce = true
script.Parent.Pad.Touched:connect(function(hit)
	if Debounce then
		local Human = hit.Parent:FindFirstChild("Humanoid")
		if Human and hit.Parent:FindFirstChild("Particle") == nil then
			Debounce = false
			local tag = Instance.new("StringValue",hit.Parent)
			tag.Name = "Particle"
			tag.Value = "Loominati"
			for i,v in pairs(script.Parent.Torso:GetChildren()) do
				v:Clone().Parent = hit.Parent.HumanoidRootPart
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