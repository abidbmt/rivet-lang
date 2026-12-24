-- Saved structs on real Roblox: two servers in one task, each a copy of
-- tests/cases/saved.rivet's Luau with its own Players, sharing the real data
-- store. tests/roblox/run.py builds and runs it; PART picks the checks.
local real = game
local PART = "{{PART}}"
local store = real:GetService("DataStoreService"):GetDataStore("Garden")

{{SERVERS}}
local function program(game, Instance, expose)
{{PROGRAM}}
end

local A, B = server(), server()
local GA, GB
program(A.game, A.Instance, function(g) GA = g end)
program(B.game, B.Instance, function(g) GB = g end)

local function player(id, name)
	return A.player(id, name)
end
local function read(id)
	local options = Instance.new("DataStoreGetOptions")
	options.UseCache = false
	local v, info = store:GetAsync("player_" .. id, options)
	return v, if info then info:GetMetadata() else {}
end
local function wait_for(cond, limit)
	local started = os.clock()
	while not cond() and os.clock() - started < limit do
		task.wait(0.25)
	end
	return cond()
end
local failed = 0
local function check(what, ok)
	if not ok then
		failed += 1
	end
	print((if ok then "ok    " else "FAIL  ") .. what)
end
local function near(a, b)
	return math.abs(a - b) < 1e-9
end
local function unlocked(id)
	return function()
		local _, meta = read(id)
		return meta.rivet_lock == nil
	end
end

if PART == "one" then
	for _, id in { 9001, 9002, 9003 } do
		store:RemoveAsync("player_" .. id)
	end

	-- A new player starts from the defaults, and the save holds every kind of value.
	local p = player(9001, "Ana")
	A.join(p)
	check("a new player loads", wait_for(function() return GA.saves[p] ~= nil end, 15))
	local g = GA.saves[p]
	check("the loaded handler ran", #g.plants == 1 and g.gold == 23)
	g.notes[7] = "seven"
	g.best = 2.5
	g.plants[1].turned = CFrame.new(1, 2, 3) * CFrame.Angles(0, 1, 0)
	local _, meta = read(9001)
	check("the save is locked while the player plays", meta.rivet_lock ~= nil)
	A.leave(p)
	wait_for(unlocked(9001), 20)
	local v, m = read(9001)
	check("saved on leave", v.gold == 23 and #v.plants == 1 and v.plants[1].seed == "Pumpkin")
	check("a Vector3 is saved as three numbers", v.plants[1].spot[1] == 1 and v.plants[1].spot[3] == 3)
	check("an int-keyed map and an optional", v.notes["7"] == "seven" and v.best == 2.5)
	check("a set is saved as a map to true", v.badges.Carrot == true and v.badges.Pumpkin == nil and v.visits["7"] == true)
	check("the lock is let go on leave", m.rivet_lock == nil)

	-- Another server reads every value back as it was.
	p = player(9001, "Ana")
	B.join(p)
	check("loads on another server", wait_for(function() return GB.saves[p] ~= nil end, 15))
	g = GB.saves[p]
	local plant = g.plants[1]
	check("ints, lists, maps and optionals come back", g.gold == 26 and #g.plants == 2 and g.notes[7] == "seven" and g.best == 2.5)
	check("a Vector3 comes back", typeof(plant.spot) == "Vector3" and plant.spot == Vector3.new(1, 2, 3))
	local want = CFrame.new(1, 2, 3) * CFrame.Angles(0, 1, 0)
	check("a CFrame comes back", typeof(plant.turned) == "CFrame" and near(plant.turned.Z, 3) and near(plant.turned.LookVector.X, want.LookVector.X))
	check("a Color3 and an enum come back", math.abs(g.color.G - 160 / 255) < 1e-6 and plant.seed == 1 and g.seeds[0] == 3)
	check("sets come back", g.badges[0] == true and g.badges[1] == nil and g.visits[7] == true)

	-- A second server waits while the first holds the save, and loads it once let go.
	local q = player(9001, "Ana")
	A.join(q)
	task.wait(6)
	check("a second server waits while the first holds it", GA.saves[q] == nil)
	B.leave(p)
	check("and loads once the first lets go", wait_for(function() return GA.saves[q] ~= nil end, 20))
	check("with the first server's last save", GA.saves[q] ~= nil and GA.saves[q].gold == 29 and #GA.saves[q].plants == 3)
	A.leave(q)
	wait_for(unlocked(9001), 20)

	-- An old field name, keys the struct doesn't know, and values that don't
	-- fit; and sets as a save kept them before a saved struct held sets: a
	-- map to bools and a list.
	store:SetAsync("player_9002", {
		coins = 50,
		extra = "kept",
		seeds = { Carrot = 2, Beet = 9 },
		plants = { { seed = "Carrot", spot = { 1, 1, 1 } }, { seed = "Beet", spot = { 2, 2, 2 } }, { seed = "Pumpkin" } },
		badges = { Carrot = false, Pumpkin = true, Beet = true },
		visits = { 4, 12, 4 },
	})
	local b = player(9002, "Bo")
	A.join(b)
	check("an old save loads", wait_for(function() return GA.saves[b] ~= nil end, 15))
	g = GA.saves[b]
	check("@was reads the old name", g.gold == 52)
	check("a list item that doesn't fit is left out", #g.plants == 2 and g.plants[1].seed == 0 and g.plants[1].planted == 0)
	check("a map entry that doesn't fit is left out", g.seeds.Beet == nil and g.seeds[0] == 2)
	check("an old map to bools loads as a set of the keys set to true", g.badges[1] == true and g.badges[0] == nil and g.badges.Beet == nil)
	check("an old list loads as a set of its items", g.visits[4] == true and g.visits[12] == true and g.visits[7] == true and g.visits[1] == nil)
	g.best = 0 / 0
	A.leave(b)
	wait_for(unlocked(9002), 20)
	v = read(9002)
	check("keys the struct doesn't know are kept", v.extra == "kept")
	check("the old name is gone and the new one saved", v.coins == nil and v.gold == 52)
	check("and the old sets saved as sets", v.badges.Pumpkin == true and v.badges.Carrot == nil and v.visits["4"] == true and v.visits["12"] == true and v.visits["1"] == nil)
	check("NaN is left out of the save", v.best == nil)

	-- Shutting down saves everyone and lets go.
	local c = player(9003, "Cy")
	A.join(c)
	wait_for(function() return GA.saves[c] ~= nil end, 15)
	GA.saves[c].gold = 77
	A.close()
	v, m = read(9003)
	check("saved on shutdown, and let go", v ~= nil and v.gold == 77 and m.rivet_lock == nil)
elseif PART == "two" then
	-- A server that never lets go is taken over after 30 seconds, and its
	-- late save is refused.
	store:RemoveAsync("player_9001")
	local q = player(9001, "Ana")
	A.join(q)
	wait_for(function() return GA.saves[q] ~= nil end, 15)
	local r = player(9001, "Ana")
	local started = os.clock()
	B.join(r)
	task.wait(10)
	check("still waiting after 10 s", GB.saves[r] == nil)
	check("taken over after 30 s", wait_for(function() return GB.saves[r] ~= nil end, 40))
	print(string.format("taken over after %.0f s", os.clock() - started))
	GB.saves[r].gold = 500
	GA.saves[q].gold = 1000
	check("the old server's save says no", GA:save(q) == false)
	check("and lets its player go, while the new one keeps them", q.kicked ~= nil and r.kicked == nil)
	A.leave(q)
	task.wait(4)
	B.leave(r)
	wait_for(unlocked(9001), 20)
	local v = read(9001)
	check("the old server's late save is refused", v.gold == 500)
elseif PART == "three" then
	-- `await Garden.save(player)`: a yes is in the store.
	store:RemoveAsync("player_9004")
	store:RemoveAsync("player_9005")
	local p = player(9004, "Dee")
	A.join(p)
	check("not loaded yet, there is no save to write", GA:save(p) == false)
	wait_for(function() return GA.saves[p] ~= nil end, 15)
	GA.saves[p].gold = 900
	local started = os.clock()
	local yes = GA:save(p)
	print(string.format("answered after %.2f s", os.clock() - started))
	local v, m = read(9004)
	check("a yes is in the store, and the save is still held", yes and v.gold == 900 and m.rivet_lock ~= nil)

	-- A hundred asked in ten seconds: a few writes answer them all.
	local answered, right = 0, 0
	started = os.clock()
	for i = 1, 100 do
		GA.saves[p].gold = 1000 + i
		task.spawn(function()
			if GA:save(p) then
				right += 1
			end
			answered += 1
		end)
		task.wait(0.1)
	end
	check("a hundred are all answered yes", wait_for(function() return answered == 100 end, 60) and right == 100)
	print(string.format("the last after %.1f s", os.clock() - started))
	v = read(9004)
	check("and the store has the last", v.gold == 1100)
	A.leave(p)
	wait_for(unlocked(9004), 20)
	check("a player who left has no save to write", GA:save(p) == false)

	-- What no saved struct wrote is no new player's save, and is left alone.
	store:SetAsync("player_9005", 12)
	local q = player(9005, "Eve")
	B.join(q)
	task.wait(8)
	check("a key that holds a number gives no save", GB.saves[q] == nil and GB:save(q) == false)
	check("and after a minute their player is let go", wait_for(function() return q.kicked ~= nil end, 70))
	B.leave(q)
	v = read(9005)
	check("and the number is still there", v == 12)
	store:RemoveAsync("player_9005")
end
print(if failed == 0 then "all passed" else `{failed} failed`)
