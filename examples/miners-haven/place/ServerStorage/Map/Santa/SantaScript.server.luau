local strings = {"ho ho ho! Holiday spirit never dies!."}

game.ReplicatedStorage.Click.OnServerEvent:connect(function(Player,Target)
	if Target.Parent == script.Parent then
		if Player:FindFirstChild("Santa") ~= nil then
			local Today = math.floor(os.time()/(60*60*24))
			if Player.Santa.Value < Today then
				Player.Santa.Value = Today
				script.Parent.Hitfox.Sound:Play()
				local Chance = math.random(1,8)
				if Chance == 1 or Chance == 2 then
					game.ReplicatedStorage.Hint:FireClient(Player,"You got a Unreal box!")
					Player.Crates.Unreal.Value = Player.Crates.Unreal.Value + 1
					game.ReplicatedStorage.Currency:FireClient(Player,Target,"+1 Unreal Box",Color3.fromRGB(144, 255, 170),3,131144461)					
				elseif Chance == 3 then
					local Amount = 20
					game.ReplicatedStorage.Hint:FireClient(Player,"Woah! You got "..Amount.."uC!")
					Player.Crystals.Value = Player.Crystals.Value + Amount
					game.ReplicatedStorage.Currency:FireClient(Player,Target,"+"..Amount.."uC",Color3.new(1,0,0.7),2,373341604)	
					-- Game Analytics Currency Reporting
					local CrystalsGained = 20
					local ProductName = "santa"
					if true then
						ProductName = ProductName or "unknown"
						game.ServerStorage.CurrencyEvent:Fire(Player, "Crystals", CrystalsGained, "granted", ProductName)
					end
					-- Game Analytics Currency Reporting						
				elseif Chance == 4 then
					game.ReplicatedStorage.Hint:FireClient(Player,"OMGGG! You got an inferno box!")
					game.ReplicatedStorage.SystemAlert:FireAllClients(Player.Name.." found an Inferno Box!")	
					Player.Crates.Inferno.Value = Player.Crates.Inferno.Value + 1
					game.ReplicatedStorage.Currency:FireClient(Player,Target,"+1 Inferno Box",Color3.new(1, 6/25, 0),4,131144461)	
				elseif Chance == 5 then
					local Amount = 30
					game.ReplicatedStorage.Hint:FireClient(Player,"Woah! You got "..Amount.."uC!")
					Player.Crystals.Value = Player.Crystals.Value + Amount
					game.ReplicatedStorage.Currency:FireClient(Player,Target,"+"..Amount.."uC",Color3.new(1,0,0.7),2,373341604)	
					-- Game Analytics Currency Reporting
					local CrystalsGained = 30
					local ProductName = "santa"
					if true then
						ProductName = ProductName or "unknown"
						game.ServerStorage.CurrencyEvent:Fire(Player, "Crystals", CrystalsGained, "granted", ProductName)
					end
					-- Game Analytics Currency Reporting					
				else
					game.Lighting.JetPack:Clone().Parent = Player.Backpack		
					game.ReplicatedStorage.Hint:FireClient(Player,"Yooo! Santa gave you a Jetpack!")
																		
				end
			else
				local String = strings[math.random(1,#strings)]
				game.ReplicatedStorage.Currency:FireClient(Player,Target,String,Color3.new(0.6,0.6,0.6),3)
			end
		end
	end
end)