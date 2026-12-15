wait(math.random(1,1000)/500)
local Owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
local lib = require(game.ReplicatedStorage.OreLibrary)
if Owner then
	repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")
	while true do
		wait(4) -- How long in between drops
		for i=1,5 do
			wait()
			if script.Parent.Parent.Parent.Producing.Value then
		
					
		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)



			
			local Multi = math.random(1,10)
			part.Reflectance = (Multi - 1) * 0.1
			
			cash.Value = math.random(10,3000) * 100 * Multi 
			part.TopSurface = "Smooth"
			part.BottomSurface = "Smooth"
			part.Material = Enum.Material.Foil
			part.BrickColor = BrickColor.new("New Yeller")
			
			part.Transparency = 0.2
			part.Size=Vector3.new(1,1,1) -- Size of the drops
			part.CFrame = script.Parent.Drop.CFrame - Vector3.new(0,1,0)

			local Light = script.Parent.LightSource.PointLight:Clone()
			Light.Parent = part
			Light.Range = 12 * Multi
			Light.Brightness = 1.5 * Multi
			
			script.Parent.Drop.Thump:Play()
			end
		end
	end
end