script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("IonField") then
			if hit.IonField.Value <= 3 then
				hit.Cash.Value = hit.Cash.Value * 1.8
				hit.Reflectance = hit.Reflectance + 0.05
				hit.IonField.Value = hit.IonField.Value + 1
			else
				script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
				wait(0.1)
				script.Parent.Upgrade.BrickColor = BrickColor.new("Neon orange")
			end
		else
			local tag = Instance.new("IntValue",hit)
			tag.Name = "IonField"
			hit.Cash.Value = hit.Cash.Value * 2.5
			hit.Reflectance = hit.Reflectance + 0.09
			hit.IonField.Value = hit.IonField.Value + 1
		end
	end
end)