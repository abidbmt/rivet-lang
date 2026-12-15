wait(math.random(1,1000)/500)
repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")
debounce = true
local lib = require(game.ReplicatedStorage.OreLibrary)
local Drops = {}
for i,Child in pairs(script.Parent:GetChildren()) do
	if Child.Name == "Drop" then
		table.insert(Drops, Child)
	end
end


game.ReplicatedStorage.RemoteDrop.OnServerEvent:connect(function(player)
	if player.ActiveTycoon.Value == script.Parent.Parent.Parent then
		if script.Parent.Parent.Parent.Producing.Value then
			if debounce then
				debounce = false
				script.Parent.Light.Sound:Play()
				for i,Drop in pairs(Drops) do
							
		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)



					cash.Value = 20000000 * 500 * i * 1000 -- How much the drops are worth
					part.Reflectance = 1.5
					part.TopSurface = "Smooth"
					part.BottomSurface = "Smooth"
					part.Material = "Neon"
					part.BrickColor = BrickColor.new("Alder")
					part.Size=Vector3.new(1,1,1) -- Size of the drops
					part.CFrame = Drop.CFrame - Vector3.new(0,2,0)
					Drop.Thump:Play()
					wait()
					
					wait(0.15)
				end
				debounce = true
			end
		end
	end
end)