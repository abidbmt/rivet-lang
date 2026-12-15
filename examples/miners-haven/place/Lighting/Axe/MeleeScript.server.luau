local Debounce = true
local Swing

local Damage = 150
--[[
local function FindTargets(Parts)
	local Targets = {}
	if Parts ~= nil and #Parts > 0 then		
		for i, Part in pairs(Parts) do
			if Part and Part.Parent then
				if Part.Parent:FindFirstChild("Humanoid") and Targets[Part.Parent.Name] == nil and Part.Parent ~= script.Parent.Parent then
					Targets[Part.Parent.Name] = {["Humanoid"] = Part.Parent.Humanoid,["Part"] = Part}
				end				
			end			
		end
	end
	return Targets
end
]]

local InSwing = false
local Human

script.Parent.Equipped:connect(function(Mouse)
	local Humanoid = script.Parent.Parent:FindFirstChild("Humanoid")
	if Swing == nil or Humanoid ~= Human then
		if Humanoid then
			Human = Humanoid
			Swing = Humanoid:LoadAnimation(script.Parent.Swing)
			Swing.KeyframeReached:connect(function(Key)
				if Key == "SwingStart" then
					InSwing = true		
					script.Parent.Handle.Swing:Play()
				elseif Key == "Hit" then
					
					
					--[[
					local Collide = Instance.new("Part",workspace)
					Collide.Size = script.Parent.Handle.Size * 1.5
					Collide.CFrame = script.Parent.Handle.CFrame
					Collide.Transparency = 1				
					
					local Parts = Collide:GetTouchingParts()
					local Targets = FindTargets(Parts)
					
					Collide:Destroy()
					
					for Name,Target in pairs(Targets) do ]]
					InSwing = false
												
					end
					
			--	end
			end)			
		end
	end
end)

script.Parent.Handle.Touched:connect(function(Hit)
	local Target = Hit.Parent
	if InSwing and Target:FindFirstChild("Humanoid") and Target ~= script.Parent.Parent then
		if Target.Humanoid:FindFirstChild("HitHard") == nil then
			if Target.Humanoid:FindFirstChild("Safe") == nil and Target.Humanoid:FindFirstChild("ForceField") == nil then
				
				Target.Humanoid:TakeDamage(Damage)
				Target.Humanoid.Sit = true
				local OldPower = Target.Humanoid.JumpPower
				Target.Humanoid.JumpPower = 0
				Target.Humanoid.WalkSpeed = Target.Humanoid.WalkSpeed - 10
				spawn(function()
					wait(1)
					if Target.Humanoid then
						Target.Humanoid.JumpPower = OldPower
						Target.Humanoid.WalkSpeed = Target.Humanoid.WalkSpeed + 8
					end
				end)
				
				if Target:FindFirstChild("HumanoidRootPart") then
					Target.HumanoidRootPart.Velocity = script.Parent.Handle.CFrame.lookVector * math.random(70,120) + Vector3.new(0,50,0)
				end
			end
		
			local Sound = script.Parent.Hit:Clone()
			Sound.Parent = Hit
			Sound:Play()
			game.Debris:AddItem(Sound,1.5)
			
			local Tag = Instance.new("BoolValue")
			Tag.Name = "HitHard"
			Tag.Parent = Target.Humanoid
			game.Debris:AddItem(Tag,1)
		end
	end
	

end)

script.Parent.Activated:connect(function()
	if Swing and Debounce then
		Debounce = false
		Swing:Play()
		wait(1)
		Debounce = true
	end
end)
