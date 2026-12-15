		wait(math.random(1,1000)/500)
repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")
local lib = require(game.ReplicatedStorage.OreLibrary)

script.Parent.Lava.Touched:connect(function(hit)
	if hit:FindFirstChild("Fuel") then

	if script.Parent.Parent.Parent.Producing.Value then
		pcall(function()
					
		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)



			cash.Value = math.random(50000,5000000) * 300
			part.CFrame = script.Parent.Drop.CFrame - Vector3.new(0,1,0)
			part.Size=Vector3.new(1,1,1) -- Size of the drops
			part.BrickColor = BrickColor.new("Really red")
			part.TopSurface = "Smooth"
			part.BottomSurface = "Smooth"
			part.Transparency = 0.5
			part.Reflectance = (math.random(1,5)-1)/20
			part.CFrame = script.Parent.Drop.CFrame
			part.Size=Vector3.new(1,1,1) -- Size of the drops
		end)
		hit:Destroy()
		end
	end
end)