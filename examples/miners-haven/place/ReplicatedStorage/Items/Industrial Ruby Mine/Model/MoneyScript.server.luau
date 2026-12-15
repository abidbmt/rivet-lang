		wait(math.random(1,1000)/500)
repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")
local lib = require(game.ReplicatedStorage.OreLibrary)

script.Parent.Lava.Touched:connect(function(hit)
	if hit:FindFirstChild("Fuel") then

	if script.Parent.Parent.Parent.Producing.Value then
		pcall(function()
					
		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)



			part.BrickColor = BrickColor.new("Really red")
			part.Material = Enum.Material.Marble
			part.TopSurface = "Smooth"
			part.BottomSurface = "Smooth"
			cash.Value = 650 -- How much the drops are worth
			part.CFrame = script.Parent.Drop.CFrame
			part.Size=Vector3.new(1,1,1) -- Size of the drops
		end)
		hit:Destroy()
		end
	end
end)