local Night = true
function check()
	if not game.ServerStorage.NightTime.Value == true then
		if Night then
			spawn(function()
				for i=1,10 do
					script.Parent.Upgrade.Transparency = script.Parent.Upgrade.Transparency + 0.05
					wait()
				end
			end)
		end
		script.Parent.Upgrade.Particle.Enabled = false
		script.Parent.Upgrade.PointLight.Enabled = false
		Night = false
	else
		if not Night then
			spawn(function()
				for i=1,10 do
					script.Parent.Upgrade.Transparency = script.Parent.Upgrade.Transparency - 0.05
					wait()
				end
				script.Parent.Upgrade.Particle.Enabled = true
				script.Parent.Upgrade.PointLight.Enabled = true
			end)
		end
		Night = true
	end
end
check()
game.ServerStorage.NightTime.Changed:connect(check)


script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") and Night then
		if hit:FindFirstChild("Lunar") == nil then
			local tag = Instance.new("IntValue",hit)
			tag.Name = "Lunar"
			tag.Value = 0
		end
		if hit.Lunar.Value < 3 then
			hit.Lunar.Value = hit.Lunar.Value + 1
			hit.Cash.Value = hit.Cash.Value * 2
			hit.Reflectance = hit.Reflectance + 0.05
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.2)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Royal purple")
		end
	end
end)