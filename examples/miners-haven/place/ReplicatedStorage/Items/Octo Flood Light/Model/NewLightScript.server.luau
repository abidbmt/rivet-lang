wait()

local function lightcheck()
	for i,Part in pairs(script.Parent:GetChildren()) do
		if Part:IsA("BasePart") and Part.Name == "Light" then
			
			if game.ServerStorage.NightTime.Value then
				Part.Color = Color3.new(1,1,1)
			else
				Part.BrickColor = BrickColor.new("Black")
			end
			
			for e,Light in pairs(Part:GetChildren()) do
				if Light:IsA("Light") then
					Light.Enabled = game.ServerStorage.NightTime.Value
				end
			end
		end
	end
end

game.ServerStorage.NightTime.Changed:connect(lightcheck)
lightcheck()