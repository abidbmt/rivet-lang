local function Remainder(Number, Division)
	return ((Number / Division) - math.floor(Number / Division)) * Division
end


script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("AncientTemple") == nil then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="AncientTemple"
			
			
			local preval = hit.Cash.Value

		--	local CoEff = hit.Cash.Value % 7
			local CoEff = Remainder(hit.Cash.Value, 7) * 4
			if CoEff < 1 then
				CoEff = 1
			end
			
			local postval = math.floor(hit.Cash.Value * CoEff)
			
			if postval > preval then			
				hit.Cash.Value = postval
				hit.Reflectance = hit.Reflectance + 0.05
			end
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("White")
		end
	end
end)