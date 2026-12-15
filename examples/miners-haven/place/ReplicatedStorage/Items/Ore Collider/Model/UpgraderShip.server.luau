
script.Parent.Cannon.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("BodyVelocity") == nil then
			--[[
			local Velo = Instance.new("BodyVelocity")
			Velo.Velocity = script.Parent.Upgrade.CFrame.lookVector * Vector3.new(7000,250,7000)
			Velo.Parent = hit
			game.Debris:AddItem(Velo,0.1)			
			]]
			local Velo = Instance.new("BoolValue")
			Velo.Name = "BodyVelocity"
			
			if hit:FindFirstChild("Collider") then
				if hit.Collider.Value <= 10 then
					hit.Cash.Value = math.ceil(hit.Cash.Value * 3)
					hit.Reflectance = hit.Reflectance + 1
					hit.Collider.Value = hit.Collider.Value + 1
				else
					script.Parent.Cannon.Error:Play()
				end
			else
				local tag = Instance.new("IntValue",hit)
				tag.Name = "Collider"
				hit.Cash.Value = math.ceil(hit.Cash.Value * 5)
				hit.Collider.Value = hit.Collider.Value + 1
			end
			
		end
	end
end)