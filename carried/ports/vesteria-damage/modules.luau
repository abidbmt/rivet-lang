-- Stand-ins for the Vesteria modules the damage manager calls, for the original only: the port has the same
-- numbers and the same steps in its own stand-in section (port/damage.rivet, "Stand-ins for the other
-- modules"), since a Rivet file can't call a Luau module yet (areas 13 and 18, not started). Read after
-- world.luau. Each is far smaller than Vesteria's own; what each does is what the play needs.

local network_folder = ReplicatedStorage.network
local log = network_folder.log
local Modules = {}

-- The players' data, as Vesteria's player data module keeps it.
local function stats(t)
	t.activePerks = t.activePerks or {}
	t.attackRangeIncrease = 0
	t.attackSpeed = t.attackSpeed or 0
	t.blockChance = t.blockChance or 0
	return t
end
local playerData = {}
local function newData(player, level, class, weapon, abilities, inventory, s)
	local data = {
		level = level, class = class, gold = 50, abilities = abilities, inventory = inventory,
		equipment = { { position = 1, id = weapon } },
		nonSerializeData = { statistics_final = stats(s) },
	}
	if #inventory > 0 then table.insert(data.equipment, { position = 2, id = 87 }) end
	data.nonSerializeData.incrementPlayerData = function(what, by) log:Fire("incrementPlayerData", player, what, by) end
	data.nonSerializeData.setNonSerializeDataValue = function(what, v) log:Fire("setNonSerializeDataValue", player, what, v) end
	playerData[player] = data
end
local ann, bo, cy = Players.Ann, Players.Bo, Players.Cy
newData(ann, 12, "Berserker", 1, { { id = 3, variant = "tripleSlash" } }, {},
	{ str = 20, int = 5, dex = 10, vit = 40, damage = 30, physicalDamage = 30, defense = 5, criticalStrikeChance = 0.25 })
newData(bo, 10, "Hunter", 2, {}, { { id = 87, stacks = 6 } },
	{ str = 25, int = 35, dex = 60, vit = 80, damage = 25, physicalDamage = 25, defense = 8, criticalStrikeChance = 0, blockChance = 0.3,
		rangedDamage = 4, attackSpeed = 0.5, activePerks = { thorns = true }, damageTakenMulti = 0.9 })
newData(cy, 15, "Mage", 3, { { id = 8 } }, {},
	{ str = 5, int = 50, dex = 15, vit = 20, damage = 40, physicalDamage = 40, defense = 3, criticalStrikeChance = 0.1,
		activePerks = { berserk = true, idle = false }, damageGivenMulti = 1.1 })

-- The monsters' data, by name.
local monsterData = {
	Goblin = { dex = 5, vit = 5, str = 5, int = 0, defense = 6, damage = 18 },
	Spider = { dex = 20, vit = 4, str = 8, int = 2, defense = 2, damage = 12, giant = true },
	Ogre = { dex = 1, vit = 30, str = 40, int = 0, defense = 12, damage = 35, boss = true, specialName = "Grukk" },
}

-- An entity's id, as Vesteria's utilities give it.
local manifestsByGuid = {}
for _, m in workspace.entityManifestCollection:GetChildren() do
	local manifest = if m:IsA("Model") then m.PrimaryPart else m
	manifestsByGuid["guid-" .. m.Name] = manifest
end

-- Ability casts the server has seen, by their id: what validateAbilityGUID gives back.
local casts = {
	["ann-whirl-1"] = { player = ann, ability = 5, ago = 0.5, hits = 1 },
	["ann-whirl-2"] = { player = ann, ability = 5, ago = 0.5, hits = 3 },
	["cy-fire-1"] = { player = cy, ability = 9, ago = 0.4, hits = 0 },
	["cy-fire-2"] = { player = cy, ability = 9, ago = 0.01, hits = 0 },
}

local handlers = {}
function handlers.getPlayerData(player) return playerData[player] end
function handlers.getMonsterDataByMonsterManifest_server(manifest, key)
	local data = monsterData[manifest.Name]
	if data == nil then return nil end
	if key == nil then return data end
	if key == "health" or key == "maxHealth" then return manifest[key].Value end
	return data[key]
end
function handlers.validateAbilityGUID(player, id, guid)
	local cast = casts[guid]
	if cast == nil or cast.player ~= player or cast.ability ~= id then return nil end
	local hitData = {}
	for i = 1, cast.hits do table.insert(hitData, { sourceTag = "spin" }) end
	return { timestamp = tick() - cast.ago, previousEntityHits = { { entityManifest = nil, hitData = hitData } } }
end
function handlers.getPlayerEquipmentDataByEquipmentPosition(player, position)
	for _, e in playerData[player].equipment do
		if e.position == position then return e end
	end
	return nil
end
function handlers.getIsPlayerOfClass_server(player, class) return string.lower(playerData[player].class) == class end
function handlers.getStatusEffectsOnEntityManifestByEntityGUID(guid)
	if guid == "guid-Bo" then
		return { { statusEffectType = "haste" }, { statusEffectType = "ranger stance", statusEffectModifier = { damageBonus = 1.25 } } }
	end
	return {}
end
function handlers.tradeItemsBetweenPlayerAndNPC(player, items, gold1, items2, gold2, npc)
	for _, item in items do
		for _, slot in playerData[player].inventory do
			if slot.id == item.id then
				if slot.stacks < item.stacks then
					log:Fire("trade refused", player, item.id, item.stacks)
					return false
				end
				slot.stacks -= item.stacks
				log:Fire("trade", player, item.id, item.stacks)
				return true
			end
		end
	end
	log:Fire("trade refused", player, items[1].id, items[1].stacks)
	return false
end
-- The monster manager: a player's hit on a monster, and the killing blow it reports.
function handlers.monsterDamageRequest_server(player, manifest, damageData)
	if manifest.health.Value <= 0 then return false end
	manifest.health.Value = manifest.health.Value - damageData.damage
	log:Fire("monster hit", manifest, manifest.health.Value)
	if manifest.health.Value <= 0 then
		network_folder.entityKillingBlow:Fire(manifest, manifestsByGuid[damageData.sourceEntityGUID], damageData)
	end
	return true
end

Modules.network = {}
function Modules.network:create(name, class, event, f)
	local i = network_folder[name]
	if event == "OnInvoke" then i.OnInvoke = f elseif event ~= nil then i[event]:Connect(f) end
end
function Modules.network:connect(name, event, f) network_folder[name][event]:Connect(f) end
function Modules.network:invoke(name, ...)
	if handlers[name] then return handlers[name](...) end
	return network_folder[name]:Invoke(...)
end
function Modules.network:fire(name, ...) network_folder[name]:Fire(...) end
function Modules.network:fireAllClients(name, ...) network_folder[name]:FireAllClients(...) end
function Modules.network:fireClient(name, player, ...) network_folder[name]:FireClient(player, ...) end

Modules.placeSetup = { getPlaceFolder = function(name) return workspace[name] end }
Modules.utilities = {
	getEntityGUIDByEntityManifest = function(manifest)
		local holder = if manifest.Parent:IsA("Model") then manifest.Parent else manifest
		return "guid-" .. holder.Name
	end,
	getEntityManifestByEntityGUID = function(guid) return manifestsByGuid[guid] end,
	safeJSONDecode = function(text)
		local id = string.match(text, "\"id\":(%d+)")
		if id == nil then return true, {} end
		return true, { id = tonumber(id) }
	end,
	calculateNumArrowsFromDex = function(dex)
		local numArrows = 1
		local dexAccumulator = 0
		local currentDexStep = 20
		repeat
			dexAccumulator = dexAccumulator + currentDexStep
			currentDexStep = currentDexStep + 10
			if dexAccumulator <= dex then numArrows = numArrows + 1 end
		until dexAccumulator >= dex
		return numArrows
	end,
	calculatePierceFromStr = function(str)
		local pierce = 0
		local accumulator = 0
		local currentStep = 20
		repeat
			accumulator = accumulator + currentStep
			currentStep = currentStep + 10
			if accumulator <= str then pierce = pierce + 1 end
		until accumulator >= str
		return pierce
	end,
}
Modules.mapping = { equipmentPosition = { weapon = 1, arrow = 2 } }
Modules.levels = { getEXPToNextLevel = function(level) return math.floor(10 * (level + 1) ^ 1.5) end }
Modules.damage = { canPlayerDamageTarget = function(player, hitbox) return hitbox.Parent ~= cy.Character end }
Modules.detection = {
	projection_Box = function(cf, size, target)
		local at = cf.Position
		return Vector3.new(
			math.clamp(target.X, at.X - size.X / 2, at.X + size.X / 2),
			math.clamp(target.Y, at.Y - size.Y / 2, at.Y + size.Y / 2),
			math.clamp(target.Z, at.Z - size.Z / 2, at.Z + size.Z / 2))
	end,
}
local CONFIGURATION = {
	doNotApplyLevelMultiToPVP = true, doUseAbilitySecurityData = true, abilityPVPDampening = 0.5,
	maxBowChargeTime = 1, minBowChargeTime = 0.2, bowPullBackTime = 1.5, bowMaxChargeDamageMultiplier = 1.4,
}
Modules.configuration = { getConfigurationValue = function(name, player) return CONFIGURATION[name] end }
Modules.projectile = {
	getUnitVelocityToImpact_predictiveByAbilityExecutionData = function(origin, speed, executionData, gravity)
		local target = executionData["mouse-world-position"]
		return (target - origin).unit, target
	end,
}
Modules.events = { fireEventLocal = function(self, name, ...) network_folder.events:Fire(name, ...) end }

-- The lookups other modules hold, with the functions in them.
rawset(ReplicatedStorage.itemData, "_module", {
	[1] = { name = "Iron Sword", module = { Name = "ironSword" }, equipmentType = "sword", category = "equipment" },
	[2] = { name = "Hunter Bow", module = { Name = "hunterBow" }, equipmentType = "bow", category = "equipment" },
	[3] = { name = "Oak Staff", module = { Name = "oakStaff" }, equipmentType = "staff", category = "equipment" },
	[87] = { name = "Arrow", module = { Name = "arrow" }, category = "arrow" },
})
rawset(ReplicatedStorage.perkLookup, "_module", {
	thorns = {
		onDamageTaken = function(source, sourceType, sourceId, target, damageData)
			damageData.damage = damageData.damage * 0.8
			log:Fire("thorns", source, target)
		end,
	},
	berserk = {
		onDamageGiven = function(source, sourceType, sourceId, target, damageData)
			damageData.damage = damageData.damage * 1.2
		end,
		onCritGiven = function(source, sourceType, sourceId, target, damageData)
			damageData.damage = damageData.damage + 5
		end,
	},
	idle = {},
})
rawset(ReplicatedStorage.abilityLookup, "_module", {
	[5] = {
		name = "Whirlwind",
		securityData = { maxHitLockout = 3, playerHitMaxPerTag = 2 },
		_serverProcessDamageRequest = function(sourceTag, damage, hitbox, hits, player)
			if sourceTag == "spin" then return damage * 1.2, "physical", "direct" end
			return nil
		end,
	},
	[9] = {
		name = "Fireball",
		projectileSpeed = 50,
		securityData = { projectileOrigin = "character" },
		_serverProcessDamageRequest = function(sourceTag, damage, hitbox, hits, player)
			if sourceTag == "fireball" then return damage * 2, "magical", "projectile" end
			return nil
		end,
	},
})
local function entity(name) return ReplicatedStorage.monsterModels[name] end
rawset(ReplicatedStorage.monsterLookup, "_module", {
	Goblin = { entity = entity("Goblin"), statesData = {} },
	Spider = {
		entity = entity("Spider"),
		statesData = {
			processDamageRequest = function(sourceId, damage)
				if sourceId == "spit" then return damage * 1.5, "magical", "projectile" end
				return nil
			end,
		},
	},
	Ogre = { entity = entity("Ogre"), statesData = {} },
})
