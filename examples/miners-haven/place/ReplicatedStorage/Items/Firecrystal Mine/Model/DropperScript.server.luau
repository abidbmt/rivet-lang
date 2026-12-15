wait(math.random(1,1000)/500)
repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")
local lib = require(game.ReplicatedStorage.OreLibrary)
while true do
		wait(3) -- How long in between drops
	if script.Parent.Parent.Parent.Producing.Value then

		
		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)



	cash.Value = 473000 -- How much the drops are worth
	part.CFrame = script.Parent.Drop.CFrame - Vector3.new(0,1,0)
	part.Size=Vector3.new(1,1,1) -- Size of the drops
	part.BrickColor = BrickColor.new("Really red")

	part.TopSurface = "Smooth"
	part.BottomSurface = "Smooth"
	part.Transparency = 0.5
	script.Parent.Drop.Thump:Play()
			end
end