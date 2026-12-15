wait(math.random(1,1000)/500)
repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")
local lib = require(game.ReplicatedStorage.OreLibrary)

for i=1,4 do 
	spawn(function()
		while true do
			if script.Parent.Parent.Parent.Producing.Value then
						
		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)



				cash.Value = 5000000 -- How much the drops are worth
				part.TopSurface = "Smooth"
				part.BottomSurface = "Smooth"
				local DropTarget = script.Parent:FindFirstChild("Drop"..i)
				part.Material = Enum.Material.Granite
				part.BrickColor = BrickColor.new("Deep orange")
				local fuse = script.Parent.Emitt.Fire:Clone()
				fuse.Parent = part
				part.CFrame = DropTarget.CFrame - Vector3.new(0,0.1,0)
				part.Size=Vector3.new(1,1,1) -- Size of the drops
				local explodesound = script.Parent.Emitt.Explode:Clone()
				explodesound.Parent = part
				DropTarget.Thump:Play()
				local Connect = part.Touched:connect(function(Hit)
					if Hit:FindFirstChild("Fuel") then
						Hit:Destroy()
						local Explode = Instance.new("Explosion")
						Explode.Position = part.Position
						Explode.Parent = workspace
						if explodesound ~= nil then
							explodesound:Play()
						end
						local Chance = math.random(2,9)
						if Chance == 7 then
							part:Destroy()
						elseif cash.Value < 10^25 then
							cash.Value = cash.Value * 10
							part.Reflectance = part.Reflectance + 0.3
						end
					end
				end)
				repeat wait(1) until fuse == nil or fuse.Parent == nil
				Connect:Disconnect()
				repeat wait(1) until part == nil or part.Parent == nil
			end
			wait(1)
		end
	end) 

end