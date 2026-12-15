wait(math.random(1,1000)/500)
repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")
local lib = require(game.ReplicatedStorage.OreLibrary)

local Owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
local ownercash = game.ServerStorage.MoneyStorage:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)

while true do
		wait(2) -- How long in between drops
	if script.Parent.Parent.Parent.Producing.Value then

			
		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)



	if ownercash then
		if ownercash.Value < 1000 then
			cash.Value = 50000
		elseif ownercash.Value < 1000000 then
			cash.Value = 10000
		elseif ownercash.Value < 100000000 then
			cash.Value = 100000
		elseif ownercash.Value < 100000000000 then
			cash.Value = 1000000
		elseif ownercash.Value < 1000000000000000 then
			cash.Value = 10000000
		elseif ownercash.Value < 100000000000000000 then
			cash.Value = 25000000
		elseif ownercash.Value < 100000000000000000000 then
			cash.Value = 100000000
			part.Reflectance = 0.1
		elseif ownercash.Value < 1000000000000000000000000000 then
			cash.Value = 250000000
			part.Reflectance = 0.12
		else
			cash.Value = 500000000
			part.Reflectance = 0.2
			script.Mesh:Clone().Parent = part
		end
	else
		warn("Mine could not find owner")
		cash.Value = 10000
	end

	part.TopSurface = "Smooth"
	part.BottomSurface = "Smooth"
	part.CFrame = script.Parent.Drop.CFrame - Vector3.new(0,1,0)
	part.Size=Vector3.new(1,1,1) -- Size of the drops
	part.BrickColor = BrickColor.new("Bright yellow")
	script.face:Clone().Parent = part
	script.Parent.Drop.Thump:Play()
	end
end