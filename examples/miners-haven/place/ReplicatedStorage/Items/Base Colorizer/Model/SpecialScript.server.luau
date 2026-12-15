local Base = script.Parent.Parent.Parent:FindFirstChild("Base")

local function set()
	
	if Base then
		pcall(function()
	--		Base.Material = script.Parent.Parent.Special.Value
	
			if script.Parent.Parent.Special.Value == "" then
				script.Parent.Parent.Special.Value = game.HttpService:JSONEncode({["r"]=Base.Color.r,["g"]=Base.Color.g,["b"]=Base.Color.b})
			end	
	
			local Color = game.HttpService:JSONDecode(script.Parent.Parent.Special.Value)	
	
			Base.Color = Color3.new(Color.r,Color.g,Color.b)
			
			for i,Child in pairs(script.Parent:GetChildren()) do
				if Child.Name == "Bulb" then
					Child.Color = Base.Color
				end
			end
			
		end)
	end
end

script.Parent.Parent.Special.Changed:connect(set)
set()


Base:GetPropertyChangedSignal("Color"):connect(function()
	script.Parent.Parent.Special.Value = game.HttpService:JSONEncode({["r"]=Base.Color.r,["g"]=Base.Color.g,["b"]=Base.Color.b})
end)


game.ReplicatedStorage.Click.OnServerEvent:connect(function(Player,Target)
	if Target.Parent == script.Parent then
		
		local Tycoon = script.Parent.Parent.Parent
		
		if Player.ActiveTycoon.Value == Tycoon then
			
			script.Parent.Parent.Special.Value = game.HttpService:JSONEncode({["r"]=Target.Color.r,["g"]=Target.Color.g,["b"]=Target.Color.b})
			
			return true			
		end
		
		return false
	end
end)