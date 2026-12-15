wait(math.random(1,1000)/500)
repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")
local lib = require(game.ReplicatedStorage.OreLibrary)
local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
while owner ~= nil do
	wait(1) -- How long in between drops

	if script.Parent.Parent.Parent.Producing.Value then
	
				
		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)



		cash.Value = 100000000 * (owner.Crates.Inferno.Value + 1) * (owner.Crates.Pumpkin.Value + 1) * game.ReplicatedStorage.MOTD.Value * (owner.Rebirths.Value + 1) -- How much the drops are worth
		part.TopSurface = "Smooth"
		part.BottomSurface = "Smooth"
		
		part.Material = "Neon"
		part.Transparency = 0.6
		part.Reflectance = 0.04
		
		part.BrickColor = BrickColor.new("Alder")
		part.CFrame = script.Parent.Drop.CFrame - Vector3.new(0,1,0)
		part.Size=Vector3.new(1,1,1) -- Size of the drops
		
		local function spawnghost()
			local Ghost = script.Parent.Ghost:Clone()
			Ghost.Parent = script.Parent.Ghosts
			Ghost.CFrame = CFrame.new(part.Position - Vector3.new(0,0.3,0)) * CFrame.Angles(0,math.rad(math.random(0,359)),0)
			Ghost.CanCollide = false
			Ghost.Anchored = true
			
			
			local ghostId = game.HttpService:GenerateGUID(false)
			
			Ghost.Touched:connect(function(hit)
				if hit:FindFirstChild("Cash") then
					
					local ghostCount = hit:FindFirstChild("ghostCount")
					if ghostCount == nil then
						ghostCount = Instance.new("IntValue")
						ghostCount.Name = "ghostCount"
						ghostCount.Parent = hit
					end
					
					local ghostTag = hit:FindFirstChild(ghostId)
					
					if ghostTag == nil and ghostCount.Value <= 10 then
						ghostTag = Instance.new("IntValue")
						ghostTag.Name = ghostId
						ghostTag.Parent = hit
						
						ghostCount.Value = ghostCount.Value + 1
					
						hit.Cash.Value = math.floor(hit.Cash.Value * 2)
						hit.Reflectance = hit.Reflectance + 0.01							
					end

				end
			end)
			
			game.CollectionService:AddTag(Ghost, "Ghost")
			local existingGhosts = game.CollectionService:GetTagged("Ghost")
			if #existingGhosts >= 6 then
				existingGhosts[1]:Destroy()
			end
		end
		
		part.Touched:connect(function(hit)
			if hit:FindFirstChild("Fuel") then
				hit:Destroy()
				spawnghost()
				part:Destroy()
			end
		end)				
	end

end
	
