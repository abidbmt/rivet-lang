script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit.Cash.Value > 0 and hit:FindFirstChild("Smoke") == nil then
			hit.Cash.Value = math.floor(hit.Cash.Value * 1.80)
			hit.Reflectance = hit.Reflectance + 0.1
			wait(math.random(1,5)) 
			if hit and hit.Parent then
				script.Parent.SmokePart.Smoke:Clone().Parent = hit
				wait(math.random(1,3))
				if hit and hit.Parent and hit:FindFirstChild("Smoke") then
					hit:Destroy()
				end
			end
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.15)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Lime green")
		end
	end
end)