script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		
		local Count = hit:FindFirstChild("LepRuneCount")
		if Count == nil then
			Count = Instance.new("IntValue")
			Count.Name = "LepRuneCount"
			Count.Value = 1
			Count.Parent = hit
		end		
		
		hit.Cash.Value = math.ceil(hit.Cash.Value * (1 + (1/Count.Value)))
		hit.Reflectance = hit.Reflectance + 0.04
		Count.Value = Count.Value + 1

	end
end)