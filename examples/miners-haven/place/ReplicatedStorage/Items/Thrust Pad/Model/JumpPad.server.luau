local Debounce = true
script.Parent.Pad.Touched:connect(function(hit)
	if Debounce then
		local Human = hit.Parent:FindFirstChild("Humanoid")
		if Human and Human.Parent.PrimaryPart then
			Debounce = false
			local t = script.BodyThrust:Clone()
			t.Parent = Human.Parent.PrimaryPart
			script.Parent.Pad.Sound:Play()
			wait(0.2)
			t:Destroy()
			wait(0.2)
			Debounce = true			
		end
	end
end)