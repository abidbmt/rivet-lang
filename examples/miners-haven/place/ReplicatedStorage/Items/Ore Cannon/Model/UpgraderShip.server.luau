
--script.Parent.Upgrade.Touched:connect(function(hit)
for i,v in pairs(script.Parent:GetChildren()) do 
	if v.Name == "Cannon" then 
		
		v.Touched:connect(function(hit)
			if hit:FindFirstChild("Cash") then
				if hit:FindFirstChild("BodyVelocity") == nil then

					--[[
					hit.Velocity = script.Parent.Upgrade.CFrame.lookVector*100
					
					local Velo = Instance.new("BodyVelocity")
					Velo.Velocity = script.Parent.Upgrade.CFrame.lookVector*100
					Velo.Name = "BodyVeocity"
					Velo.Parent = hit
					]]
					
					local Velo = Instance.new("BoolValue")
					Velo.Name = "BodyVelocity"
					Velo.Parent = hit					
					
				--	hit.BrickColor = BrickColor.new("Bright green")
					
					game.Debris:AddItem(Velo,0.1)					
					
					--spawn(function()
					--	wait(0.1)
					--	if Velo then
					--		Velo:Destroy()
					--	end
					--end)		
					
					if hit:FindFirstChild("Cannon") then
						if hit.Cannon.Value <= 4 then
							hit.Cash.Value = math.ceil(hit.Cash.Value * 1.5)
							hit.Reflectance = hit.Reflectance + 0.025
							hit.Cannon.Value = hit.Cannon.Value + 1
						else
							v.Error:Play()
						end
					else
						local tag = Instance.new("IntValue",hit)
						tag.Name = "Cannon"
						hit.Cash.Value = math.ceil(hit.Cash.Value * 1.5)
						hit.Cannon.Value = hit.Cannon.Value + 1
					end
					
				end
			end
		end)   
	end 
end
--end)