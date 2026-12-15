local function TagOre(Ore)
	local Tag = Instance.new("BoolValue")
	Tag.Name = "EggDebounce"
	Tag.Parent = Ore
	game.Debris:AddItem(Tag,6)
end

script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("EggDebounce") then
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("White")
			TagOre(hit)
		elseif hit:FindFirstChild("DiamondEgg") then
			if hit.DiamondEgg.Value <= 3 then
				hit.Cash.Value = hit.Cash.Value * 2.5
				hit.Reflectance = hit.Reflectance + 0.06
				hit.DiamondEgg.Value = hit.DiamondEgg.Value + 1
				TagOre(hit)
			else
				script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
				script.Parent.Upgrade.Error:Play()
				wait(0.1)
				script.Parent.Upgrade.BrickColor = BrickColor.new("White")
			end
		else
			local tag = Instance.new("IntValue",hit)
			tag.Name = "DiamondEgg"
			hit.Cash.Value = hit.Cash.Value * 2.5
			hit.Reflectance = hit.Reflectance + 0.07
			hit.DiamondEgg.Value = hit.DiamondEgg.Value + 1
			TagOre(hit)
		end
	end
end)