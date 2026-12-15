wait()
game.ServerStorage.NightTime.Changed:connect(function()
	if not game.ServerStorage.NightTime.Value == true then
		script.Parent.Light.BrickColor = BrickColor.new("Pastel orange")
		for i,v in pairs(script.Parent.Light:GetChildren()) do
			v.Enabled = false
		end
	else
		script.Parent.Light.BrickColor = BrickColor.new("Pastel orange")
		for i,v in pairs(script.Parent.Light:GetChildren()) do
			v.Enabled = true
		end		
	end
end)
	if not game.ServerStorage.NightTime.Value == true then
		script.Parent.Light.BrickColor = BrickColor.new("Pastel orange")
		for i,v in pairs(script.Parent.Light:GetChildren()) do
			v.Enabled = false
		end
	else
		script.Parent.Light.BrickColor = BrickColor.new("Pastel orange")
		for i,v in pairs(script.Parent.Light:GetChildren()) do
			v.Enabled = true
		end		
	end