

wait(math.random(1,1000)/500)
local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)

local lib = require(game.ReplicatedStorage.OreLibrary)

if owner then
	local WubTag = owner:FindFirstChild("Wub")
	
	if WubTag == nil then
		WubTag = Instance.new("BoolValue")
		WubTag.Name = "Wub"
		WubTag.Parent = owner
		WubTag.Value = false
	end 
	
	spawn(function()
		while wait(math.random(3,6)) do
			if owner and WubTag and WubTag.Value == false then
				WubTag.Value = true
				script.Parent.Drop.Wub:Play()
				game.ReplicatedStorage.Wub:FireClient(owner)
			--	game.ServerStorage.Wub:Invoke(owner)
				wait(4)
				WubTag.Value = false
			end
		end
	end)

	repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")
	while true do
			wait(0.1) -- How long in between drops
			for i=1,3 do
				if script.Parent.Parent.Parent.Producing.Value then
		
						
		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)



					cash.Value = math.random(300000,800000) * 1000
					part.CFrame = script.Parent.Drop.CFrame - Vector3.new(0,1.5,0)
					part.BrickColor = BrickColor.new("Bright purple")
					part.TopSurface = "Smooth"
					part.BottomSurface = "Smooth"
					part.Transparency = math.random(1,5)/10
					part.Reflectance = (math.random(1,20)-1)/20
					part.CFrame = script.Parent.Drop.CFrame
					part.Size=Vector3.new(1,1.5,1) -- Size of the drops
			script.Parent.Drop.Thump:Play()
				end
			end
	end
end