local count = 0 

script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Pirateee") == nil then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="Pirateee"
			
			count = 0

			script.Parent.Upgrade.RopeConstraint.Attachment0 = script.Parent.Upgrade.Attachment
			local attach = hit:FindFirstChild("Attachment")
			if attach == nil then
				attach = Instance.new("Attachment",hit)
			end
			script.Parent.Upgrade.RopeConstraint.Attachment1 = attach
			
			
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Beige")
		end
	end
end)

while wait(0.5) do
	local attach = script.Parent.Upgrade.RopeConstraint.Attachment1
	if attach and attach.Parent and attach.Parent:FindFirstChild("Cash") then
		if count >= 25 then
			script.Parent.Upgrade.RopeConstraint.Attachment1 = nil
		else
			count = count + 1
			attach.Parent.Cash.Value = math.ceil(attach.Parent.Cash.Value * 1.13)
			attach.Parent.Reflectance = attach.Parent.Reflectance + 0.01
			script.Parent.Upgrade.RopeConstraint.Color = BrickColor.new("Bright yellow")
			wait(0.1)
			script.Parent.Upgrade.RopeConstraint.Color = BrickColor.new("Earth orange")
		end
	end
end