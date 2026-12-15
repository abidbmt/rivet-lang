script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") and script.Parent.Count.Value > 0 then

		if hit:FindFirstChild("Welding") == nil then
			local Thunderbolt = Instance.new("NumberValue",hit)
			Thunderbolt.Name = "Welding"
			Thunderbolt.Value = 1
			hit.Cash.Value = math.ceil(hit.Cash.Value * 2)
			hit.Reflectance = hit.Reflectance + 0.05
		elseif hit.Welding.Value >= math.random(3,5) then
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			if script.Parent.Upgrade.BrickColor == BrickColor.new("Black") then
				script.Parent.Upgrade.BrickColor = BrickColor.new("White")
			end			
		else
		    hit.Welding.Value = hit.Welding.Value + 1
			hit.Cash.Value = math.ceil(hit.Cash.Value * 1.75)
			hit.Reflectance = hit.Reflectance + 0.05	
		end
	end
end)

script.Parent.Lava.Touched:connect(function(hit)
	if hit:FindFirstChild("Fuel") then
		hit:Destroy()
		script.Parent.Count.Value = script.Parent.Count.Value + 1
	end
end)

while true do
	if script.Parent.Count.Value > 0 then
		script.Parent.Upgrade.BrickColor = BrickColor.new("White")
		wait(1)
		script.Parent.Count.Value = script.Parent.Count.Value - 1
	else
		script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
		wait(1)
	end
end