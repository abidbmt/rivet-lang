
local timeleft = 0

local DB = true
game.ReplicatedStorage.RemoteDrop.OnServerEvent:connect(function(player)
	if player.ActiveTycoon.Value == script.Parent.Parent.Parent then
		if DB then
			DB = false
			timeleft = timeleft + 1
			wait(0.2)
			DB = true
		end
	end
end)

local mode = true

spawn(function()
	while wait(1) do
		if timeleft < 1 then
			if mode then
				mode = false
				for i,v in pairs(script.Parent:GetChildren()) do
					if v.Name == "Crystals" then
						v.Transparency = 0.8
						if v:FindFirstChild("PointLight") then
							v.PointLight.Enabled = false
						end
					end
				end
			end
		else
			if not mode then
				mode = true
				for i,v in pairs(script.Parent:GetChildren()) do
					if v.Name == "Crystals" then
						v.Transparency = 0.5
						if v:FindFirstChild("PointLight") then
							v.PointLight.Enabled = true
						end
					end
				end
			end
			timeleft = timeleft - 1
		end
	end
end)

local count = 0
script.Parent.Lava.Touched:connect(function(hit)
		if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then

		pcall(function()
			count = count + 1
			if count >= 70 then
				count = 0
				local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
				if owner then
					local Amount = (mode and 15) or 3
					game.PointsService:AwardPoints(owner.userId,Amount)
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Amount.."RP",Color3.new(0.4,0.7,1),2,245520987)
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
					
					local multi = (mode and 200) or 40		
					if hit:FindFirstChild("Educated") and not hit.Educated.Enabled then
						multi = multi * 1.5
					end			
					
					cash.Value = cash.Value + math.floor(hit.Cash.Value * ((mode and 200) or 40) ) 
										
					local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
					local Money = MoneyLib.HandleMoney(hit.Cash.Value * ((mode and 200) or 40))
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,
						(mode and Color3.new(0.2,1,0.5)) or Color3.new(0.7,0.7,0.7),1,215468456)
				end
			end
		end)
		hit:Destroy()
	end
end)
