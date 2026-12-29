--!nocheck
-- How long the game's own code runs in each frame, on the server and on the first player's side, and what it asks of the
-- engine meanwhile. `timed.py` puts it in `seen.luau`'s place. The stand-in's own time says nothing of Roblox's: it isn't
-- counted, and each thing asked of it is counted by its name instead, for Roblox's price of it.

local clock = os.clock

-- A little of everything that games do, the same everywhere: how long it takes says how fast a machine is.
local function work()
	local sum, list, made = 0, {}, nil
	for k = 1, 20000 do
		local v = vector.create(k, k * 0.5, 1)
		sum += vector.magnitude(v * 2 - vector.one)
		list[k % 64 + 1] = { at = v, n = k }
		made = list[k % 7 + 1]
		sum += if made ~= nil then made.n + math.floor(made.at.x) else 1
	end
	for _ = 1, 40 do
		for _, one in list do
			sum += math.sin(one.n)
		end
		table.sort(list, function(a, b)
			return a.n < b.n
		end)
	end
	return sum
end

return function(S, T)
	local meta, current, rec = T.instance_meta, T.current, S.inside.rec

	-- Of each side in this frame: its own seconds, and how often it asked for what.
	local own, asked = {}, {}
	local side, inside, since = nil, true, clock()
	-- And whose time it was: that up to where the engine is asked goes to the function that asks, what comes after the last
	-- question to the function that the thread began with.
	local whose = {}
	local function lasted(f, seconds: number)
		own[side] = (own[side] or 0) + seconds
		if f ~= nil then
			local of = whose[side]
			if of == nil then
				of = {}
				whose[side] = of
			end
			of[f] = (of[f] or 0) + seconds
		end
	end

	local function enter(name: string)
		local at = clock()
		inside = true
		lasted(debug.info(3, "f"), at - since)
		local of = asked[side]
		if of == nil then
			of = {}
			asked[side] = of
		end
		of[name] = (of[name] or 0) + 1
	end
	local function leave(...)
		inside = false
		since = clock()
		return ...
	end
	local function timed(name: string, f)
		return function(...)
			if inside then
				return f(...)
			end
			enter(name)
			return leave(f(...))
		end
	end
	-- One that moves many costs by how many.
	local function moves_many(f)
		return function(i, parts, ...)
			if inside then
				return f(i, parts, ...)
			end
			enter("BulkMoveTo of a part")
			asked[side]["BulkMoveTo of a part"] += #parts - 1
			return leave(f(i, parts, ...))
		end
	end

	-- A thread of the game goes on: from here to where it stops it is the game's time, but for what it asks.
	function S.on_resume(thread)
		if not inside then
			lasted(nil, clock() - since)
		end
		local was = { side, inside, S.began[thread] }
		side, inside, since = current().name, false, clock()
		return was
	end
	function S.on_resumed(was)
		if not inside then
			lasted(was[3], clock() - since)
		end
		side, inside, since = was[1], was[2], clock()
	end

	local reads, writes = meta.__index, meta.__newindex
	local wrapped = setmetatable({}, { __mode = "k" })
	meta.__index = function(i, key)
		if inside then
			return reads(i, key)
		end
		enter("read")
		local v = reads(i, key)
		if type(v) == "function" then
			local f = wrapped[v]
			if f == nil then
				f = if key == "BulkMoveTo" then moves_many(v) else timed(`:{key}`, v)
				wrapped[v] = f
			end
			v = f
			local of = asked[side]
			of.read -= 1
		end
		inside, since = false, clock()
		return v
	end
	meta.__newindex = function(i, key, v)
		if inside then
			return writes(i, key, v)
		end
		-- What stands there already costs less, on Roblox too.
		local r = rec[i]
		enter(if r ~= nil and r.props[key] == v then `=={key}` else `={key}`)
		writes(i, key, v)
		inside, since = false, clock()
	end
	for name, f in T.signal_methods do
		T.signal_methods[name] = timed(`signal:{name}`, f)
	end
	for name, f in T.connection_methods do
		T.connection_methods[name] = timed(`connection:{name}`, f)
	end
	for _, name in { "wait", "spawn", "defer", "delay", "cancel" } do
		S.task[name] = timed(`task.{name}`, S.task[name])
	end
	S.Instance.new = timed("Instance.new", S.Instance.new)

	-- What asking costs here by itself, to be taken off again.
	local empty = timed("nothing", function() end)
	side, inside, since = "try", false, clock()
	for _ = 1, 200000 do
		empty()
	end
	inside = true
	local each = own.try / 200000
	-- And how fast this machine is: `timed.py` compares it with others.
	local best = math.huge
	for _ = 1, 30 do
		local at = clock()
		work()
		best = math.min(best, clock() - at)
	end
	print(`\1m\t{each * 1e6}\t{best * 1e3}`)
	own, asked, whose = {}, {}, {}

	-- What the play does now goes by a name that the player's workspace holds (`plays/play.rivet`).
	local I, does = S.inside, nil
	return function(sides)
		local first = sides.all[1]
		if first ~= nil then
			local now = nil
			I.on(first, function()
				now = first.services.Workspace:GetAttribute("Doing")
			end)
			if now ~= does then
				does = now
				print(`\1d\t{I.frame()}\t{does}`)
			end
		end
		for name, seconds in own do
			local many, list = 0, {}
			for what, n in asked[name] or {} do
				many += n
				table.insert(list, `{what} {n}`)
			end
			print(`\1f\t{I.frame()}\t{name}\t{string.format("%.4f", math.max(seconds - many * each, 0) * 1000)}\t{table.concat(list, ",")}`)
		end
		for name, of in whose do
			local list = {}
			for f, seconds in of do
				if seconds > 0.000002 then
					local source, line, called = debug.info(f, "sln")
					table.insert(list, string.format("%s:%d %s %.4f", source, line, called, seconds * 1000))
				end
			end
			print(`\1w\t{I.frame()}\t{name}\t{table.concat(list, ",")}`)
		end
		own, asked, whose = {}, {}, {}
	end
end
