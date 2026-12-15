-- STAND-IN for Roblox's data stores, memory stores, messaging and players, off Roblox only, for
-- research/bench/saving.luau and research/bench/trades.luau. Every request is counted by its kind,
-- takes a tenth of a virtual second, and keeps its value as JSON, as a data store does. Written
-- for these benchmarks only: it does what the saving libraries ask of Roblox, and nothing more.
-- research/bench/mocks.luau takes its HttpService JSON too.
-- For trades.luau: `__fault` stops the server after a set number of writes have landed (the
-- write that lands last is in the stores, the request never answers, and no request after it is
-- sent); `__snapshot()` gives the stores and memory stores then as JSON, and `__restore(json)`
-- puts them in a new process with its clock moved on to theirs, as a new server finds them.
local __requests = {}
local __stores = {}
local __advance
local __player
local __join, __leave
local __newPlayer
local __fault = { counting = false, requests = 0, writes = 0, crash_after = nil, crashed = false, snapshot = nil, at = nil }
local __snapshot, __restore
if __standin then -- off Roblox only; on Roblox, Roblox's own services answer
	local HttpService = game:GetService("HttpService")

	-- JSON, as HttpService writes and reads it: tables with keys 1..n are arrays.
	local function encode(v, out, seen)
		local t = type(v)
		if t == "nil" then table.insert(out, "null")
		elseif t == "boolean" then table.insert(out, tostring(v))
		elseif t == "number" then
			if v ~= v or v == math.huge or v == -math.huge then error("Can't convert to JSON") end
			table.insert(out, if v == math.floor(v) and math.abs(v) < 2^53 then string.format("%d", v) else string.format("%.17g", v))
		elseif t == "string" then
			table.insert(out, '"' .. string.gsub(v, '[%c"\\]', function(c)
				return ({ ['"'] = '\\"', ["\\"] = "\\\\", ["\n"] = "\\n", ["\r"] = "\\r", ["\t"] = "\\t" })[c] or string.format("\\u%04x", string.byte(c))
			end) .. '"')
		elseif t == "table" then
			if seen[v] then error("Can't convert to JSON: a cycle") end
			seen[v] = true
			local n = #v
			local count = 0
			for _ in v do count += 1 end
			if count == n and (n > 0 or next(v) == nil) then
				table.insert(out, "[")
				for i = 1, n do
					if i > 1 then table.insert(out, ",") end
					encode(v[i], out, seen)
				end
				table.insert(out, "]")
			else
				table.insert(out, "{")
				local first = true
				for k, x in v do
					if not first then table.insert(out, ",") end
					first = false
					encode(tostring(k), out, seen)
					table.insert(out, ":")
					encode(x, out, seen)
				end
				table.insert(out, "}")
			end
			seen[v] = nil
		elseif t == "buffer" then
			-- Roblox stores a buffer as base64 inside an object; the length is what counts here.
			table.insert(out, '{"m":null,"t":"buffer","base64":"' .. string.rep("A", math.ceil(buffer.len(v) / 3) * 4) .. '"}')
		else
			error("Can't convert to JSON: " .. t)
		end
	end
	local function jsonEncode(v)
		local out = {}
		encode(v, out, {})
		return table.concat(out)
	end
	local function jsonDecode(s)
		local i = 1
		local function ws() i = string.find(s, "[^ \t\r\n]", i) or #s + 1 end
		local value
		function value()
			ws()
			local c = string.sub(s, i, i)
			if c == "{" then
				i += 1
				local t = {}
				ws()
				if string.sub(s, i, i) == "}" then i += 1 return t end
				while true do
					local k = value()
					ws(); i += 1 -- :
					t[k] = value()
					ws()
					local d = string.sub(s, i, i); i += 1
					if d == "}" then return t end
				end
			elseif c == "[" then
				i += 1
				local t = {}
				ws()
				if string.sub(s, i, i) == "]" then i += 1 return t end
				while true do
					table.insert(t, value())
					ws()
					local d = string.sub(s, i, i); i += 1
					if d == "]" then return t end
				end
			elseif c == '"' then
				local j = i + 1
				local parts = {}
				while true do
					local c2 = string.sub(s, j, j)
					if c2 == '"' then break end
					if c2 == "\\" then
						local e = string.sub(s, j + 1, j + 1)
						if e == "u" then
							table.insert(parts, utf8.char(tonumber(string.sub(s, j + 2, j + 5), 16)))
							j += 6
						else
							table.insert(parts, ({ n = "\n", r = "\r", t = "\t" })[e] or e)
							j += 2
						end
					else
						table.insert(parts, c2)
						j += 1
					end
				end
				i = j + 1
				return table.concat(parts)
			elseif string.sub(s, i, i + 3) == "true" then i += 4 return true
			elseif string.sub(s, i, i + 4) == "false" then i += 5 return false
			elseif string.sub(s, i, i + 3) == "null" then i += 4 return nil
			else
				local num = string.match(s, "^-?[%d.eE+-]+", i)
				i += #num
				return tonumber(num)
			end
		end
		return value()
	end
	HttpService.JSONEncode = function(_, v) return jsonEncode(v) end
	HttpService.JSONDecode = function(_, s) return jsonDecode(s) end

	-- Every request: counted, then a tenth of a second passes. A stopped server sends nothing more:
	-- the thread that asks waits for ever.
	local function request(kind)
		if __fault.crashed then coroutine.yield() end
		if __fault.counting then __fault.requests += 1 end
		__requests[kind] = (__requests[kind] or 0) + 1
		task.wait(0.1)
		if __fault.crashed then coroutine.yield() end
	end
	-- A write has landed: past the set number, the server stops here, before it hears the answer.
	local function landed()
		if not __fault.counting then return end
		__fault.writes += 1
		if __fault.crash_after == __fault.writes then
			__fault.crashed = true
			__fault.at = time()
			__fault.snapshot = __snapshot()
			coroutine.yield()
		end
	end
	local function clock() return math.floor(time() * 1000) end

	local KeyInfo = { __type = "DataStoreKeyInfo" }
	KeyInfo.__index = KeyInfo
	function KeyInfo:GetUserIds() return table.clone(self._userIds or {}) end
	function KeyInfo:GetMetadata() return table.clone(self._metadata or {}) end
	local function keyInfo(entry)
		return setmetatable({ CreatedTime = entry.created, UpdatedTime = entry.updated, Version = tostring(entry.version), _userIds = entry.userIds, _metadata = entry.metadata }, KeyInfo)
	end

	local DataStore = { __type = "DataStore" }
	DataStore.__index = DataStore
	function DataStore:IsA(c) return c == "DataStore" or c == "GlobalDataStore" or c == "Instance" end
	local function write(store, key, value, userIds, metadata)
		key = tostring(key)
		local entry = store._data[key]
		if not entry then
			entry = { created = clock(), version = 0 }
			store._data[key] = entry
		end
		entry.json = jsonEncode(value)
		entry.updated = clock()
		entry.version += 1
		entry.userIds = userIds
		if metadata ~= nil then entry.metadata = metadata end
		return entry
	end
	local function read(store, key)
		key = tostring(key)
		local entry = store._data[key]
		if not entry or entry.json == nil then return nil, nil end
		return jsonDecode(entry.json), keyInfo(entry)
	end
	function DataStore:GetAsync(key)
		request("GetAsync")
		return read(self, key)
	end
	function DataStore:SetAsync(key, value, userIds, options)
		request("SetAsync")
		local entry = write(self, key, value, userIds, options and options:GetMetadata())
		landed()
		return tostring(entry.version)
	end
	function DataStore:UpdateAsync(key, transform)
		request("UpdateAsync")
		local value, info = read(self, key)
		local new, userIds, metadata = transform(value, info)
		if new == nil then return nil, nil end
		local entry = write(self, key, new, userIds, metadata)
		landed()
		return jsonDecode(entry.json), keyInfo(entry)
	end
	function DataStore:RemoveAsync(key)
		request("RemoveAsync")
		local value, info = read(self, key)
		self._data[tostring(key)] = nil
		landed()
		return value, info
	end
	function DataStore:IncrementAsync(key, delta, userIds)
		request("IncrementAsync")
		local value = read(self, key) or 0
		local entry = write(self, key, value + (delta or 1), userIds)
		landed()
		return jsonDecode(entry.json), keyInfo(entry)
	end
	function DataStore:GetVersionAsync(key)
		request("GetVersionAsync")
		return read(self, key)
	end

	local DataStoreService = game:GetService("DataStoreService")
	local function getStore(_, name, scope)
		local id = name .. "/" .. (if type(scope) == "string" then scope else "global")
		__stores[id] = __stores[id] or setmetatable({ Name = name, _data = {} }, DataStore)
		return __stores[id]
	end
	DataStoreService.GetDataStore = getStore
	-- An ordered store holds numbers, apart from the data store of the same name.
	local OrderedStore = setmetatable({ __type = "OrderedDataStore" }, { __index = DataStore })
	OrderedStore.__index = OrderedStore
	function OrderedStore:GetSortedAsync(ascending, pageSize)
		request("GetSortedAsync")
		local list = {}
		for key, entry in self._data do
			if entry.json then table.insert(list, { key = key, value = jsonDecode(entry.json) }) end
		end
		table.sort(list, function(a, b) if ascending then return a.value < b.value else return a.value > b.value end end)
		local page = table.move(list, 1, math.min(pageSize, #list), 1, {})
		return { IsFinished = #list <= pageSize, GetCurrentPage = function() return page end }
	end
	DataStoreService.GetOrderedDataStore = function(_, name, scope)
		local id = "ordered:" .. name .. "/" .. (if type(scope) == "string" then scope else "global")
		__stores[id] = __stores[id] or setmetatable({ Name = name, _data = {} }, OrderedStore)
		return __stores[id]
	end
	DataStoreService.GetGlobalDataStore = function(self) return getStore(self, "global") end
	DataStoreService.GetRequestBudgetForRequestType = function() return 1000 end

	-- Instances the libraries make for data stores.
	local realNew = Instance.new
	Instance.new = function(className, parent)
		local inst = realNew(className, parent)
		if className == "DataStoreSetOptions" or className == "DataStoreOptions" or className == "DataStoreGetOptions" or className == "DataStoreIncrementOptions" then
			local metadata = {}
			inst.SetMetadata = function(_, m) metadata = m end
			inst.GetMetadata = function() return metadata end
			inst.SetExperimentalFeatures = function() end
		elseif className == "RemoteEvent" or className == "UnreliableRemoteEvent" or className == "RemoteFunction" or className == "BindableEvent" then
			-- No client is connected: what is sent to clients goes nowhere, and is not counted.
			inst.OnServerEvent = __newSignal()
			inst.OnClientEvent = __newSignal()
			inst.Event = __newSignal()
			inst.FireClient = function() end
			inst.FireAllClients = function() end
			inst.FireServer = function() end
			inst.Fire = function(self, ...) self.Event:Fire(...) end
			inst.InvokeClient = function() end
		end
		return inst
	end
	if Random == nil then
		Random = { new = function(seed)
			local r = { _s = seed or 1 }
			function r:NextNumber(a, b) a = a or 0; b = b or 1; return a + math.random() * (b - a) end
			function r:NextInteger(a, b) return math.random(a, b) end
			function r:Clone() return Random.new() end
			return r
		end }
	end

	-- Memory stores: sorted maps, hash maps and queues, with expiry.
	local MemoryMap = { __type = "MemoryStoreSortedMap" }
	MemoryMap.__index = MemoryMap
	local function live(map, key)
		key = tostring(key)
		local e = map._data[key]
		if e and e.expires <= time() then map._data[key] = nil; e = nil end
		return e
	end
	function MemoryMap:GetAsync(key)
		request("MemoryStore")
		local e = live(self, key)
		if e then return jsonDecode(e.json), e.sortKey end
		return nil
	end
	function MemoryMap:SetAsync(key, value, expiration, sortKey)
		request("MemoryStore")
		self._data[tostring(key)] = { json = jsonEncode(value), expires = time() + expiration, sortKey = sortKey }
		landed()
		return true
	end
	function MemoryMap:UpdateAsync(key, transform, expiration)
		request("MemoryStore")
		local e = live(self, key)
		local new, sortKey = transform(if e then jsonDecode(e.json) else nil, if e then e.sortKey else nil)
		if new == nil then return nil end
		self._data[tostring(key)] = { json = jsonEncode(new), expires = time() + expiration, sortKey = sortKey }
		landed()
		return new
	end
	function MemoryMap:RemoveAsync(key)
		request("MemoryStore")
		self._data[tostring(key)] = nil
		landed()
	end
	-- Ordered by key (the sort key is not modelled), after `lower` and before `upper`.
	function MemoryMap:GetRangeAsync(direction, count, lower, upper)
		request("MemoryStore")
		local keys = {}
		for key in self._data do
			if live(self, key) and (lower == nil or key > lower) and (upper == nil or key < upper) then table.insert(keys, key) end
		end
		local descending = direction == Enum.SortDirection.Descending
		table.sort(keys, function(a, b) if descending then return a > b else return a < b end end)
		local items = {}
		for i = 1, math.min(count, #keys) do
			local e = self._data[keys[i]]
			table.insert(items, { key = keys[i], value = jsonDecode(e.json), sortKey = e.sortKey })
		end
		return items
	end
	local MemoryStoreService = game:GetService("MemoryStoreService")
	local maps = {}
	local function getMap(_, name)
		maps[name] = maps[name] or setmetatable({ _data = {} }, MemoryMap)
		return maps[name]
	end
	-- What a server leaves behind: every data store and memory store, and the clock.
	__snapshot = function()
		local out = { time = time(), stores = {}, maps = {} }
		for id, store in __stores do
			local data = {}
			for key, entry in store._data do data[key] = entry end
			out.stores[id] = data
		end
		for name, map in maps do
			local data = {}
			for key, entry in map._data do data[key] = entry end
			out.maps[name] = data
		end
		return jsonEncode(out)
	end
	local restoreStores = function(saved)
		for id, data in saved.stores do
			local ordered, name, scope = string.match(id, "^(ordered:)(.-)/([^/]*)$")
			if not ordered then name, scope = string.match(id, "^(.-)/([^/]*)$") end
			local store = if ordered then DataStoreService:GetOrderedDataStore(name, scope) else getStore(nil, name, scope)
			for key, entry in data do
				if type(entry.userIds) == "table" and next(entry.userIds) == nil then entry.userIds = {} end
				store._data[key] = entry
			end
		end
		for name, data in saved.maps do
			local map = getMap(nil, name)
			for key, entry in data do map._data[key] = entry end
		end
	end
	__restore = function(json)
		local saved = jsonDecode(json)
		restoreStores(saved)
		__advance(math.max(0, saved.time - time()))
	end
	MemoryStoreService.GetSortedMap = getMap
	MemoryStoreService.GetHashMap = getMap
	MemoryStoreService.GetQueue = function(_, name)
		return {
			AddAsync = function() request("MemoryStore") end,
			ReadAsync = function() request("MemoryStore"); return {}, "" end,
			RemoveAsync = function() request("MemoryStore") end,
		}
	end

	-- Messaging: delivered to this server's own subscribers on the next resumption.
	local MessagingService = game:GetService("MessagingService")
	local topics = {}
	MessagingService.PublishAsync = function(_, topic, message)
		request("PublishAsync")
		for _, f in topics[topic] or {} do
			task.defer(f, { Data = jsonDecode(jsonEncode(message)), Sent = os.time() })
		end
	end
	MessagingService.SubscribeAsync = function(_, topic, f)
		topics[topic] = topics[topic] or {}
		table.insert(topics[topic], f)
		return { Disconnect = function()
			local i = table.find(topics[topic], f)
			if i then table.remove(topics[topic], i) end
		end }
	end

	-- Players, who join and leave when the benchmark says: one by default, more with __newPlayer.
	local Players = game:GetService("Players")
	local present = {}
	Players.GetPlayers = function() return table.clone(present) end
	Players.GetPlayerByUserId = function(_, id) for _, p in present do if p.UserId == id then return p end end return nil end
	Players.GetPlayerFromCharacter = function() return nil end
	__newPlayer = function(name, id)
		local player = realNew("Player")
		player.Name = name
		player.UserId = id
		player.Kick = function() end
		return player
	end
	__player = __newPlayer("Player1", 1)
	__join = function(player)
		player = player or __player
		player.Parent = Players
		table.insert(present, player)
		Players.PlayerAdded:Fire(player)
	end
	__leave = function(player)
		player = player or __player
		Players.PlayerRemoving:Fire(player)
		task.defer(function()
			table.remove(present, table.find(present, player))
			player.Parent = nil
		end)
	end

	Players.PlayerMembershipChanged = __newSignal()

	-- A hash of the right length, not SHA-256 or Blake3: the libraries use it for names and ids.
	local EncodingService = game:GetService("EncodingService")
	EncodingService.ComputeBufferHash = function(_, input, _algorithm)
		local out = buffer.create(32)
		local h = 2166136261
		for lane = 0, 7 do
			h = bit32.bxor(h, lane)
			for i = 0, buffer.len(input) - 1 do
				h = bit32.bxor(h, buffer.readu8(input, i))
				h = (h * 16777619) % 2^32
			end
			buffer.writeu32(out, lane * 4, h)
		end
		return out
	end

	local closing = {}
	game.BindToClose = function(_, f) table.insert(closing, f) end

	-- Virtual time passes in steps of `step` seconds, a Heartbeat each step, with os.clock moving
	-- with it, since the libraries time their autosaves by it.
	local RunService = game:GetService("RunService")
	-- os.clock is the virtual time plus the real time spent, so a loop that works until its frame
	-- budget runs out still ends.
	local realClock = getmetatable(os).__index.clock
	os.clock = function() return time() + realClock() end
	__advance = function(seconds, step)
		step = step or 0.5
		local t = 0
		while t < seconds do
			__flush(step)
			t += step
			RunService.Heartbeat:Fire(step)
			RunService.Stepped:Fire(time(), step)
			RunService.PostSimulation:Fire(step)
			__flush()
		end
	end
end
