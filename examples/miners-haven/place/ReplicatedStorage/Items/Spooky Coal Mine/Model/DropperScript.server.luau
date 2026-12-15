wait(math.random(1,1000)/500)
repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")
local lib = require(game.ReplicatedStorage.OreLibrary)
while true do
		wait(4) -- How long in between drops
		if script.Parent.Parent.Parent.Producing.Value then
		
		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)



	part.Material = Enum.Material.Slate
	part.BrickColor=BrickColor.new("Black")

	local coal = Instance.new("BoolValue",part)
	coal.Name = "Fuel"
	coal.Value = true

	cash.Value = 0 -- How much the drops are worth
	part.TopSurface = "Smooth"
	part.BottomSurface = "Smooth"
	part.CFrame = script.Parent.Drop.CFrame - Vector3.new(0,1,0)
	part.Size=Vector3.new(1,1,1) -- Size of the drops
	for i,v in pairs(script.Parent.Drops:GetChildren()) do
		local newpart = part:Clone()
		newpart.Parent = workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name)
		newpart.CFrame = v.CFrame - Vector3.new(0,1,0)
		game.Debris:AddItem(newpart,20)
	end
	game.Debris:AddItem(part,20) -- How long until the drops expire
	script.Parent.Drop.Thump:Play()
		end
end