-- Ore Library, used by items in Miner's Haven to create/modify ores

local lib = {}

local Physics = game:GetService("PhysicsService")
Physics:CreateCollisionGroup("DroppedOre")
Physics:CollisionGroupSetCollidable("DroppedOre","DroppedOre",false)

local function getOwner(Tycoon)
	for i,Player in pairs(game.Players:GetPlayers()) do
		if Player.PlayerTycoon.Value == Tycoon then
			return Player
		end
	end
end

function lib.newOre(Item, Name)
	local Tycoon = Item.Parent
	if Tycoon == nil then
		error("Tycoon not found")
	end
	local Parent = workspace.DroppedParts:FindFirstChild(Tycoon.Name)
	if Parent == nil then
		error("DroppedParts not found")
	end
	if Tycoon.Producing.Value then
		Name = Name or "Unknown"
		local Ore = Instance.new("Part")
		Ore.Size = Vector3.new(1,1,1)
		Ore.TopSurface = Enum.SurfaceType.Smooth
		Ore.BottomSurface = Enum.SurfaceType.Smooth
		Ore.Name = Name
		
		local Cash = Instance.new("NumberValue") -- todo: infinite money?
		Cash.Name = "Cash"
		Cash.Value = 1
		Cash.Parent = Ore
		
		local Config = Instance.new("Folder")
		Config.Name = "OreInfo"
		
		local Timestamp = Instance.new("NumberValue")
		Timestamp.Name = "Created"
		Timestamp.Value = os.time()
		Timestamp.Parent = Config
		
		local Origin = Instance.new("ObjectValue")
		Origin.Name = "Origin"
		Origin.Value = Item
		Origin.Parent = Config
				
		Config.Parent = Ore
		

		
		Physics:SetPartCollisionGroup(Ore, "DroppedOre")
		
		game.CollectionService:AddTag(Ore,"DroppedOre")
		
		-- todo x2: make special ore like hade's fang still collide
		
		Ore.Parent = Parent
		
		
		-- Prevent non-owners from being assigned network ownership of a part
		local Player = getOwner(Tycoon)
		if Player == nil then
			print("Whoopsie!")
		end
		if Player then
			Ore:SetNetworkOwner(Player)
			
			local BadgeId = 1612341794
			local BadgeString = "Badge"..tostring(BadgeId)		
			
			if Player:FindFirstChild(BadgeString) == nil then		
				Ore:GetPropertyChangedSignal("Reflectance"):Connect(function()
					if Ore.Reflectance >= 0.05 * 10 then
						game.ServerStorage.AwardBadge:Invoke(Player, BadgeId)
					end
				end)
			end	
			
			
		end		
		
		return Ore, Cash
	end
end

return lib