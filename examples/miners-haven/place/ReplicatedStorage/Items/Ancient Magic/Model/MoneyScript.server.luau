local count = 0

local otherfurnaces = {}

local function scan()
	otherfurnaces = {}
	for i,Child in pairs(script.Parent.Parent.Parent:GetChildren()) do
		if Child:FindFirstChild("Model") and Child.Model:FindFirstChild("Lava") and Child.Model.Lava:FindFirstChild("TeleportSend") == nil and Child:FindFirstChild("Coal") == nil and Child ~= script.Parent.Parent then
			table.insert(otherfurnaces, Child.Model.Lava)
		end
	end
end


wait(1)
scan()
script.Parent.Parent.Parent.ChildAdded:connect(function(Child)
	wait()
	if Child and Child:FindFirstChild("Model") and Child.Model:FindFirstChild("Lava") and Child.Model.Lava:FindFirstChild("TeleportSend") == nil and Child:FindFirstChild("Coal") == nil then
		table.insert(otherfurnaces, Child.Model.Lava)
	end
end)
script.Parent.Parent.Parent.ChildRemoved:connect(function(Child)
	if Child and Child:FindFirstChild("Model") and Child.Model:FindFirstChild("Lava") then
		for i,Furnace in pairs(otherfurnaces) do
			if Furnace == Child.Model.Lava then
				table.remove(otherfurnaces,i)
			end
		end
	end
end)

script.Parent.Lava.Touched:connect(function(hit)
		if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then

		pcall(function()
			count = count + 1
			if count >= 80 then
				count = 0
				local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
				if owner then
					game.PointsService:AwardPoints(owner.userId,6)
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+6RP",Color3.new(0.4,0.7,1),2,245520987)
				end
			end
			
			if hit:FindFirstChild("AncientCloned") == nil and #otherfurnaces > 0 then
				local tagg = Instance.new("BoolValue",hit)
				tagg.Name = "AncientCloned"
				local copy = hit:Clone()
				local furnace = otherfurnaces[math.random(1,#otherfurnaces)]
				copy.Parent = hit.Parent
				copy.CFrame = furnace.CFrame + Vector3.new(math.random(-10,10)/10,4 + math.random(-10,10)/10,math.random(-10,10)/10) 
				copy:SetNetworkOwner(hit:GetNetworkOwner())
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
					cash.Value = cash.Value + math.floor(hit.Cash.Value*35)
					
					local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
					local Money = MoneyLib.HandleMoney(hit.Cash.Value*35)
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color3.new(0.3,0.9,0.7),1,298181829)
				end
			end
		end)
		hit:Destroy()
	end
end)