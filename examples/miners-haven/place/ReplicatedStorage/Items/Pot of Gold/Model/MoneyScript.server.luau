local count = 0
script.Parent.Lava.Touched:connect(function(hit)

		if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then

		pcall(function()

			local tag = Instance.new("BoolValue",hit)
			tag.Name = "Tag"
			hit.Material = "Slate"
			hit.BrickColor=BrickColor.new("Bronze")
			wait(0.08)
			hit.BrickColor=BrickColor.new("Bright orange")
			wait(0.08)
			hit.BrickColor=BrickColor.new("Deep orange")
			wait(0.08)
			local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
			
			if hit and hit:FindFirstChild("Cash") and owner then
				local cash = game.ServerStorage.MoneyStorage:FindFirstChild(owner.Name) 
				if cash and hit.Cash.Value > -10000 then
					
					local multi = 100
					if hit.Reflectance <= 0 then
						multi = 5000
					elseif hit.Reflectance <= 0.1 then
						multi = 1000
					elseif hit.Reflectance <= 0.25 then
						multi = 500
					elseif hit.Reflectance <= 1 then
						multi = 200
					end
					cash.Value = cash.Value + math.floor(hit.Cash.Value*multi)

					
					local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
					local Money = MoneyLib.HandleMoney(math.floor(hit.Cash.Value*multi))
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color3.new(1, 208/255, 67/255),2,198717452)
					
				end
			end
		end)
		hit:Destroy()
	end
end)