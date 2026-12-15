
wait(math.random(1,1000)/500)
repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")

local lib = require(game.ReplicatedStorage.OreLibrary)

while true do
	wait(2) -- How long in between drops

		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)

	


	cash.Value = math.random(1000000,5000000) * 1000 -- How much the drops are worth
	part.Material = "Neon"
	part.Reflectance = 0
	part.Transparency = 0.2
	part.Color = Color3.fromRGB(226,155,64)
	part.CFrame = script.Parent.Drop.CFrame 
	
	part.Size=Vector3.new(1,1,1) -- Size of the drops
	script.Parent.Drop.Thump:Play()
	
	--[[
	local Tag = Instance.new("BoolValue")
	Tag.Name = "Precursor"
	Tag.Parent = part
	]]
	game.CollectionService:AddTag(part,"Precursor")

	

end
--[[
wait(math.random(1,1000)/500)
repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")
while true do
		wait(0.5) -- How long in between drops
	if script.Parent.Parent.Parent.Producing.Value then

	local part = Instance.new("Part",workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name))
		part.Name = "DroppedPart"
	part:SetNetworkOwner(nil)
	if script.Parent.Parent.Parent:FindFirstChild("PartColor") then
		part.BrickColor=script.Parent.Parent.Parent.PartColor.Value
	end
		local cash = Instance.new("NumberValue",part)
	cash.Name = "Cash"
	cash.Value = math.random(100000000,5000000000) -- How much the drops are worth
	part.TopSurface = "Smooth"
	part.BottomSurface = "Smooth"
	part.CFrame = script.Parent.Drop.CFrame - Vector3.new(0,1,0)
	part.Size=Vector3.new(1,1,1) -- Size of the drops
	part.Material = Enum.Material.Foil
	part.BrickColor = BrickColor.new("Lime green")
	part.Transparency = 0.3
	part.Reflectance = 0.12
	script.Parent.Drop.Thump:Play()
	end
end
]]