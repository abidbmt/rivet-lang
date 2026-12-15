wait(math.random(1,1000)/500)
repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")
local lib = require(game.ReplicatedStorage.OreLibrary)
while true do
		wait(1) -- How long in between drops
	if script.Parent.Parent.Parent.Producing.Value then

			
		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)



	cash.Value = 495000000 -- How much the drops are worth
	part.TopSurface = "Smooth"
	part.BottomSurface = "Smooth"
	part.Material = "Granite"
	part.BrickColor = BrickColor.new("Bright yellow")
	part.CFrame = script.Parent.Drop.CFrame - Vector3.new(0,1,0)
	
	part.Size=Vector3.new(0.7,0.7,0.7) -- Size of the drops
	script.Parent.Drop.Thump:Play()
	end
end