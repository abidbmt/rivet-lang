local function Remainder(Number, Division)
	return ((Number / Division) - math.floor(Number / Division)) * Division
end



script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Spore") == nil then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="Spore"
			hit.Cash.Value = math.floor(hit.Cash.Value * 2)
		end
		for i,Child in pairs(hit:GetChildren()) do
			if Child:IsA("Fire") or Child.Name == "Radio" or Child:IsA("Smoke") then
				Child:Destroy()
			end
		end
		hit.Reflectance = hit.Reflectance + 0.03
		hit.Cash.Value = hit.Cash.Value + (Remainder(hit.Cash.Value, 10000))
	end
end)