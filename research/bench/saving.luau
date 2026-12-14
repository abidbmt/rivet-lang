--!stand-in stand-in-data.luau
-- Pains 21 to 23: every saving library in the collection that runs as Luau, through one player's
-- session. What a data store library spends is requests: by default Roblox gives a server 60 + 40 ×
-- players reads a minute and as many writes (an UpdateAsync is both), and each takes time. So each
-- library is driven through the same
-- session, and its requests are counted:
--   the player joins; the library loads their data (a key that has never been written);
--   the game sets coins to 7; ten minutes pass; the player leaves; two more minutes pass.
-- Then the store must hold coins = 7, or the library lost the change.
-- Off Roblox only: on Roblox this would write the test place's real data stores.
-- Built and run by research/bench/saving.sh, one library per Luau process.

local only, timeline = ...
if game:GetService("RunService").Name ~= "RunService" or not __standin then
	error("the saving benchmark runs off Roblox only")
end
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")

-- Each driver is given the session's events and does what a game does with the library.
--   s.joined: waits until the player is in the game, and returns them
--   s.loaded(): says the data is ready, and is when the clock for "load" stops
--   s.left: waits until the player has left
local drivers = {}

drivers["ProfileStore"] = function(s)
	local ProfileStore = require(Packages.ProfileStore)
	local store = ProfileStore.New("PlayerData", { coins = 0 })
	local player = s.joined()
	local profile = store:StartSessionAsync(`Player_{player.UserId}`, {
		Cancel = function() return player.Parent ~= Players end,
	})
	profile:AddUserId(player.UserId)
	profile:Reconcile()
	s.loaded()
	profile.Data.coins = 7
	s.left()
	profile:EndSession()
end

drivers["ProfileService"] = function(s)
	local ProfileService = require(Packages.ProfileService)
	local store = ProfileService.GetProfileStore("PlayerData", { coins = 0 })
	local player = s.joined()
	local profile = store:LoadProfileAsync(`Player_{player.UserId}`)
	profile:AddUserId(player.UserId)
	profile:Reconcile()
	s.loaded()
	profile.Data.coins = 7
	s.left()
	profile:Release()
end

drivers["Lapis"] = function(s)
	local Lapis = require(Packages.Lapis)
	local collection = Lapis.createCollection("PlayerData", { defaultData = { coins = 0 } })
	local player = s.joined()
	local document = collection:load(`Player{player.UserId}`, { player.UserId }):expect()
	s.loaded()
	document:write({ coins = 7 })
	s.left()
	document:close():expect()
end

drivers["DocumentService"] = function(s)
	local DocumentService = require(Packages.DocumentService)
	local store = DocumentService.DocumentStore.new({
		dataStore = DataStoreService:GetDataStore("PlayerData"),
		check = function(data) return type(data) == "table", data end,
		default = { coins = 0 },
		migrations = {},
		lockSessions = true,
	})
	local player = s.joined()
	local document = store:GetDocument(tostring(player.UserId))
	local result = document:OpenAsync()
	assert(result.success, result.reason)
	s.loaded()
	local data = table.clone(document:GetCache())
	data.coins = 7
	document:SetCache(data)
	s.left()
	document:CloseAsync()
end

drivers["DocumentService (christopher-buss)"] = function(s)
	local DocumentService = require(Packages.DocumentServiceFork)
	local store = DocumentService.DocumentStore.new({
		dataStore = DataStoreService:GetDataStore("PlayerData"),
		check = function(data) return type(data) == "table", data end,
		default = { coins = 0 },
		migrations = {},
		lockSessions = true,
	})
	local player = s.joined()
	local document = store:GetDocument(tostring(player.UserId))
	local result = document:Open()
	assert(result.success, result.reason)
	s.loaded()
	local data = table.clone(document:GetCache())
	data.coins = 7
	document:SetCache(data)
	s.left()
	document:Close()
end

drivers["keyForm"] = function(s)
	local keyForm = require(Packages.keyForm)
	local store = keyForm.store("PlayerData", { coins = 0 })
	local setCoins = store:createTransform(function(data, coins)
		local new = table.clone(data)
		new.coins = coins
		return new
	end)
	local player = s.joined()
	local key = store:lockAndLoad(`Player_{player.UserId}`, player.UserId)
	assert(key, "keyForm could not lock the key")
	s.loaded()
	setCoins(key, 7)
	s.left()
	store:unlock(key)
end

drivers["Suphi's DataStore"] = function(s)
	local DataStoreModule = require(Packages.SuphiDataStore)
	local player = s.joined()
	local dataStore = DataStoreModule.new("PlayerData", player.UserId)
	assert(dataStore:Open({ coins = 0 }) == "Success", "Suphi's DataStore did not open")
	s.loaded()
	dataStore.Value.coins = 7
	s.left()
	dataStore:Destroy()
end

drivers["ProfileStore2"] = function(s)
	local ProfileStore2 = require(Packages.ProfileStore2)
	local store = ProfileStore2.create("PlayerData", { coins = 0 }):await()
	local player = s.joined()
	local profile = store:LoadProfileAsync(`Player_{player.UserId}`):await()
	profile:AddUserId(player.UserId)
	profile:Reconcile()
	s.loaded()
	profile.Data.coins = 7
	s.left()
	profile:EndSession()
end

drivers["Lyra"] = function(s)
	local Lyra = require(Packages.Lyra)
	local t = require(Packages.t)
	local store = Lyra.createPlayerStore({
		name = "PlayerData",
		template = { coins = 0 },
		schema = t.strictInterface({ coins = t.number }),
	})
	local player = s.joined()
	store:loadAsync(player)
	s.loaded()
	store:updateAsync(player, function(data)
		data.coins = 7
		return true
	end)
	s.left()
	store:unloadAsync(player)
end

drivers["silo"] = function(s)
	local silo = require(Packages.silo)
	local store = silo.record(silo.schema({ coins = 0 }), silo.roblox.datastore("PlayerData"))
	local player = s.joined()
	local key = `Player_{player.UserId}`
	store:view(key):get()
	s.loaded()
	store:update(key, function(data)
		data.coins = 7
		return data
	end)
	s.left()
end

drivers["skilift"] = function(s)
	local skilift = require(Packages.skilift)
	local store = skilift.store({
		name = "PlayerData",
		migrations = {},
		default_data = function() return { coins = 0 } end,
	})
	local function setCoins(data, n)
		data.coins = n
		return data
	end
	store:action(setCoins)
	local player = s.joined()
	local session = store:load(`Player_{player.UserId}`)
	session:await()
	s.loaded()
	session:patch(setCoins, 7)
	s.left()
	session:stop()
	session:await()
end

drivers["Mailroom"] = function(s)
	local Mailroom = require(Packages.Mailroom)
	local mailroom = Mailroom.new()
	local collection = mailroom:createCollection(
		DataStoreService:GetDataStore("PlayerData"),
		function(data) return data or { coins = 0 } end,
		function(data) return data end
	)
	local player = s.joined()
	local document = collection:get(`Player_{player.UserId}`)
	local snapshot = mailroom:createSnapshot(document)
	s.loaded()
	snapshot:update(function(data)
		local new = table.clone(data)
		new.coins = 7
		return new
	end)
	snapshot:sync()
	s.left()
end

drivers["KeepBlox"] = function(s)
	local KeepBlox = require(Packages.KeepBlox)
	local store = KeepBlox.store("PlayerData", { template = { coins = 0 } })
	local player = s.joined()
	local result = store:load(`u_{player.UserId}`, { cancel = function() return player.Parent == nil end })
	assert(result.ok, result.reason)
	s.loaded()
	result.profile.Data.coins = 7
	s.left()
	result.profile:release()
end

drivers["Ledger"] = function(s)
	local Ledger = require(Packages.Ledger)
	local store = Ledger.New({
		Name = "PlayerData",
		Keys = "Player",
		Default = { coins = 0 },
		MustExist = false,
		Erasable = true,
		Reducer = function(data, op)
			if op.Kind == "SetCoins" then
				local new = table.clone(data)
				new.coins = op.Amount
				return new
			end
			return nil
		end,
	})
	local player = s.joined()
	local session = store:Load(player)
	assert(session, "Ledger did not load")
	s.loaded()
	local ok, why = session:Commit({ Kind = "SetCoins", Amount = 7 })
	assert(ok, why)
	s.left()
end

drivers["geode"] = function(s)
	local Geode = require(Packages.Geode)
	local loaded = false
	local PlayerData = Geode.players({ name = "PlayerData", template = { coins = 0 } })
	PlayerData:onLoaded(function(_, profile)
		loaded = true
		s.loaded()
		profile:set("coins", 7)
	end)
	s.joined()
	s.left()
end

drivers["Scribe"] = function(s)
	local Scribe = require(Packages.Scribe)
	local Data = Scribe({
		Template = { coins = 0 },
		ProfileStoreIndex = "PlayerData",
		ProfileKeyPrefix = "PLAYER_",
		Mode = "Live",
	}).Server
	local player = s.joined()
	local data = Data.WaitForData(player)
	assert(data, "Scribe did not load")
	s.loaded()
	data.coins.Set(7)
	s.left()
end

drivers["Lapis (sasial-dev)"] = function(s)
	local Lapis = require(Packages.LapisFork)
	local collection = Lapis.createCollection("PlayerData", { defaultData = { coins = 0 } })
	local player = s.joined()
	local document = collection:load(`Player{player.UserId}`, { player.UserId }):expect()
	s.loaded()
	document:write({ coins = 7 })
	s.left()
	document:close():expect()
end

drivers["DataStore (Praxis)"] = function(s)
	local DataStore = require(Packages.Praxis.DataStore)
	local store = DataStore.CreateStore({ Name = "PlayerData", Template = { coins = 0 } })
	local player = s.joined()
	local key = `Player_{player.UserId}`
	local data = DataStore.Load(store, key)
	s.loaded()
	data.coins = 7
	s.left()
	DataStore.Save(store, key, data)
	-- Praxis packs what it saves, so the check reads it back through Praxis, after the count.
	s.verify = function() return DataStore.Load(store, key).coins == 7 end
end

drivers["EliteDataStoreService"] = function(s)
	local Elite = require(Packages.Elite)
	local store = Elite:GetDataStore("PlayerData")
	local player = s.joined()
	local data
	local result = store:UpdateAsync({ Key = player.UserId, Function = function(current)
		data = current or { coins = 0 }
		return data
	end })
	assert(result.Success, result.Error)
	s.loaded()
	data.coins = 7
	s.left()
	local saved = store:UpdateAsync({ Key = player.UserId, Function = function() return data end })
	assert(saved.Success, saved.Error)
end

drivers["spaceship"] = function(s)
	local Spaceship = require(Packages.spaceship)
	local collection = Spaceship.CreateCollection({
		Name = "PlayerData",
		Default = { coins = 0 },
		Validate = function(data) return type(data) == "table" end,
	})
	local player = s.joined()
	local key = `Player_{player.UserId}`
	local data, err = collection:Select(key)
	assert(not err, err and tostring(err))
	s.loaded()
	data = table.clone(data)
	data.coins = 7
	collection:Update(key, data, { player.UserId })
	s.left()
end

drivers["dataforge"] = function(s)
	local dataforge = require(Packages.dataforge)
	local store = dataforge.create_store({ name = "PlayerData", template = { coins = 0 } })
	local player = s.joined()
	local profile = store:load(`Player_{player.UserId}`, { player.UserId }):unwrap()
	s.loaded()
	profile:update(function(data) return { coins = 7 } end)
	s.left()
	profile:release()
end

drivers["quicksave (OverHash)"] = function(s)
	local Quicksave = require(Packages.Quicksave)
	local t = require(Packages.t)
	local collection = Quicksave.createCollection("PlayerData", {
		schema = { coins = t.number },
		defaultData = { coins = 0 },
	})
	local player = s.joined()
	local document = collection:getDocument(`Player_{player.UserId}`):expect()
	s.loaded()
	document:set("coins", 7)
	s.left()
	document:close():expect()
end

drivers["HeatUp"] = function(s)
	local HeatUp = require(Packages.HeatUp)
	local store = HeatUp.new("PlayerData")
	local player = s.joined()
	local key = `Player_{player.UserId}`
	store:Update(key, function(old) return old or { coins = 0 } end)
	s.loaded()
	store:Update(key, function(old)
		local new = table.clone(old)
		new.coins = 7
		return new
	end)
	s.left()
end

drivers["DataStore2 (osyrisrblx)"] = function(s)
	local DataStore2 = require(Packages.DataStore2)
	local player = s.joined()
	local store = DataStore2("PlayerData", player)
	store:Get({ coins = 0 })
	s.loaded()
	store:Set({ coins = 7 })
	s.left()
end

drivers["rbx-persist"] = function(s)
	local Persist = require(Packages.Persist)
	local coins = 0
	local store = Persist.Store.new("PlayerData", {
		key = function(player) return `Player_{player.UserId}` end,
		data = function() return { coins = coins } end,
		default = function() return { coins = 0 } end,
		userIds = function(player) return { player.UserId } end,
	})
	local player = s.joined()
	local session = store:load(player):expect()
	coins = session.data.coins
	s.loaded()
	coins = 7
	s.left()
	session:release():expect()
end

-- The session, the same for every library.
local function session(name, driver)
	local joinedThreads, leftThreads = {}, {}
	local hasJoined, hasLeft = false, false
	local t0, loadedAt, finished, failure = time(), nil, false, nil
	local s = {
		joined = function()
			if not hasJoined then table.insert(joinedThreads, coroutine.running()); coroutine.yield() end
			return __player
		end,
		left = function()
			if not hasLeft then table.insert(leftThreads, coroutine.running()); coroutine.yield() end
		end,
		loaded = function() loadedAt = time() end,
	}
	task.spawn(function()
		local ok, err = xpcall(driver, debug.traceback, s)
		if not ok then failure = err end
		finished = true
	end)
	__advance(1)
	t0 = time()
	local before = table.clone(__requests)
	hasJoined = true
	__join()
	for _, t in joinedThreads do task.spawn(t) end
	if timeline then
		for minute = 1, 10 do
			__advance(60)
			local now = {}
			for kind, n in __requests do table.insert(now, `{kind} {n}`) end
			print(`  minute {minute}: {table.concat(now, ", ")}`)
		end
	else
		__advance(600)
	end
	local load = loadedAt and loadedAt - t0
	hasLeft = true
	__leave()
	for _, t in leftThreads do task.spawn(t) end
	__advance(120)
	-- The change must be in a store: coins = 7 somewhere in the saved JSON.
	local kept = false
	local HttpService = game:GetService("HttpService")
	for _, store in __stores do
		for _, entry in store._data do
			-- Some libraries keep JSON inside a string: there the quotes are escaped.
			if entry.json and (string.find(entry.json, '"coins":7', 1, true) or string.find(entry.json, 'coins\\":7', 1, true)) then kept = true end
		end
	end
	local verify = rawget(s, "verify")
	local counted = table.clone(__requests)
	if verify then
		local done = false
		task.spawn(function() kept = verify(); done = true end)
		__advance(5)
	end
	local counts = {}
	for kind, n in counted do
		local was = before[kind] or 0
		if n > was then table.insert(counts, `{kind} {n - was}`) end
	end
	table.sort(counts)
	local total = 0
	for kind, n in counted do total += n - (before[kind] or 0) end
	print(`saving | {name} | requests {total} | {table.concat(counts, ", ")} | loaded in {if load then string.format("%.1f s", load) else "never"} | coins kept {kept}{if failure then " | failed: " .. string.gsub(tostring(failure), "\n.*", "") elseif not finished then " | still running" else ""}`)
end

for name, driver in drivers do
	if only == nil or only == name then session(name, driver) end
end
