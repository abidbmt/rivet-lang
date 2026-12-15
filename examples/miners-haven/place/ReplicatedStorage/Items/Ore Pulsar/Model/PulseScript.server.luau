debounce = true

game.ReplicatedStorage.Pulse.OnServerEvent:connect(function(player)
	if player.ActiveTycoon.Value == script.Parent.Parent.Parent and debounce then
		debounce = false
		for i,Part in pairs(workspace.DroppedParts[script.Parent.Parent.Parent.Name]:GetChildren()) do
			if game.CollectionService:HasTag(Part,"Gargantium") then
				game.CollectionService:RemoveTag(Part,"Gargantium")
				Part.Color = Color3.fromRGB(213, 115, 61)
				if Part:FindFirstChild("Cash") then
					Part.Cash.Value = Part.Cash.Value * 50
					Part.Reflectance = Part.Reflectance + 0.1
				end
			else
				Part:Destroy()
			end
		end
		--workspace.DroppedParts[script.Parent.Parent.Parent.Name]:ClearAllChildren()
		local Explosion = Instance.new("Explosion",script.Parent.Pulse.PulseCore)
		Explosion.BlastPressure = 0
		Explosion.Position = script.Parent.Pulse.PulseCore.Position
		script.Parent.Pulse.PulseCore.Sound:Play()
		for i=1,8 do
			for e,v in pairs(script.Parent.Pulse:GetChildren()) do
				v.Transparency = v.Transparency + 0.1
				wait()
			end
		end
		spawn(function()
			wait(30)
			for i=1,8 do
				for e,v in pairs(script.Parent.Pulse:GetChildren()) do
					v.Transparency = v.Transparency - 0.1
					wait()
				end
			end
			debounce = true
		end)
		return true
	end
	return false
end)

script.Parent.Pulse.PrimaryPart = script.Parent.Pulse.PulseCore
while true do
	for i=1,30 do
		script.Parent.Pulse:SetPrimaryPartCFrame(script.Parent.Pulse.PulseCore.CFrame + Vector3.new(0,0.014,0))
		wait()
	end
	for i=1,60 do
		script.Parent.Pulse:SetPrimaryPartCFrame(script.Parent.Pulse.PulseCore.CFrame - Vector3.new(0,0.014,0))
		wait()
	end
	for i=1,30 do
		script.Parent.Pulse:SetPrimaryPartCFrame(script.Parent.Pulse.PulseCore.CFrame + Vector3.new(0,0.014,0))
		wait()
	end
end