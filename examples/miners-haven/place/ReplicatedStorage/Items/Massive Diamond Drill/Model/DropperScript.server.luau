
wait(math.random(1,10000)/5000)
repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")

local lib = require(game.ReplicatedStorage.OreLibrary)

while true do
		wait(0.7) -- How long in between drops
	if script.Parent.Parent.Parent.Producing.Value then

		
		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)



	cash.Value = 9500000 -- How much the drops are worth
	part.TopSurface = "Smooth"
	part.BottomSurface = "Smooth"
	
	part.Reflectance = -0.1
	
	part.Material = "Foil"
	part.BrickColor = BrickColor.new("Toothpaste")
	part.CFrame = script.Parent.Drop.CFrame - Vector3.new(0,1,0)
	part.Size=Vector3.new(4,4,4) -- Size of the drops
	script.Parent.Drop.Thump:Play()
	end
end