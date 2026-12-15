script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit.Cash.Value <= 100000000 then
			if script.Parent.Upgrade.BrickColor == BrickColor.new("Really red") then
				hit.Cash.Value = math.floor(hit.Cash.Value * 1.05)
			elseif script.Parent.Upgrade.BrickColor == BrickColor.new("Bright orange") then
				hit.Cash.Value = math.floor(hit.Cash.Value * 1.25)
			elseif script.Parent.Upgrade.BrickColor == BrickColor.new("New Yeller") then
				hit.Cash.Value = math.floor(hit.Cash.Value * 1.40)
			elseif script.Parent.Upgrade.BrickColor == BrickColor.new("Lime green") then
				hit.Cash.Value = math.floor(hit.Cash.Value * 1.55)
			elseif script.Parent.Upgrade.BrickColor == BrickColor.new("Teal") then
				hit.Cash.Value = math.floor(hit.Cash.Value * 1.70)
			elseif script.Parent.Upgrade.BrickColor == BrickColor.new("Really blue") then
				hit.Cash.Value = math.floor(hit.Cash.Value * 1.85)
			elseif script.Parent.Upgrade.BrickColor == BrickColor.new("Royal purple") then
				hit.Cash.Value = math.floor(hit.Cash.Value * 2)
			else
				hit.Cash.Value = math.floor(hit.Cash.Value * 1.4)
			end
			
			hit.Reflectance = hit.Reflectance + 0.05
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
		end
	end
end)
while true do
	script.Parent.Upgrade.BrickColor = BrickColor.new("Really red")
	wait(0.3)
	script.Parent.Upgrade.BrickColor = BrickColor.new("Bright orange")
	wait(0.3)
	script.Parent.Upgrade.BrickColor = BrickColor.new("New Yeller")
	wait(0.3)
	script.Parent.Upgrade.BrickColor = BrickColor.new("Lime green")
	wait(0.3)
	script.Parent.Upgrade.BrickColor = BrickColor.new("Teal")
	wait(0.3)
	script.Parent.Upgrade.BrickColor = BrickColor.new("Really blue")
	wait(0.3)
	script.Parent.Upgrade.BrickColor = BrickColor.new("Royal purple")
	wait(0.3)
end