wait()

--Modified by Locard 6/8/2018
--Had to add a check to make sure what we enable is a light source or a particle emitter

game.ServerStorage.NightTime.Changed:connect(function()
	if not game.ServerStorage.NightTime.Value == true then
		script.Parent.Light.BrickColor = BrickColor.new("Black")
		for i,v in pairs(script.Parent.Light:GetChildren()) do
			if v:IsA"Light" or v.ClassName == "ParticleEmitter" then
				v.Enabled = false
			end
		end
	else
		script.Parent.Light.BrickColor = BrickColor.new("Institutional white")
		for i,v in pairs(script.Parent.Light:GetChildren()) do
			if v:IsA"Light" or v.ClassName == "ParticleEmitter" then
				v.Enabled = true
			end
		end		
	end
end)
	if not game.ServerStorage.NightTime.Value == true then
		script.Parent.Light.BrickColor = BrickColor.new("Black")
		for i,v in pairs(script.Parent.Light:GetChildren()) do
			if v:IsA"Light" or v.ClassName == "ParticleEmitter" then
				v.Enabled = false
			end
		end
	else
		script.Parent.Light.BrickColor = BrickColor.new("Institutional white")
		for i,v in pairs(script.Parent.Light:GetChildren()) do
			if v:IsA"Light" or v.ClassName == "ParticleEmitter" then
				v.Enabled = true
			end
		end		
	end