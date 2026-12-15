repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")
local lib = require(game.ReplicatedStorage.OreLibrary)
function Drop()
	if script.Parent.Parent.Parent.Producing.Value then


	local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)



	cash.Value = 45000000 * 1000000
	part.Material = "Foil"
	part.Reflectance = 0.4
	part.Transparency = 0.2
	part.BrickColor = BrickColor.new("Lime green")
	part.CFrame = script.Parent.Drop.CFrame 
	
	part.Size=Vector3.new(2,2,2) -- Size of the drops
	script.Parent.Drop.Thump:Play()


--[[			
		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)



	part.TopSurface = "Smooth"
	part.BottomSurface = "Smooth"
	cash.Value = 250 -- How much the drops are worth
	part.Material = "Foil"
	part.BrickColor = BrickColor.new("New Yeller")
	part.CFrame = script.Parent.Drop.CFrame - Vector3.new(0,1,0)
	part.Size=Vector3.new(2,2,2) -- Size of the drops
	script.Parent.Drop.Thump:Play()
	
	
]]	
	
	end
end

game.ReplicatedStorage.Click.OnServerEvent:connect(function(Player,Target)
	if Target.Parent == script.Parent then
		if Target.BrickColor == BrickColor.new("Lime green") then
			Target.BrickColor = BrickColor.new("Really red")
			Drop()
			wait(0.5)
			Target.BrickColor = BrickColor.new("Lime green")
		end
	end
end)
