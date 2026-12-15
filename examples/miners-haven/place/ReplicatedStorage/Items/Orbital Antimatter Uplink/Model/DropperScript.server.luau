wait(math.random(1,1000)/500)
repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")
local lib = require(game.ReplicatedStorage.OreLibrary)
while true do
		wait(2) -- How long in between drops
	if script.Parent.Parent.Parent.Producing.Value then

			
		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)



	cash.Value = 100000 -- How much the drops are worth
	part.TopSurface = "Smooth"
	part.BottomSurface = "Smooth"
	part.CFrame = script.Parent.Drop.CFrame + Vector3.new(math.random(-300,300)/50,math.random(50,70),math.random(-300,300)/50)
	part.BrickColor = BrickColor.new("Royal purple")
	part.Transparency = 0.7
	part.Size=Vector3.new(1,1,1) -- Size of the drops
	script.Parent.Drop.Thump:Play()
	end
end