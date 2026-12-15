script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") and hit:FindFirstChild("Educated") == nil then
		local Education = script.Educated:Clone()
		Education.Parent = hit
		hit.Reflectance = hit.Reflectance + 0.1
		local Reflect = hit.Reflectance
		wait(1)
		if hit.Reflectance ~= Reflect then
			hit:Destroy()
		end
		wait(1)
		if hit.Reflectance ~= Reflect then
			hit:Destroy()
		end
		wait(1)
		if hit.Reflectance ~= Reflect then
			hit:Destroy()
		end
		wait(1)
		if hit.Reflectance == Reflect and Education ~= nil and Education.Parent == hit then
			hit.Cash.Value = hit.Cash.Value * 7
			Education.Enabled = false
		elseif hit.Reflectance ~= Reflect then
			hit:Destroy()
		end
	end
end)