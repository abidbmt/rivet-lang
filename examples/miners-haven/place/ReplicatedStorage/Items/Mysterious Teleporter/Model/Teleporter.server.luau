script.Parent.Pad.Touched:connect(function(Hit)
	local Human = Hit.Parent:FindFirstChild("Humanoid")
	if Human then
		if Human.Parent.PrimaryPart and workspace:FindFirstChild("Market") and Human.Parent.PrimaryPart:FindFirstChild("TeleFire") == nil then
			local Fire = script.Parent.Pad.TeleFire:Clone()
			local Sound = script.Parent.Pad.Sound:Clone()
			Sound.Parent = Human.Parent.PrimaryPart
			Sound:Play()
			local Walkspeed = Human.WalkSpeed
			Human.WalkSpeed = 0
			Fire.Parent = Human.Parent.PrimaryPart
			wait(0.5)
			pcall(function()
				Human.Parent.PrimaryPart.CFrame = workspace.Market.Torso.CFrame + Vector3.new(0,2,0) + (workspace.Market.Torso.CFrame.lookVector * 4)
				Human.WalkSpeed = Walkspeed
				wait(0.5)				
				Fire:Destroy()
			end)
		end
	end
end)