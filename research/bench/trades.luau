--!stand-in stand-in-data.luau
-- Pain 65: every saving library in the collection, on one trade between two players. Ana has a
-- sword, Ben has 100 coins, both saved. Both join one server and load; Ana's sword goes to Ben
-- for his 100 coins, each library's own way: its transaction where it has one, else as a game
-- writes it, both changed and each saved as the library saves. Ana leaves 30 s later, Ben 30 s
-- after her, and two minutes pass.
-- The server stops after each write that lands from the trade on, one run each: the write is in
-- the store, and nothing after it is sent. A new server then waits 31 minutes, past every
-- library's lock, loads both players and reads what they own: the trade in both, in neither, or
-- half (a sword or coins copied or lost).
-- Off Roblox only: on Roblox this would write the test place's real data stores.
-- Built and run by research/bench/trades.sh: one Luau process for each stop and each new server.
--   stock <library>             both players saved with what they start with; prints the stores
--   run <library> <stores> [n] the trade, stopped after the n-th write if n is given
--   recover <library> <stores>  a new server loads both and reads them
local mode, only, stores, stopAfter = ...
if game:GetService("RunService").Name ~= "RunService" or not __standin then
	error("the trades benchmark runs off Roblox only")
end
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")

-- Each process is a server of its own: its own JobId, GUIDs and random numbers.
local server = if mode == "recover" then 3 elseif mode == "run" then 2 else 1
game.JobId = string.format("%08x-0000-4000-8000-%012x", server, server)
math.randomseed(server)
__guidServer = server
-- Today's date: Ledger counts from 2026-01-01, and refuses a clock before it.
__epochBase = 1797292800

local PRICE = 100
local ana = __newPlayer("Ana", 1001)
local ben = __newPlayer("Ben", 1002)

-- A trade checks what each owns, then moves the sword one way and the coins the other.
local function canTrade(seller, buyer)
	return seller.sword == true and buyer.coins >= PRICE
end
local function sell(data)
	data.sword = false
	data.coins += PRICE
	return data
end
local function buy(data)
	data.sword = true
	data.coins -= PRICE
	return data
end
local function copy(data)
	return { sword = data.sword, coins = data.coins }
end

-- Each driver does what a game does with the library:
--   open(): the library made ready, once a server
--   load(player): the player's data loaded, a handle the other calls take
--   read(h): what the game sees of it, { sword, coins }
--   stock(h, data): sets it, as the game would set anything
--   trade(a, b): the trade, the library's own way; true if it happened
--   leave(h, player): what the game does as a player leaves, if anything
local drivers = {}
local names = {}
local function add(name, driver)
	drivers[name] = driver
	table.insert(names, name)
end

-- A library that holds a table per player, saved as it saves: the game changes both tables.
local function inTables(get)
	return function(a, b)
		local x, y = get(a), get(b)
		if not canTrade(x, y) then return false end
		sell(x)
		buy(y)
		return true
	end
end

add("ProfileStore", {
	open = function()
		local ProfileStore = require(Packages.ProfileStore)
		return ProfileStore.New("Trade", { sword = false, coins = 0 })
	end,
	load = function(store, player)
		local profile = store:StartSessionAsync(`Player_{player.UserId}`, {
			Cancel = function() return player.Parent ~= Players end,
		})
		profile:AddUserId(player.UserId)
		profile:Reconcile()
		return profile
	end,
	read = function(_, profile) return profile.Data end,
	stock = function(_, profile, data) profile.Data.sword, profile.Data.coins = data.sword, data.coins end,
	trade = function(_, a, b) return inTables(function(p) return p.Data end)(a, b) end,
	leave = function(_, profile) profile:EndSession() end,
})

add("ProfileService", {
	open = function()
		local ProfileService = require(Packages.ProfileService)
		return ProfileService.GetProfileStore("Trade", { sword = false, coins = 0 })
	end,
	load = function(store, player)
		local profile = store:LoadProfileAsync(`Player_{player.UserId}`)
		profile:AddUserId(player.UserId)
		profile:Reconcile()
		return profile
	end,
	read = function(_, profile) return profile.Data end,
	stock = function(_, profile, data) profile.Data.sword, profile.Data.coins = data.sword, data.coins end,
	trade = function(_, a, b) return inTables(function(p) return p.Data end)(a, b) end,
	leave = function(_, profile) profile:Release() end,
})

add("ProfileStore2", {
	open = function()
		local ProfileStore2 = require(Packages.ProfileStore2)
		return ProfileStore2.create("Trade", { sword = false, coins = 0 }):await()
	end,
	load = function(store, player)
		local profile = store:LoadProfileAsync(`Player_{player.UserId}`):await()
		profile:AddUserId(player.UserId)
		profile:Reconcile()
		return profile
	end,
	read = function(_, profile) return profile.Data end,
	stock = function(_, profile, data) profile.Data.sword, profile.Data.coins = data.sword, data.coins end,
	trade = function(_, a, b) return inTables(function(p) return p.Data end)(a, b) end,
	leave = function(_, profile) profile:EndSession() end,
})

local function lapis(package)
	return {
		open = function()
			local Lapis = require(package)
			return Lapis.createCollection("Trade", { defaultData = { sword = false, coins = 0 } })
		end,
		load = function(collection, player)
			return collection:load(`Player{player.UserId}`, { player.UserId }):expect()
		end,
		read = function(_, document) return document:read() end,
		stock = function(_, document, data) document:write(copy(data)) end,
		trade = function(_, a, b)
			local x, y = copy(a:read()), copy(b:read())
			if not canTrade(x, y) then return false end
			a:write(sell(x))
			b:write(buy(y))
			return true
		end,
		leave = function(_, document) document:close():expect() end,
	}
end
add("Lapis", lapis(Packages.Lapis))
add("Lapis (sasial-dev)", lapis(Packages.LapisFork))

local function documentService(package, open, close)
	return {
		open = function()
			local DocumentService = require(package)
			return DocumentService.DocumentStore.new({
				dataStore = DataStoreService:GetDataStore("Trade"),
				check = function(data) return type(data) == "table", data end,
				default = { sword = false, coins = 0 },
				migrations = {},
				lockSessions = true,
			})
		end,
		load = function(store, player)
			local document = store:GetDocument(tostring(player.UserId))
			local result = document[open](document)
			assert(result.success, result.reason)
			return document
		end,
		read = function(_, document) return document:GetCache() end,
		stock = function(_, document, data) document:SetCache(copy(data)) end,
		trade = function(_, a, b)
			local x, y = copy(a:GetCache()), copy(b:GetCache())
			if not canTrade(x, y) then return false end
			a:SetCache(sell(x))
			b:SetCache(buy(y))
			return true
		end,
		leave = function(_, document) document[close](document) end,
	}
end
add("DocumentService", documentService(Packages.DocumentService, "OpenAsync", "CloseAsync"))
add("DocumentService (christopher-buss)", documentService(Packages.DocumentServiceFork, "Open", "Close"))

add("keyForm", {
	open = function()
		local keyForm = require(Packages.keyForm)
		local store = keyForm.store("Trade", { sword = false, coins = 0 })
		return {
			store = store,
			set = store:createTransform(function(_, data) return copy(data) end),
		}
	end,
	load = function(lib, player)
		local key = lib.store:lockAndLoad(`Player_{player.UserId}`, player.UserId)
		assert(key, "keyForm could not lock the key")
		return key
	end,
	read = function(_, key) return key._data end,
	stock = function(lib, key, data) lib.set(key, data) end,
	trade = function(lib, a, b)
		local x, y = copy(a._data), copy(b._data)
		if not canTrade(x, y) then return false end
		lib.set(a, sell(x))
		lib.set(b, buy(y))
		return true
	end,
	leave = function(lib, key) lib.store:unlock(key) end,
})

add("Suphi's DataStore", {
	open = function() return require(Packages.SuphiDataStore) end,
	load = function(DataStoreModule, player)
		local dataStore = DataStoreModule.new("Trade", player.UserId)
		assert(dataStore:Open({ sword = false, coins = 0 }) == "Success", "Suphi's DataStore did not open")
		return dataStore
	end,
	read = function(_, dataStore) return dataStore.Value end,
	stock = function(_, dataStore, data) dataStore.Value.sword, dataStore.Value.coins = data.sword, data.coins end,
	trade = function(_, a, b) return inTables(function(d) return d.Value end)(a, b) end,
	leave = function(_, dataStore) dataStore:Destroy() end,
})

add("Lyra", {
	open = function()
		local Lyra = require(Packages.Lyra)
		local t = require(Packages.t)
		return Lyra.createPlayerStore({
			name = "Trade",
			template = { sword = false, coins = 0 },
			schema = t.strictInterface({ sword = t.boolean, coins = t.number }),
		})
	end,
	load = function(store, player)
		store:loadAsync(player)
		return { store = store, player = player }
	end,
	read = function(_, h) return h.store:getAsync(h.player) end,
	stock = function(_, h, data)
		h.store:updateAsync(h.player, function(d)
			d.sword, d.coins = data.sword, data.coins
			return true
		end)
	end,
	trade = function(store, a, b)
		return store:txAsync({ a.player, b.player }, function(state)
			local x, y = state[a.player], state[b.player]
			if not canTrade(x, y) then return false end
			sell(x)
			buy(y)
			return true
		end)
	end,
	leave = function(_, h) h.store:unloadAsync(h.player) end,
})

add("silo", {
	open = function()
		local silo = require(Packages.silo)
		return silo.record(silo.schema({ sword = false, coins = 0 }), silo.roblox.datastore("Trade"))
	end,
	load = function(store, player)
		local key = `Player_{player.UserId}`
		local view = store:view(key)
		view:get()
		return { key = key, view = view }
	end,
	read = function(_, h)
		h.view:refresh()
		return h.view:get()
	end,
	stock = function(store, h, data)
		store:update(h.key, function(d)
			d.sword, d.coins = data.sword, data.coins
			return d
		end)
	end,
	trade = function(store, a, b)
		return store:tx({ a.key, b.key }, function(x, y)
			if not canTrade(x, y) then return nil end
			return sell(x), buy(y)
		end)
	end,
	leave = function() end,
})

add("skilift", {
	open = function()
		local skilift = require(Packages.skilift)
		local store = skilift.store({
			name = "Trade",
			migrations = {},
			default_data = function() return { sword = false, coins = 0 } end,
		})
		local function set(data, sword, coins)
			data.sword, data.coins = sword, coins
			return data
		end
		local function sold(data, price)
			data.sword = false
			data.coins += price
			return data
		end
		local function bought(data, price)
			data.sword = true
			data.coins -= price
			return data
		end
		store:action(set)
		-- The name first, as skilift's code, tests and example take it; its transactions page writes
		-- `store:transaction(give_money, "give_money")`, which registers nothing the trade can use.
		store:transaction("sold", sold)
		store:transaction("bought", bought)
		return { skilift = skilift, store = store, set = set, sold = sold, bought = bought }
	end,
	load = function(lib, player)
		local session = lib.store:load(`Player_{player.UserId}`)
		session:await()
		local h = { session = session, data = nil }
		session:updated(function(data) h.data = data end)
		return h
	end,
	read = function(_, h) return h.data end,
	stock = function(lib, h, data) h.session:patch(lib.set, data.sword, data.coins) end,
	trade = function(lib, a, b)
		if not canTrade(a.data, b.data) then return false end
		return lib.skilift.transaction(function()
			a.session:patch(lib.sold, PRICE)
			b.session:patch(lib.bought, PRICE)
		end)
	end,
	leave = function(_, h)
		h.session:stop()
		h.session:await()
	end,
})

add("Mailroom", {
	open = function()
		local Mailroom = require(Packages.Mailroom)
		local mailroom = Mailroom.new()
		local collection = mailroom:createCollection(
			DataStoreService:GetDataStore("Trade"),
			function(data) return data or { sword = false, coins = 0 } end,
			function(data) return data end
		)
		return { mailroom = mailroom, collection = collection }
	end,
	load = function(lib, player)
		local document = lib.collection:get(`Player_{player.UserId}`)
		return lib.mailroom:createSnapshot(document)
	end,
	read = function(_, snapshot) return snapshot:get() end,
	stock = function(_, snapshot, data)
		snapshot:update(function() return copy(data) end)
		snapshot:sync()
	end,
	trade = function(lib, a, b)
		if not canTrade(a:get(), b:get()) then return false end
		local stages = lib.mailroom:runTransaction({
			[a] = { function(data) return sell(copy(data)) end },
			[b] = { function(data) return buy(copy(data)) end },
		})
		return stages == 1
	end,
	leave = function() end,
})

add("KeepBlox", {
	open = function()
		local KeepBlox = require(Packages.KeepBlox)
		return KeepBlox.store("Trade", { template = { sword = false, coins = 0 } })
	end,
	load = function(store, player)
		local key = `u_{player.UserId}`
		local result = store:load(key, { cancel = function() return player.Parent == nil end })
		assert(result.ok, result.reason)
		return { key = key, profile = result.profile }
	end,
	read = function(_, h) return h.profile.Data end,
	stock = function(_, h, data) h.profile.Data.sword, h.profile.Data.coins = data.sword, data.coins end,
	trade = function(store, a, b)
		if not canTrade(a.profile.Data, b.profile.Data) then return false end
		local result = store:trade(a.key, b.key, function(x, y)
			sell(x)
			buy(y)
		end)
		return result.ok
	end,
	leave = function(_, h) h.profile:release() end,
})

add("Ledger", {
	open = function()
		local Ledger = require(Packages.Ledger)
		local store = Ledger.New({
			Name = "Trade",
			Keys = "Player",
			Default = { sword = false, coins = 0 },
			MustExist = false,
			Erasable = true,
			Reducer = function(data, op)
				local new = table.clone(data)
				if op.Kind == "Set" then
					new.sword, new.coins = op.Sword, op.Coins
				elseif op.Kind == "Sell" then
					if not data.sword then return nil end
					new.sword = false
					new.coins += op.Price
				elseif op.Kind == "Buy" then
					if data.coins < op.Price then return nil end
					new.sword = true
					new.coins -= op.Price
				else
					return nil
				end
				return new
			end,
		})
		return { Ledger = Ledger, store = store }
	end,
	load = function(lib, player)
		local session = lib.store:Load(player)
		assert(session, "Ledger did not load")
		return { session = session, player = player }
	end,
	read = function(_, h) return h.session:Get() end,
	stock = function(_, h, data)
		local ok, why = h.session:Commit({ Kind = "Set", Sword = data.sword, Coins = data.coins })
		assert(ok, why)
	end,
	-- As Ledger's trading page writes it: each session flushed first and refreshed after, since the
	-- trade works on the saved data and not on what a session shows.
	trade = function(lib, a, b)
		a.session:Flush()
		b.session:Flush()
		local ok, result, info = lib.Ledger.Tx({
			lib.store:Leg(a.player.UserId, { Kind = "Sell", Price = PRICE }),
			lib.store:Leg(b.player.UserId, { Kind = "Buy", Price = PRICE }),
		})
		if result == lib.Ledger.Reason.Unresolved and info and info.Outcome then
			ok = info.Outcome:Wait()
		end
		a.session:Refresh()
		b.session:Refresh()
		return ok == true
	end,
	leave = function() end,
})

add("dataforge", {
	open = function()
		local dataforge = require(Packages.dataforge)
		return { dataforge = dataforge, store = dataforge.create_store({ name = "Trade", template = { sword = false, coins = 0 } }) }
	end,
	load = function(lib, player)
		return lib.store:load(`Player_{player.UserId}`, { player.UserId }):unwrap()
	end,
	read = function(_, profile) return profile:get_data() end,
	stock = function(_, profile, data) profile:update(function() return copy(data) end) end,
	trade = function(lib, a, b)
		local result = lib.dataforge.transaction({ a, b }, function(ctx)
			local x, y = copy(ctx:get(a)), copy(ctx:get(b))
			if not canTrade(x, y) then return false end
			ctx:set(a, sell(x))
			ctx:set(b, buy(y))
			return true
		end)
		return result.success == true and result.value == true
	end,
	leave = function(_, profile) profile:release() end,
})

add("geode", {
	open = function()
		local Geode = require(Packages.Geode)
		local lib = { profiles = {} }
		lib.data = Geode.players({ name = "Trade", template = { sword = false, coins = 0 } })
		lib.data:onLoaded(function(player, profile) lib.profiles[player] = profile end)
		return lib
	end,
	load = function(lib, player)
		while not lib.profiles[player] do task.wait(0.5) end
		return lib.profiles[player]
	end,
	read = function(_, profile) return { sword = profile:get("sword"), coins = profile:get("coins") } end,
	stock = function(_, profile, data)
		profile:set("sword", data.sword)
		profile:set("coins", data.coins)
	end,
	trade = function(_, a, b)
		if not canTrade({ sword = a:get("sword"), coins = a:get("coins") }, { sword = b:get("sword"), coins = b:get("coins") }) then return false end
		a:set("sword", false)
		a:set("coins", a:get("coins") + PRICE)
		b:set("sword", true)
		b:set("coins", b:get("coins") - PRICE)
		return true
	end,
	leave = function() end,
})

add("Scribe", {
	open = function()
		local Scribe = require(Packages.Scribe)
		return Scribe({
			Template = {
				Coins = Scribe.Int(0, { Min = 0 }),
				Inventory = Scribe.DictOf({ Qty = Scribe.Int(1, { Min = 1, Max = 999 }) }, { MaxKeys = 200 }),
			},
			ProfileStoreIndex = "Trade",
			ProfileKeyPrefix = "PLAYER_",
			Mode = "Live",
			Exchangeable = {
				Item = { Path = { "Inventory" }, Kind = "Key" },
				Money = { Path = { "Coins" }, Kind = "Qty" },
			},
		}).Server
	end,
	load = function(Data, player)
		local data = Data.WaitForData(player)
		assert(data, "Scribe did not load")
		return { player = player, data = data }
	end,
	read = function(_, h) return { sword = h.data.Inventory.Get().Sword ~= nil, coins = h.data.Coins.Get() } end,
	stock = function(_, h, data)
		h.data.Coins.Set(data.coins)
		if data.sword then h.data.Inventory.Sword.Qty.Set(1) else h.data.Inventory.Remove("Sword") end
	end,
	-- Each basket is what that player gives.
	trade = function(Data, a, b)
		local outcome = Data.Exchange.Attempt(a.player, {
			{ Path = { "Inventory" }, Kind = "Key", Key = "Sword" },
		}, b.player, {
			{ Path = { "Coins" }, Kind = "Qty", Amount = PRICE },
		})
		return outcome == "Committed"
	end,
	leave = function() end,
})

add("DataStore (Praxis)", {
	open = function()
		local DataStore = require(Packages.Praxis.DataStore)
		return { DataStore = DataStore, store = DataStore.CreateStore({ Name = "Trade", Template = { sword = false, coins = 0 } }) }
	end,
	load = function(lib, player)
		local key = `Player_{player.UserId}`
		return { key = key, data = lib.DataStore.Load(lib.store, key) }
	end,
	read = function(_, h) return h.data end,
	stock = function(lib, h, data)
		h.data.sword, h.data.coins = data.sword, data.coins
		lib.DataStore.Save(lib.store, h.key, h.data)
	end,
	-- Praxis saves when the game says: the trade saves both, seller first.
	trade = function(lib, a, b)
		if not canTrade(a.data, b.data) then return false end
		sell(a.data)
		buy(b.data)
		lib.DataStore.Save(lib.store, a.key, a.data)
		lib.DataStore.Save(lib.store, b.key, b.data)
		return true
	end,
	leave = function(lib, h) lib.DataStore.Save(lib.store, h.key, h.data) end,
})

add("EliteDataStoreService", {
	open = function()
		local Elite = require(Packages.Elite)
		return Elite:GetDataStore("Trade")
	end,
	load = function(store, player)
		local h = { key = player.UserId }
		local result = store:UpdateAsync({ Key = h.key, Function = function(current)
			h.data = current or { sword = false, coins = 0 }
			return h.data
		end })
		assert(result.Success, result.Error)
		return h
	end,
	read = function(_, h) return h.data end,
	stock = function(store, h, data)
		h.data = copy(data)
		store:UpdateAsync({ Key = h.key, Function = function() return h.data end })
	end,
	trade = function(store, a, b)
		if not canTrade(a.data, b.data) then return false end
		sell(a.data)
		buy(b.data)
		store:UpdateAsync({ Key = a.key, Function = function() return a.data end })
		store:UpdateAsync({ Key = b.key, Function = function() return b.data end })
		return true
	end,
	leave = function(store, h) store:UpdateAsync({ Key = h.key, Function = function() return h.data end }) end,
})

add("spaceship", {
	open = function()
		local Spaceship = require(Packages.spaceship)
		return Spaceship.CreateCollection({
			Name = "Trade",
			Default = { sword = false, coins = 0 },
			Validate = function(data) return type(data) == "table" end,
		})
	end,
	load = function(collection, player)
		local key = `Player_{player.UserId}`
		local data, err = collection:Select(key)
		assert(not err, err and tostring(err))
		return { key = key, data = copy(data), userId = player.UserId }
	end,
	read = function(_, h) return h.data end,
	stock = function(collection, h, data)
		h.data = copy(data)
		collection:Update(h.key, h.data, { h.userId })
	end,
	trade = function(collection, a, b)
		if not canTrade(a.data, b.data) then return false end
		sell(a.data)
		buy(b.data)
		collection:Update(a.key, a.data, { a.userId })
		collection:Update(b.key, b.data, { b.userId })
		return true
	end,
	leave = function() end,
})

add("quicksave (OverHash)", {
	open = function()
		local Quicksave = require(Packages.Quicksave)
		local t = require(Packages.t)
		return Quicksave.createCollection("Trade", {
			schema = { sword = t.boolean, coins = t.number },
			defaultData = { sword = false, coins = 0 },
		})
	end,
	load = function(collection, player)
		local document = collection:getDocument(`Player_{player.UserId}`):expect()
		-- quicksave hands every new document the one defaultData table (DocumentData.lua L34), so
		-- Ana's changes would show in Ben's: each is given its own copy first.
		document._data:write(table.clone(document._data:read()))
		return document
	end,
	read = function(_, document) return { sword = document:get("sword"), coins = document:get("coins") } end,
	stock = function(_, document, data)
		document:set("sword", data.sword)
		document:set("coins", data.coins)
	end,
	trade = function(_, a, b)
		if not canTrade({ sword = a:get("sword"), coins = a:get("coins") }, { sword = b:get("sword"), coins = b:get("coins") }) then return false end
		a:set("sword", false)
		a:set("coins", a:get("coins") + PRICE)
		b:set("sword", true)
		b:set("coins", b:get("coins") - PRICE)
		return true
	end,
	leave = function(_, document) document:close():expect() end,
})

add("HeatUp", {
	open = function()
		local HeatUp = require(Packages.HeatUp)
		return HeatUp.new("Trade")
	end,
	load = function(store, player)
		local key = `Player_{player.UserId}`
		store:Update(key, function(old) return old or { sword = false, coins = 0 } end)
		return key
	end,
	read = function(store, key) return store:Get(key) end,
	stock = function(store, key, data) store:Update(key, function() return copy(data) end) end,
	trade = function(store, a, b)
		if not canTrade(store:Get(a), store:Get(b)) then return false end
		store:Update(a, function(old) return sell(copy(old)) end)
		store:Update(b, function(old) return buy(copy(old)) end)
		return true
	end,
	leave = function() end,
})

add("DataStore2 (osyrisrblx)", {
	open = function() return require(Packages.DataStore2) end,
	load = function(DataStore2, player)
		local store = DataStore2("Trade", player)
		store:Get({ sword = false, coins = 0 })
		return store
	end,
	read = function(_, store) return store:Get({ sword = false, coins = 0 }) end,
	stock = function(_, store, data) store:Set(copy(data)) end,
	-- As Zombie Strike's trade handler: each inventory set, saved when its player leaves.
	trade = function(_, a, b)
		local x, y = copy(a:Get()), copy(b:Get())
		if not canTrade(x, y) then return false end
		a:Set(sell(x))
		b:Set(buy(y))
		return true
	end,
	leave = function() end,
})

add("rbx-persist", {
	open = function()
		local Persist = require(Packages.Persist)
		local lib = { held = {} }
		lib.store = Persist.Store.new("Trade", {
			key = function(player) return `Player_{player.UserId}` end,
			data = function(player) return copy(lib.held[player]) end,
			default = function() return { sword = false, coins = 0 } end,
			userIds = function(player) return { player.UserId } end,
		})
		return lib
	end,
	load = function(lib, player)
		local session = lib.store:load(player):expect()
		lib.held[player] = copy(session.data)
		return { player = player, session = session }
	end,
	read = function(lib, h) return lib.held[h.player] end,
	stock = function(lib, h, data) lib.held[h.player] = copy(data) end,
	trade = function(lib, a, b) return inTables(function(h) return lib.held[h.player] end)(a, b) end,
	leave = function(_, h) h.session:release():expect() end,
})

-- By hand, as the data store docs give a game: each player's data read with GetAsync, and the
-- trade written at once, one UpdateAsync a player.
add("by hand: two UpdateAsync", {
	open = function() return DataStoreService:GetDataStore("Trade") end,
	load = function(store, player)
		local key = `Player_{player.UserId}`
		return { key = key, data = store:GetAsync(key) or { sword = false, coins = 0 } }
	end,
	read = function(_, h) return h.data end,
	stock = function(store, h, data)
		h.data = copy(data)
		store:UpdateAsync(h.key, function() return h.data end)
	end,
	trade = function(store, a, b)
		if not canTrade(a.data, b.data) then return false end
		sell(a.data)
		buy(b.data)
		store:UpdateAsync(a.key, function() return a.data end)
		store:UpdateAsync(b.key, function() return b.data end)
		return true
	end,
	leave = function() end,
})

-- Tesmi's Transaction (@rbxts/transact): each side's write an entity, rolled back in memory if
-- another fails.
add("Transaction (Tesmi)", {
	open = function()
		local TS = require(Packages.rbxts_include.RuntimeLib)
		local transact = TS.import(Packages, Packages.node_modules["@rbxts"].transact.out)
		return { Transaction = transact.Transaction, store = DataStoreService:GetDataStore("Trade") }
	end,
	load = function(lib, player)
		local key = `Player_{player.UserId}`
		return { key = key, data = lib.store:GetAsync(key) or { sword = false, coins = 0 } }
	end,
	read = function(_, h) return h.data end,
	stock = function(lib, h, data)
		h.data = copy(data)
		lib.store:UpdateAsync(h.key, function() return h.data end)
	end,
	trade = function(lib, a, b)
		if not canTrade(a.data, b.data) then return false end
		local function entity(h, change)
			local before = copy(h.data)
			return {
				Init = function() end,
				Transact = function()
					local TS = require(Packages.rbxts_include.RuntimeLib)
					return TS.Promise.new(function(resolve)
						h.data = change(copy(h.data))
						lib.store:UpdateAsync(h.key, function() return h.data end)
						resolve()
					end)
				end,
				Rollback = function()
					local TS = require(Packages.rbxts_include.RuntimeLib)
					return TS.Promise.new(function(resolve)
						h.data = before
						lib.store:UpdateAsync(h.key, function() return before end)
						resolve()
					end)
				end,
				End = function() end,
			}
		end
		local transaction = lib.Transaction.new({ entity(a, sell), entity(b, buy) })
		local report = transaction:Transact():expect()
		return report.StatusCode == "Success"
	end,
	leave = function() end,
})

-- Rivet: `Hoard.trade` in research/bench/trades.rivet, built at -O1 as a game is.
add("Rivet: Hoard.trade", {
	open = function() return require(Packages.Game["rivet-program"]) end,
	load = function(rivet, player)
		while not rivet.loaded(player) do task.wait(0.5) end
		return player
	end,
	read = function(rivet, player) return { sword = rivet.sword(player), coins = rivet.coins(player) } end,
	stock = function(rivet, player, data) rivet.stock(player, data.sword, data.coins) end,
	trade = function(rivet, a, b) return rivet.trade(a, b, PRICE) end,
	leave = function() end,
})

-- The session, the same for every library.
local driver = drivers[only]
assert(driver, `no library named {only}`)

local function describe(data)
	if data == nil then return "nothing" end
	return `{if data.sword then "sword" else "no sword"}, {data.coins} coins`
end

-- Where the sword and the coins are, against where they started and where the trade puts them.
local function outcome(x, y)
	if x == nil or y == nil then return "not loaded" end
	local swords = (if x.sword then 1 else 0) + (if y.sword then 1 else 0)
	local coins = x.coins + y.coins
	if not x.sword and y.sword and x.coins == PRICE and y.coins == 0 then return "in both" end
	if x.sword and not y.sword and x.coins == 0 and y.coins == PRICE then return "in neither" end
	local parts = {}
	if swords > 1 then table.insert(parts, "sword copied") elseif swords < 1 then table.insert(parts, "sword lost") end
	if coins > PRICE then table.insert(parts, "coins copied") elseif coins < PRICE then table.insert(parts, "coins lost") end
	if #parts == 0 then table.insert(parts, "half") end
	return table.concat(parts, ", ")
end

local failure = nil
local lib
local handles = {}
local function run(f)
	task.spawn(function()
		local ok, err = xpcall(f, debug.traceback)
		if not ok and not failure then failure = string.gsub(tostring(err), "\n.*", "") end
	end)
end
local function waitFor(check, seconds)
	local waited = 0
	while not check() and waited < seconds and not __fault.crashed do
		__advance(0.5)
		waited += 0.5
	end
	return check()
end

-- What both players own, as the game reads it (a read may wait on a request).
local function readBoth()
	local x, y, done = nil, nil, false
	run(function()
		x = copy(driver.read(lib, handles[ana]))
		y = copy(driver.read(lib, handles[ben]))
		done = true
	end)
	waitFor(function() return done end, 30)
	return x, y
end

if stores and stores ~= "" then __restore(stores) end
-- A new server comes after every library's lock has lapsed: the longest, ProfileService's, Lapis's
-- and rbx-persist's, is 30 minutes.
if mode == "recover" then __advance(31 * 60) end
__advance(1)
run(function() lib = driver.open() end)
waitFor(function() return lib ~= nil or failure ~= nil end, 30)
__join(ana)
__join(ben)
for _, player in { ana, ben } do
	run(function() handles[player] = driver.load(lib, player) end)
end
local wait = if mode == "recover" then 600 else 120
local loaded = waitFor(function() return (handles[ana] ~= nil and handles[ben] ~= nil) or failure ~= nil end, wait)
loaded = loaded and failure == nil

if mode == "stock" then
	if loaded then
		run(function() driver.stock(lib, handles[ana], { sword = true, coins = 0 }) end)
		run(function() driver.stock(lib, handles[ben], { sword = false, coins = PRICE }) end)
	end
	__advance(5)
	for _, player in { ana, ben } do
		run(function() driver.leave(lib, handles[player], player) end)
		__leave(player)
	end
	__advance(120)
	if failure or not loaded then
		print(`stock | {only} | {if failure then "fails: " .. failure else "never loaded"}`)
	else
		print(`stores | {__snapshot()}`)
	end
elseif mode == "run" then
	if not loaded then
		print(`run | {only} | {if failure then "fails: " .. failure else "never loaded"}`)
		return
	end
	__advance(5)
	local t0 = time()
	__fault.counting = true
	__fault.crash_after = tonumber(stopAfter)
	local traded, tradeTime, tradeRequests, tradeWrites = nil, nil, nil, nil
	if __fault.crash_after == 0 then
		__fault.crashed = true
		__fault.at = time()
		__fault.snapshot = __snapshot()
	end
	run(function()
		traded = driver.trade(lib, handles[ana], handles[ben])
		tradeTime, tradeRequests, tradeWrites = time() - t0, __fault.requests, __fault.writes
	end)
	waitFor(function() return false end, 30)
	local seen = nil
	if tradeTime and not __fault.crashed then
		local x, y = readBoth()
		seen = { ana = x, ben = y }
	end
	for i, player in { ana, ben } do
		if __fault.crashed then break end
		run(function() driver.leave(lib, handles[player], player) end)
		__leave(player)
		waitFor(function() return false end, if i == 1 then 30 else 120)
	end
	if __fault.crashed then
		print(`stopped | {__fault.writes} | {string.format("%.1f", __fault.at - t0)} | {__fault.snapshot}`)
	else
		print(`trade | {only} | {if traded then "traded" else "refused"} | {if tradeTime then string.format("%.1f s", tradeTime) else "never returned"} | requests {tradeRequests or "-"}, writes {tradeWrites or "-"} | writes to the end {__fault.writes} | game sees {if seen then outcome(seen.ana, seen.ben) else "-"}{if failure then " | fails: " .. failure else ""}`)
		print(`stores | {__snapshot()}`)
	end
elseif mode == "recover" then
	-- A new server, past every library's lock: both players load, and what they own is read, then
	-- read every 30 seconds for 35 minutes, while each library finishes what the stopped server
	-- left (Ledger says it finishes a stopped trade within about 30 minutes).
	if not loaded then
		print(`recover | never loaded{if failure then ": " .. failure else ""} | Ana nothing, Ben nothing`)
		return
	end
	local x, y = readBoth()
	local first = outcome(x, y)
	local settled, changed = first, 0
	for i = 1, 70 do
		waitFor(function() return false end, 30)
		x, y = readBoth()
		local now = outcome(x, y)
		if now ~= settled then
			settled, changed = now, i * 30
		end
	end
	local late = if first ~= settled then ` | at load {first}, changed within {changed} s` else ""
	print(`recover | {settled} | Ana {describe(x)}, Ben {describe(y)}{late}{if failure then " | fails: " .. failure else ""}`)
end
