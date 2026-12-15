wait(math.random(1,1000)/500)
repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")
local lib = require(game.ReplicatedStorage.OreLibrary)
debounce = true
game.ReplicatedStorage.RemoteDrop.OnServerEvent:connect(function(player)
	if player.ActiveTycoon.Value == script.Parent.Parent.Parent then
		if script.Parent.Parent.Parent.Producing.Value then
		if debounce then
			debounce = false
			script.Parent.Light.Sound:Play()
			
		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)



	cash.Value = 800000000 -- How much the drops are worth
	part.TopSurface = "Smooth"
	part.BottomSurface = "Smooth"
	part.Material = "Granite"
	part.BrickColor = BrickColor.new("Bright yellow")
	part.CFrame = script.Parent.Drop.CFrame - Vector3.new(0,1,0)
	
	part.Size=Vector3.new(1.4,1.4,1.4) -- Size of the drops
	script.Parent.Drop.Thump:Play()


			wait(0.3)
			debounce = true
		end
		end
	end
end)