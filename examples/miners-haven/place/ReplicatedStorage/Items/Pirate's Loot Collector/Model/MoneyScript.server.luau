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
					if hit.Reflectance < 0.01 then
					cash.Value = cash.Value + math.floor(((hit.Cash.Value ^ 1.1) + 500) * 15000)
					
					local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
					local Money = MoneyLib.HandleMoney(math.floor(((hit.Cash.Value ^ 1.1) + 500) * 15000))
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color3.new(0.85,0.8,0),1,138129320)
					end
				end
			end
		end)
		hit:Destroy()
	end
end)

