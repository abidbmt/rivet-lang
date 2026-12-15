wait(math.random(1,1000)/500)

local lib = require(game.ReplicatedStorage.OreLibrary)

local function Upgrade(Ore)
	if Ore:FindFirstChild("Cash") then
		if Ore:FindFirstChild("XMASGIFT") == nil then
			local tag = Instance.new("IntValue",Ore)
			tag.Name = "XMASGIFT"
			tag.Value = 1
		else
			Ore.XMASGIFT.Value = Ore.XMASGIFT.Value + 1
		end
		if Ore.XMASGIFT.Value <= 5 then
			Ore.Cash.Value = Ore.Cash.Value * 1.07
			Ore.Reflectance = Ore.Reflectance + 0.03
		end
	end
end


repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")
while true do
		wait(0.6) -- How long in between drops
	if script.Parent.Parent.Parent.Producing.Value then

			
		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)



	part.Material = Enum.Material.Fabric
	
	local chance = math.random(1,15)
	if chance <= 7 then
		part.BrickColor = BrickColor.new("Lime green")
	elseif chance <= 14 then
		part.BrickColor = BrickColor.new("Really red")
	else
		part.BrickColor = BrickColor.new("Lily white")
		spawn(function()
			wait(math.random(2,20))
			if part ~= nil and part.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then
				part.Anchored = true
				local CordFrame = part.CFrame
				part.CanCollide = false
				part.Size = Vector3.new(3,3,3)
				part.Transparency = 0.4
				part.CFrame = CordFrame
				part.Touched:connect(Upgrade)
				game.Debris:AddItem(part,30)
			end
			
		end)
	end	
	
	cash.Value = 550000000 -- How much the drops are worth
	part.TopSurface = "Smooth"
	part.BottomSurface = "Smooth"
	part.Transparency = 0
	part.Reflectance = 0.1
	part.CFrame = script.Parent.Drop.CFrame - Vector3.new(0,1,0)
	part.Size=Vector3.new(1,1,1) -- Size of the drops
	end
end