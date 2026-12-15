local count = 0


local Stage = script.Parent.Parent.Special

local ColoredParts = {}

for i,Part in pairs(script.Parent:GetChildren()) do
	if Part:IsA("BasePart") and Part.BrickColor == BrickColor.new("Alder") then
		table.insert(ColoredParts,Part)
	end
end

local function color()
	local ColorTo = BrickColor.new("Alder")
	script.Parent.Crystal.Light.Enabled = false
	local SealTrans = 0
	if Stage.Value == "Stage1" then
		script.Parent.Parent.ItemName.Value = "Fiery Crystal Shrine"
		ColorTo = BrickColor.new("Persimmon")
		SealTrans = 0.2
	elseif Stage.Value == "Stage2" then
		script.Parent.Parent.ItemName.Value = "Weakened Crystal Shrine"
		ColorTo = BrickColor.new("Daisy orange")
		SealTrans = 0.4
	elseif Stage.Value == "Activated" then
		script.Parent.Parent.ItemName.Value = "Unsealed Crystal Shrine"
		ColorTo = BrickColor.new("Institutional white")
		script.Parent.Crystal.Light.Enabled = true
		SealTrans = 1
	end
	for i,Part in pairs(ColoredParts) do
		if Part and Part:IsA("BasePart") then
			Part.BrickColor = ColorTo
			if Part.Name == "Seal" then
				Part.Transparency = 0 + SealTrans
			elseif Part.Name == "Seal2" then
				Part.Transparency = 0.3 + SealTrans
			end
		end
	end
end
color()
Stage.Changed:Connect(function()
	script.Parent.Lava.ChangeColor:Play()
	color()
end)

local function consider(hit)
	print("considering")
	if Stage.Value == "Stage1" then
		print("stage 1")
		if hit.Material == Enum.Material.Ice then
			Stage.Value = "Stage2"
		end
		
	elseif Stage.Value == "Stage2" then
		print("stage 2")
		if hit.Reflectance >= 2 then 
			Stage.Value = "Activated"
			script.Parent.Lava.SealBreak:Play()
		end

	else
		print("untouched")
		if hit:FindFirstChild("Fire") then
			print("ice baby")
			Stage.Value = "Stage1"
		end
	end
end

script.Parent.Lava.Touched:connect(function(hit)
		if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then

		pcall(function()

			local tag = Instance.new("BoolValue",hit)
			tag.Name = "Tag"
			--hit.Material = "Slate"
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
					
					local Color = Color3.new(0.75,0.75,0.75)					
					
					local multi = 0
					if Stage.Value == "Activated" then
						multi = 7777
						Color = Color3.new(1,1,1)
					else
						consider(hit)
					end					
					
					cash.Value = cash.Value + math.floor(hit.Cash.Value * multi)
					
					local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
					local Money = MoneyLib.HandleMoney(math.floor(hit.Cash.Value * multi))
					
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color,1,298181829)
					
				end
			end
		end)
		hit:Destroy()
	end
end)