local count = 0

local eggy = 0
local total = 0
local MoneyLib = require(game.ReplicatedStorage.MoneyLib)

script.Parent.Lava.Touched:connect(function(hit)

	if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil then
		pcall(function()
		
			local tag = Instance.new("BoolValue",hit)
			tag.Name = "Tag"
			hit.Material = "Slate"
			hit.BrickColor=BrickColor.new("Dark stone grey")
			wait(0.08)
			hit.BrickColor=BrickColor.new("Black")
			wait(0.08)
			hit.BrickColor=BrickColor.new("Really black")
			wait(0.08)

			eggy = eggy + 1
			total = total + hit.Cash.Value
			
			if eggy >= 20 then
				local egg = script.Parent.Egg:Clone()
				egg.Parent = workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name)
				egg.Position = egg.Position + Vector3.new(math.random(-150,150),100,math.random(-100,100))
				local eggreward = total
				eggy = 0
				total = 0
				local DB = true
				
				egg.Material = Enum.Material.Foil
				egg.BrickColor = BrickColor.Random()
				egg.Anchored = false
				egg.CanCollide = true
				
				egg.Touched:connect(function(Hit)
					local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)	
					local Human = Hit.Parent:FindFirstChild("Humanoid")
					if Human and owner and DB and egg.Transparency == 0 then
						local Player = game.Players:GetPlayerFromCharacter(Human.Parent)
						if Player and Player == owner then
							DB = false
							if Player:DistanceFromCharacter(egg.Position) > 10 then
								egg:Destroy()
							else
								local cash = game.ServerStorage.MoneyStorage:FindFirstChild(owner.Name)
						
								if cash and total > -10000 then
									
									egg.Transparency = 0.5									
									
									cash.Value = cash.Value + math.ceil(total*125)
											
									local Money = MoneyLib.HandleMoney(total*125)							
									game.ServerStorage.Currency:Fire(owner,egg,"+"..Money,Color3.new(1,1,1),1,298181829)
									spawn(function()
										game.PointsService:AwardPoints(owner.userId,10)
									end)
									game.ServerStorage.Currency:Fire(owner,egg,"+10RP",Color3.new(0.4,0.7,1),1.5,245520987)
									
									
									spawn(function()
										wait(2)
										egg:Destroy()
									end)

								end					
							end
						end
					end				
				end)
				game.Debris:AddItem(egg,120) -- Egg expires after 2 minutes
				
			end
			

		end)
		hit:Destroy()
	end
end)



