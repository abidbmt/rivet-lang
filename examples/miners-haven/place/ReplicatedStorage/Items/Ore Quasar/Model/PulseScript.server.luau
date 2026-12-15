debounce = true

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

game.ReplicatedStorage.Pulse.OnServerEvent:connect(function(player)
	if player.ActiveTycoon.Value == script.Parent.Parent.Parent and debounce then
		debounce = false
		for i,Part in pairs(workspace.DroppedParts[script.Parent.Parent.Parent.Name]:GetChildren()) do
			if game.CollectionService:HasTag(Part,"Gargantium") then
				game.CollectionService:RemoveTag(Part,"Gargantium")
				Part.Color = Color3.fromRGB(71, 255, 169)
				if Part:FindFirstChild("Cash") then
					Part.Cash.Value = Part.Cash.Value * 100
					Part.Reflectance = Part.Reflectance + 0.1
				end
			else
				Part:Destroy()
			end
		end		
		--workspace.DroppedParts[script.Parent.Parent.Parent.Name]:ClearAllChildren()
		local Explosion = Instance.new("Explosion",script.Parent.Pulse.PulseCore)
		Explosion.BlastPressure = 6000
		Explosion.DestroyJointRadiusPercent = 0
		Explosion.BlastRadius = 25
		Explosion.Position = script.Parent.Pulse.PulseCore.Position
		Explosion.Hit:connect(function(Hit)
			if Hit.Parent:FindFirstChild("Humanoid") then
				local ePlayer = game.Players:GetPlayerFromCharacter(Hit.Parent)
				if ePlayer ~= nil and ePlayer.TeamColor ~= player.TeamColor then
					Hit.Parent.Humanoid:TakeDamage(10)
					tagHumanoid(Hit.Parent.Humanoid,player)
					spawn(function()
						wait(0.2)
						untagHumanoid(Hit.Parent.Humanoid)
					end)
				end
			end
		end)
		script.Parent.Pulse.PulseCore.Sound:Play()
		for i=1,8 do
			for e,v in pairs(script.Parent.Pulse:GetChildren()) do
				v.Transparency = v.Transparency + 0.1
				wait()
			end
		end
		spawn(function()
			wait(0.5)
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