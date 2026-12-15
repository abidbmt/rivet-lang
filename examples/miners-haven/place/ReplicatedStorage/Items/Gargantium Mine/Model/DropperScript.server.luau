
wait(math.random(1,30000)/50000)
repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")

local lib = require(game.ReplicatedStorage.OreLibrary)

while true do
		wait(0.3) -- How long in between drops
	if script.Parent.Parent.Parent.Producing.Value then

		
		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)

	game.CollectionService:AddTag(part,"Gargantium")

	cash.Value = 10000000000000000000000 -- How much the drops are worth
	part.TopSurface = "Smooth"
	part.BottomSurface = "Smooth"
	
	part.Reflectance = -0.2
	
	part.Material = "Neon"
	part.Transparency = 0.3
	part.Color = Color3.fromRGB(190, 104, 98)
	part.Size=Vector3.new(1.8,1.8,1.8) -- Size of the drops

	local Final = PhysicalProperties.new(8,0.5,0)
	part.CustomPhysicalProperties = Final

	part.CFrame = script.Parent.Drop.CFrame
	script.Parent.Drop.Thump:Play()
	end
end