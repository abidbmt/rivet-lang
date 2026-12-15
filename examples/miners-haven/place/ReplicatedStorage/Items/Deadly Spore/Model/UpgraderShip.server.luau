local function Remainder(Number, Division)
	return ((Number / Division) - math.floor(Number / Division)) * Division
end



script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Spore") == nil then
			
			local tag=Instance.new("BoolValue",hit)
			tag.Name="Spore"
			local Multi = 5
			if hit:FindFirstChild("Fire") then
				Multi = Multi + 2
			elseif hit:FindFirstChild("Smoke") then
				Multi = Multi + 1
			elseif hit:FindFirstChild("Radio") then
				Multi = Multi + 1
			end
			hit.Cash.Value = math.floor(hit.Cash.Value * Multi)
			hit.Reflectance = hit.Reflectance + 0.06
			
		end
		for i,Child in pairs(hit:GetChildren()) do
			if Child:IsA("Fire") or Child.Name == "Radio" or Child:IsA("Smoke") then
				Child:Destroy()
			end
		end
		

	end
end)