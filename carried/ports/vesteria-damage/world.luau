-- The world both programs run in, as instances: three players with their characters, three monsters, the
-- remotes and bindables Vesteria's network module made, the weapons' asset folders and the animations the
-- damage manager measures when it starts. Read after roblox.luau. The players' and monsters' numbers that
-- live in Vesteria's other modules (stats, equipment, abilities) are in modules.luau for the original and in
-- the port's own stand-in section, the same numbers in each.

game.PlaceId = 2103419922   -- the arena place, where a kill levels the killer up (manager_damage.lua line 263)

local function value(class, name, v, parent)
	local i = Instance.new(class)
	i.Name = name
	i.Value = v
	i.Parent = parent
	return i
end
local function part(name, at, size, parent)
	local p = Instance.new("Part")
	p.Name = name
	p.Position = at
	p.Size = size
	p.CFrame = CFrame.new(at.X, at.Y, at.Z)
	p.Parent = parent
	return p
end

local collection = Instance.new("Folder")
collection.Name = "entityManifestCollection"
collection.Parent = workspace

-- Players. Each character is a Model in the collection whose PrimaryPart is the manifest the game hits.
local function newPlayer(name, id, level, at, health, ability)
	local p = Instance.new("Player")
	p.Name = name
	p.UserId = id
	p.userId = id
	value("IntValue", "level", level, p)
	local character = Instance.new("Model")
	character.Name = name
	character.Parent = collection
	local root = part(name .. "Root", at, Vector3.new(2, 5, 2), character)
	character.PrimaryPart = root
	value("NumberValue", "health", health, root)
	value("NumberValue", "maxHealth", health, root)
	value("StringValue", "entityType", "character", root)
	value("StringValue", "state", "idle", root)
	value("StringValue", "activeAbilityExecutionData", ability, root)
	value("NumberValue", "mana", 20, root)
	value("NumberValue", "maxMana", 50, root)
	value("NumberValue", "stamina", 3, root)
	value("NumberValue", "maxStamina", 5, root)
	p.Character = character
	p.Parent = Players
	return p
end
local ann = newPlayer("Ann", 1, 12, Vector3.new(0, 0, 0), 100, "{}")
local bo = newPlayer("Bo", 2, 10, Vector3.new(30, 0, 0), 90, "{\"id\":17}")
local cy = newPlayer("Cy", 3, 15, Vector3.new(0, 0, 10), 80, "{\"id\":8}")

-- Monsters: a manifest Part each, named as the monster.
local function newMonster(name, at, level, health)
	local m = part(name, at, Vector3.new(3, 4, 3), collection)
	value("NumberValue", "health", health, m)
	value("NumberValue", "maxHealth", health, m)
	value("StringValue", "entityType", "monster", m)
	value("StringValue", "state", "idle", m)
	value("IntValue", "level", level, m)
	return m
end
local goblin = newMonster("Goblin", Vector3.new(5, 0, 0), 8, 200)
local spider = newMonster("Spider", Vector3.new(40, 0, 0), 14, 60)
local ogre = newMonster("Ogre", Vector3.new(0, 0, 30), 20, 500)

-- What Vesteria's network module made, by name.
local network = Instance.new("Folder")
network.Name = "network"
network.Parent = ReplicatedStorage
for _, name in { "playerRequest_damageEntity", "signal_playerKilledByPlayer", "signal_damageModificationByActiveAbility",
	"signal_damage", "signal_alertChatMessage", "replicatePlayerAnimationSequence", "effects_requestEffect" } do
	Instance.new("RemoteEvent", network).Name = name
end
for _, name in { "entityKillingBlow", "playerKilledByPlayer", "playerRequest_damageEntity_server",
	"reportMonsterInDamageState_server", "playerAnimationReplicated", "abilityDealtDamageToEntity", "events",
	"log" } do
	Instance.new("BindableEvent", network).Name = name
end
Instance.new("BindableFunction", network).Name = "playerDamageRequest_server"

-- The weapons' asset folders: a sword with a manifest, a bow, a staff held in a container.
local assets = Instance.new("Folder", ReplicatedStorage)
assets.Name = "assets"
local items = Instance.new("Folder", assets)
items.Name = "items"
local function itemFolder(name)
	local f = Instance.new("Folder", items)
	f.Name = name
	return f
end
part("manifest", Vector3.new(0, 0, 0), Vector3.new(1, 4, 1), itemFolder("ironSword"))
part("manifest", Vector3.new(0, 0, 0), Vector3.new(1, 3, 1), itemFolder("hunterBow"))
local container = Instance.new("Model", itemFolder("oakStaff"))
container.Name = "container"
local hand = Instance.new("Model", container)
hand.Name = "RightHand"
hand.PrimaryPart = part("shaft", Vector3.new(0, 0, 0), Vector3.new(1, 5, 1), hand)
for _, name in { "itemData", "perkLookup", "abilityLookup", "monsterLookup", "defaultMonsterState" } do
	Instance.new("ModuleScript", ReplicatedStorage).Name = name
end

-- The character the damage manager loads each weapon's animations on when it starts.
local base = Instance.new("Model", ReplicatedStorage)
base.Name = "playerBaseCharacter"
part("HumanoidRootPart", Vector3.new(0, 0, 0), Vector3.new(2, 2, 1), base)
part("Torso", Vector3.new(0, 0, 0), Vector3.new(2, 2, 1), base)
local controller = Instance.new("AnimationController", base)
controller.Name = "AnimationController"
Instance.new("Animator", controller).Name = "Animator"

-- Each melee weapon type's three strikes, as animation ids, and their lengths and keyframes.
local playerScripts = Instance.new("StarterPlayerScripts", StarterPlayer)
playerScripts.Name = "StarterPlayerScripts"
local playerAssets = Instance.new("Folder", playerScripts)
playerAssets.Name = "assets"
local animations = Instance.new("Folder", playerAssets)
animations.Name = "animations"
for i, weaponType in { "dagger", "staff", "sword", "greatsword", "dual", "swordAndShield" } do
	local m = Instance.new("ModuleScript", animations)
	m.Name = weaponType .. "Animations"
	local strikes = {}
	for s = 1, 3 do
		local id = `rbxassetid://{i * 10 + s}`
		strikes["strike" .. s] = { animationId = id }
		ANIMATIONS[id] = { length = 0.5 + 0.05 * s + 0.01 * i, keys = {
			startDamageSequence = 0.1 + 0.01 * s, stopDamageSequence = 0.3 + 0.01 * s,
			slash2PeriodStart = 0.25, slash1PeriodStart = 0.2 + 0.01 * i,
		} }
	end
	m._module = strikes
end
local bowTool = Instance.new("ModuleScript", animations)
bowTool.Name = "bowToolAnimations_noChar"
bowTool._module = {}

-- The monsters' models, which the damage manager clones when it starts.
local monsterModels = Instance.new("Folder", ReplicatedStorage)
monsterModels.Name = "monsterModels"
for _, name in { "Goblin", "Spider", "Ogre" } do
	local m = Instance.new("Model", monsterModels)
	m.Name = name
	Instance.new("Part", m).Name = "HumanoidRootPart"
end
