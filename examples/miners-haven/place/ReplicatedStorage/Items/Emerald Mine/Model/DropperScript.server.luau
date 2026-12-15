wait(math.random(1,1000)/500)
repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")
while true do
		wait(2.5) -- How long in between drops
		
local lib = require(game.ReplicatedStorage.OreLibrary)		

		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)


	cash.Value = 4000 -- How much the drops are worth
	part.Material = "Foil"
	part.Color = Color3.new(0,1,140/255)
	part.CFrame = script.Parent.Drop.CFrame - Vector3.new(0,1,0)
	part.Size=Vector3.new(1.4,1.4,1.4) -- Size of the drops
	script.Parent.Drop.Thump:Play()
	
end