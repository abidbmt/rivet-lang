local count = 0
script.Parent.Lava.Touched:connect(function(hit)

		if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then
		
			pcall(function()
				count = count + 1
				if count >= 100 then
					count = 0
					local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
					if owner then
						local Amount = math.random(1,20)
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
					if cash and hit.Cash.Value > 0 then

						
						local sound = 298181829
						local color = Color3.new(0.4,1,0.6)		
						local multi = 1
						
						if hit:FindFirstChild("Sparkles") then
							script.Parent.Charge.Value = script.Parent.Charge.Value + 1
							multi = 1.25
							sound = 528781006
							color = Color3.new(0,1,1)
						end						
	
						cash.Value = cash.Value + math.ceil(hit.Cash.Value * (5 + script.Parent.Charge.Value) * multi)	
						
						local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
						local Money = MoneyLib.HandleMoney(math.ceil(hit.Cash.Value * (5 + script.Parent.Charge.Value) * multi))
						
						game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,color,1,sound)					
					end
				end
			end)
			
		hit:Destroy()
	end
end)

local Reys = {}
for i,Model in pairs(script.Parent:GetChildren()) do
	if Model.Name == "Ray" then
		table.insert(Reys,Model)
		Model.Upgrade.Touched:connect(function(hit)		
			if Model.Upgrade.Transparency ~= 1 then
				if hit:FindFirstChild("Cash") then
					
					if hit:FindFirstChild("Dreamcatcher") == nil then
						
						local tag = Instance.new("BoolValue")
						tag.Name = "Dreamcatcher"
						tag.Parent = hit
						
						hit.Cash.Value = math.ceil(hit.Cash.Value * 5)
						hit.Reflectance = hit.Reflectance + 0.1						
						
						if hit:FindFirstChild("Sparkles") == nil then
							Instance.new("Sparkles",hit)
						end
					end
				else
					Model.Upgrade.BrickColor = BrickColor.new("Black")
					Model.Upgrade.Error:Play()
					wait(0.1)
					Model.Upgrade.BrickColor = BrickColor.new("Pastel Blue")	
				end
			end
		end)
	end
end

local function Update()
	if script.Parent.Charge.Value < 0 then
		script.Parent.Charge.Value = 0
	end
	if script.Parent.Charge.Value > 45 then
		script.Parent.Charge.Value = 45
	end
	print(script.Parent.Charge.Value)
	
	for i,Rey in pairs(Reys) do
		if i * 10 >= script.Parent.Charge.Value and Rey.Upgrade.Transparency ~= 1 then	
			for e,Child in pairs(Rey:GetChildren()) do
				Child.Transparency = 1
				if Child.Name == "Core" then
					Child.Light.Enabled = false
				end
			end		
		elseif i * 10 < script.Parent.Charge.Value and Rey.Upgrade.Transparency ~= 0.6 then
			for e,Child in pairs(Rey:GetChildren()) do
				Child.Transparency = 0.6
				if Child.Name == "Core" then
					Child.Light.Enabled = true
				end				
			end				
		end		
	end	
end

script.Parent.Charge.Changed:connect(Update)

Update()

while script.Parent and script.Parent.Parent do
	wait(10)
	script.Parent.Charge.Value = script.Parent.Charge.Value - math.random(1,4)
end