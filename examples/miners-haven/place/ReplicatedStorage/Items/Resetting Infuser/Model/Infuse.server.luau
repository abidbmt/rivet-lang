local Debounce = true
script.Parent.Pad.Touched:connect(function(hit)
	if Debounce then
		local Human = hit.Parent:FindFirstChild("Humanoid")
		if Human and hit.Parent:FindFirstChild("Infusion") and hit.Parent:FindFirstChild("2ndInfuse") == nil then
			
			local tag = Instance.new("BoolValue")
			tag.Name = "2ndInfuse"
			tag.Parent = hit.Parent			
			
			hit.Parent.Infusion:Destroy()

			
			script.Parent.Pad.Sound:Play()
			script.Parent.Pad.Boom.Enabled = true
			wait(0.1)
			script.Parent.Pad.Boom.Enabled = false
			wait(0.9)
			Debounce = true
		end
	end
end)