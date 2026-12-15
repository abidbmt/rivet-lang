
wait(math.random(1,1000)/500)
repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")

wait(1)

local lib = require(game.ReplicatedStorage.OreLibrary)

local function scan()
	for i,Child in pairs(script.Parent.Parent.Parent:GetChildren()) do
		if Child.Name == script.Parent.Parent.Name and Child ~= script.Parent.Parent then
			return false
		end
	end
	return true
end

local ores = {}
-- *1.013 every second
-- 400 counts


if scan() then
	while wait(1) do

		for i,Ore in pairs(ores) do
			if Ore and Ore.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then
				local Val = Ore:FindFirstChild("SymCount")
				if Val and Val.Value < 400 and Ore:FindFirstChild("Cash") then
					Val.Value = Val.Value + 1
					Ore.Cash.Value = math.ceil(Ore.Cash.Value *1.013)
				end
			else
				table.remove(ores,i)
			end
		end	

	
				local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)

		
			if script.Parent.Parent.Parent:FindFirstChild("PartColor") then
				part.BrickColor=script.Parent.Parent.Parent.PartColor.Value
			end
			
			local Count = Instance.new("IntValue")
			Count.Name = "SymCount"
			Count.Parent = part
		

			cash.Value = math.random(10000000) * 5000 -- How much the drops are worth

			script.Parent.FirePart.Fire:Clone().Parent = part
			part.Material = "Neon"
			part.Reflectance = 0
			part.Transparency = 0
			part.BrickColor = BrickColor.new("Dark blue")
			
			
			local Fire = script.Parent.FirePart.Fire:Clone()
			Fire.Parent = part
			
			
		
			part.Size=Vector3.new(1,1,1) -- Size of the drops
	
			script.Parent.Drop.Thump:Play()
			
			part.CFrame = script.Parent.Drop.CFrame 
						
			table.insert(ores,part)
			

						
	
		end
		
	

end