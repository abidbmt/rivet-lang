wait(math.random(1,1000)/500)
local Owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
local lib = require(game.ReplicatedStorage.OreLibrary)
if Owner then
	repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")
	while true do
			wait(2) -- How long in between drops
		if script.Parent.Parent.Parent.Producing.Value then
	
				
		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)



		
			
		local max = 500000
		local min = 1
		
		if Owner:FindFirstChild("Crystals") then
			if Owner.Crystals.Value >= 10000 then
				max = 500000000
				min = 10000
			elseif Owner.Crystals.Value >= 1000 then
				max = 50000000
				min = 1000
			elseif Owner.Crystals.Value >= 100 then
				max = 5000000
				min = 100
			elseif Owner.Crystals.Value >= 10 then
				max = 1000000
				min = 50				
			end
		end
		
		
		
		cash.Value = math.random(min,max) -- How much the drops are worth
		part.TopSurface = "Smooth"
		part.BottomSurface = "Smooth"
		part.Material = Enum.Material.Foil
		part.BrickColor = BrickColor.new("Hot pink")
		part.Reflectance = 0.7
		part.CFrame = script.Parent.Drop.CFrame - Vector3.new(0,1,0)
		part.Size=Vector3.new(1,1,1) -- Size of the drops
		script.Parent.Drop.Thump:Play()
		end
	end
end