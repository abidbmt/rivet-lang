local count = 0
local multi = 1000

script.Parent.Lava.Touched:connect(function(hit)
		if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then

		pcall(function()
			count = count + 5
			if count >= 50 then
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
			hit.BrickColor=BrickColor.new("Baby blue")
			wait(0.08)
			hit.BrickColor=BrickColor.new("Pastel blue")
			wait(0.08)
			hit.BrickColor=BrickColor.new("Cyan")
			wait(0.08)
			
			local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
			
			if hit and hit:FindFirstChild("Cash") and owner then 
				local cash = game.ServerStorage.MoneyStorage:FindFirstChild(owner.Name)
				if cash and hit.Cash.Value > -10000 then
					
					if hit:FindFirstChild("Fire") == nil and hit:FindFirstChild("Radio") == nil and hit:FindFirstChild("Smoke") == nil and hit:FindFirstChild("Zapped") == nil and hit:FindFirstChild("Cursed") == nil then

						cash.Value = cash.Value + math.ceil(hit.Cash.Value*multi)
											
						local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
						local Money = MoneyLib.HandleMoney(math.ceil(hit.Cash.Value*multi))
						
						local Color = Color3.fromRGB(100 + 155 * (multi/400), 100, 100 + 155 * (multi/400))
						if multi < 0 then
							Color = Color3.fromRGB(255,100,100)
						end
						
						game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color,1,298181829)
						multi = multi - 1
					else
						game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"-25%",Color3.fromRGB(255,50,50),1,298181829)
						multi = multi - 25
					end
				
				end
			end
		end)
		hit:Destroy()
	end
end)
while wait(1.5) do
	if Multi < 400 then
		Multi = Multi + 1
	end
end