wait(math.random(1,1000)/500)
local Owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
local lib = require(game.ReplicatedStorage.OreLibrary)
if Owner then
	repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")
	while true do
			wait(math.random(1,10)/5) -- How long in between drops
		if script.Parent.Parent.Parent.Producing.Value then
	
			
		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)



		cash.Value = math.random(30000,4500000) -- How much the drops are worth
		part.TopSurface = "Smooth"
		part.BottomSurface = "Smooth"
		part.Material = Enum.Material.Foil
		part.BrickColor = BrickColor.new("Hot pink")
		part.Reflectance = 1
		part.CFrame = script.Parent.Drop.CFrame - Vector3.new(0,1,0)
		part.Size=Vector3.new(1,1,1) -- Size of the drops
		script.Parent.Drop.Thump:Play()
		end
	end
end