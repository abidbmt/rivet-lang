local count = 0
local multi = 1
script.Parent.Lava.Touched:connect(function(hit)
		if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then

		pcall(function()
			count = count + 1
			if count >= 100 then
				count = 0
				local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
				if owner then
					game.PointsService:AwardPoints(owner.userId,35)
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+35RP",Color3.new(0.4,0.7,1),2,245520987)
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
					
					local truemulti = multi
					if truemulti >= 1700 then
						truemulti = 2000
					end					
					
					cash.Value = cash.Value + math.ceil(hit.Cash.Value * truemulti)
					
					local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
					local Money = MoneyLib.HandleMoney(hit.Cash.Value * truemulti)
					
					if hit:FindFirstChild("Fuel") then

						if multi < 2000 then
							multi = multi + 1
						end
						
						game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"x"..truemulti,Color3.fromRGB(255,135,75),1,298181829)
					else
						game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color3.new(0.4,0.4 + (0.6 * (truemulti/2000)) ,0.4 + (0.2 * (truemulti/2000))),1,298181829)
					end
					
				end
			end
		end)
		hit:Destroy()
	end
end)

while wait(1) do
	if multi > 900 then
		multi = multi - 25
	elseif multi > 750 then
		multi = multi - 20
	elseif multi > 500 then
		multi = multi - 15
	elseif multi > 250 then
		multi = multi - 10
	elseif multi > 100 then
		multi = multi - 7
	elseif multi > 50 then
		multi = multi - 5
	elseif multi > 25 then
		multi = multi - 3
	elseif multi > 1 then
		multi = multi - 1
	end
	if multi > 5 then
		script.Parent.MiniLava.Multi.Enabled = true
	else
		script.Parent.MiniLava.Multi.Enabled = false
	end
	script.Parent.MiniLava.Multi.TextLabel.Text = "x"..multi
end