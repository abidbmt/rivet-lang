wait(math.random(1,1000)/500)
repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")
local lib = require(game.ReplicatedStorage.OreLibrary)
while true do
	wait(1) -- How long in between drops
	for i,v in pairs(script.Parent.Drop:GetChildren()) do
		if script.Parent.Parent.Parent.Producing.Value then
	
					
	local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)


			cash.Value = 500000 -- How much the drops are worth
			cash.Parent = part
			part.Size=Vector3.new(1,1,1)
			
			part.Material = Enum.Material.Fabric
			part.Reflectance = 0
			part.Color = Color3.new(1,1,1)
			
			part.CFrame = v.CFrame - Vector3.new(1,1,1)
			
			 
			v.Thump:Play()
		end
	end
end