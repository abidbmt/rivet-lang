
local color = Color3.new(1,1,1)

local function set()
	local Button = script.Parent:FindFirstChild(script.Parent.Parent.Special.Value)
	
	if Button then
		color = Button.Color
		for i,Object in pairs(script.Parent:GetChildren()) do
			if Object:IsA("BasePart") and Object.Name == "Color" then
				Object.Color = color
				if Object:FindFirstChild("Emitt") then
					Object.Emitt.Color = ColorSequence.new(color)
				end
			end
		end
	end
end

script.Parent.Parent.Special.Changed:connect(set)
set()


game.ReplicatedStorage.Click.OnServerEvent:connect(function(Player,Target)
	if Target.Parent == script.Parent then
		if Player.ActiveTycoon.Value == script.Parent.Parent.Parent then
			script.Parent.Parent.Special.Value = Target.Name
		end
	end
end)

script.Parent.Upgrade.Touched:connect(function(Part)
	Part.Color = color
end)