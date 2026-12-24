-- A pretend Roblox for several servers in one process, and the judge of what they did to the sectors.
-- `rivet_game(...)` above this, put there by `run.py` or `compiler/tests/sector.rs`, is `judge/` as Rivet
-- builds it; each server runs it with a world of its own.
--
-- From Roblox's docs, 2026-12-18: a message is best effort; a write that errors may have landed; when
-- another write came between, UpdateAsync runs its function again; GetAsync answers from a cache for 4 s
-- unless told not to. How often each goes wrong is made up, and far more than on Roblox.

local START = 1790000000

-- ---------------------------------------------------------------- the clock

local now, order, heap = 0, 0, {}

local function sooner(a, b)
	return a.at < b.at or (a.at == b.at and a.order < b.order)
end

local function push(e)
	local i = #heap + 1
	heap[i] = e
	while i > 1 and sooner(heap[i], heap[i // 2]) do
		heap[i], heap[i // 2] = heap[i // 2], heap[i]
		i //= 2
	end
end

local function pop()
	local top, last = heap[1], table.remove(heap)
	if #heap > 0 then
		heap[1] = last
		local i = 1
		while true do
			local l, r, s = 2 * i, 2 * i + 1, i
			if heap[l] and sooner(heap[l], heap[s]) then s = l end
			if heap[r] and sooner(heap[r], heap[s]) then s = r end
			if s == i then break end
			heap[i], heap[s] = heap[s], heap[i]
			i = s
		end
	end
	return top
end

local current -- the server whose code runs now

-- Runs `f`, a function or a thread, `after` seconds from now, on a server or, with none, in the cloud.
local function later(after, server, f, ...)
	order += 1
	local e = { at = now + after, order = order, server = server, f = f, args = table.pack(...) }
	push(e)
	return e
end

local function step()
	local e = pop()
	now = math.max(now, e.at)
	if e.off then return end
	local server = e.server
	if server then
		if not server.alive then return end
		if server.still > now then -- a server that stands still runs all of it when it goes on
			e.at = server.still
			push(e)
			return
		end
	end
	local before = current
	current = server
	local co = if type(e.f) == "thread" then e.f else coroutine.create(e.f)
	if coroutine.status(co) == "suspended" then
		local ok, err = coroutine.resume(co, table.unpack(e.args, 1, e.args.n))
		if not ok then
			if server then table.insert(server.errors, tostring(err)) else error(err, 0) end
		end
	end
	current = before
end

local function run_until(t)
	while heap[1] and heap[1].at <= t do step() end
	now = math.max(now, t)
end

-- ---------------------------------------------------------------- what a store takes

local function kept(v, path)
	local t = type(v)
	if t == "number" then
		if v ~= v or math.abs(v) == math.huge then error(path .. ": not a number JSON has", 0) end
		return v
	elseif t == "string" then
		if utf8.len(v) == nil then error(path .. ": not UTF-8", 0) end
		return v
	elseif t == "boolean" then
		return v
	elseif t ~= "table" then
		error(`{path}: can't store a {t}`, 0)
	end
	local out, texts, count = {}, 0, 0
	for k, x in v do
		count += 1
		if type(k) == "string" then texts += 1 end
		out[k] = kept(x, `{path}.{k}`)
	end
	if texts ~= count and (texts > 0 or #v ~= count) then error(path .. ": a table that is neither a list nor a map by text", 0) end
	return out
end

local function json(v)
	local t = type(v)
	if t == "string" then
		return '"' .. string.gsub(v, '[%c"\\]', "\\%0") .. '"'
	elseif t ~= "table" then
		return if t == "number" then string.format("%.17g", v) else tostring(v)
	end
	local parts = {}
	if #v > 0 then
		for _, x in v do table.insert(parts, json(x)) end
		return "[" .. table.concat(parts, ",") .. "]"
	end
	for k, x in v do table.insert(parts, json(k) .. ":" .. json(x)) end
	return "{" .. table.concat(parts, ",") .. "}"
end

-- ---------------------------------------------------------------- the cloud

local V = {}
V.__index = V
V.__type = "Vector3"
local Vector3 = { new = function(x, y, z) return table.freeze(setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, V)) end }
Vector3.zero = Vector3.new(0, 0, 0)

local function a_typeof(v)
	return if type(v) == "table" and getmetatable(v) == V then "Vector3" else type(v)
end

-- What Roblox gives as one of its own things: with methods, and not a table.
local function a_thing(methods)
	local thing = newproxy(true)
	getmetatable(thing).__index = methods
	return thing
end

local function new_cloud(faults, random)
	local cloud = { keys = {}, topics = {}, servers = {}, faults = faults, count = { read = 0, write = 0, publish = 0, heard = 0 }, longest = 0 }

	local function between(a, b) return a + (b - a) * random() end
	cloud.between = between

	-- A request of `server`: the cloud does it, whatever the server does meanwhile, and answers. Half of
	-- those that fail were done. A few that fail take a minute to say so.
	local function request(server, writes, commit)
		local co = coroutine.running()
		local function answer(after, ...) later(after, server, co, ...) end
		later(between(0.02, 0.3), nil, function()
			local slow = if random() < 0.1 then between(20, 60) else between(0.1, 3)
			if random() < faults.fail / (if writes then 2 else 1) then
				return answer(slow, false, "502: API Services rejected request with error. HTTP 500")
			end
			local got = table.pack(commit())
			if writes and random() < faults.fail / 2 then
				return answer(slow, false, "504: Data store request failed. (it was written)")
			end
			answer(between(0.02, 0.1), true, table.unpack(got, 1, got.n))
		end)
		local got = table.pack(coroutine.yield())
		if not got[1] then error(got[2], 0) end
		return table.unpack(got, 2, got.n)
	end

	-- With a `refusal` it is a playtest in Studio that has no data stores: Roblox gives that error as soon as a place
	-- that isn't published asks for one, and with each request where Studio only lacks access.
	function cloud.new_server(id, refusal: string?)
		local unpublished = refusal ~= nil and string.find(refusal, "publish", 1, true) ~= nil
		local server = { id = `s{id}`, alive = true, still = 0, errors = {}, closing = {}, off = between(-0.9, 0.9), said = {}, runs = {}, sees = {}, versions = {} }
		table.insert(cloud.servers, server)

		local task = {
			wait = function(t)
				local co, from = coroutine.running(), now
				later(math.max(t or 0, 1 / 30), server, co)
				coroutine.yield()
				return now - from
			end,
			spawn = function(f, ...)
				local co = if type(f) == "thread" then f else coroutine.create(f)
				local ok, err = coroutine.resume(co, ...)
				if not ok then table.insert(server.errors, tostring(err)) end
				return co
			end,
			delay = function(t, f, ...)
				local co = if type(f) == "thread" then f else coroutine.create(f)
				later(t, server, co, ...)
				return co
			end,
			defer = function(f, ...)
				local co = if type(f) == "thread" then f else coroutine.create(f)
				later(0, server, co, ...)
				return co
			end,
			cancel = function(co)
				if coroutine.status(co) == "suspended" then coroutine.close(co) end
			end,
		}

		local cache = {}
		local function store_of(name, scope)
			if unpublished then error(refusal, 0) end
			local at = `{scope}/{name}/`
			local store = {}
			function store.GetAsync(_, key, options)
				key = at .. key
				local c = cache[key]
				if c and c.at + 4 > now and not (options and options.UseCache == false) then return kept(c.value, key) end
				cloud.count.read += 1
				local value = request(server, false, function()
					local e = cloud.keys[key]
					return e and kept(e.value, key)
				end)
				cache[key] = value and { at = now, value = kept(value, key) }
				return value, nil
			end
			function store.UpdateAsync(_, key, f)
				local name_of = key
				key = at .. key
				cloud.count.read += 1
				cloud.count.write += 1
				while true do
					local version, value = request(server, false, function()
						local e = cloud.keys[key]
						return if e then e.version else 0, e and kept(e.value, key)
					end)
					local co = coroutine.create(f)
					local got = table.pack(coroutine.resume(co, value, nil))
					if not got[1] then error(got[2], 0) end
					if coroutine.status(co) ~= "dead" then error("the function of UpdateAsync can't yield", 0) end
					if got[2] == nil then return nil end
					local new = kept(got[2], key)
					if #json(new) > 4194304 then error("105: Serialized value exceeds 4194304 limit", 0) end
					local fits = request(server, true, function()
						local e = cloud.keys[key]
						if (if e then e.version else 0) ~= version then return false end
						cloud.keys[key] = { value = new, version = version + 1 }
						if cloud.wrote then cloud.wrote(new, name_of) end
						cloud.longest = math.max(cloud.longest, #json(new))
						-- Written, but told that another write came first: the function runs again.
						return random() >= faults.fail / 5
					end)
					if fits then return kept(new, key) end
				end
			end
			if refusal then
				local function refused()
					task.wait()
					error(refusal, 0)
				end
				store = { GetAsync = refused, UpdateAsync = refused }
			end
			return a_thing(store)
		end

		local messages = {}
		function messages.PublishAsync(_, topic, message)
			if refusal then error(refusal, 0) end
			cloud.count.publish += 1
			local size = #json(message)
			if size > 1024 then error("a message holds 1 kB", 0) end
			message = kept(message, topic)
			request(server, true, function()
				for _, one in cloud.topics[topic] or {} do
					local function deliver()
						cloud.count.heard += 1
						later(if random() < faults.late then between(2, 40) else between(0.05, 1), one.server, function()
							one.f({ Data = kept(message, topic), Sent = START + now })
						end)
					end
					if random() >= faults.lost then deliver() end
					if random() < faults.twice then deliver() end
				end
			end)
		end
		function messages.SubscribeAsync(_, topic, f)
			if refusal then error(refusal, 0) end
			request(server, false, function()
				cloud.topics[topic] = cloud.topics[topic] or {}
				table.insert(cloud.topics[topic], { server = server, f = f })
			end)
			return newproxy() -- not a table, as a connection isn't
		end

		local guids = 0
		local services = {
			DataStoreService = { GetDataStore = function(_, name, scope) return store_of(name, scope or "global") end },
			MessagingService = messages,
			HttpService = {
				GenerateGUID = function() guids += 1; return `{server.id}-{guids}-{random() * 1e9 // 1}` end,
				JSONEncode = function(_, v) return json(v) end,
			},
			RunService = { IsStudio = function() return refusal ~= nil end },
			LogService = {},
		}
		local game = { PlaceId = if unpublished then 0 else 2, JobId = server.id }
		function game.GetService(_, name) return services[name] or error("the cloud has no " .. name) end
		function game.BindToClose(_, f) table.insert(server.closing, f) end
		local workspace = {}
		function workspace.GetServerTimeNow() return START + now + server.off end
		function workspace.GetAttribute(_, name) return if name == "Quiet" then cloud.quiet elseif name == "Idle" then cloud.idle else nil end

		local a_math = table.clone(math)
		a_math.random = function(a, b)
			local r = random()
			return if a == nil then r elseif b == nil then 1 + r * a // 1 else a + r * (b - a + 1) // 1
		end
		local Instance = { new = function() return {} end }
		local function print(...) cloud.said(server, string.split((...), " ")) end
		local function warn(text) table.insert(server.errors, "warned: " .. tostring(text)) end

		later(between(0, 3), server, function()
			rivet_game(game, workspace, task, Instance, a_typeof, Vector3, a_math, { clock = function() return now end, time = function() return START + now // 1 end }, print, warn)
		end)
		return server
	end

	-- Roblox closes a server: it ends once the functions it was given are done, or after 30 seconds.
	function cloud.close(server)
		local left = #server.closing
		for _, f in server.closing do
			later(0, server, function()
				f()
				left -= 1
				if left == 0 then server.alive = false end
			end)
		end
		later(30, nil, function() server.alive = false end)
	end
	return cloud
end

-- ---------------------------------------------------------------- the judge

-- One war. Gives what is wrong, and what it measured.
local function war(seed, options)
	now, order, heap, current = 0, 0, {}, nil
	local state = seed * 7919 % 2147483647 + 1
	local function random()
		state = state * 48271 % 2147483647
		return state / 2147483647
	end
	for _ = 1, 5 do random() end

	local faults = table.clone(options.faults)
	local cloud = new_cloud(faults, random)
	local wrong, orders, stats = {}, {}, { two = 0, none = 0, longest_none = 0, answers = {}, dead = {} }
	local function bad(text) table.insert(wrong, text) end

	function cloud.said(server, words)
		local what, name = words[1], words[2]
		if what == "asked" then
			orders[table.concat(words, " ", 3)] = { sector = name, at = now, server = server }
		elseif what == "done" or what == "refused" then
			local o = orders[table.concat(words, " ", 3)]
			if o.answer then bad("answered twice: " .. table.concat(words, " ")) end
			o.answer = what
			table.insert(stats.answers, now - o.at)
		elseif what == "runs" then
			server.runs[name] = tonumber(words[3])
		elseif what == "stops" then
			if server.runs[name] ~= tonumber(words[3]) then bad("stopped a turn it didn't have") end
			server.runs[name] = nil
		elseif what == "sees" then
			server.sees[name] = tonumber(words[3])
			if tonumber(words[5]) < (server.versions[name] or 0) then bad(`{server.id} saw {name} go back`) end
			server.versions[name] = tonumber(words[5])
			if words[4] ~= "50" then bad("a new field is missing") end
		end
	end

	local id = 0
	local function start() id += 1; return cloud.new_server(id) end
	for _ = 1, options.servers do start() end

	local NAMES = { "Mill", "Ford", "Hill" }

	-- The Hill as a game before this one left it, without the newest fields.
	cloud.keys["global/Front Valley/Hill"] = {
		version = 1,
		value = {
			version = 4, changed = 4, state = { supplies = 1000, spot = { ["#v"] = { 1.5, 0, -2 } }, held = { ["#m"] = { 7, 1 } }, done = {}, turn = 0 },
			fields = { supplies = true, spot = true, held = true, done = true, turn = true },
			runner = "", turn = 0, till = START - 1000, taken = {}, born = "old", rules = 1, sent = 0, out = {}, log = {},
		},
	}
	local none = {}
	local function watch(seconds, trouble)
		local trouble_at = now + if trouble then cloud.between(15, 40) else math.huge
		for _ = 1, seconds * 2 do
			run_until(now + 0.5)
			for _, name in NAMES do
				local n = 0
				for _, s in cloud.servers do
					if s.alive and s.still <= now and s.runs[name] then n += 1 end
				end
				if n > 1 then stats.two += 0.5 end
				none[name] = if n == 0 then (none[name] or 0) + 0.5 else 0
				if n == 0 then stats.none += 0.5 end
				stats.longest_none = math.max(stats.longest_none, none[name])
			end
			if now >= trouble_at then
				trouble_at = now + cloud.between(10, 60)
				local up = {}
				for _, s in cloud.servers do if s.alive and s.still <= now and not s.leaves then table.insert(up, s) end end
				local one = up[1 + random() * #up // 1]
				local what = random()
				if one and what < options.dies then
					one.alive = false
					start()
				elseif one and what < options.dies + options.closes then
					one.leaves = true
					cloud.close(one)
					start()
				elseif one and what < options.dies + options.closes + options.stalls then
					one.still = now + (if random() < 0.5 then 90 else cloud.between(3, 150))
				end
			end
		end
	end

	watch(options.seconds, true)

	-- Between evenings: every server closes, or some die, and nothing asks for anything for a day.
	if seed % 2 == 0 then
		for _, s in cloud.servers do
			if s.alive and random() < 0.3 then s.alive = false elseif s.alive then cloud.close(s) end
		end
		run_until(now + 200)
		local before = cloud.count.read + cloud.count.write + cloud.count.publish
		run_until(now + 90000)
		if cloud.count.read + cloud.count.write + cloud.count.publish ~= before then bad("it cost something while it slept") end
		none = {}
		for _ = 1, options.servers do start() end
		watch(options.seconds / 2, true)
	end

	-- Then nobody orders more and nothing goes wrong, until all is told.
	cloud.quiet = true
	for name in faults do faults[name] = 0 end
	watch(270, false)

	local supplies, taken = 0, 0
	local ledger = {}
	for _, name in NAMES do
		local key = cloud.keys[`global/Front Valley/{name}`].value
		ledger[name] = key.state.done
		supplies += key.state.supplies
		if #key.out > 0 then bad(name .. " still sends something") end
		if key.state.spot["#v"][1] ~= 1.5 then bad("a Vector3 changed") end
		for what, n in key.state.done do
			if n ~= 1 then bad(`{name}: {what} counted {n} times`) end
			if string.sub(what, -4) == "take" then taken += 3 end
			if string.sub(what, 1, 2) == "an" or string.find(what, "never") then bad(`{name}: {what}`) end
		end
		for _, line in key.log do
			if string.find(line.text, "lost") then bad(name .. " lost what was sent back") end
			local o = orders[line.text]
			if line.by ~= "Ana" or not o then bad(`{name}: a line in the log that nobody wrote: {line.text}`) else o.logged = true end
		end
		local n = 0
		for _, s in cloud.servers do
			if s.alive then
				if s.sees[name] ~= key.state.supplies then bad(`{s.id} sees {s.sees[name]} at {name}, not {key.state.supplies}`) end
				if s.runs[name] then n += 1 end
			end
		end
		if n ~= 1 then bad(`{n} servers run {name} at the end`) end
	end
	local confirmed, silent = 0, 0
	for what, o in orders do
		local n = ledger[o.sector][what] or 0
		if o.answer == "done" then
			confirmed += 1
			if n ~= 1 then bad(`{o.sector}: {what} confirmed and counted {n} times`) end
		elseif o.answer == "refused" then
			if n ~= 0 then bad(`{o.sector}: {what} refused and counted {n} times`) end
		else
			silent += 1
			-- A battle's lines end with their turn, and don't hear the answer.
			if o.server.alive and string.sub(what, -6) ~= "battle" then bad(`{o.sector}: {what} never answered`) end
		end
		if n == 1 and string.sub(what, -3) == "set" and not o.logged then bad(what .. " isn't in the log") end
		if n == 1 and string.sub(what, -4) == "send" then
			local brought, back = 0, 0
			for _, name in NAMES do
				brought += ledger[name][what .. " brought"] or 0
				back += ledger[name][what .. " back"] or 0
			end
			if brought + back ~= 1 then bad(`{what} arrived {brought} times and came back {back} times`) end
		end
	end
	if stats.two > 0 then bad(`two servers ran a sector for {stats.two} s`) end
	if supplies ~= 3000 - taken then bad(`{supplies} supplies, not {3000 - taken}`) end
	for _, s in cloud.servers do
		for _, e in s.errors do
			if not string.find(e, "no place 1 in a list of 0", 1, true) and string.sub(e, 1, 7) ~= "warned:" and not string.find(e, "Broken", 1, true) then
				bad(`{s.id} stopped: {e}`)
			end
		end
	end
	stats.confirmed, stats.silent, stats.cloud, stats.total = confirmed, silent, cloud, now
	return wrong, stats
end

-- What the wars don't ask: how soon, how much, and what a key put back by hand does.
local function small(seed)
	now, order, heap, current = 0, 0, {}, nil
	local state = seed * 104729 % 2147483647 + 1
	local function random()
		state = state * 48271 % 2147483647
		return state / 2147483647
	end
	for _ = 1, 5 do random() end
	local faults = { fail = 0, lost = 0, twice = 0, late = 0 }
	local cloud = new_cloud(faults, random)
	local wrong, orders, told, writes = {}, {}, {}, {}
	local function bad(text) table.insert(wrong, text) end
	local function has(cloud_key, what) return cloud.keys["global/Front Valley/" .. cloud_key].value.state.done[what] or 0 end
	local NAMES = { "Mill", "Ford", "Hill" }

	function cloud.said(server, words)
		local what, name = words[1], words[2]
		if what == "asked" then
			orders[table.concat(words, " ", 3)] = { sector = name, at = now }
		elseif what == "done" or what == "refused" then
			orders[table.concat(words, " ", 3)].answer = what
		elseif what == "runs" then
			server.runs[name] = true
		elseif what == "stops" then
			server.runs[name] = nil
		elseif what == "sees" then
			table.insert(told, { server = server, name = name, version = tonumber(words[5]), fuel = words[4], at = now })
			server.sees[name] = tonumber(words[3])
		end
	end
	local function nobody(seconds)
		local worst = 0
		local none = {}
		for _ = 1, seconds * 10 do
			run_until(now + 0.1)
			for _, name in NAMES do
				local n = 0
				for _, s in cloud.servers do if s.alive and s.runs[name] then n += 1 end end
				none[name] = if n == 0 then (none[name] or 0) + 0.1 else 0
				worst = math.max(worst, none[name])
			end
		end
		return worst
	end
	local function requests() return cloud.count.read + cloud.count.write end

	-- A server that only looks on brings what a dead one had sent, and costs a read now and then.
	cloud.idle = true
	cloud.keys["global/Front Valley/Mill"] = {
		version = 1,
		value = {
			version = 4, changed = 4, state = { supplies = 1000, done = {} }, fields = { supplies = true, done = true },
			runner = "gone", turn = 3, till = START - 1000, taken = {}, born = "old", rules = 1, sent = 9, log = {},
			out = { { n = 9, to = "Ford", at = START - 100, order = { "Bring", "left behind", 5 }, back = { "Return", "left behind", 5 } } },
		},
	}
	local first = cloud.new_server(1)
	run_until(60)
	if has("Ford", "left behind brought") ~= 1 then bad("what a dead server sent never arrived") end
	local before = requests()
	run_until(360)
	if (requests() - before) / 5 > 10 then bad(`looking on at three sectors costs {(requests() - before) / 5} requests a minute`) end

	-- A change whose message is lost, and a message from a game before the newest field.
	local function seen() return told[#told] end
	local hill = cloud.keys["global/Front Valley/Hill"] or { version = 0, value = kept(cloud.keys["global/Front Valley/Ford"].value, "") }
	local value = kept(hill.value, "")
	value.version += 1
	value.changed = value.version
	value.state.supplies = 777
	cloud.keys["global/Front Valley/Hill"] = { version = hill.version + 1, value = value }
	run_until(now + 40)
	if first.sees.Hill ~= 777 then bad("a change without a message is never seen") end
	local news = { version = value.version + 1, changed = value.version + 1, state = { supplies = 778, done = {} }, fields = { supplies = true, done = true }, runner = "", turn = 0, till = START }
	for _, one in cloud.topics["Valley/Hill"] do one.f({ Data = kept(news, "") }) end
	run_until(now + 1)
	if first.sees.Hill ~= 778 or seen().fuel ~= "50" then bad("a new field is missing after an older game's message") end
	first.alive = false
	cloud.idle = false
	told = {}

	-- Two servers and no faults: each change is seen soon, and nothing goes without a runner for long.
	function cloud.wrote(key, name) table.insert(writes, { key = key, name = name, at = now }) end
	local two, three = cloud.new_server(2), cloud.new_server(3)
	run_until(now + 20)
	before = requests()
	told, writes = {}, {}
	run_until(now + 180)
	local rate = (requests() - before) / 3
	local most = 0
	cloud.quiet = true
	local last = now
	run_until(now + 60)
	for _, w in writes do
		if w.at > last or w.key.changed ~= w.key.version then continue end
		for _, s in { two, three } do
			local seen = math.huge
			for _, t in told do
				if t.server == s and t.version >= w.key.version and t.name == w.name then seen = math.min(seen, t.at) end
			end
			w.seen = math.max(w.seen or 0, seen)
		end
		most = math.max(most, w.seen - w.at)
	end
	if most > 10 then bad(`a change was seen {most} s later`) end
	if rate > 260 then bad(`three busy sectors cost {rate} requests a minute`) end
	cloud.quiet = false

	local four, five = cloud.new_server(4), cloud.new_server(5)
	run_until(now + 20)
	cloud.close(two)
	cloud.close(three)
	local gap = nobody(40)
	if gap > 6 then bad(`after a close nobody ran a sector for {gap} s`) end
	if four.runs.Mill then four.alive = false else five.alive = false end
	local death = nobody(60)
	if death > 36 then bad(`after a crash nobody ran a sector for {death} s`) end

	-- The data stores are down for five minutes: nobody hammers at them.
	cloud.new_server(6)
	run_until(now + 20)
	faults.fail = 1
	before = requests()
	run_until(now + 300)
	local down = (requests() - before) / 5 / 2 / 3
	if down > 15 then bad(`{down} requests a minute for each sector and server while the data stores are down`) end
	faults.fail = 0
	run_until(now + 90)

	-- Between evenings somebody puts a key back to an older version, or deletes it.
	local older = {}
	for name, e in cloud.keys do older[name] = kept(e.value, name) end
	run_until(now + 120)
	for _, s in cloud.servers do if s.alive then cloud.close(s) end end
	run_until(now + 3600)
	local put = now
	for _, name in { "Ford", "Hill" } do
		local key = "global/Front Valley/" .. name
		if seed % 2 == 0 then cloud.keys[key] = { version = 99999, value = older[key] } elseif name == "Ford" then cloud.keys[key] = nil end
	end
	cloud.new_server(7)
	cloud.new_server(8)
	run_until(now + 200)
	cloud.quiet = true
	run_until(now + 90)
	for what, o in orders do
		if o.at < put then continue end
		local n = has(o.sector, what)
		if o.answer == "done" and n ~= 1 or o.answer == "refused" and n ~= 0 then bad(`after a key was put back: {what} {o.answer} and counted {n} times`) end
		if n == 1 and string.sub(what, -4) == "send" then
			local arrived = 0
			for _, name in NAMES do arrived += has(name, what .. " brought") + has(name, what .. " back") end
			if arrived == 0 then bad(`after a key was put back: {what} never arrived`) end
		end
	end

	-- Another server has taken a sector over, and the one that ran it closes before it knows.
	local mill = cloud.keys["global/Front Valley/Mill"]
	local taken = kept(mill.value, "Mill")
	taken.version += 1
	taken.runner, taken.turn, taken.till = "another", taken.turn + 1, START + now + 60
	cloud.keys["global/Front Valley/Mill"] = { version = mill.version + 1, value = taken }
	for _, s in cloud.servers do if s.alive and s.runs.Mill then cloud.close(s) end end
	run_until(now + 5)
	if cloud.keys["global/Front Valley/Mill"].value.runner ~= "another" then bad("a server that closed gave back another's turn") end

	-- A playtest in Studio without data stores: a front of its own, whose orders are answered, and Stop is quick.
	for _, s in cloud.servers do s.alive = false end
	cloud.quiet = false
	for i, refusal in { "You must publish this place to the web to access DataStore.", "403: Cannot write to DataStore from studio" } do
		orders = {}
		local alone = cloud.new_server(8 + i, refusal)
		run_until(now + 60)
		local done, open = 0, 0
		for _, o in orders do
			if o.answer == "done" then done += 1 elseif o.answer == nil and o.at < now - 10 then open += 1 end
		end
		if done < 10 or open > 0 then bad(`{refusal}: {done} orders done, {open} without an answer`) end
		local warned = 0
		for _, e in alone.errors do if string.sub(e, 1, 7) == "warned:" then warned += 1 end end
		if warned ~= 1 then bad(`{refusal}: warned {warned} times`) end
		cloud.close(alone)
		run_until(now + 1)
		if alone.alive then bad(`{refusal}: Stop takes longer than 1 s`) end
	end
	return wrong, string.format("seen after %.1f s at most, %.0f requests a minute, without a runner %.1f s after a close and %.1f s after a crash, %.1f requests a minute while down", most, rate, gap, death, down)
end

for seed = FROM, FROM + 1 do
	local wrong, said = small(seed)
	print("alone: " .. said)
	for i = 1, math.min(#wrong, 6) do print("  wrong 1: " .. wrong[i]) end
end

local worst = { fail = 0.1, lost = 0.1, twice = 0.1, late = 0.1 }
local options = { servers = 4, seconds = SECONDS or 240, faults = FAULTS or worst, dies = 0.3, closes = 0.2, stalls = 0.4 }
local wars, broken, confirmed, silent, two, longest, longest_key = 0, 0, 0, 0, 0, 0, 0
local answers, nobody, watched = {}, 0, 0

for seed = FROM, TO do
	local wrong, stats = war(seed, options)
	wars += 1
	confirmed += stats.confirmed
	silent += stats.silent
	two += stats.two
	longest = math.max(longest, stats.longest_none)
	longest_key = math.max(longest_key, stats.cloud.longest)
	nobody += stats.none
	for _, a in stats.answers do table.insert(answers, a) end
	if #wrong > 0 then
		broken += 1
		if broken <= 3 then
			print(`war {seed}:`)
			for i = 1, math.min(#wrong, 6) do print("  " .. wrong[i]) end
		end
	end
end
table.sort(answers)
print(`wars {wars} wrong {broken} confirmed {confirmed} unanswered {silent} two {two} longest {longest} nobody {nobody} middle {string.format("%.2f", answers[#answers // 2 + 1])} late {string.format("%.1f", answers[math.ceil(#answers * 0.99)])} key {longest_key}`)
