
-- 4/2 BUFF: smaller hitbox, x5/4s instead of x2-5/5s

script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") and script.Parent.Upgrade.BrickColor == BrickColor.new("Really red")then
		if hit:FindFirstChild("Exec") == nil then
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			local tag = Instance.new("BoolValue",hit)
			tag.Name = "Exec"
			hit.Cash.Value = math.ceil(hit.Cash.Value * 5)
			wait(4)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Really red")
	--		hit.Reflectance = hit.Reflectance + 0.05
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.2)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Really red")
		end
	end
end)