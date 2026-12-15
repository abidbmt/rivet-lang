
wait(math.random(1,1000)/500)
repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")
local lib = require(game.ReplicatedStorage.OreLibrary)

while wait(7) do -- How long in between drops
	for i=1,3 do
		if script.Parent.Parent.Parent.Producing.Value then
					
		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)



			cash.Value = 20 -- How much the drops are worth
			part.TopSurface = "Smooth"
			part.BottomSurface = "Smooth"
			part.BrickColor = BrickColor.new("Nougat")
			part.Material = "Slate"
			part.CFrame = script.Parent.Drop.CFrame - Vector3.new(0,1,0)
			part.Size=Vector3.new(1,1,1) -- Size of the drops
			script.Parent.Drop.Thump:Play()
			wait(0.1)
		end
	end
end