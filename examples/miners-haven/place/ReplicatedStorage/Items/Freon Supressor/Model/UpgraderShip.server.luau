script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Fire") then
			hit.Fire:Destroy()
			script.Parent.Upgrade.BrickColor = BrickColor.new("White")
			script.Parent.Upgrade2.BrickColor = BrickColor.new("Toothpaste")
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Toothpaste")
			script.Parent.Upgrade2.BrickColor = BrickColor.new("Toothpaste")			
		elseif hit.Cash.Value <= 10^23 then
			hit.Cash.Value = math.floor(hit.Cash.Value * 1.70)
			hit.Reflectance = hit.Reflectance + 0.05
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			script.Parent.Upgrade2.BrickColor = BrickColor.new("Bright red")
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Toothpaste")
			script.Parent.Upgrade2.BrickColor = BrickColor.new("Toothpaste")
		end
	end
end)