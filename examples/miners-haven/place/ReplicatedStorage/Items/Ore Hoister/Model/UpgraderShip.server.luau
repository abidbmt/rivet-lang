script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then

		if hit:FindFirstChild("Hoist") == nil  then
			local tag = Instance.new("BoolValue")
			tag.Name = "Hoist"
			tag.Parent = hit
			hit.Cash.Value = math.floor(hit.Cash.Value * 2.5)
			hit.Reflectance = hit.Reflectance + 0.07			
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Royal purple")
		end

	end
end)

--[[
script.Parent.Boost.Touched:connect(function(hit)
	if hit:FindFirstChild("BodyVelocity") == nil then
		local Velo = Instance.new("BodyVelocity",hit)
		Velo.Velocity = script.Parent.Boost.CFrame.lookVector * 40
		wait(0.2)
		if hit and Velo then
			Velo.Velocity = script.Parent.Ref.CFrame.lookVector * 20
		end
		wait(0.2)
		Velo:Destroy()
	end
end)
]]