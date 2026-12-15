local count = 0

local lib = require(game.ReplicatedStorage.OreLibrary)

script.Parent.Lava.Touched:connect(function(hit)
		if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then

		pcall(function()
			local chance = math.random(1,100)
			if chance == 50 then
				local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
				if owner then
					local Amount = math.random(-15,-1)
					game.PointsService:AwardPoints(owner.userId,Amount)
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,Amount.."RP",Color3.new(1,0.4,0.6),2,245520987)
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
					cash.Value = cash.Value + (hit.Cash.Value + math.random(-10000,10000)) * (math.random(-50,450)/10)
										
					local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
					local Money = MoneyLib.HandleMoney((hit.Cash.Value + math.random(-10000,10000)) * (math.random(-50,450)/10))
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color3.new(math.random(60,90)/100,0.3,math.random(70,100)/100),1,298181829)
					if cash.Value < 0 then
						cash.Value = 0.1
					end
				end
			end
		end)
		hit:Destroy()
	end
end)

wait()

if script.Parent.Parent.Parent.Producing.Value then
	for i,v in pairs(script.Parent.BlossomTree.Leaves:GetChildren()) do
		local CF = v.CFrame
		v.Anchored = false
		v.Parent = workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name)
		
		v.CFrame = CF
		v.Cash.Value = math.random(1,50000)
	end
end