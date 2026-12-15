debounce = true

game.ReplicatedStorage.Pulse.OnServerEvent:connect(function(player)
	if player.ActiveTycoon.Value == script.Parent.Parent.Parent and debounce then
		debounce = false
		--[[
		if script.Parent.Parent.Parent:FindFirstChild("Nebula Receiver") then
			script.Parent.Pulse.PulseCore.Teleport:Play()
			for i,Child in pairs(workspace.DroppedParts[script.Parent.Parent.Parent.Name]:GetChildren()) do
				Child.Position = script.Parent.Parent.Parent:FindFirstChild("Nebula Receiver").Model.TargetPad.Position + Vector3.new(math.random(-2,2),math.random(3,7),math.random(-2,2))
			end
		else
			workspace.DroppedParts[script.Parent.Parent.Parent.Name]:ClearAllChildren()		
			local Explosion = Instance.new("Explosion",script.Parent.Pulse.PulseCore)
			Explosion.BlastPressure = 0
			Explosion.Position = script.Parent.Pulse.PulseCore.Position
			script.Parent.Pulse.PulseCore.Sound:Play()			
		end
		]]
		local tag = script.Parent.Pulse.PulseCore.Supernova		
		
		script.Parent.Pulse.PulseCore.Sound:Play()
		for i,Child in pairs(workspace.DroppedParts[script.Parent.Parent.Parent.Name]:GetChildren()) do
			if Child:IsA("BasePart") and Child:FindFirstChild("Cash") and Child:FindFirstChild("Supernova") == nil then
				if game.CollectionService:HasTag(Child,"Gargantium") then
					game.CollectionService:RemoveTag(Child,"Gargantium")
					Child.Color = Color3.fromRGB(100, 42, 230)
					
					Child.Cash.Value = math.ceil(Child.Cash.Value * 5000)
					Child.Reflectance = Child.Reflectance + 0.5					
				else
					Child.Cash.Value = math.ceil(Child.Cash.Value * 500)
					Child.Reflectance = Child.Reflectance + 0.15
				end
				tag:Clone().Parent = Child
			end
		end		
		
		for i=1,8 do
			for e,v in pairs(script.Parent.Pulse:GetChildren()) do
				v.Transparency = v.Transparency + 0.1
				wait()
			end
		end
		spawn(function()
			wait(60)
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