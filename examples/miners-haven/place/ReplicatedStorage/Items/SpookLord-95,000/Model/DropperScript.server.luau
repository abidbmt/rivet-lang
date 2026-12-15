wait(math.random(1,1000)/500)
repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")
local lib = require(game.ReplicatedStorage.OreLibrary)
local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
while owner ~= nil do
		wait(1) -- How long in between drops
	for i=1,2 do
		if script.Parent.Parent.Parent.Producing.Value then
		
					
		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)



			cash.Value = 1000000 * (owner.Crates.Inferno.Value + 1) * game.ReplicatedStorage.MOTD.Value * (owner.Rebirths.Value + 1) -- How much the drops are worth
			part.TopSurface = "Smooth"
			part.BottomSurface = "Smooth"
			
			part.Material = "Neon"
			part.Transparency = 0.6
			part.Reflectance = 0.06
			if i==1 then
				part.BrickColor = BrickColor.new("Alder")
				part.CFrame = script.Parent.Drop.CFrame - Vector3.new(0,1,0)
				part.Size=Vector3.new(1,1,1) -- Size of the drops
			else
				part.BrickColor = BrickColor.new("Bright red")
				part.CFrame = script.Parent.Drop.CFrame + Vector3.new(math.random(-20,20),math.random(-3,10),math.random(-20,20))
				part.Rotation = Vector3.new(math.random(-180,180),math.random(-180,180),math.random(-180,180))
				local Scale = math.random(1,15)/3
				cash.Value = cash.Value * Scale
				part.Size = Vector3.new(Scale,Scale,Scale)
				part.Transparency = 1-(Scale/10)
			end
			local GhostChance = math.random(1,100)
			if GhostChance == 77 then
				local Ghost = script.Parent.Ghost:Clone()
				Ghost.Parent = script.Parent.Ghosts
				Ghost.CFrame = script.Parent.Ghost.CFrame + Vector3.new(math.random(-60,60),math.random(-12,-5),math.random(-60,60))
				Ghost.Rotation = Vector3.new(math.random(-180,180),math.random(-180,180))
				
				Ghost.Touched:connect(function(hit)
					if hit:FindFirstChild("Cash") then
						if hit:FindFirstChild("Ghosted") == nil then
							local tag=Instance.new("BoolValue",hit)
							tag.Name="Ghosted"
							hit.Cash.Value = math.floor(hit.Cash.Value * 3)
							hit.Reflectance = hit.Reflectance + 0.04
						end
					end
				end)
				game.Debris:AddItem(Ghost,math.random(30,200))
			end
		end
	end
end