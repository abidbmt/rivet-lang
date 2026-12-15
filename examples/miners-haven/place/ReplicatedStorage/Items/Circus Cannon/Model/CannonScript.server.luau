script.Parent.Boye.Touched:connect(function(Hit)
	local Human = Hit.Parent:FindFirstChild("Humanoid")
	if Human and Human.Parent.PrimaryPart then
		local Part = Human.Parent.PrimaryPart
		Part.CFrame = script.Parent.TelePos.CFrame
		Part.Velocity = script.Parent.ShootDir.CFrame.lookVector * 400
		script.Parent.ShootDir.Boing:Play()
	elseif Hit:FindFirstChild("Cash") then
		Hit.CFrame = script.Parent.TelePos.CFrame
		Hit.Velocity = script.Parent.ShootDir.CFrame.lookVector * 350
		script.Parent.ShootDir.Boing:Play()
	end
end)