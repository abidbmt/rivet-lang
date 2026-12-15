local count = 0
script.Parent.Lava.Touched:connect(function(hit)
		if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then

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
			local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
			
			if hit and hit:FindFirstChild("Cash") and owner then
				local cash = game.ServerStorage.MoneyStorage:FindFirstChild(owner.Name) 
				if cash and hit.Cash.Value > -10000 then
					cash.Value = cash.Value + (hit.Cash.Value * 100)
										
					local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
					local Money = MoneyLib.HandleMoney((hit.Cash.Value * 100))
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color3.new(0.9,0.4,0.9),1,298181829)
				end
			end
		end)
		hit:Destroy()
	end
end)