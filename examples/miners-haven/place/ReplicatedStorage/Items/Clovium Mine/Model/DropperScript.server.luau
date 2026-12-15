wait(math.random(1,1000)/500)
repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")
local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
local lib = require(game.ReplicatedStorage.OreLibrary)
while true do
		wait(1) -- How long in between drops
	if script.Parent.Parent.Parent.Producing.Value then

			
		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)



	local orevalue = 2500
	if owner and owner:FindFirstChild("Clovers") then
		orevalue = orevalue * (owner.Clovers.Value * 2 + 1)
	end
	local up = owner.Clovers.Value
	if up > 100 then
		up = 100
	end
	part.Reflectance = up/200
	
	cash.Value = orevalue -- How much the drops are worth
	part.Material = Enum.Material.Cobblestone
	part.BrickColor = BrickColor.new("Bright green")
	part.TopSurface = "Smooth"
	part.BottomSurface = "Smooth"
	part.Size=Vector3.new(1,1,1) -- Size of the drops
	
	part.CFrame = script.Parent.Drop.CFrame - Vector3.new(0,1,0)
	script.Parent.Drop.Thump:Play()
	end
end