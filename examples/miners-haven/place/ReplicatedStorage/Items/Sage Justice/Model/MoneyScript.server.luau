local count = 0
script.Parent.Lava.Touched:connect(function(hit)
		if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then

		pcall(function()
			count = count + 1
			if count >= 100 then
				count = 0
				local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
				if owner then
					game.PointsService:AwardPoints(owner.userId,17)
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+10RP",Color3.new(0.4,0.7,1),2,245520987)
				end
			end
			local tag = Instance.new("BoolValue",hit)
			tag.Name = "Tag"
			hit.Material = "Slate"
			hit.BrickColor=BrickColor.new("Earth green")
			wait(0.08)
			hit.BrickColor=BrickColor.new("Bright green")
			wait(0.08)
			hit.BrickColor=BrickColor.new("Lime green")
			wait(0.08)
			local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
			
			if hit and hit:FindFirstChild("Cash") and owner then 
				local cash = game.ServerStorage.MoneyStorage:FindFirstChild(owner.Name)
				if cash and hit.Cash.Value > -10000 then
					
					local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
						
					if hit.Reflectance <= 0.12 then -- Blind Justice Style
		
						cash.Value = cash.Value + math.floor(hit.Cash.Value * 2500000000 * (1 - hit.Reflectance*2) )
											

						local Money = MoneyLib.HandleMoney(math.floor(hit.Cash.Value * 2500000000 * (1 - hit.Reflectance*2) ))
						game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color3.new(1,1,0.5),1,298181829)
						
					else -- Sage Redeemer Style
						
						if hit.Reflectance > 6 then
							hit.Reflectance = 6
						end					
						cash.Value = cash.Value + math.floor(hit.Cash.Value * 25 * hit.Reflectance)	
						local Money = MoneyLib.HandleMoney(math.floor(hit.Cash.Value * 25 * hit.Reflectance))
						game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color3.new(0,0.8,0.4),1,106805531)	
							
					end
				end
			end
		end)
		hit:Destroy()
	end
end)


local Frogs = {} -- THE FROGS WILL CROAK AGAIN!!!!!!

for i,v in pairs(script.Parent:GetChildren()) do
	if v.Name == "Frog" then
		table.insert(Frogs,v)
	end
end

while script.Parent do
	for i,Frog in pairs(Frogs) do
		spawn(function()
			wait(math.random(1,120)/100)
			if Frog and Frog:FindFirstChild("Croak") then
				Frog.Croak:Play()
			end
		end)
	end
	wait(math.random(3,30))
end