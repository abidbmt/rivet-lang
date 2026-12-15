local count = 0

script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Rushh") == nil then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="Rushh"
			count = count + 1
			hit.Cash.Value = math.ceil(hit.Cash.Value * 1 + count/10) + (count * 500)
			hit.Reflectance = hit.Reflectance + 0.2
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Lily white")
		end
	end
end)

while script.Parent ~= nil and script.Parent.Parent ~= nil do
	wait(1)
	count = count - 5
	if count < 0 then
		count = 0
	end
	if count > 40 then
		count = 40
	end
end