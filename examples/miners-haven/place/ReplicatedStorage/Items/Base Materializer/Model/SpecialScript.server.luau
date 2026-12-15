
local Base = script.Parent.Parent.Parent:FindFirstChild("Base")

local function set()
	
	if Base then
		pcall(function()
			
			if script.Parent.Parent.Special.Value == "" then
				script.Parent.Parent.Special.Value = Base.Material.Name
			end
			
			for i,Part in pairs(script.Parent:GetChildren()) do
				if Part.Name == "Button" or Part.Name == "Rock" then
					Part.Color = Base.Color
				end
			end			
			
			Base.Material = script.Parent.Parent.Special.Value
			script.Parent.Rock.Material = Base.Material
			
		end)
	end
end

script.Parent.Parent.Special.Changed:connect(set)
Base:GetPropertyChangedSignal("Color"):connect(set)

Base:GetPropertyChangedSignal("Material"):connect(function()
	
	script.Parent.Parent.Special.Value = Base.Material.Name
	
end)

set()



game.ReplicatedStorage.Click.OnServerEvent:connect(function(Player,Target)
	if Target.Parent == script.Parent then
		
		local Tycoon = script.Parent.Parent.Parent
		
		spawn(function()
			wait(0.2)
			Target.Color = Tycoon.Base.Color
		end)
		
		if Player.ActiveTycoon.Value == Tycoon then
			
			print(tostring(Target.Material.Name))
			script.Parent.Parent.Special.Value = Target.Material.Name
			
			Target.Color = Color3.new(0.1,0.1,0.1)
			
			return true			
		end
		
		Target.Color = Color3.new(1,0.2,0.2)
		
		
		return false
	end
end)