wait(math.random(1,1000)/500)
repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")

local Drops = {}
table.insert(Drops,script.Parent.Drop1)
table.insert(Drops,script.Parent.Drop2)

local lib = require(game.ReplicatedStorage.OreLibrary)

while true do
	
	wait(1) -- How long in between drops
	if script.Parent.Parent.Parent.Producing.Value then
		
		for i,Drop in pairs(Drops) do
	

				local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)

			
			cash.Name = "Cash"
			part.TopSurface = "Smooth"
			part.BottomSurface = "Smooth"
			part.Material = "Foil"
			part.Color = Color3.new(0,0,0)
			local Mag = math.random(60,200)/100
			cash.Value = 25000000000000 * (Mag ^ 3)
			part.Size=Vector3.new(Mag,Mag,Mag) -- Size of the drops
			part.CFrame = Drop.CFrame - Vector3.new(0,Mag,0)
			
			
			Drop.Thump:Play()
		end
	end
end