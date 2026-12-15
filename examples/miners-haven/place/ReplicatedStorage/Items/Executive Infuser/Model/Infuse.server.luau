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

local Debounce = true
script.Parent.Pad.Touched:connect(function(hit)
	if Debounce then
		local Human = hit.Parent:FindFirstChild("Humanoid")
		if Human and hit.Parent:FindFirstChild("Infusion") == nil then
			Debounce = false
			local tag = Instance.new("StringValue",hit.Parent)
			tag.Name = "Infusion"
			tag.Value = "Executive"
			
			-- 4/2 Walkspeed 5 -> 15, JumpPower 10 -> 20, MaxHealth 30 -> 50
			Human.WalkSpeed = Human.WalkSpeed + 15
			Human.MaxHealth = Human.MaxHealth + 50
			Human.JumpPower = Human.JumpPower + 20
			
			if Human:FindFirstChild("ExplodeOnDeath") == nil then			
				
				local Tag = Instance.new("BoolValue")
				Tag.Name = "ExplodeOnDeath"
				Tag.Parent = Human
			
				Human.Died:connect(function()
					local Explode = Instance.new("Explosion")
					Explode.BlastRadius = Explode.BlastRadius * 2
					Explode.BlastPressure = 2500000
					Explode.DestroyJointRadiusPercent = 0
					Explode.Hit:connect(function(Hit)
						local EnHuman = Hit.Parent:FindFirstChild("Humanoid")
						if EnHuman ~= nil then
							
							local Player = game.Players:GetPlayerFromCharacter(Human.Parent)
							if Player ~= nil then
								tagHumanoid(EnHuman,Player)
								spawn(function()
									wait(1)
									untagHumanoid(EnHuman)
								end)
							end
							
							local Infusion = EnHuman.Parent:FindFirstChild("Infusion")
							if Infusion == nil then	
								EnHuman:TakeDamage(math.random(20,30))
							elseif Infusion.Value ~= "Righteous Will" then
						--		EnHuman:TakeDamage(math.random(70,145))
							else
								EnHuman:TakeDamage(math.random(30,35))
							end
							
						end
						
						
					end)
					local Torso = Human.Parent.PrimaryPart
					if Torso ~= nil then
						Explode.Position = Torso.Position
						Explode.Parent = workspace
						local Sound = script.Parent.Pad.Explode:Clone()
						Sound.Parent = Torso
						Sound:Play()
					end
				end)
			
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