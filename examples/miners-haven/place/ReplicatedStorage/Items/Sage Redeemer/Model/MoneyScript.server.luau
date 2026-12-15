local count = 0
script.Parent.Lava.Touched:connect(function(hit)
		if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then

		pcall(function()
			count = count + 1
			if count >= 90 then
				count = 0
				local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
				if owner then
					game.PointsService:AwardPoints(owner.userId,5)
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
				local cash = game.ServerStorage.MoneyStorage:FindFirstChild(owner.Name)
				if cash and hit.Cash.Value > -10000 then
					
					if hit.Reflectance > 5 then
						hit.Reflectance = 5
					end
			

					cash.Value = cash.Value + math.ceil(hit.Cash.Value*10*hit.Reflectance)
											
					local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
					
					local Money = MoneyLib.HandleMoney(math.ceil(hit.Cash.Value*10*hit.Reflectance))
					
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color3.new(0,0.8,0.4),1,106805531)
					
				end
			end
		end)
		hit:Destroy()
	end
end)

local Frogs = {}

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