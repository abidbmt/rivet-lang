-- Worlds that stay, on servers that crash and over a store that fails. `run.py` and `compiler/tests/worlds.rs`
-- put the Luau of `judge/main.rivet` before this, as the function `program(game, workspace, Instance, task, os,
-- DateTime, Enum, Vector3, typeof, math, print, warn)`, so that many servers, each with a copy of its own, share
-- one store and one clock. The clock and the store are those of `tests/saving/storm.luau`.
--
-- What must hold, whatever fails:
--   * sandbags and shells are neither copied nor lost: those in bags, in crates and in walls are as many as ever;
--   * a wall whose building answered `Ok` stands until somebody takes it down, and one that was refused never does;
--   * no two servers write a square in the same turn;
--   * a wreck that was stored is there until it has rotted, and never after;
--   * once all is well again nothing waits any more: no trade half done, no change that the store doesn't have.
local MODE, FIRST, LAST = ...
FIRST, LAST = tonumber(FIRST), tonumber(LAST)

local FRAME = 0.05
local START = 1.7e9
local floor, max = math.floor, math.max

-- ---------------------------------------------------------------- JSON, and what a store takes

local ESCAPES = { ['"'] = '\\"', ["\\"] = "\\\\", ["\n"] = "\\n", ["\t"] = "\\t" }
local function encode(v): string
	local t = type(v)
	if t == "string" then
		return '"' .. string.gsub(v, '["\\\n\t]', ESCAPES) .. '"'
	elseif t == "table" then
		local parts = {}
		if #v > 0 then
			for _, x in v do table.insert(parts, encode(x)) end
			return "[" .. table.concat(parts, ",") .. "]"
		end
		for k, x in v do table.insert(parts, encode(tostring(k)) .. ":" .. encode(x)) end
		return "{" .. table.concat(parts, ",") .. "}"
	end
	return if t == "number" then string.format("%.17g", v) else tostring(v)
end
local function decode(s: string): any
	local at = 1
	local value
	local function skip() at = string.find(s, "[^ \n\t]", at) or #s + 1 end
	local function text()
		local out = {}
		at += 1
		while true do
			local from, to = string.find(s, '^[^"\\]+', at)
			if from then table.insert(out, string.sub(s, from, to)); at = to + 1 end
			local c = string.sub(s, at, at)
			if c == '"' then at += 1; return table.concat(out)
			elseif c == "\\" then
				local e = string.sub(s, at + 1, at + 1)
				table.insert(out, if e == "n" then "\n" elseif e == "t" then "\t" else e)
				at += 2
			else error("bad JSON text", 0) end
		end
	end
	function value()
		skip()
		local c = string.sub(s, at, at)
		if c == '"' then return text() end
		if c == "{" or c == "[" then
			local out, close = {}, if c == "{" then "}" else "]"
			at += 1; skip()
			if string.sub(s, at, at) == close then at += 1; return out end
			while true do
				if c == "{" then
					skip()
					local k = text()
					skip(); at += 1
					out[k] = value()
				else table.insert(out, value()) end
				skip()
				local d = string.sub(s, at, at)
				at += 1
				if d == close then return out elseif d ~= "," then error("bad JSON", 0) end
			end
		end
		local from, to = string.find(s, "^[%w%.%+%-]+", at)
		if not from then error("bad JSON", 0) end
		local word = string.sub(s, from, to)
		at = to + 1
		if word == "true" then return true elseif word == "false" then return false elseif word == "null" then return nil end
		return tonumber(word) or error("bad JSON number", 0)
	end
	return value()
end

local function stored(v, path)
	local t = type(v)
	if t == "number" then
		if v ~= v or math.abs(v) == math.huge then error(path .. ": not a number JSON has", 0) end
	elseif t == "table" then
		local texts, count = 0, 0
		for k, x in v do
			count += 1
			if type(k) == "string" then texts += 1 end
			stored(x, `{path}.{k}`)
		end
		if texts ~= count and (texts > 0 or #v ~= count) then error(path .. ": neither a list nor a map by text", 0) end
	elseif t ~= "string" and t ~= "boolean" then
		error(`{path}: can't store a {t}`, 0)
	end
end

local V = {}
V.__index = V
local function vector(x, y, z) return table.freeze(setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, V)) end
function V.Min(a, b) return vector(math.min(a.X, b.X), math.min(a.Y, b.Y), math.min(a.Z, b.Z)) end
function V.Max(a, b) return vector(math.max(a.X, b.X), math.max(a.Y, b.Y), math.max(a.Z, b.Z)) end
local Vector3 = { new = vector, zero = vector(0, 0, 0) }
local function a_typeof(v) return if type(v) == "table" and getmetatable(v) == V then "Vector3" else type(v) end

-- The world: one clock, one store, and the servers.
local function new_world(seed: number)
	math.randomseed(seed)
	local w = {
		now = 0, order = 0, heap = {},
		stores = {}, servers = {}, at = {}, sure = {}, loaded = {}, waiting = {}, faults = {}, log = {},
		steps = 0, kinds = {}, ids = 0,
		tally = { writes = 0, yes = 0, no = 0, crashes = 0, closes = 0, trades = 0, kicks = 0, loads = 0, fails = 0 },
	}
	-- Luau alone has no `Random`: a small one, the same on every machine.
	local state = seed * 2654435 % 2147483647 + 1
	function w.roll(): number
		state = state * 48271 % 2147483647
		return state / 2147483647
	end
	function w.pick(a: number, b: number): number
		return a + floor(w.roll() * (b - a + 1))
	end
	function w.say(text: string)
		table.insert(w.log, string.format("%8.2f %s", w.now, text))
	end
	function w.fault(text: string)
		table.insert(w.faults, string.format("%.2f s: %s", w.now, text))
		w.say("FAULT " .. text)
	end
	local heap = w.heap
	local function less(a, b)
		return a.at < b.at or (a.at == b.at and a.order < b.order)
	end
	-- `thread` goes on at `at`, unless its server is gone by then.
	function w.later(server, at: number, thread: thread, ...)
		w.order += 1
		local e = { at = at, order = w.order, server = server, thread = thread, values = table.pack(...) }
		local i = #heap + 1
		heap[i] = e
		while i > 1 do
			local p = i // 2
			if less(heap[p], e) then
				break
			end
			heap[i] = heap[p]
			i = p
		end
		heap[i] = e
	end
	local function pop()
		local top, last = heap[1], table.remove(heap)
		local n = #heap
		if n > 0 then
			local i = 1
			while true do
				local c = 2 * i
				if c > n then
					break
				end
				if c < n and less(heap[c + 1], heap[c]) then
					c += 1
				end
				if not less(heap[c], last) then
					break
				end
				heap[i] = heap[c]
				i = c
			end
			heap[i] = last
		end
		return top
	end
	function w.resume(server, thread: thread, ...)
		if server ~= nil and server.dead or coroutine.status(thread) ~= "suspended" then
			return
		end
		local ok, message = coroutine.resume(thread, ...)
		if not ok then
			w.fault(`{if server then server.name else "the storm"} stopped: {message}`)
		end
	end
	function w.run(seconds: number)
		local till = w.now + seconds
		while heap[1] ~= nil and heap[1].at <= till do
			local e = pop()
			w.now = max(w.now, e.at)
			w.resume(e.server, e.thread, table.unpack(e.values, 1, e.values.n))
		end
		w.now = till
	end
	function w.tasks(server)
		local t = {}
		local function thread_of(f)
			return if type(f) == "thread" then f else coroutine.create(f)
		end
		function t.spawn(f, ...)
			local thread = thread_of(f)
			w.resume(server, thread, ...)
			return thread
		end
		function t.defer(f, ...)
			local thread = thread_of(f)
			w.later(server, w.now, thread, ...)
			return thread
		end
		function t.delay(seconds: number, f, ...)
			local thread = thread_of(f)
			w.later(server, w.now + max(seconds, FRAME), thread, ...)
			return thread
		end
		function t.wait(seconds: number?)
			local s = max(seconds or 0, FRAME)
			w.later(server, w.now + s, coroutine.running(), s)
			return coroutine.yield()
		end
		function t.cancel(thread)
			pcall(coroutine.close, thread)
		end
		return t
	end
	w.task = w.tasks(nil)
	return w
end

local function copied(v)
	if type(v) ~= "table" then
		return v
	end
	local out = {}
	for k, x in v do
		out[k] = copied(x)
	end
	return out
end

-- What Roblox gives as one of its own things: with methods, and not a table.
local function a_thing(methods)
	local thing = newproxy(true)
	getmetatable(thing).__index = methods
	return thing
end

-- One data store, as a server's line reaches it. What a server has sent goes on without it: a request is the world's
-- own thread, and the server's waits for the answer.
local function data_store(w, server, name: string)
	local keys = w.stores[name] or {}
	w.stores[name] = keys
	local task = w.task
	local s = {}
	local function step(what: string)
		w.steps += 1
		table.insert(w.kinds, what)
		if w.at_step then
			w.at_step(w.steps, server, what)
		end
	end
	-- `edit` gives the new value and its metadata, or nil to leave the key. A write is dropped when another came
	-- between its read and it, but a `blind` one, `SetAsync`'s, which reads nothing. A key taken out keeps its turn.
	local GONE = {}
	local function ask(key: string, edit, blind: boolean?)
		local caller = coroutine.running()
		local answered = false
		local function answer(...)
			if not answered then
				answered = true
				w.later(server, w.now, caller, ...)
			end
		end
		task.spawn(function()
			local line = server.line
			line.fate = nil
			step("asked")
			local fate = line.fate
			task.wait(line.slow * (1 + w.roll()))
			if server.dead then
				return
			end
			if line.away or fate == "Refuse" or w.roll() < line.refuse then
				w.tally.fails += 1
				answer(false, "502: the store refused")
				return
			end
			while true do
				local e = keys[key]
				local turn = if e then e.turn else 0
				if server.dead then
					return
				end
				if e and e.value == nil then
					e = nil
				end
				local value, meta = edit(if e then copied(e.value) else nil, e)
				if value ~= nil and line.full then
					w.tally.fails += 1
					answer(false, "the data store is full")
					return
				end
				if value ~= nil and value ~= GONE then
					stored(value, name .. "/" .. key)
				end
				if value == nil then
					step("left alone")
					task.wait(line.slow)
					answer(true, nil)
					return
				end
				local sent, tags = copied(value), copied(meta or {})
				if fate == "Late" or w.roll() < line.late then
					w.tally.fails += 1
					answer(false, "504: the store said nothing")
					task.wait(5 + 40 * w.roll())
				else
					task.wait(line.slow * w.roll())
				end
				e = keys[key]
				if not blind and (if e then e.turn else 0) ~= turn then
					if answered or server.dead then
						return
					end
					continue
				end
				keys[key] = {
					value = if value == GONE then nil else sent, meta = tags,
					turn = max(turn, if e then e.turn else 0) + 1, UpdatedTime = floor((w.now + 1.7e9) * 1000),
				}
				w.tally.writes += 1
				w.wrote(name, key, sent, server)
				step("written")
				local quiet = fate == "Silent" or w.roll() < line.silent
				task.wait(line.slow)
				if quiet then
					w.tally.fails += 1
				end
				answer(not quiet, if quiet then "504: the store said nothing" else nil)
				return
			end
		end)
		local ok, message = coroutine.yield()
		if not ok then
			error(message, 0)
		end
	end
	function s:UpdateAsync(key: string, f)
		ask(key, function(old, e)
			local info = if e == nil then nil else {
				UpdatedTime = e.UpdatedTime,
				GetMetadata = function()
					return copied(e.meta)
				end,
			}
			local value, _, meta = f(old, info)
			return value, meta
		end)
	end
	function s:GetAsync(key: string)
		local got = nil
		ask(key, function(old)
			got = old
			return nil
		end)
		return got, nil
	end
	function s:RemoveAsync(key: string)
		ask(key, function(old)
			if old == nil then
				return nil
			end
			return GONE, {}
		end)
	end
	return s
end

local function event(w, server)
	local handlers = {}
	local e = {}
	function e:Connect(f)
		table.insert(handlers, f)
		return { Disconnect = function() end }
	end
	function e.fire(...)
		for _, f in handlers do
			w.later(server, w.now, coroutine.create(f), ...)
		end
	end
	return e
end

-- With a `refusal` it is a playtest in Studio that has no data stores: Roblox gives that error as soon as a place that
-- isn't published asks for one, and with each request where Studio only lacks access.
local function new_server(w, build: any, refusal: string?)
	local unpublished = refusal ~= nil and string.find(refusal, "publish", 1, true) ~= nil
	local server: any = { dead = false, closing = false, players = {}, name = "", warned = {} }
	table.insert(w.servers, server)
	server.name = `S{#w.servers}`
	server.line = { slow = 0.1, refuse = 0, silent = 0, late = 0, away = false }
	-- No two servers' clocks agree.
	local skew, started = w.roll() * 2 - 1, w.now
	local task = w.tasks(server)
	server.task = task
	local Players = { PlayerAdded = event(w, server), PlayerRemoving = event(w, server) }
	function Players:GetPlayers()
		local out = {}
		for _, p in server.players do table.insert(out, p) end
		return out
	end
	function Players:GetPlayerByUserId(id) return server.players[id] end
	local closers, stores = {}, {}
	local tight = w.ids % 2 == 0
	local services = {
		Players = Players,
		LogService = {},
		DataStoreService = {
			GetDataStore = function(_, name: string, scope: string?)
				local function refused()
					task.wait()
					error(refusal, 0)
				end
				if unpublished then error(refusal, 0) end
				if refusal then return a_thing({ GetAsync = refused, UpdateAsync = refused, RemoveAsync = refused }) end
				local full = `{scope or "global"}/{name}`
				stores[full] = stores[full] or a_thing(data_store(w, server, full))
				return stores[full]
			end,
			-- In every second server the players' saves take all the room, for a while now and again.
			GetRequestBudgetForRequestType = function()
				return if tight and w.now % 40 < 12 then 3 else 100
			end,
		},
		HttpService = {
			GenerateGUID = function() w.ids += 1; return `{server.name}-{w.ids}` end,
			JSONEncode = function(_, v) return encode(v) end,
			JSONDecode = function(_, s) return decode(s) end,
		},
		RunService = { IsStudio = function() return refusal ~= nil end, Heartbeat = event(w, server) },
	}
	local game = {
		PlaceId = if unpublished then 0 else 1, PlaceVersion = 1, JobId = server.name, ServerRestartScheduled = event(w, server),
		GetService = function(_, name: string) return services[name] or error(`the storm has no {name}`) end,
		BindToClose = function(_, f) table.insert(closers, f) end,
	}
	local workspace = {
		GetServerTimeNow = function() return START + w.now + skew end,
		GetAttribute = function(_, name) return if name == "Quiet" then w.quiet else nil end,
	}
	local clock = setmetatable({
		clock = function() return w.now - started end,
		time = function() return floor(START + w.now + skew) end,
	}, { __index = os })
	local date = { now = function() return { UnixTimestampMillis = floor((START + w.now + skew) * 1000) } end }
	local a_math = table.clone(math)
	a_math.random = function(a, b)
		return if a == nil then w.roll() elseif b == nil then w.pick(1, a) else w.pick(a, b)
	end
	local function say(...)
		local text = table.concat({ ... }, " ")
		w.say(`{server.name}: {text}`)
		w.heard(server, string.split(text, " "))
	end
	local function warned(...)
		table.insert(server.warned, table.concat({ ... }, " "))
		w.say(`{server.name} warns: {server.warned[#server.warned]}`)
	end
	w.resume(server, coroutine.create(build or program), game, workspace, { new = function() return {} end }, task, clock, date, { DataStoreRequestType = {} }, Vector3, a_typeof, a_math, say, warned)
	function server.join(user: number)
		if server.players[user] then server.leave(user) end
		local p = { UserId = user, Name = `P{user}`, Parent = Players, LocaleId = "en-us" }
		function p.Kick(_, why: string)
			w.say(`{server.name} lets P{user} go: {why}`)
			if w.at[user] == server then w.at[user] = nil end
			server.leave(user)
		end
		server.players[user] = p
		Players.PlayerAdded.fire(p)
	end
	function server.leave(user: number)
		local p = server.players[user]
		if p == nil or server.dead then return end
		server.players[user] = nil
		Players.PlayerRemoving.fire(p)
		task.defer(function() p.Parent = nil end)
	end
	function server.crash()
		server.dead = true
		w.tally.crashes += 1
		w.say(`{server.name} crashes`)
		for user, at in w.at do if at == server then w.at[user] = nil end end
	end
	-- Roblox closes a server: everyone is out, and 30 seconds are left.
	function server.close()
		if server.closing or server.dead then return end
		server.closing = true
		w.tally.closes += 1
		w.say(`{server.name} closes`)
		for user, at in w.at do if at == server then w.at[user] = nil end end
		for user in table.clone(server.players) do server.leave(user) end
		local left = #closers
		for _, f in closers do task.spawn(function() f(); left -= 1 end) end
		w.task.spawn(function()
			local till = w.now + 30
			while left > 0 and w.now < till do w.task.wait(0.1) end
			server.dead = true
			w.say(`{server.name} is gone`)
		end)
	end
	return server
end

-- ---------------------------------------------------------------- the judge

local SQUARES = "global/World Valley"
local USERS = 4

local function things_of(value)
	local out = {}
	for _, text in value.things do
		if text ~= "" then
			local parts = string.split(text, "|")
			local body = string.gsub(string.sub(text, #parts[1] + #parts[2] + 3), "[\"']", { ['"'] = "'", ["'"] = '"' })
			table.insert(out, { kind = parts[1], till = tonumber(parts[2]), it = decode(body) })
		end
	end
	return out
end

local function new_judged(seed: number)
	local w = new_world(seed)
	w.quiet = false
	w.walls, w.wrecks, w.turns = {}, {}, {}
	w.tally = { writes = 0, crashes = 0, closes = 0, fails = 0, built = 0, took = 0, refused = 0, reads = 0 }
	function w.heard(server, words)
		local what, id = words[1], words[2]
		if what == "asked" then w.walls[id] = "asked"
		elseif what == "built" then w.tally.built += 1; if w.walls[id] == "asked" then w.walls[id] = "built" end
		elseif what == "not" then w.tally.refused += 1; w.walls[id] = "not"
		elseif what == "takes" then w.walls[id] = if w.walls[id] == "built" then "taken?" else w.walls[id] .. "?"
		elseif what == "took" then w.tally.took += 1; w.walls[id] = "taken"
		elseif what == "wreck" then w.wrecks[id] = w.now end
	end
	-- Every write of a square: whose turn it is never goes back, and has one server.
	w.wrote = function(name, key, value, server)
		if name ~= SQUARES or key == "servers" then return end
		local before = w.turns[key]
		if before and value.turn < before.turn then w.fault(`{server.name} wrote turn {value.turn} of {key} after {before.turn}`) end
		if before and value.turn == before.turn and value.holder ~= "" and value.holder ~= before.holder then
			w.fault(`two servers in turn {value.turn} of {key}`)
		end
		if value.holder ~= "" or not before then w.turns[key] = { turn = value.turn, holder = value.holder } end
	end
	function w.connect(user: number, server)
		if w.at[user] ~= nil or server.dead or server.closing then return end
		w.at[user] = server
		w.say(`P{user} joins {server.name}`)
		server.join(user)
	end
	function w.disconnect(user: number, late: number)
		local server = w.at[user]
		if server == nil then return end
		w.at[user] = nil
		local p = server.players[user]
		w.say(`P{user} leaves {server.name}`)
		w.task.delay(late, function() if server.players[user] == p then server.leave(user) end end)
	end
	-- What the store holds, by kind.
	function w.read()
		local all = { wall = {}, wreck = {}, crate = {} }
		for key, e in w.stores[SQUARES] or {} do
			if e.value ~= nil and e.value.things then
				for _, one in things_of(e.value) do table.insert(all[one.kind], one) end
			end
		end
		return all
	end
	function w.count()
		local all = w.read()
		local bags, shells = 0, 0
		for user = 1, USERS do
			local e = (w.stores["global/Soldier"] or {})[`player_{user}`]
			local bag = if e and e.value and e.value.bag then e.value.bag else { things = { sandbag = 30, shell = 20 }, open = {} }
			bags += bag.things.sandbag or 0
			shells += bag.things.shell or 0
			if next(bag.open or {}) ~= nil then w.fault(`P{user} still has a trade that is not over`) end
			for id in bag.over or {} do w.fault(`P{user} still remembers the trade {id}`) end
			for what, n in bag.things do if n < 0 then w.fault(`P{user} has {n} of {what}`) end end
		end
		local seen = {}
		for _, wall in all.wall do
			bags += 3
			local id = wall.it.id
			if seen[id] then w.fault(`the wall {id} stands twice`) end
			seen[id] = true
			if w.walls[id] == "not" or w.walls[id] == "taken" then w.fault(`the wall {id} stands, and is {w.walls[id]}`) end
		end
		for id, how in w.walls do
			if how == "built" and not seen[id] then w.fault(`the wall {id} was built, and is gone`) end
		end
		for _, crate in all.crate do shells += crate.it.shells end
		if bags ~= 30 * USERS then w.fault(`there are {bags - 30 * USERS} sandbags too many`) end
		if #all.crate ~= 2 then w.fault(`there are {#all.crate} crates`) end
		if shells ~= 20 * USERS + 100 * #all.crate then w.fault(`there are {shells - 20 * USERS - 100 * #all.crate} shells too many`) end
		local rots = {}
		for _, wreck in all.wreck do
			rots[wreck.it.id] = true
			if wreck.till < START + w.now - 15 then w.fault(`the wreck {wreck.it.id} should have rotted {START + w.now - wreck.till} s ago`) end
		end
		for id, at in w.wrecks do
			if w.now < at + 60 and not rots[id] then w.fault(`the wreck {id}, stored {w.now - at} s ago, is gone`) end
		end
		w.left = `{#all.wall} walls, {#all.wreck} wrecks`
	end
	-- All is well again: every trade ends, one way or the other.
	function w.calm()
		w.say("CALM")
		w.at_step = nil
		for _, s in w.servers do s.line = { slow = 0.1, refuse = 0, silent = 0, late = 0, away = false } end
		w.run(5)
		w.quiet = true
		w.run(100)
		local up = nil
		for _, s in w.servers do
			if not s.dead and not s.closing then
				if up == nil then up = s else s.close() end
			end
		end
		up = up or new_server(w)
		w.run(35)
		for user = 1, USERS do w.connect(user, up) end
		w.run(150)
		for user = 1, USERS do
			if w.at[user] ~= up then w.fault(`P{user} was let go though all is well`) end
		end
		up.close()
		w.run(40)
		w.count()
		local servers = 0
		for _ in ((w.stores[SQUARES] or {}).servers or { value = {} }).value do servers += 1 end
		if servers > 0 then w.fault(`{servers} servers are still in the store`) end
		-- Everybody came back and did nothing. After that nobody can ask about a trade any more.
		for key, e in w.stores[SQUARES] or {} do
			for id in e.value.done or {} do w.fault(`the trade {id} is still remembered in {key}`) end
		end
	end
	return w
end

local bad, sum = 0, {}
local function judge(w, what: string)
	for k, v in w.tally do sum[k] = (sum[k] or 0) + v end
	if #w.faults > 0 then
		bad += 1
		if bad <= 3 then print(`{what}: {table.concat(w.faults, "\n  ")}`) end
		if bad == 1 then
			for i = max(1, #w.log - 5000), #w.log do print("  " .. w.log[i]) end
		end
	end
end

-- Players who come, go, build and trade, on servers that crash and close, over a store that fails.
local function storm(seed: number)
	local w = new_judged(seed)
	local up = { new_server(w), new_server(w) }
	local mild = seed % 3 == 0
	local function trouble(s)
		local r = w.roll()
		s.line = {
			slow = 0.03 + 0.5 * w.roll() ^ 3, refuse = if r < 0.5 then 0.15 * w.roll() else 0,
			silent = 0.15 * w.roll(), late = if mild then 0 else 0.08 * w.roll(), away = not mild and w.roll() < 0.05,
		}
	end
	local lasts = w.pick(60, 300)
	local till = w.now + lasts
	while w.now < till do
		w.run(1 + 8 * w.roll())
		for i, s in up do
			if w.roll() < 0.3 then trouble(s) end
			if s.dead or s.closing then up[i] = new_server(w) end
		end
		local user, s = w.pick(1, USERS), up[w.pick(1, 2)]
		local roll = w.roll()
		if w.at[user] == nil then w.connect(user, s)
		elseif roll < 0.12 then w.disconnect(user, if w.roll() < 0.5 then 0 else 10 * w.roll())
		elseif roll < 0.18 then s.crash()
		elseif roll < 0.23 then s.close() end
	end
	w.calm()
	return w
end

if MODE == "storms" then
	for seed = FIRST, LAST do judge(storm(seed), `storm {seed}`) end
	print(`storms {LAST - FIRST + 1}, wrong {bad}`)
elseif MODE == "plug" then
	-- The same evening again and again, and at each step of the store the plug of the server that asked is pulled.
	local function evening(seed, pull)
		local w = new_judged(seed)
		local one, two = new_server(w), new_server(w)
		w.at_step = function(n, server)
			if n == pull then server.crash() end
		end
		w.run(8)
		for user = 1, USERS do w.connect(user, if one.dead then two else one) end
		w.run(30)
		local steps = w.steps
		w.calm()
		return w, steps
	end
	local tries = 0
	for seed = FIRST, LAST do
		local w, steps = evening(seed, 0)
		judge(w, `evening {seed}`)
		for pull = 1, steps do
			tries += 1
			judge(evening(seed, pull), `evening {seed}, plug {pull}`)
		end
	end
	print(`plugs pulled {tries}, wrong {bad}`)
elseif MODE == "edges" then
	-- A store that takes nothing for twenty minutes, while everybody builds on.
	local w = new_judged(1)
	local one = new_server(w)
	for user = 1, USERS do w.connect(user, one) end
	w.run(60)
	one.line.full = true
	w.run(1200)
	w.calm()
	judge(w, "a full store")

	-- The same, and the server is lost too: what nobody was told of is gone, on both sides.
	w = new_judged(2)
	one = new_server(w)
	for user = 1, USERS do w.connect(user, one) end
	w.run(60)
	one.line.full = true
	w.run(300)
	one.crash()
	w.calm()
	judge(w, "a full store and a crash")

	-- A game that knows only walls, and those without `hits`, has the world for an evening.
	w = new_judged(3)
	one = new_server(w)
	for user = 1, USERS do w.connect(user, one) end
	w.run(120)
	one.close()
	w.run(31)
	local before = w.read()
	local old = new_server(w, older)
	w.run(30)
	old.close()
	w.run(31)
	local after = w.read()
	local hits, marked = 0, 0
	for kind, list in before do
		if #list ~= #after[kind] then w.fault(`{#list} of {kind} became {#after[kind]}`) end
	end
	for _, wall in before.wall do hits += wall.it.hits end
	for _, wall in after.wall do
		hits -= wall.it.hits or 1e9
		if wall.it.id and string.sub(wall.it.id, -1) == "!" then marked += 1; wall.it.id = string.sub(wall.it.id, 1, -2) end
	end
	if hits ~= 0 then w.fault("the older game lost a field it doesn't know") end
	if marked ~= #after.wall or marked == 0 then w.fault(`the older game changed {marked} of {#after.wall} walls`) end
	judge(w, "an older game")

	-- A square of a newer form is left alone.
	w = new_judged(4)
	w.stores[SQUARES] = { ["0,0"] = { turn = 1, meta = {}, UpdatedTime = 0, value = { form = 2, secret = 7 } } }
	one = new_server(w)
	w.run(120)
	if w.stores[SQUARES]["0,0"].value.secret ~= 7 or w.stores[SQUARES]["0,0"].turn ~= 1 then w.fault("a newer square was written over") end
	judge(w, "a newer form")
	-- A playtest in Studio without data stores: everything works for as long as it lasts, and Stop is quick.
	for seed, refusal in { "You must publish this place to the web to access DataStore.", "403: Cannot write to DataStore from studio" } do
		w = new_judged(4 + seed)
		one = new_server(w, nil, refusal)
		for user = 1, USERS do w.connect(user, one) end
		w.run(60)
		if w.tally.built == 0 then w.fault("nobody could build") end
		if #one.warned ~= 2 then w.fault(`warned {#one.warned} times, not once for the saves and once for the world`) end
		one.close()
		w.run(1)
		if not one.dead then w.fault("Stop takes longer than 1 s") end
		judge(w, refusal)
	end

	-- The store is away as a server closes, and comes back after ten seconds: the server waits for it, and nothing that
	-- its players did is left out.
	w = new_judged(7)
	one = new_server(w)
	for user = 1, USERS do w.connect(user, one) end
	w.run(60)
	one.line.away = true
	w.run(1)
	one.close()
	w.run(10)
	if one.dead then w.fault("the server didn't wait for its store") end
	one.line.away = false
	w.run(20)
	if next(w.stores[SQUARES].servers.value) ~= nil then w.fault("the closed server still has its squares") end
	w.calm()
	judge(w, "a store that is away as the server closes")
	print(`edges 7, wrong {bad}`)
elseif MODE == "week" then
	-- Seven evenings of an hour, a server of its own for each.
	local w = new_judged(FIRST)
	local before = 0
	for day = 1, 7 do
		local s = new_server(w)
		for user = 1, USERS do w.connect(user, s) end
		w.run(3600)
		s.close()
		w.run(82800)
		local bytes, done = 0, 0
		for key, e in w.stores[SQUARES] do
			bytes += #encode(e.value)
			for _ in e.value.done or {} do done += 1 end
		end
		local all = w.read()
		print(`evening {day}: {#all.wall} walls, {#all.wreck} wrecks, {bytes} characters, {done} trades remembered, {w.tally.writes} writes`)
		if bytes > 12000 then w.fault(`{bytes} characters`) end
	end
	w.calm()
	judge(w, "a week")
end
local names = {}
for k, v in sum do table.insert(names, `{k} {v}`) end
table.sort(names)
print(table.concat(names, ", "))
print(if bad == 0 then "all passed" else "FAILED")
