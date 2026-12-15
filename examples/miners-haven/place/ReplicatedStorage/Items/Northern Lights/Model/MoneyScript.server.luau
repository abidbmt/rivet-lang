local count = 0
local charge = 0
script.Parent.Blades.PrimaryPart = script.Parent.Blades.Main
local function HackBuildIntoGames()
	if charge >= 25 then
		charge = 25
	elseif charge < 0 then
		charge = 0
	end
	script.Parent.Blades:SetPrimaryPartCFrame(script.Parent.Lava.CFrame - Vector3.new(0,16 * (1 - charge/20),0))
end
HackBuildIntoGames()
script.Parent.Lava.Touched:connect(function(hit)
		if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then

		pcall(function()
	
			count = count + 1

			if count >= 25 then
				charge = charge - 1
								local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)

				game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"-1 Charge",Color3.new(1,0,0),2)
				HackBuildIntoGames()
				count = 0
				if owner then
					spawn(function()
						game.PointsService:AwardPoints(owner.userId,5)
					end)
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+5RP",Color3.new(0.4,0.7,1),2,245520987)
				end
			end
			local tag = Instance.new("BoolValue",hit)
			tag.Name = "Tag"
			hit.Material = "Slate"
			hit.BrickColor=BrickColor.new("Dark stone grey")
			wait(0.08)
			hit.BrickColor=BrickColor.new("Black")
			wait(0.08)
			hit.BrickColor=BrickColor.new("Really black")
			wait(0.08)
			local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
			
			if hit and hit:FindFirstChild("Cash") and owner then 
				if hit:FindFirstChild("Fuel") then
					if hit:FindFirstChild("Sparkles") then
						charge = charge + 1
						game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+1 Charge",Color3.new(0,0,1),2)

						HackBuildIntoGames()
					end	
				else
					local cash = game.ServerStorage.MoneyStorage:FindFirstChild(owner.Name)
					if cash and hit.Cash.Value > -10000 then
						
						--3/27 doubled power BUFF
						--4/2 doubles power Buff AGAIN (x4 total)
						cash.Value = cash.Value + math.floor(hit.Cash.Value * 800 * (charge/5))
						
						local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
						local Money = MoneyLib.HandleMoney(math.floor(hit.Cash.Value * 800 * (charge/5)))
						game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color3.new(0,1,charge/5),1,298181829)
					end
				end
			end
		end)
		hit:Destroy()
	end
end)