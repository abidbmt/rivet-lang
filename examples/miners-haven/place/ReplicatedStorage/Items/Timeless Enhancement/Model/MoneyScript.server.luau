local count = 0
script.Parent.Lava.Touched:connect(function(hit)
		if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then

		pcall(function()
			count = count + 1
			if count >= 50 then
				count = 0
				local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
				if owner then
					game.PointsService:AwardPoints(owner.userId,12)
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+12RP",Color3.new(0.4,0.7,1),2,245520987)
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
					
				local Multi = 300
				local col = Color3.new(0.3,1,0.7)
				local Count = #hit:GetChildren() 
				if Count > 40 then
					Multi = 20
					col = Color3.new(0.6,0.6,0.6)
				else
					Multi = (Multi - (Count * 6))
				end				
					
				local cash = game.ServerStorage.MoneyStorage:FindFirstChild(owner.Name)
				if cash and hit.Cash.Value > -10000 then
					cash.Value = cash.Value + math.floor(hit.Cash.Value*Multi)
					
					local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
					local Money = MoneyLib.HandleMoney(hit.Cash.Value*Multi)
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,col,1,298181829)
				end
			end
		end)
		hit:Destroy()
	end
end)