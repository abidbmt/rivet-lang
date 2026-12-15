


wait(math.random(1,1000)/500)
repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")

wait(1)
local lib = require(game.ReplicatedStorage.OreLibrary)
local Leaves = {}
for i,v in pairs(script.Parent:GetChildren()) do
	if v.Name == "Leaf" then
		table.insert(Leaves,v)
	end
end

while #Leaves > 0 do
		
	if script.Parent.Parent.Parent.Producing.Value then
		
		if #Leaves > 0 then
			local Index = math.random(1,#Leaves)
			local Leaf = Leaves[Index]
			table.remove(Leaves,Index)
			Leaf:Destroy()
		else
			break;
		end

				
		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)


game.PhysicsService:SetPartCollisionGroup(part,"Default")

		cash.Value = 0 -- How much the drops are worth
		part.Material = "Grass"
		part.Reflectance = 0
		part.Transparency = 0
		part.BrickColor = BrickColor.new("Deep orange")
		part.CFrame = script.Parent.Drop.CFrame 
	
		part.Size=Vector3.new(1.3,1.3,1.3) -- Size of the drops

		script.Parent.Drop.Thump:Play()
		
		local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)

		
		local Upgraded = false
		
		part.Touched:connect(function(Hit)
			if Hit:FindFirstChild("Cash") and Hit:IsDescendantOf(workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name)) and not Upgraded then
				if Hit:FindFirstChild("Breeze") == nil or Hit.Breeze.Value < 7 then
					Upgraded = true
					game.ServerStorage.Currency:Fire(owner,Hit,"+50%",Color3.new(1,0.7,0.3),1,148746016)
					Hit.Cash.Value = Hit.Cash.Value * 1.5
					Hit.Reflectance = Hit.Reflectance + 0.1
					if Hit:FindFirstChild("Breeze") == nil then
						local Breeze = Instance.new("IntValue")
						Breeze.Name = "Breeze"
						Breeze.Parent = Hit
					else
						Hit.Breeze.Value = Hit.Breeze.Value + 1
					end
					part:Destroy()
				end
			end
		end)
		
		repeat wait(1) until Upgraded or part == nil or part.Parent == nil
		
		--[[
		while wait(1) do
			if part and part.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then
				if Count < 400 then
					part.Cash.Value = part.Cash.Value * 1.013
					Count = Count + 1
				else
					toggleFire(false)
				end
			else
				wait()
				break
			end
		end
		]]
		
		wait(2)
	end
end
