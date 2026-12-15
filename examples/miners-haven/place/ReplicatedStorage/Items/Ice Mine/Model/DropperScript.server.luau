wait(math.random(1,1000)/500)
repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")
local lib = require(game.ReplicatedStorage.OreLibrary)



while true do
		wait(3) -- How long in between drops
	if script.Parent.Parent.Parent.Producing.Value then

			
		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)



	cash.Value = 500 -- How much the drops are worth
	part.Reflectance = 0.07
	part.TopSurface = "Smooth"
	part.Transparency = 0.3
	part.Color = Color3.fromRGB(0, 255, 255)
	part.Material = Enum.Material.Marble
	part.BottomSurface = "Smooth"
	part.CFrame = script.Parent.Drop.CFrame - Vector3.new(0,1,0)
	part.Size=Vector3.new(1,1,1) -- Size of the drops
	script.Parent.Drop.Thump:Play()
	end
end