local count = 0


local Owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
local ownercash = game.ServerStorage.MoneyStorage:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)


script.Parent.Lava.Touched:connect(function(hit)
		if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then

		pcall(function()
			count = count + 1
			if count >= 200 then
				count = 0
				local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
				if owner then
					game.PointsService:AwardPoints(owner.userId,35)
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+35RP",Color3.new(0.4,0.7,1),2,245520987)
				end
			end
			local tag = Instance.new("BoolValue",hit)
			tag.Name = "Tag"
			hit.Material = "Neon"
			hit.BrickColor=BrickColor.new("Bright red")
			wait(0.08)
			hit.BrickColor=BrickColor.new("Really red")
			wait(0.08)
			hit.BrickColor=BrickColor.new("White")
			wait(0.08)
			local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
			
			if hit and hit:FindFirstChild("Cash") and owner then 
				local cash = game.ServerStorage.MoneyStorage:FindFirstChild(owner.Name)
				if cash and hit.Cash.Value > -10000 then
					if hit.Reflectance <= 0 then
						if true then
							local Multi = 1
							
							if ownercash then
								if ownercash.Value < 10^4 then
									Multi = 10
								elseif ownercash.Value < 10^7 then
									Multi = 100
								elseif ownercash.Value < 10^10 then
									Multi = 10000
								elseif ownercash.Value < 10^13 then
									Multi = 10000000
								elseif ownercash.Value < 10^16 then
									Multi = 100000000
								elseif ownercash.Value < 10^19 then
									Multi = 10000000000
								elseif ownercash.Value < 10^22 then
									Multi = 500000000000
								elseif ownercash.Value < 10^25 then
									Multi = 1000000000000
								elseif ownercash.Value < 10^28 then
									Multi = 2000000000000
								elseif ownercash.Value < 10^34 then
									Multi = 3000000000000
								elseif ownercash.Value < 10^43 then
									Multi = 50000000000000
								elseif ownercash.Value < 10^48 then
									Multi = 600000000000000
								elseif ownercash.Value < 10^65 then
									Multi = 700000000000000
								elseif ownercash.Value < 10^94 then
									Multi = 25000000000000000
								else
									Multi = 79999999999999999
								end
							else
								warn("Mine could not find owner")
								Multi = 10000
							end
							
							cash.Value = cash.Value + math.floor(hit.Cash.Value * Multi)
							
							local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
							local Money = MoneyLib.HandleMoney(hit.Cash.Value * Multi)
							game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color3.new(0.7,0,0),1,298181829)
															
							
						end
					end
				end
			end
		end)
		hit:Destroy()
	end
end)

