
local function Remainder(Number, Division)
	return ((Number / Division) - math.floor(Number / Division)) * Division
end


script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Azure") == nil and hit:FindFirstChild("Spore") == nil then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="Azure"
			hit.Cash.Value = math.floor(hit.Cash.Value * 10)
			hit.Reflectance = hit.Reflectance + 0.12
			local tag2=Instance.new("BoolValue",hit)
			tag2.Name="Spore"		
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Teal")
		end
		
		for i,Child in pairs(hit:GetChildren()) do
			if Child:IsA("Fire") or Child.Name == "Radio" or Child:IsA("Smoke") or Child.Name == "Radioactive" then
				Child:Destroy()
			end
		end
		
		hit.Reflectance = hit.Reflectance + 0.03
		hit.Cash.Value = hit.Cash.Value + (Remainder(hit.Cash.Value, 50000))		
	end
end)
