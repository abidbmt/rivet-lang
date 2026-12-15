script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") and script.Parent.Count.Value > 0 then
		hit.Cash.Value = hit.Cash.Value * math.random(2,7)
		hit.Reflectance = hit.Reflectance + 0.05
		if hit:FindFirstChild("Thunderbolt") == nil then
			local Thunderbolt = Instance.new("NumberValue",hit)
			Thunderbolt.Name = "Thunderbolt"
			Thunderbolt.Value = 1
		else
		    hit.Thunderbolt.Value = hit.Thunderbolt.Value + 1
			local Chance = math.random(1,hit.Thunderbolt.Value+2)
			if Chance > 4 then
				script.Parent.Upgrade.Error:Play()
				hit:Destroy()
			end
		end
	end
end)

local Debounce = true
game.ReplicatedStorage.Click.OnServerEvent:connect(function(Player,Target)
	if Target.Parent == script.Parent then
		if Debounce then
			Debounce = false
			script.Parent.Click.BrickColor = BrickColor.new("Black")
			script.Parent.Click.PointLight.Enabled = false
			script.Parent.Count.Value = script.Parent.Count.Value + 1
			wait(0.2)
			Debounce = true
			script.Parent.Click.BrickColor = BrickColor.new("Lime green")
			script.Parent.Click.PointLight.Enabled = true
		end
	end
end)


while true do
	if script.Parent.Count.Value > 0 then
		script.Parent.Upgrade.BrickColor = BrickColor.new("New Yeller")
		wait(1)
		script.Parent.Count.Value = script.Parent.Count.Value - 1
	else
		script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
		wait(1)
	end
end