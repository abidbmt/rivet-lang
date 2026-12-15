local count = 0

local parts = {}


local color = Color3.fromRGB(70,70,70)

for i,Part in pairs(script.Parent:GetChildren()) do
	if Part:IsA("BasePart") and Part.Color == Color3.fromRGB(226,155,64) then
		table.insert(parts,Part)
	end
end

local function colorize(col)
	for i,Part in pairs(parts) do
		Part.Color = col
	end
end

colorize(color)

local multi = 70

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

					local Precusor = game.CollectionService:HasTag(hit,"Precursor")

					if Precusor and multi == 70 then
						multi = 500
						color = Color3.fromRGB(226,155,64)
						colorize(color)
					elseif Precusor == nil and multi == 500 then
						multi = 70
						color = Color3.fromRGB(70,70,70)
						colorize(color)
					end
										
					
					
					cash.Value = cash.Value + math.floor(hit.Cash.Value*multi)
					
					local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
					local Money = MoneyLib.HandleMoney(hit.Cash.Value*multi)
					
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,color,1,298181829)
				end
			end
		end)
		hit:Destroy()
	end
end)