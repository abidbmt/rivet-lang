
local function Upgrader1()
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
			if hit.Cash.Value <= 10^72 then
				
				
				local multi = 1.65
				if hit:FindFirstChild("NovaStar") then
					multi = multi * 4
				end			
				
				if hit.Cash.Value >= 10^65 then
					multi = 1 + (multi - 1) * 0.1
				elseif hit.Cash.Value >= 10^60 then
					multi = 1 + (multi - 1) * 0.25
				elseif hit.Cash.Value >= 10^50 then
					multi = 1 + (multi - 1) * 0.5
				end				
				
				hit.Cash.Value = math.floor(hit.Cash.Value * multi)
				
				hit.Reflectance = hit.Reflectance + 0.05

				if hit:FindFirstChild("Fire") == nil then
					local fire = Instance.new("Fire",hit)
					fire.Heat = 15
					fire.Color = script.Parent.Upgrade.Color
					fire.SecondaryColor = script.Parent.Upgrade.Color
					spawn(function()
						wait(3)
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
				script.Parent.Upgrade.BrickColor = BrickColor.new("Pastel light blue")
			end
		end
	end)
end
Upgrader1()

local function Upgrader2()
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

	script.Parent.Upgrade2.Touched:connect(function(hit)
		if hit:FindFirstChild("Cash") then
			if hit.Cash.Value <= 10^72 then
				
				
				local multi = 2
				if hit:FindFirstChild("NovaStar") then
					multi = multi * 4
				end		
				
				if hit.Cash.Value >= 10^65 then
					multi = 1 + (multi - 1) * 0.1
				elseif hit.Cash.Value >= 10^60 then
					multi = 1 + (multi - 1) * 0.25
				elseif hit.Cash.Value >= 10^50 then
					multi = 1 + (multi - 1) * 0.5
				end					
				
				hit.Cash.Value = math.floor(hit.Cash.Value * multi)			
				
				hit.Reflectance = hit.Reflectance + 0.07
				if hit:FindFirstChild("Fire") == nil then
					local fire = Instance.new("Fire",hit)
					fire.Heat = 15
					fire.Color = script.Parent.Upgrade2.Color
					fire.SecondaryColor = script.Parent.Upgrade2.Color
					spawn(function()
						wait(3)
						if fire ~= nil and fire.Parent == hit then
							hit:Destroy()
						end
					end)
				end
				TagOre(hit)
			else
				script.Parent.Upgrade2.BrickColor = BrickColor.new("Black")
				script.Parent.Upgrade2.Error:Play()
				wait(0.1)
				script.Parent.Upgrade2.BrickColor = BrickColor.new("Pastel light blue")
			end
		end
	end)
end
Upgrader2()