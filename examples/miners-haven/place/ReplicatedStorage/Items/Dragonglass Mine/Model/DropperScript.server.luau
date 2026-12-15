wait(math.random(1,1000)/500)



repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")

local lib = require(game.ReplicatedStorage.OreLibrary)

debounce = true
local Streak = 0
game.ReplicatedStorage.RemoteDrop.OnServerEvent:connect(function(player)
	if player.ActiveTycoon.Value == script.Parent.Parent.Parent then
		if script.Parent.Parent.Parent.Producing.Value then
			if debounce then
				debounce = false
				script.Parent.Light.Sound:Play()
				if Streak <= 1000 then
					Streak = Streak + 1
				end
				
				local Cur = Streak
				spawn(function()
					wait(5)
					if Streak == Cur then
						Streak = 0
					end
				end)
				
				for i=1,3 do			
							
		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)



					cash.Value = 20000000 * 200 * Streak -- How much the drops are worth
		
					local Chance = math.random(1,3)
					if i ~= 2 then
						part.Reflectance = 0.2
					end
					
					part.TopSurface = "Smooth"
					part.BottomSurface = "Smooth"
					part.Material = "Granite"
					part.BrickColor = BrickColor.new("Alder")
					part.Size=Vector3.new(1,1,1) -- Size of the drops
					part.CFrame = script.Parent.Drop.CFrame - Vector3.new(0,2,0)
					script.Parent.Drop.Thump:Play()
					wait(0.1)
				end
				debounce = true
			end
		end
	end
end)