-- Plays Simple Roblox Game's server for two minutes on the stand-in (roblox.luau): four players join, one with
-- an old save that is a number, one with a save that is a table, one whose load fails and one new; coins are
-- touched by players and by things that are not; the board is drawn, fails once, and is drawn again; saves
-- run every minute and when a player leaves, one of them failing. The same play drives the original and the port.

local say, instances = world.say, world.instances

local function at(t, what)
	world.advance_to(t)
	say(string.format("[%g] %s", t, what))
end

local function coin()
	for _, k in world.Workspace:GetChildren() do
		local name = instances[k].Name
		if name == "Coin" or name == "RareCoin" then return k end
	end
	return nil
end

local function touch(part, c)
	c = c or coin()
	say(string.format("  (%s touches %s at %s)", instances[part].Name, instances[c].Name, tostring(instances[c].Position)))
	instances[c].Touched:Fire(part)
	return c
end

local function character(player)
	local model = world.make("Model", player.Name)
	local humanoid = world.make("Humanoid", "Humanoid")
	humanoid.Parent = model
	local head = world.make("Part", "Head")
	head.Position = Vector3.new(60, 60, 60)
	head.Parent = model
	model.Parent = world.Workspace
	instances[player].Character = model
	instances[player].CharacterAdded:Fire(model)
	return head
end

local players = {}
local function join(name, id)
	local p = world.make("Player", name)
	instances[p].UserId = id
	instances[p].Presence = Enum.PlayerPresence.Connected -- loaded at once: nobody here watches an ad
	instances[p].CharacterAdded = world.make("Folder").Touched -- a signal of its own
	p.Parent = world.Players
	instances[world.Players].PlayerAdded:Fire(p)
	players[name] = p
	return p
end

local function leave(name)
	local p = players[name]
	instances[world.Players].PlayerRemoving:Fire(p)
	p.Parent = nil
end

-- What the stores hold when the server starts.
local coins, board = world.stores.PlayerCoinsStore, world.stores.GlobalCoinLeaderboard
coins["1"] = 40
coins["2"] = { coins = 12, SpeedPurchases = 1, JumpPurchases = 2 }
coins["3"] = 77
board["1"] = 40
board["2"] = 12
board["3"] = 77
board["900"] = 500
board["901"] = 75
world.names[1], world.names[2], world.names[3], world.names[4] = "Ana", "Bo", "Cy", "Di"
world.names[901] = "OldTimer"
world.fails["GlobalCoinLeaderboard/sorted"] = 1
world.fails["PlayerCoinsStore/3"] = 1

at(0, "the server started; the board's first read fails")

join("Ana", 1)
join("Bo", 2)
join("Cy", 3)
join("Di", 4)
at(1, "four joined: an old save, a new save, a load that fails, no save")
local heads = {}
for _, name in { "Ana", "Bo", "Cy", "Di" } do
	heads[name] = character(players[name])
end

at(2, "Ana touches the coin, then Bo the same coin")
local touched = touch(heads.Ana)
touch(heads.Bo, touched)

at(3.5, "the new coin is touched by a loose part, an NPC and a part with no parent")
local loose = world.make("Part", "Loose")
loose.Position = Vector3.new(80, 80, 80)
loose.Parent = world.Workspace
touch(loose)
local npc = world.make("Model", "Npc")
world.make("Humanoid", "Humanoid").Parent = npc
local npcHand = world.make("Part", "Hand")
npcHand.Position = Vector3.new(90, 90, 90)
npcHand.Parent = npc
npc.Parent = world.Workspace
touch(npcHand)
touch(world.make("Part", "Orphan"))

at(4, "Bo touches the coin")
touch(heads.Bo)
at(6, "Di touches the coin")
touch(heads.Di)
at(8, "Ana's character comes back")
heads.Ana = character(players.Ana)
touch(heads.Ana)

world.fails["PlayerCoinsStore/2"] = 1
at(60, "a minute: the save and the board")
at(61, "Cy leaves")
leave("Cy")
at(62, "Cy is gone")
at(120, "two minutes")

say("[end] what the stores hold")
for _, name in { "PlayerCoinsStore", "GlobalCoinLeaderboard" } do
	local keys = {}
	for k in world.stores[name] do table.insert(keys, k) end
	table.sort(keys)
	for _, k in keys do
		local v = world.stores[name][k]
		if type(v) == "table" then
			v = string.format("{coins=%s, JumpPurchases=%s, SpeedPurchases=%s}", tostring(v.coins),
				tostring(v.JumpPurchases), tostring(v.SpeedPurchases))
		end
		say(string.format("  %s[%s] = %s", name, k, tostring(v)))
	end
end
