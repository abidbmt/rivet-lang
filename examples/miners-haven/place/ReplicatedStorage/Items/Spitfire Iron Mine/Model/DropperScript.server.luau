wait(math.random(1,1000)/500)
repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")
local lib = require(game.ReplicatedStorage.OreLibrary)
while true do
		wait(2) -- How long in between drops
			if script.Parent.Parent.Parent.Producing.Value then

			

	for i,v in pairs(script.Parent.Drops:GetChildren()) do
		
		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)

		cash.Name = "Cash"
		cash.Value = 2 -- How much the drops are worth
		part.CFrame = script.Parent.Drop.CFrame
		part.Size=Vector3.new(1,1,1) -- Size of the drops
		part.TopSurface = "Smooth"
		part.BottomSurface = "Smooth"		
			
		local newpart = part
		newpart.CFrame = v.CFrame
		newpart.Parent = workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name)
	end
	script.Parent.Drop.Thump:Play()
	end
end