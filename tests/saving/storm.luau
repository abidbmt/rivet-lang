-- Saving, on servers that crash and over a store that fails. `compiler/tests/saving.rs` puts the Luau of `main.rivet`
-- before this, as the function `program(game, Instance, task, os, DateTime, warn, print, Enum, expose)`, so that
-- many servers, each with a copy of its own, share one store and one clock. `older` and `newer` are the same for the
-- games in those folders: one game before an update and after it.
--
-- What must hold, whatever fails:
--   * a save that answered `true` is in the store, and no later write or load holds less;
--   * nobody whose save is there is ever given a new player's;
--   * gems and things are neither copied nor lost, whatever a trade and what is done beside it come to;
--   * once all is well again, everyone connected has their save, and every `save` was answered;
--   * a save that a server holds for a body, with its player gone, is taken by no other while that server can write;
--   * what a server of the newer game saved is never undone by one of the older.
local MODE, FIRST, LAST = ...
MODE = MODE or "{{MODE}}"
FIRST, LAST = tonumber(FIRST) or {{FIRST}}, tonumber(LAST) or {{LAST}}

local FRAME = 0.05
local floor, max, min = math.floor, math.max, math.min

-- The world: one clock, one store, and the servers.
local function new_world(seed: number)
	math.randomseed(seed)
	local w = {
		now = 0, order = 0, heap = {},
		stores = {}, servers = {}, at = {}, locales = {}, sure = {}, loaded = {}, waiting = {}, faults = {}, log = {},
		steps = 0, kinds = {}, ids = 0,
		tally = {
			writes = 0, yes = 0, no = 0, crashes = 0, closes = 0, trades = 0, kicks = 0, loads = 0, fails = 0,
			holds = 0, refused = 0,
		},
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
				local was = if e then e.meta else {}
				if was.rivet_held and tags.rivet_lock ~= nil and tags.rivet_lock ~= was.rivet_lock then
					local silent = w.now + 1.7e9 - e.UpdatedTime / 1000
					if silent < 85 then
						w.fault(`{server.name} takes {key}, which another holds and wrote {silent} s ago`)
					end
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
	function s:SetAsync(key: string, value)
		ask(key, function()
			return value, {}
		end, true)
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

local function new_server(w, studio: boolean?, refusal: string?, build: any, version: number?)
	local server: any = { dead = false, closing = false, players = {}, said = {}, name = "" }
	table.insert(w.servers, server)
	server.name = `S{#w.servers}`
	server.line = { slow = 0.1, refuse = 0, silent = 0, late = 0, away = false }
	-- Since when it holds each save.
	server.held = {}
	-- No two servers' clocks agree.
	local skew, started = w.pick(-3, 3), w.now
	local task = w.tasks(server)
	server.task = task
	local Players = {
		PlayerAdded = event(w, server), PlayerRemoving = event(w, server),
	}
	function Players:GetPlayers()
		local out = {}
		for _, p in server.players do
			table.insert(out, p)
		end
		return out
	end
	function Players:GetPlayerByUserId(id)
		return server.players[id]
	end
	local closers = {}
	local stores = {}
	local services = {
		Players = Players,
		DataStoreService = {
			GetDataStore = function(_, name: string, scope: string?)
				local full = `{scope or "global"}/{name}`
				if refusal then
					local bad = function()
						task.wait()
						error(refusal, 0)
					end
					return { UpdateAsync = bad, SetAsync = bad, RemoveAsync = bad }
				end
				stores[full] = stores[full] or data_store(w, server, full)
				return stores[full]
			end,
		},
		HttpService = {
			GenerateGUID = function()
				w.ids += 1
				return `{server.name}-{w.ids}`
			end,
		},
		RunService = {
			IsStudio = function()
				return studio == true
			end,
			Heartbeat = event(w, server),
		},
	}
	local game = {
		PlaceId = 1,
		PlaceVersion = version or 1,
		ServerRestartScheduled = event(w, server),
		GetService = function(_, name: string)
			return services[name] or error(`the storm has no {name}`)
		end,
		BindToClose = function(_, f)
			table.insert(closers, f)
		end,
	}
	local clock = setmetatable({
		clock = function()
			return w.now - started
		end,
		time = function()
			return floor(1.7e9 + w.now + skew)
		end,
	}, { __index = os })
	local date = {
		now = function()
			return { UnixTimestampMillis = floor((1.7e9 + w.now + skew) * 1000) }
		end,
	}
	local function say(...)
		local text = table.concat({ ... }, " ")
		table.insert(server.said, text)
		w.say(`{server.name}: {text}`)
	end
	w.resume(server, coroutine.create(build or program), game, nil, task, clock, date, say, say, nil, function(kind)
		server.kind = kind
	end)
	-- This server has the save now.
	local function has(user: number, record)
		w.tally.loads += 1
		w.loaded[user] = true
		w.say(`{server.name}: P{user} has {record.count}, {record.gems} gems`)
		if record.count < (w.sure[user] or 0) then
			w.fault(`P{user} was given {record.count} on {server.name}, and {w.sure[user]} was saved`)
		end
		for _, other in w.servers do
			local session = other.kind.sessions[user]
			local held = other.held[user]
			if session == nil or session.holds == 0 then
				other.held[user] = nil
			elseif other ~= server and not other.dead and not other.closing and session.live and held ~= nil and w.now - held > 60
				and w.now - (other.line.back or 0) > 100 and not other.line.away
			then
				w.fault(`{server.name} has P{user}'s save, and {other.name} holds it for a body that stands there`)
			end
		end
	end
	server.kind.loaded:Connect(function(player, record)
		has(player.UserId, record)
	end)
	-- The save stays here for `seconds`, the player gone or not. `act` is run with it.
	function server.hold(user: number, seconds: number, act: ((any) -> ())?)
		if server.kind.hold == nil or server.dead then
			return
		end
		local hears = {}
		local id = {}
		w.waiting[id] = server
		task.delay(seconds, function()
			for _, f in hears do
				task.spawn(f)
			end
		end)
		task.spawn(function()
			local was = server.kind.saves[user]
			local record = server.kind:hold(server.players[user] or user, {
				Connect = function(_, f)
					table.insert(hears, f)
				end,
			})
			w.waiting[id] = nil
			if record == nil then
				w.tally.refused += 1
				w.say(`{server.name} can't hold P{user}`)
				return
			end
			w.tally.holds += 1
			server.held[user] = server.held[user] or w.now
			w.say(`{server.name} holds P{user} for {seconds} s`)
			if was == nil then
				has(user, record)
			end
			if act ~= nil then
				act(record)
			end
		end)
	end
	function server.join(user: number)
		if server.players[user] then
			server.leave(user)
		end
		local p = { UserId = user, Name = `P{user}`, Parent = Players, LocaleId = w.locales[user] or "en-us" }
		function p.Kick(_, why: string)
			assert(#why <= 500, "Roblox shows its own message for one longer than 500 bytes")
			w.tally.kicks += 1
			w.say(`{server.name} lets P{user} go: {why}`)
			p.kicked = why
			if w.at[user] == server then
				w.at[user] = nil
			end
			server.leave(user)
		end
		server.players[user] = p
		Players.PlayerAdded.fire(p)
		return p
	end
	function server.leave(user: number)
		local p = server.players[user]
		if p == nil or server.dead then
			return
		end
		server.players[user] = nil
		Players.PlayerRemoving.fire(p)
		task.defer(function()
			p.Parent = nil
		end)
	end
	function server.crash()
		server.dead = true
		w.tally.crashes += 1
		w.say(`{server.name} crashes`)
	end
	-- Roblox closes a server: everyone is out, and 30 seconds are left.
	function server.close()
		if server.closing then
			return
		end
		server.closing = true
		w.tally.closes += 1
		w.say(`{server.name} closes`)
		local left = #closers
		for _, f in closers do
			task.spawn(function()
				f()
				left -= 1
			end)
		end
		w.task.spawn(function()
			local till = w.now + 30
			while left > 0 and w.now < till do
				w.task.wait(0.1)
			end
			if left > 0 then
					end
			server.dead = true
			w.say(`{server.name} is gone`)
		end)
	end
	-- One more for the player, and saved now. What `true` promises is held to from here on.
	function server.count(user: number)
		local p = server.players[user] or user
		local record = server.kind.saves[p]
		if record == nil then
			return
		end
		record.count += 1
		local mine = record.count
		local id = {}
		w.waiting[id] = server
		task.spawn(function()
			w.say(`{server.name} asks for P{user}: {mine}`)
			local yes = server.kind:save(p)
			w.waiting[id] = nil
			w.say(`{server.name} hears {yes} for P{user}: {mine}`)
			if yes then
				w.tally.yes += 1
				local e = w.stores["global/Purse"][`player_{user}`]
				if e == nil or (e.value.count or 0) < mine then
					w.fault(`{server.name} heard yes for {mine} of P{user}, and the store has {if e then e.value.count else "nothing"}`)
				end
				w.sure[user] = max(w.sure[user] or 0, mine)
			else
				w.tally.no += 1
			end
		end)
	end
	-- More, without asking: the next write takes it.
	function server.more(user: number)
		local record = server.kind.saves[user]
		if record ~= nil then
			record.count += 1
		end
	end
	-- Something done beside whatever else goes on, a trade too: a gem or a thing is earned or used, and saved.
	function server.live(user: number)
		local p = server.players[user] or user
		local record = server.kind.saves[p]
		if record == nil or record.worn == nil then
			return
		end
		local roll = w.pick(1, 5)
		local made: string? = nil
		if roll == 1 then
			record.gems += 1
			record.earned += 1
		elseif roll == 2 and record.gems > 0 then
			record.gems -= 1
			record.spent += 1
		elseif roll == 3 then
			w.ids += 1
			made = `T{w.ids}`
			table.insert(record.bag, w.pick(1, #record.bag + 1), { name = made, uses = 0 })
		elseif roll == 4 and #record.bag > 0 then
			table.insert(record.worn, table.remove(record.bag, w.pick(1, #record.bag)).name)
		elseif #record.bag > 0 then
			record.bag[w.pick(1, #record.bag)].uses += 1
		end
		w.say(`{server.name}: P{user} has {record.gems} gems, {record.earned} earned, {record.spent} spent, {#record.bag} things`)
		task.spawn(function()
			if server.kind:save(p) and made then
				w.made[made] = `P{user} on {server.name}`
			end
		end)
	end
	function server.give(a: number, b: number)
		local pa, pb = server.players[a], server.players[b]
		if pa == nil or pb == nil then
			return
		end
		local id = {}
		w.waiting[id] = server
		task.spawn(function()
			local kept = server.kind:trade(pa, pb, function(x, y)
				if x.gems > 0 then
					x.gems -= 1
					y.gems += 1
				end
				if x.worn ~= nil and #x.bag > 0 then
					table.insert(y.bag, table.remove(x.bag, 1))
				end
			end)
			w.waiting[id] = nil
			if kept then
				w.tally.trades += 1
			end
			w.say(`{server.name}: P{a} gives P{b} a gem: {kept}`)
		end)
	end
	return server
end

-- What only the newer game knows, all of it told by one number, so that a save that lost any of it shows.
local function enrich(record)
	record.born += 1
	local n = record.born
	record.rank = 2
	record.hold = if n % 2 == 0 then { "Flying", n } else { "Down", n, "Ivan" }
	table.insert(record.bag, { name = `item {n}`, rank = n % 3, shine = n })
	record.best.jump = n + 0.5
end
local function rich(record): string?
	local n = record.born
	if n == 0 then
		return nil
	end
	local hold = record.hold
	if record.rank ~= 2 then
		return `rank {record.rank} after {n}`
	elseif hold[1] ~= (if n % 2 == 0 then "Flying" else "Down") or hold[2] ~= n or (n % 2 == 1 and hold[3] ~= "Ivan") then
		return `hold {hold[1]}({hold[2]}, {hold[3]}) after {n}`
	elseif record.best.jump ~= n + 0.5 then
		return `best {record.best.jump} after {n}`
	elseif #record.bag ~= n then
		return `{#record.bag} items after {n}`
	end
	for i, item in record.bag do
		if item.name ~= `item {i}` or item.rank ~= i % 3 or item.shine ~= i then
			return `item {i} is {item.name}, rank {item.rank}, shine {item.shine}`
		end
	end
	return nil
end

local function storm_world(seed: number, users: number)
	local w = new_world(seed)
	w.users = users
	-- Each thing that a save which answered `true` held, by its name.
	w.made = {}
	w.wrote = function(name, key, value, server)
		if name == "global/Purse" then
			local user = tonumber(string.sub(key, 8))
			w.say(`store: {key} = {value.count}, {value.gems} gems, by {server.name}`)
			if (value.count or 0) < (w.sure[user] or 0) then
				w.fault(`{server.name} wrote {value.count} over {w.sure[user]} of P{user}`)
			end
		end
	end
	function w.connect(user: number, server)
		if w.at[user] ~= nil or server.dead or server.closing then
			return
		end
		w.at[user] = server
		w.say(`P{user} joins {server.name}`)
		server.join(user)
	end
	-- The server hears of a lost connection after `late` seconds.
	function w.disconnect(user: number, late: number)
		local server = w.at[user]
		if server == nil then
			return
		end
		w.at[user] = nil
		w.say(`P{user} leaves {server.name}, heard after {late} s`)
		local p = server.players[user]
		w.task.delay(late, function()
			if server.players[user] == p then
				server.leave(user)
			end
		end)
	end
	function w.fail(server)
		server.crash()
		for user, at in w.at do
			if at == server then
				w.at[user] = nil
			end
		end
	end
	function w.shut(server)
		for user, at in w.at do
			if at == server then
				w.at[user] = nil
			end
		end
		server.close()
	end
	-- Each save as a server that loads it would find it.
	local function found(user: number): any
		local e = (w.stores["global/Purse"] or {})[`player_{user}`]
		local save = if e then copied(e.value) else {}
		local trade = save.rivet_trade
		if trade then
			local t = (w.stores["global/RivetTrades"] or {})[trade.id]
			if t and (t.value == "pending" or t.value == "undone") then
				for name, v in trade.before do
					save[name] = v
				end
				for _, name in trade.cleared or {} do
					save[name] = nil
				end
			end
		end
		return save
	end
	function w.count_all()
		local gems, seen = 0, {}
		for user = 1, users do
			local save = found(user)
			gems += (save.gems or 10) + (save.spent or 0) - (save.earned or 0)
			if save.worn == nil then
				continue
			end
			for _, thing in save.bag do
				seen[thing.name] = (seen[thing.name] or 0) + 1
			end
			for _, name in save.worn do
				seen[name] = (seen[name] or 0) + 1
			end
		end
		if gems ~= 10 * users then
			w.fault(`there are {gems - 10 * users} gems too many`)
		end
		for name, times in seen do
			if times > 1 then
				w.fault(`there are {times} of the thing {name}`)
			end
		end
		for name, by in w.made do
			if seen[name] == nil then
				w.fault(`the thing {name}, saved for {by}, is gone`)
			end
		end
	end
	-- All is well again: who is connected must have their save, whoever asked must hear, and no gem is gone.
	function w.settle()
		w.say("CALM")
		w.at_step = nil
		w.stormy = w.steps
		for _, s in w.servers do
			s.line = { slow = 0.1, refuse = 0, silent = 0, late = 0, away = false, back = w.now }
		end
		w.run(100)
		-- An update that has gone all the way round has only servers of the newer game left.
		local up = nil
		for _, s in w.servers do
			if s.dead or s.closing then
				continue
			elseif w.start and s.newer == false then
				w.shut(s)
			else
				up = s
			end
		end
		up = up or if w.start then w.start(true) else new_server(w)
		for user = 1, users do
			w.connect(user, up)
		end
		w.run(75)
		for user = 1, users do
			local s = w.at[user]
			if s == nil then
				w.fault(`P{user} was let go though all is well`)
			elseif s.kind.saves[s.players[user]] == nil then
				w.fault(`P{user} is on {s.name} and has no save, though all is well`)
			end
		end
		for _, s in w.waiting do
			if not s.dead then
				w.fault(`{s.name} asked for a write and never heard`)
			end
		end
		for user = 1, users do
			w.disconnect(user, 0)
		end
		w.run(60)
		for user = 1, users do
			local e = w.stores["global/Purse"][`player_{user}`]
			if e == nil or e.meta.rivet_lock ~= nil then
				w.fault(`P{user} left, and the save is {if e then "still held" else "nowhere"}`)
			end
		end
		w.count_all()
	end
	return w
end

local function add(sum, tally)
	for k, v in tally do
		sum[k] = (sum[k] or 0) + v
	end
end
local function shown(sum)
	local names = {}
	for k in sum do
		table.insert(names, k)
	end
	table.sort(names)
	for i, k in names do
		names[i] = `{k} {sum[k]}`
	end
	return table.concat(names, ", ")
end
local bad = 0
local function judge(w, what: string)
	if #w.faults > 0 then
		bad += 1
		if bad <= 3 then
			print(`{what}: {w.faults[1]}`)
			for i = max(1, #w.log - 60), #w.log do
				if bad == 1 then
					print("  " .. w.log[i])
				end
			end
		end
	end
end

-- Players who come, go, count and trade, on servers that crash and close, over a store that fails. In `updates` half the
-- servers run the older game and half the newer, whose players gain what only it knows. In `bodies` a save is held for
-- a while after its player leaves, or for somebody who isn't there.
local function storm(seed: number, mild: boolean, updates: boolean, bodies: boolean): any
	local w = storm_world(seed, 4)
	local born = {}
	local function start(new: boolean)
		if not updates then
			return new_server(w)
		end
		local s = new_server(w, nil, nil, if new then newer else older, if new then 2 else 1)
		s.newer = new
		s.kind.loaded:Connect(function(player, record)
			local user = player.UserId
			if new then
				local lost = rich(record)
				if lost then
					w.fault(`{player.Name} on {s.name}: {lost}`)
				elseif record.born < (born[user] or 0) then
					w.fault(`{player.Name} was given {record.born} on {s.name}, and {born[user]} was saved`)
				end
			end
		end)
		return s
	end
	w.start = start
	local function gain(server, user: number)
		local p = server.players[user]
		local record = if p then server.kind.saves[p] else nil
		if record == nil then
			return
		end
		enrich(record)
		local mine = record.born
		server.task.spawn(function()
			if server.kind:save(p) then
				born[user] = max(born[user] or 0, mine)
			end
		end)
	end
	local function up()
		local out = {}
		for _, s in w.servers do
			if not s.dead and not s.closing then
				table.insert(out, s)
			end
		end
		while #out < 3 do
			local s = start(w.roll() < 0.5)
			s.line = {
				slow = w.roll() * 0.6, refuse = w.roll() * 0.3, silent = w.roll() * 0.2, late = w.roll() * 0.2, away = false,
			}
			table.insert(out, s)
		end
		return out
	end
	-- In half the storms they keep to one server, where they trade.
	local together = seed % 2 == 1
	for _ = 1, 400 do
		w.run(1)
		local servers = up()
		local user = w.pick(1, w.users)
		local server = w.at[user]
		local roll = w.pick(1, 100)
		if bodies then
			-- What stands somewhere with its player gone lives on, and somebody far away may ask for a save.
			for _, s in servers do
				for each = 1, w.users do
					if s.players[each] == nil and s.kind.saves[each] ~= nil and w.roll() < 0.3 then
						s[if w.roll() < 0.5 then "count" elseif w.roll() < 0.5 then "live" else "more"](each)
					end
				end
			end
			if server ~= nil and w.roll() < 0.1 then
				server.hold(user, 1 + w.roll() * 80)
			elseif w.roll() < 0.04 then
				local far = servers[w.pick(1, #servers)]
				far.hold(user, 1 + w.roll() * 10, function()
					far.count(user)
				end)
			end
		end
		if server == nil then
			w.connect(user, servers[if together then 1 else w.pick(1, #servers)])
		elseif roll <= 15 and server.newer then
			gain(server, user)
		elseif roll <= 25 then
			server.count(user)
		elseif roll <= 35 then
			server.live(user)
		elseif roll <= 45 then
			server.more(user)
		elseif roll <= 60 then
			local other = w.pick(1, w.users)
			if other ~= user and w.at[other] == server then
				server.give(user, other)
				while w.roll() < 0.6 do
					server.live(if w.roll() < 0.5 then user else other)
					w.run(w.roll() * 0.3)
				end
			end
		elseif roll <= 80 then
			w.disconnect(user, if w.roll() < 0.3 then w.roll() * 40 else 0)
			if w.roll() < 0.7 then
				w.connect(user, servers[w.pick(1, #servers)])
			end
		elseif roll <= 85 and not mild then
			w.fail(server)
		elseif roll <= 88 then
			w.shut(server)
		elseif roll <= 95 and not mild then
			local line = server.line
			line.away = true
			w.say(`{server.name} loses the store`)
			w.task.delay(w.roll() * (if w.roll() < 0.3 then 250 else 60), function()
				line.away, line.back = false, w.now
				w.say(`{server.name} has the store again`)
			end)
		end
	end
	w.settle()
	return w
end

-- Short scenes, run once for each step the store takes in them and each way to pull the plug there.
local scenes = {}
function scenes.saved_and_left(w, one, two)
	w.connect(1, one)
	w.run(2)
	one.count(1)
	w.run(3)
	one.count(1)
	w.disconnect(1, 0)
	w.run(5)
	w.connect(1, two)
	w.run(5)
	two.count(1)
	w.run(20)
end
function scenes.hopped_at_once(w, one, two)
	w.connect(1, one)
	w.run(2)
	one.count(1)
	w.disconnect(1, 0)
	w.connect(1, two)
	w.run(8)
	two.count(1)
	w.run(2)
	w.disconnect(1, 0)
	w.connect(1, one)
	w.run(40)
end
function scenes.back_to_the_same(w, one)
	w.connect(1, one)
	w.run(2)
	one.more(1)
	one.count(1)
	w.disconnect(1, 0)
	w.connect(1, one)
	w.run(12)
	one.count(1)
	w.run(30)
end
function scenes.a_line_cut(w, one, two)
	w.connect(1, one)
	w.run(2)
	w.disconnect(1, 25)
	w.connect(1, two)
	w.run(6)
	one.count(1)
	w.run(30)
	two.count(1)
	one.count(1)
	w.run(30)
end
function scenes.left_while_it_loads(w, one, two)
	w.connect(1, one)
	w.run(0.15)
	w.disconnect(1, 0)
	w.connect(1, two)
	w.run(6)
	two.count(1)
	w.run(30)
end
function scenes.traded(w, one, two)
	w.connect(1, one)
	w.connect(2, one)
	w.run(2)
	one.count(1)
	one.give(1, 2)
	w.run(0.5)
	one.count(1)
	one.count(2)
	w.disconnect(1, 0)
	w.connect(1, two)
	w.run(40)
	two.count(1)
	w.run(20)
end
-- What the trade gives is used at once, and more comes in beside it.
function scenes.traded_and_used(w, one, two)
	w.connect(1, one)
	w.connect(2, one)
	w.run(2)
	local a, b = one.kind.saves[one.players[1]], one.kind.saves[one.players[2]]
	if a == nil or b == nil then
		w.run(60)
		return
	end
	a.bag = { { name = "sword", uses = 0 }, { name = "lamp", uses = 0 } }
	b.gems, b.spent = 0, 10
	one.count(1)
	one.count(2)
	w.run(2)
	one.give(1, 2)
	for _ = 1, 8 do
		w.run(0.15)
		if b.gems > 0 then
			b.gems -= 1
			b.spent += 1
		end
		a.gems += 1
		a.earned += 1
		if #b.bag > 0 then
			table.insert(b.worn, table.remove(b.bag, 1).name)
		end
		if #a.bag > 0 then
			a.bag[1].uses += 1
		end
		one.count(1)
		one.count(2)
	end
	w.run(3)
	w.disconnect(2, 0)
	w.connect(2, two)
	w.run(20)
	two.count(2)
	w.run(20)
end
-- One side has used up its writes at once, so the other's is in the store seconds before it.
function scenes.traded_far_apart(w, one, two)
	w.connect(1, one)
	w.connect(2, one)
	w.run(2)
	for _ = 1, 6 do
		one.count(1)
		w.run(0.6)
	end
	one.give(1, 2)
	w.run(9)
	w.disconnect(2, 0)
	w.connect(2, two)
	w.run(45)
	two.count(2)
	w.run(20)
end
-- The trade is done, and the server stops before either save is written again.
function scenes.traded_then_crashed(w, one, two)
	w.connect(1, one)
	w.connect(2, one)
	w.run(2)
	one.give(1, 2)
	w.run(4)
	w.fail(one)
	w.run(50)
	w.connect(1, two)
	w.connect(2, two)
	w.run(40)
end
function scenes.closed(w, one, two)
	w.connect(1, one)
	w.run(2)
	one.count(1)
	one.more(1)
	w.shut(one)
	w.connect(1, two)
	w.run(45)
	two.count(1)
	w.run(10)
end

-- The body stays after its player left, and is still hurt. They come back to another server, which waits for it.
function scenes.held_as_they_left(w, one, two)
	w.connect(1, one)
	w.run(2)
	one.hold(1, 27)
	one.count(1)
	w.run(3)
	w.disconnect(1, 0)
	w.run(1)
	w.connect(1, two)
	w.run(5)
	one.count(1)
	w.run(6)
	one.more(1)
	w.run(20)
	two.count(1)
	w.run(20)
end
-- They come back to where the body stands, and leave again.
function scenes.held_and_back(w, one, two)
	w.connect(1, one)
	w.run(2)
	one.hold(1, 14)
	w.disconnect(1, 0)
	w.run(3)
	one.count(1)
	w.run(1)
	w.connect(1, one)
	w.run(2)
	one.count(1)
	w.disconnect(1, 0)
	w.run(2)
	one.more(1)
	w.run(8)
	w.connect(1, two)
	w.run(5)
	two.count(1)
	w.run(20)
end
-- A server changes the save of somebody who is nowhere, who comes back in the middle of it.
function scenes.held_from_afar(w, one, two)
	w.connect(1, one)
	w.run(2)
	one.count(1)
	w.disconnect(1, 0)
	w.run(3)
	two.hold(1, 6, function()
		two.count(1)
	end)
	w.run(1)
	w.connect(1, one)
	w.run(15)
	one.count(1)
	w.run(20)
end

local function play(scene: string, pull: string?, at: number?)
	local w = storm_world(1, if string.find(scene, "traded") then 2 else 1)
	local one, two = new_server(w), new_server(w)
	if pull then
		w.at_step = function(step, server, what)
			if step ~= at then
				return
			end
			w.say(`{pull} as it is {what}`)
			if pull == "Crash" then
				w.fail(server)
			elseif pull == "Away" then
				local line = server.line
				line.away = true
				w.task.delay(70, function()
					line.away, line.back = false, w.now
				end)
			else
				server.line.fate = pull
			end
		end
	end
	scenes[scene](w, one, two)
	w.settle()
	return w
end

local function check(what: string, ok: boolean)
	if not ok then
		bad += 1
		print(`FAIL  {what}`)
	end
end

if MODE == "storms" or MODE == "mild" or MODE == "updates" or MODE == "bodies" then
	local sum = {}
	for seed = FIRST, LAST do
		local w = storm(seed, MODE == "mild", MODE == "updates", MODE == "bodies")
		judge(w, `storm {seed}`)
		add(sum, w.tally)
	end
	print(`{LAST - FIRST + 1} {MODE}: {bad} bad; {shown(sum)}`)
elseif MODE == "plug" then
	local names = {}
	for name in scenes do
		table.insert(names, name)
	end
	table.sort(names)
	local tries, sum = 0, {}
	for _, name in names do
		local calm = play(name)
		judge(calm, name)
		local steps = calm.stormy
		local kinds = calm.kinds
		for step = 1, steps do
			for _, pull in { "Crash", "Away", "Refuse", "Silent", "Late" } do
				-- Only a crash or an outage can come between a request and its answer.
				if (pull == "Crash" or pull == "Away" or kinds[step] == "asked") then
					local w = play(name, pull, step)
					judge(w, `{name}, {pull} at step {step}`)
					add(sum, w.tally)
					tries += 1
				end
			end
		end
	end
	print(`plug pulled {tries} times: {bad} bad; {shown(sum)}`)
elseif MODE == "edges" then
	-- Studio without access to data stores: everything answers, and is gone with the playtest.
	for _, refusal in { "403: Forbidden", "You must publish this place to the web to access DataStore." } do
		local w = storm_world(1, 2)
		local s = new_server(w, true, refusal)
		w.connect(1, s)
		w.connect(2, s)
		w.run(2)
		check(`{refusal}: both have a save`, s.kind.saves[s.players[1]] ~= nil and s.kind.saves[s.players[2]] ~= nil)
		local yes, kept = nil, nil
		w.task.spawn(function()
			s.kind.saves[s.players[1]].count = 5
			yes = s.kind:save(s.players[1])
		end)
		w.run(1)
		w.task.spawn(function()
			kept = s.kind:trade(s.players[1], s.players[2], function(a, b)
				a.gems -= 1
				b.gems += 1
			end)
		end)
		w.run(3)
		check(`{refusal}: a save is answered`, yes == true)
		check(`{refusal}: a trade is kept`, kept == true)
		w.disconnect(1, 0)
		w.connect(1, s)
		w.run(3)
		check(`{refusal}: who joins again has what they had`, s.kind.saves[s.players[1]].count == 5)
		check(`{refusal}: it is said once`, #s.said == 1)
	end

	-- A live server the store refuses for good gives nobody a new player's save.
	do
		local w = storm_world(1, 1)
		local s = new_server(w, false, "403: Forbidden")
		w.connect(1, s)
		local p = s.players[1]
		w.run(50)
		check("no save is made up", s.kind.saves[p] == nil and p.kicked == nil)
		w.run(20)
		check("they are asked to join again", p.kicked ~= nil and w.at[1] == nil)
	end

	-- Each reads it in their language: the game's own words where it wrote them, Rivet's else, English last.
	do
		local w = storm_world(1, 1)
		local reads = {
			{ "en-us", "Your progress is safe, but it can't be loaded" },
			{ "es-mx", "La tienda de Roblox no responde" },
			{ "pt-br", "Seu progresso está seguro" },
			{ "zh-cn", "现在无法加载" },
			{ "zh-tw", "現在無法載入" },
			{ "zh-hant-hk", "現在無法載入" },
			{ "zh-hans-cn", "现在无法加载" },
			{ "tl-ph", "Ligtas ang progress mo" },
			{ "FR-FR", "Votre progression" },
			{ "no-no", "Your progress is safe" },
			{ "", "Your progress is safe" },
		}
		local s = new_server(w, false, "403: Forbidden")
		local players = {}
		for user, line in reads do
			w.locales[user] = line[1]
			w.connect(user, s)
			players[user] = s.players[user]
		end
		w.run(70)
		for user, line in reads do
			local why = players[user].kicked
			check(`{line[1]} reads {why}`, why ~= nil and string.find(why, line[2], 1, true) ~= nil)
		end
	end

	-- What no saved struct wrote is left as it is.
	do
		local w = storm_world(1, 1)
		w.stores["global/Purse"] = { player_1 = { value = 500, meta = {}, turn = 1, UpdatedTime = 0 } }
		local s = new_server(w)
		w.connect(1, s)
		w.run(70)
		check("a number is no save", w.stores["global/Purse"].player_1.value == 500 and w.at[1] == nil)
	end

	-- A game that saves for every coin.
	do
		local w = storm_world(1, 1)
		local s = new_server(w)
		w.connect(1, s)
		w.run(1)
		local before = w.tally.writes
		for _ = 1, 600 do
			s.count(1)
			w.run(0.1)
		end
		w.run(10)
		check(`600 saves in a minute take {w.tally.writes - before} writes`, w.tally.writes - before <= 20)
		check("each is answered", w.tally.yes == 600 and next(w.waiting) == nil)
		judge(w, "every coin")
	end

	-- A body stands on one server, and its player joins another.
	do
		local w = storm_world(1, 1)
		local one, two = new_server(w), new_server(w)
		w.connect(1, one)
		w.run(2)
		local mine = one.kind.saves[1]
		one.hold(1, 100)
		w.run(1)
		two.hold(1, 100)
		w.run(1)
		check("nobody holds the save of a player who is somewhere else", w.tally.holds == 1 and w.tally.refused == 1)
		w.disconnect(1, 0)
		w.run(30)
		two.hold(1, 100)
		w.run(1)
		check("nor one that another server holds", w.tally.holds == 1 and w.tally.refused == 2)
		check("the save is there by their user id", one.kind.saves[1] == mine)

		local told = nil
		two.kind.not_loaded:Connect(function(_, why)
			told = { w.now, why }
		end)
		local from = w.now
		w.connect(1, two)
		w.run(60)
		check("the game hears at once why it waits", told ~= nil and told[1] - from < 1
			and told[2] == "another server still holds it")
		check("and keeps the player, who has no save yet", two.players[1] ~= nil and two.kind.saves[1] == nil)
		mine.count = 7
		w.run(12)
		check("it loads within seconds of the body's end", two.kind.saves[1] ~= nil and two.kind.saves[1].count == 7)
		judge(w, "a body on another server")
	end

	-- A game that doesn't hear `not_loaded` lets them go after two minutes.
	do
		local w = storm_world(1, 1)
		local one, two = new_server(w), new_server(w)
		w.connect(1, one)
		w.run(2)
		one.hold(1, 200)
		w.disconnect(1, 0)
		w.run(2)
		w.connect(1, two)
		local p = two.players[1]
		w.run(115)
		check("they wait two minutes for it", p.kicked == nil)
		w.run(10)
		check(`and are let go: {p.kicked}`, p.kicked ~= nil and string.find(p.kicked, "in use on another server", 1, true) ~= nil)
		w.connect(1, one)
		w.run(2)
		check("where the body stands they are welcome", one.kind.saves[one.players[1]] ~= nil)
		judge(w, "let go over a body")
	end

	-- Their line is lost, which the server hears of long after they joined another.
	do
		local w = storm_world(1, 1)
		local one, two = new_server(w), new_server(w)
		w.connect(1, one)
		w.run(2)
		one.hold(1, 70)
		w.run(3)
		w.disconnect(1, 50)
		w.connect(1, two)
		w.run(60)
		check("a body whose player's line is lost keeps its save", one.kind.saves[1] ~= nil and two.kind.saves[1] == nil)
		w.run(20)
		check("until it is gone", one.kind.saves[1] == nil and two.kind.saves[1] ~= nil)
		judge(w, "a lost line")
	end

	-- They come back to where the body stands, whose server lost the save without hearing of it.
	do
		local w = storm_world(1, 1)
		local one, two = new_server(w), new_server(w)
		two.kind.not_loaded:Connect(function() end)
		w.connect(1, one)
		w.run(2)
		one.hold(1, 9000)
		w.disconnect(1, 0)
		w.run(5)
		one.line.away = true
		w.connect(1, two)
		w.run(130)
		two.count(1)
		w.run(3)
		w.disconnect(1, 0)
		w.run(3)
		check("the other server took it, and this one hasn't heard", one.kind.saves[1] ~= nil and w.sure[1] == 1)
		one.line.away = false
		w.connect(1, one)
		w.run(5)
		check("they get what was saved last", one.kind.saves[one.players[1]] ~= nil and one.kind.saves[1].count == 1)
		judge(w, "back to a server that lost it")
	end

	-- Their line is lost on a server that still waits for their save. They play elsewhere, and nobody takes it there.
	do
		local w = storm_world(1, 1)
		local one, two, far = new_server(w), new_server(w), new_server(w)
		w.connect(1, far)
		w.run(2)
		w.disconnect(1, 14)
		w.connect(1, one)
		w.run(5)
		w.disconnect(1, 60)
		w.connect(1, two)
		w.run(30)
		check("it is theirs where they are", two.kind.saves[1] ~= nil and one.kind.saves[1] == nil)
		-- A server hears at its next write that its save was taken.
		w.run(100)
		check("and stays so", two.kind.saves[1] ~= nil and two.players[1] ~= nil and w.tally.kicks == 0)
		judge(w, "a server that still waits")
	end

	-- A game whose bodies always hold: who comes back after their server stopped gets in by themselves.
	do
		local w = storm_world(1, 1)
		local one, two = new_server(w), new_server(w)
		w.connect(1, one)
		w.run(2)
		one.hold(1, 9000)
		w.run(43)
		w.fail(one)
		w.connect(1, two)
		w.run(120)
		check("a server that stopped keeps nobody out for long", two.kind.saves[1] ~= nil)
		judge(w, "back after a stop")
	end

	-- The server that holds it stops, or loses the store for a while.
	do
		local w = storm_world(1, 1)
		local one, two = new_server(w), new_server(w)
		two.kind.not_loaded:Connect(function() end)
		w.connect(1, one)
		w.run(2)
		one.hold(1, 1000)
		w.disconnect(1, 0)
		w.run(5)
		w.connect(1, two)
		one.line.away = true
		w.run(60)
		one.line.away = false
		w.run(200)
		check("a server that can't reach the store for a minute keeps what it holds",
			two.kind.saves[1] == nil and one.kind.saves[1] ~= nil)
		w.fail(one)
		w.run(80)
		check("one that stopped is waited for", two.kind.saves[1] == nil)
		w.run(50)
		check("but not for ever", two.kind.saves[1] ~= nil)
	end

	-- After an hour without the store, whoever asks first must not take what the other still holds.
	do
		local w = storm_world(1, 1)
		local one = new_server(w)
		w.connect(1, one)
		w.run(2)
		one.hold(1, 9000)
		one.count(1)
		w.disconnect(1, 0)
		w.run(5)
		one.line.away = true
		w.run(3600)
		one.more(1)
		local two = new_server(w)
		two.kind.not_loaded:Connect(function() end)
		w.connect(1, two)
		w.run(1)
		one.line.away = false
		w.run(120)
		check("an outage takes no body from its server", two.kind.saves[1] == nil and one.kind.saves[1] ~= nil)
		check("which writes again", w.stores["global/Purse"].player_1.value.count == 2)
	end
	print(`edges: {bad} bad`)
elseif MODE == "builds" then
	-- One player goes from a server of one game to a server of the other, and back. `first` and `last` are given their
	-- save and may change it; `between` is what the other server has, or nothing when it lets them go.
	local function visit(w, build, version: number, act: (any, any) -> ()): any
		local s = new_server(w, nil, nil, build, version)
		w.connect(1, s)
		local p = s.players[1]
		w.run(3)
		local record = s.kind.saves[p]
		if record ~= nil then
			act(record, s)
		end
		w.disconnect(1, 0)
		w.run(8)
		return record, p.kicked, s
	end
	local function none() end

	-- A save that holds what the older game doesn't know.
	do
		local w = storm_world(1, 1)
		visit(w, newer, 2, function(record)
			enrich(record)
			enrich(record)
		end)
		local held = copied(w.stores["global/Purse"].player_1.value)
		local record, why = visit(w, older, 1, function(record)
			record.count += 1
		end)
		check(`an older server lets go of a save it can't read: {why}`, record == nil and why ~= nil)
		visit(w, newer, 2, function(record)
			check(`the newer game has it all: {rich(record)}`, record.born == 2 and rich(record) == nil)
		end)
		check("nothing of it was written over", held.count == 0 and held.rank == "Legend")
	end

	-- One the older game can read, but for what it has no place for.
	do
		local w = storm_world(1, 1)
		visit(w, newer, 2, function(record)
			record.born = 5
			record.rank = 1
			record.hold = { "Down", 60, "Ivan" }
			record.bag = { { name = "sword", rank = 1, shine = 7 }, { name = "lamp", rank = 0, shine = 8 } }
			record.best.jump = 3
		end)
		local record = visit(w, older, 1, function(record)
			check("the older game reads what it knows",
				record.rank == 1 and record.hold[2] == 60 and #record.bag == 2 and record.best.jump == 3)
			record.count += 1
			record.hold = { "Down", 40 }
			record.bag = { record.bag[2], record.bag[1], { name = "rope", rank = 0 } }
		end)
		check("an older server takes a save it can read", record ~= nil)
		visit(w, newer, 2, function(record)
			local names = {}
			for _, item in record.bag do
				table.insert(names, `{item.name} {item.shine}`)
			end
			check(`what the older game doesn't know is still there: {record.hold[3]}, {table.concat(names, ", ")}`,
				record.count == 1 and record.born == 5 and record.hold[2] == 40 and record.hold[3] == "Ivan"
				and table.concat(names, ", ") == "lamp 8, sword 7, rope 0")
		end)
	end

	-- The older game published again, as a newer version: what it can't read stays until it sets it.
	do
		local w = storm_world(1, 1)
		visit(w, newer, 2, function(record)
			enrich(record)
			enrich(record)
		end)
		visit(w, older, 3, function(record)
			check("it has the default for what it can't read",
				record.rank == 0 and record.hold[1] == "Fit" and #record.bag == 2 and record.bag[2].rank == 0
				and record.best.jump == nil)
			record.count += 1
			table.insert(record.bag, { name = "rope", rank = 0 })
		end)
		visit(w, newer, 4, function(record)
			check("and gives it back",
				record.count == 1 and record.rank == 2 and record.hold[1] == "Flying" and record.hold[2] == 2
				and #record.bag == 3 and record.bag[2].rank == 2 and record.bag[2].shine == 2
				and record.best.jump == 2.5)
		end)
		visit(w, older, 5, function(record)
			record.rank = 1
			record.best.jump = 4
		end)
		visit(w, newer, 6, function(record)
			check("but for what it set itself", record.rank == 1 and record.best.jump == 4 and record.hold[1] == "Flying")
		end)
	end
	print(`builds: {bad} bad`)
end
print(if bad == 0 then "all passed" else "failed")
