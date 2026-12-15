local count = 0
script.Parent.Lava.Touched:connect(function(hit)

		if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then
			if hit:FindFirstChild("WispGlow") and not hit.Anchored then
				pcall(function()
					count = count + 1
					if count >= 50 then
						count = 0
						local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
						if owner then
							game.PointsService:AwardPoints(owner.userId,90)
							game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+90RP",Color3.new(0.4,0.7,1),2,245520987)
						end
					end
					local tag = Instance.new("BoolValue",hit)
					tag.Name = "Tag"
					hit.Material = "Slate"
					hit.BrickColor=BrickColor.new("Dark stone grey")
					wait(0.08)
					hit.BrickColor=BrickColor.new("Bright violet")
					wait(0.08)
					hit.BrickColor=BrickColor.new("Hot pink")
					wait(0.08)
					local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
					
					if hit and hit:FindFirstChild("Cash") and owner then 
						local cash = game.ServerStorage.MoneyStorage:FindFirstChild(owner.Name)
						if cash and hit.Cash.Value > -10000 then
							
							cash.Value = cash.Value + math.floor(hit.Cash.Value*300)
		
							
							local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
							local Money = MoneyLib.HandleMoney(hit.Cash.Value*300)
							game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color3.new(1,1,1),1,298181829)
							
						end
					end
				end)
				
				hit:Destroy()
			else
				hit.Position = hit.Position + Vector3.new(math.random(-30,30),math.random(6,9),math.random(-30,30))
				local Owner = hit:GetNetworkOwner()
				hit.Anchored = true
				wait()
				if hit then
					script.Parent.Particle.WispGlow:Clone().Parent = hit
				end
				wait(3)
				if hit then
					hit.Anchored = false
					if Owner then
						hit:SetNetworkOwner(Owner)
					end
				end
			end
	end
end)