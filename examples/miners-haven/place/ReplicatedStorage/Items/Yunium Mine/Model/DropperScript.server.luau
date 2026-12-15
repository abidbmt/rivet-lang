
wait(math.random(1,1000)/500)
repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")
local lib = require(game.ReplicatedStorage.OreLibrary)
while true do
		wait(1) -- How long in between drops
		if script.Parent.Parent.Parent.Producing.Value then

				
		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)



	cash.Value = math.random(50000,5000000) * 500 -- How much the drops are worth
	part.Material = "Neon"
	part.Reflectance = 0
	part.Transparency = 0.3
	part.BrickColor = BrickColor.new("New Yeller")
	part.CFrame = script.Parent.Drop.CFrame 
	
	part.Size=Vector3.new(1,1,1) -- Size of the drops
	part.Velocity = Vector3.new(math.random(-30,30),math.random(-10,10),math.random(-30,30))
	script.Parent.Drop.Thump:Play()
				end
end
