-- Rapid upgrade protection
local Genesis = tick()
local function Time()
	return tick() - Genesis
end
local Rand = Random.new(os.time())
local UpgradeId = game.HttpService:GenerateGUID()
local function TagOre(hit)
	local ExistingTag = hit:FindFirstChild(UpgradeId)
	if ExistingTag then
		local Dif = Time() - ExistingTag.Value
		if Dif <= 1.5 then
			local Chance = Rand:NextInteger(-150,150)
			local Treshold = math.ceil(Dif * 150)
			if Chance >= Treshold then
				return hit:Destroy()
			end
		end
		ExistingTag:Destroy()
	end
	local Tag = Instance.new("NumberValue")
	Tag.Name = UpgradeId
	Tag.Value = Time()
	Tag.Parent = hit
	game.Debris:AddItem(Tag,1.5)
end
-- End rapid upgrade protection

script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit.Cash.Value <= 10^60 then
			
			
			local multi = 1.7
			if hit:FindFirstChild("NovaStar") then
				multi = multi * 4
			end		
			
				if hit.Cash.Value >= 10^55 then
					multi = 1 + (multi - 1) * 0.1
				elseif hit.Cash.Value >= 10^50 then
					multi = 1 + (multi - 1) * 0.25
				elseif hit.Cash.Value >= 10^40 then
					multi = 1 + (multi - 1) * 0.5
				end						
			
			hit.Cash.Value = math.floor(hit.Cash.Value * multi)
			
			hit.Reflectance = hit.Reflectance + 0.03
			if hit:FindFirstChild("Fire") == nil then
				local fire = Instance.new("Fire",hit)
				fire.Heat = 15
				fire.Color = Color3.new(236/255,56/255,32/255)
				fire.SecondaryColor = Color3.new(139/255,35/255,28/255)
				spawn(function()
					wait(2)
					if fire ~= nil and fire.Parent == hit then
						hit:Destroy()
					end
				end)
			end
			TagOre(hit)
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Deep orange")
		end
	end
end)