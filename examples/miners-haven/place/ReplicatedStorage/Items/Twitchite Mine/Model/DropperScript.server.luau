wait(math.random(1,1000)/500)
repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")
local lib = require(game.ReplicatedStorage.OreLibrary)

local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
if owner then

	while owner do
			
		if script.Parent.Parent.Parent.Producing.Value then
	
					
		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)



			cash.Value = math.random(50000,3000000) * 200 * (1 + owner.TwitchPoints.Value/7) -- How much the drops are worth
			part.Reflectance = math.random(0,5)/100
			part.CFrame = script.Parent.Drop.CFrame - Vector3.new(0,1,0)
			part.Size=Vector3.new(1,1,1) -- Size of the drops
			part.BrickColor = BrickColor.new("Really red")
		
			part.TopSurface = "Smooth"
			part.BottomSurface = "Smooth"
			part.BrickColor = BrickColor.new("Magenta")
			Instance.new("PointLight",part).Brightness = 0.2
			part.Transparency = 0
			part.Material = Enum.Material.Sand
			script.Parent.Drop.Thump:Play()
		end
		wait(0.7)
	end
end