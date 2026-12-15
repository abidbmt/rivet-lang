local Count = 0
local CombinedValue = 0

repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")
local lib = require(game.ReplicatedStorage.OreLibrary)

script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("TIX") == nil then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="TIX"
			
			Count = Count + 1
			
			for i,Child in pairs(hit:GetChildren()) do
				if script:FindFirstChild(Child.Name) == nil then
					Child:Clone().Parent = script
				end
			end			
			
			CombinedValue = CombinedValue + hit.Cash.Value

			if Count >= 10 then
				if script.Parent.Parent.Parent.Producing.Value then
					
					for i=1,6 do
						local Tix = script.Parent.Tix:Clone()
						Tix.Name = "DroppedPart"
						Tix.Reflectance = 2
	
						local tag=Instance.new("BoolValue",Tix)
						tag.Name="TIX"
						
						for i,Child in pairs(script:GetChildren()) do
							Child:Clone().Parent = Tix
						end					
						Tix.Anchored = false
						Tix.Parent = workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name)
						Tix:SetNetworkOwner(hit:GetNetworkOwner())
						local cash = Instance.new("NumberValue",Tix)
						cash.Name = "Cash"
						cash.Value = math.ceil(CombinedValue/6)
						Tix.CFrame = script.Parent.Upgrade.CFrame + Vector3.new(math.random(-5,5)/10,math.random(-5,5)/10,math.random(-5,5)/10)

						game.PhysicsService:SetPartCollisionGroup(Tix, "DroppedOre")
						
					end
					
					script:ClearAllChildren()
					CombinedValue = 0
					Count = 0
				
				end
			end

		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Gold")
		end
	end
end)