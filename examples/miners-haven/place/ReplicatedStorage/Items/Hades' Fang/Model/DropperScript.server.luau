


wait(math.random(1,1000)/500)
repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")

wait(1)

local lib = require(game.ReplicatedStorage.OreLibrary)
while true do
		
	if script.Parent.Parent.Parent.Producing.Value then

				
		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)

	
	game.PhysicsService:SetPartCollisionGroup(part,"Default") -- undo any shenanegans


		cash.Value = 10000000 -- How much the drops are worth
		part.Material = "Granite"
		part.Reflectance = 0
		part.Transparency = 0
		part.BrickColor = BrickColor.new("White")
		part.CFrame = script.Parent.Drop.CFrame 
	
		part.Size=Vector3.new(1.2,1.2,1.2) -- Size of the drops

		script.Parent.Drop.Thump:Play()
		
		local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)

		
		
		
		part.Touched:connect(function(Hit)
			if Hit:FindFirstChild("Cash") and Hit:IsDescendantOf(workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name)) then
				for i,Child in pairs(Hit:GetChildren()) do
					if Child.Name ~= "Cash" and Child.Name ~= "Tracker" and Child.Name ~= "OreInfo" then
						local existing = part:FindFirstChild(Child.Name)
						if existing == nil then
							Child.Parent = part
						else
							if existing:IsA("IntValue") or existing:IsA("NumberValue") then
								existing.Value = existing.Value + Child.Value
							end
						end
					end
				end
				part.Cash.Value = part.Cash.Value + math.ceil(Hit.Cash.Value * 1.2)
				if Hit.Reflectance > 0 then
					part.Reflectance = part.Reflectance + Hit.Reflectance 
				end
				Hit:Destroy()
			end
		end)
		
		repeat wait(1) until part == nil or part.Parent == nil
		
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
		
	end
end
