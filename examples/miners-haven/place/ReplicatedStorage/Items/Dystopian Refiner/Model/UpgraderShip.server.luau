local love = 0

script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Dystopian") == nil then			
			
			
			local tag=Instance.new("BoolValue",hit)
			tag.Name="Dystopian"
			
			if love <= 6000 then
				love = love + 1
			end
			
			local Style = 3
			
			if hit:FindFirstChild("Fire") then
				Style = Style + 4
			end
			if hit:FindFirstChild("Sparkles") then
				Style = Style + 7
			end
			if hit:FindFirstChild("Smoke") then
				Style = Style + 5
			end
			if hit:FindFirstChild("Radioactive") then
				Style = Style + 12
			end
			if hit.Reflectance > 2 then
				Style = Style + 7
			elseif hit.Reflectance > 1 then
				Style = Style + 4
			end
			if hit.Cash.Value == 2 then
				Style = Style + 500
			elseif hit.Cash.Value == 1337 then
				Style = Style + 75000
			end
			
			Style = Style + (love/1500)			
			
			hit.Cash.Value = math.ceil(hit.Cash.Value * Style)
			hit.Reflectance = hit.Reflectance + 1
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Lily white")
		end
	end
end)