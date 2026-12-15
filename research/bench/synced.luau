--!stand-in stand-in-players.luau
-- Pain 40: the state libraries in the collection that send state to every client, on game 17's
-- lot and board, beside Rivet's `synced var`. Eight players are in the hall and on the board.
--   the lot:   { number, curio, stage, bid, leader, seconds }, six fields
--   the board: eight rows of { name, worth, count }
-- Four moments, as game 17 has them:
--   open:   a new lot, the whole lot changes
--   tick:   a second passes, seconds goes down by one
--   bid:    a bid, bid and leader change
--   hammer: the lot is sold, its stage changes, and the buyer's row on the board
-- A moment is the change, then what Roblox runs at its end: deferred threads, then a frame's
-- Heartbeat. Each library is written the way its README writes it, with the fewest sends it
-- allows for each moment. Built and run by research/bench/synced.sh, one library a run.

local ONLY = ... or __only
local ROUNDS = 300
local NAMES = { "Ada", "Bo", "Cy", "Di", "Ed", "Flo", "Gus", "Hal" }
local CURIOS = { "Teacup", "Pocketwatch", "Snowglobe", "Compass" }

-- How fast this machine runs Luau: a fixed loop, the middle of 21. Roblox's servers run at two
-- speeds; input-merge.py takes every library's times on one (bench/README.md).
do
	local times = {}
	for round = 1, 21 do
		local t0 = os.clock()
		local list = table.create(2000)
		for i = 1, 2000 do
			list[i] = i * 2
		end
		local sum = 0
		for i = 1, 2000 do
			sum += list[i]
		end
		times[round] = os.clock() - t0
	end
	table.sort(times)
	print(string.format("server | %s | a fixed loop | %.2f us", ONLY, times[11] * 1e6))
end

local function new_lot()
	return { number = 0, curio = "Teacup", stage = "Waiting", bid = 0, leader = nil, seconds = 0 }
end
local function new_board()
	local rows = {}
	for i, name in NAMES do
		rows[i] = { name = name, worth = 100 * i, count = i }
	end
	return rows
end

-- Each library: what a player's client does once it has loaded, and the four moments.
local libraries = {}

libraries["nothing"] = function()
	return {
		ready = function(player) end,
		open = function(n, curio) end,
		tick = function() end,
		bid = function(name, price) end,
		hammer = function(row, worth) end,
	}
end

libraries["Replica"] = function()
	rivet_bench.adopt("ReplicaShared", Packages.ReplicaShared)
	local Replica = require(Packages.ReplicaServer)
	local auction = Replica.New({
		Token = Replica.Token("Auction"),
		Data = { lot = new_lot(), board = new_board() },
	})
	auction:Replicate()
	return {
		ready = function(player)
			rivet_bench.fire_server("ReplicaRequestData", player)
		end,
		open = function(n, curio)
			auction:Set({ "lot" }, { number = n, curio = curio, stage = "Open", bid = 0, seconds = 30 })
		end,
		tick = function()
			auction:Set({ "lot", "seconds" }, auction.Data.lot.seconds - 1)
		end,
		bid = function(name, price)
			auction:SetValues({ "lot" }, { bid = price, leader = name })
		end,
		hammer = function(row, worth)
			local was = auction.Data.board[row]
			auction:Set({ "lot", "stage" }, "Sold")
			auction:SetValues({ "board", row }, { worth = was.worth + worth, count = was.count + 1 })
		end,
	}
end

libraries["Replion"] = function()
	local Replion = require(Packages.Replion)
	local auction = Replion.Server.new({
		channel = "Auction",
		data = { lot = new_lot(), board = new_board() },
	})
	return {
		ready = function(player)
			rivet_bench.fire_server("ReplionNetwork", player, "I", "Auction")
		end,
		open = function(n, curio)
			auction:set({ "lot" }, { number = n, curio = curio, stage = "Open", bid = 0, seconds = 30 })
		end,
		tick = function()
			auction:set({ "lot", "seconds" }, auction:get({ "lot", "seconds" }) - 1)
		end,
		bid = function(name, price)
			auction:set({ "lot", "bid" }, price)
			auction:set({ "lot", "leader" }, name)
		end,
		hammer = function(row, worth)
			local was = auction:get({ "board", row })
			auction:set({ "lot", "stage" }, "Sold")
			auction:set({ "board", row, "worth" }, was.worth + worth)
			auction:set({ "board", row, "count" }, was.count + 1)
		end,
	}
end

libraries["DataStream"] = function()
	local DataStream = require(Packages.DataStream).Server
	local auction = DataStream:MakeStream("Auction", { lot = new_lot(), board = new_board() }, { Default = true })
	return {
		ready = function(player)
			rivet_bench.invoke_server("FunctionGetData", player)
		end,
		open = function(n, curio)
			auction.lot = { number = n, curio = curio, stage = "Open", bid = 0, seconds = 30 }
		end,
		tick = function()
			auction.lot.seconds -= 1
		end,
		bid = function(name, price)
			auction.lot.bid = price
			auction.lot.leader = name
		end,
		hammer = function(row, worth)
			auction.lot.stage = "Sold"
			local was = auction.board[row]
			was.worth += worth
			was.count += 1
		end,
	}
end

libraries["charm-sync"] = function()
	local Charm = require(Packages.Charm)
	local server = require(Packages.CharmSync).server
	local lot = Charm.atom(new_lot())
	local board = Charm.atom(new_board())
	-- The game's own remotes, as the README has them.
	local ready = Instance.new("RemoteEvent")
	ready.Name = "PlayerReady"
	ready.Parent = game:GetService("ReplicatedStorage")
	local sync = Instance.new("RemoteEvent")
	sync.Name = "SyncEvent"
	sync.Parent = game:GetService("ReplicatedStorage")
	ready.OnServerEvent:Connect(function(player)
		server.addSignalsToClient(player, { lot = lot, board = board })
	end)
	game:GetService("Players").PlayerRemoving:Connect(function(player)
		server.removeClient(player)
	end)
	server.connect(function(player, updates)
		sync:FireClient(player, updates)
	end)
	local function change(f)
		return function(was)
			local now = table.clone(was)
			f(now)
			return now
		end
	end
	return {
		ready = function(player)
			rivet_bench.fire_server("PlayerReady", player)
		end,
		open = function(n, curio)
			lot({ number = n, curio = curio, stage = "Open", bid = 0, seconds = 30 })
		end,
		tick = function()
			lot(change(function(now)
				now.seconds -= 1
			end))
		end,
		bid = function(name, price)
			lot(change(function(now)
				now.bid = price
				now.leader = name
			end))
		end,
		hammer = function(row, worth)
			lot(change(function(now)
				now.stage = "Sold"
			end))
			board(change(function(now)
				local was = now[row]
				now[row] = { name = was.name, worth = was.worth + worth, count = was.count + 1 }
			end))
		end,
	}
end

libraries["Reflex"] = function()
	local Reflex = require(Packages.Reflex)
	local auction = Reflex.createProducer({ lot = new_lot(), board = new_board() }, {
		open = function(state, n, curio)
			return { lot = { number = n, curio = curio, stage = "Open", bid = 0, seconds = 30 }, board = state.board }
		end,
		tick = function(state)
			local lot = table.clone(state.lot)
			lot.seconds -= 1
			return { lot = lot, board = state.board }
		end,
		bid = function(state, name, price)
			local lot = table.clone(state.lot)
			lot.bid = price
			lot.leader = name
			return { lot = lot, board = state.board }
		end,
		hammer = function(state, row, worth)
			local lot = table.clone(state.lot)
			lot.stage = "Sold"
			local board = table.clone(state.board)
			local was = board[row]
			board[row] = { name = was.name, worth = was.worth + worth, count = was.count + 1 }
			return { lot = lot, board = board }
		end,
	})
	local slices = { auction = auction }
	local producer = Reflex.combineProducers(slices)
	-- The game's own remotes, as the guide has them.
	local start = Instance.new("RemoteEvent")
	start.Name = "start"
	start.Parent = game:GetService("ReplicatedStorage")
	local dispatch = Instance.new("RemoteEvent")
	dispatch.Name = "dispatch"
	dispatch.Parent = game:GetService("ReplicatedStorage")
	local broadcaster = Reflex.createBroadcaster({
		producers = slices,
		dispatch = function(player, actions)
			dispatch:FireClient(player, actions)
		end,
	})
	start.OnServerEvent:Connect(function(player)
		broadcaster:start(player)
	end)
	producer:applyMiddleware(broadcaster.middleware)
	return {
		ready = function(player)
			rivet_bench.fire_server("start", player)
		end,
		open = function(n, curio)
			producer.open(n, curio)
		end,
		tick = function()
			producer.tick()
		end,
		bid = function(name, price)
			producer.bid(name, price)
		end,
		hammer = function(row, worth)
			producer.hammer(row, worth)
		end,
	}
end

libraries["Mirror"] = function()
	local Mirror = require(Packages.Mirror)
	local auction = Mirror.new("Auction", { lot = new_lot(), board = new_board() })
	auction:Replicate()
	-- Blink's Ready event from a client: event 0, and no Instances.
	local ready = buffer.create(1)
	return {
		ready = function(player)
			rivet_bench.fire_server("Mirror_BLINK_RELIABLE_REMOTE", player, ready, {})
		end,
		open = function(n, curio)
			auction:Set({ "lot" }, { number = n, curio = curio, stage = "Open", bid = 0, seconds = 30 })
		end,
		tick = function()
			auction:Set({ "lot", "seconds" }, auction.Data.lot.seconds - 1)
		end,
		bid = function(name, price)
			auction:SetValues({ "lot" }, { bid = price, leader = name })
		end,
		hammer = function(row, worth)
			local was = auction.Data.board[row]
			auction:Set({ "lot", "stage" }, "Sold")
			auction:SetValues({ "board", row }, { worth = was.worth + worth, count = was.count + 1 })
		end,
	}
end

-- Rivet: synced.rivet as the compiler writes it at -O1, its functions handed to the bench.
libraries["Rivet synced var"] = function()
	local auction = require(Packages.Rivet)
	for _, name in NAMES do
		auction.seat(name)
	end
	local curios = {}
	for i, name in CURIOS do
		curios[name] = i - 1
	end
	return {
		ready = function(player) end,
		open = function(n, curio)
			auction.open(curios[curio])
		end,
		tick = auction.tick,
		bid = auction.bid,
		hammer = auction.hammer,
	}
end

local lib = (libraries[ONLY] or error(`synced.luau: no library {ONLY}`))()

-- The end of a moment: deferred threads run, then a frame's Heartbeat fires.
local function settle()
	rivet_bench.drain()
	rivet_bench.heartbeat()
	rivet_bench.drain()
end
-- On Roblox, a real frame passes, untimed.
local function breathe()
	if not __standin then
		task.wait()
	end
end

local n = 0
local function cycle(moment)
	n += 1
	local name = NAMES[(n - 1) % #NAMES + 1]
	if moment == "open" then
		lib.open(n, CURIOS[(n - 1) % #CURIOS + 1])
	elseif moment == "tick" then
		lib.tick()
	elseif moment == "bid" then
		lib.bid(name, 10 * n)
	elseif moment == "hammer" then
		lib.hammer((n - 1) % #NAMES + 1, 10)
	end
	settle()
end
local MOMENTS = { "open", "tick", "bid", "hammer" }

-- What a send holds, short: strings quoted, buffers by their length.
local function show(value: any, depth: number?): string
	depth = depth or 0
	local kind = typeof(value)
	if kind == "string" then
		return string.format("%q", value)
	elseif kind == "buffer" then
		return `buffer({buffer.len(value)})`
	elseif kind ~= "table" then
		return tostring(value)
	elseif depth > 3 then
		return "{...}"
	end
	local parts = {}
	if #value > 0 then
		for _, v in value do
			table.insert(parts, show(v, depth + 1))
		end
	else
		local keys = {}
		for k in value do
			table.insert(keys, k)
		end
		table.sort(keys, function(a, b)
			return tostring(a) < tostring(b)
		end)
		for _, k in keys do
			table.insert(parts, `{if type(k) == "string" then k else "[" .. tostring(k) .. "]"} = {show(value[k], depth + 1)}`)
		end
	end
	local text = "{" .. table.concat(parts, ", ") .. "}"
	return if #text > 200 then string.sub(text, 1, 197) .. "..." else text
end
local function sends(player): string
	local parts = {}
	for _, send in rivet_bench.kept[player] or {} do
		local values = {}
		for i = 1, send[2].n do
			table.insert(values, show(send[2][i]))
		end
		table.insert(parts, `{send[1]}({table.concat(values, ", ")})`)
	end
	return if #parts == 0 then "nothing" else table.concat(parts, "; ")
end
local function tally(player)
	local t = rivet_bench.tally[player] or { calls = 0, bytes = 0 }
	return t.calls, t.bytes
end

-- The hall fills: each player joins, and their client says it has loaded.
local players = {}
for i, name in NAMES do
	players[i] = rivet_bench.join(name, i)
	lib.ready(players[i])
	settle()
	breathe()
end
-- A first lot, so every library has sent each kind of change once.
for _ = 1, 2 do
	for _, moment in MOMENTS do
		cycle(moment)
		breathe()
	end
end

-- Weighed: each moment once, as the first player gets it.
local per = {}
for _, moment in MOMENTS do
	rivet_bench.weigh_from_now(true)
	cycle(moment)
	breathe()
	local calls, bytes = tally(players[1])
	per[moment] = { calls, bytes }
	print(`weigh | {ONLY} | {moment} | {calls} | {bytes} | {sends(players[1])}`)
end
-- A lot of game 17: opened, 30 seconds, 5 bids, sold.
local lot_calls = per.open[1] + 30 * per.tick[1] + 5 * per.bid[1] + per.hammer[1]
local lot_bytes = per.open[2] + 30 * per.tick[2] + 5 * per.bid[2] + per.hammer[2]
print(`weigh | {ONLY} | a lot | {lot_calls} | {lot_bytes} | open, 30 ticks, 5 bids, hammer`)
-- A minute with no change.
rivet_bench.weigh_from_now(true)
rivet_bench.drain()
rivet_bench.heartbeat(60)
rivet_bench.drain()
breathe()
local calls, bytes = tally(players[1])
print(`weigh | {ONLY} | a quiet minute | {calls} | {bytes} | {sends(players[1])}`)
-- A ninth player joins: what reaches them, and what their client sends.
rivet_bench.weigh_from_now(true)
local joiner = rivet_bench.join("Ivy", 9)
lib.ready(joiner)
settle()
breathe()
calls, bytes = tally(joiner)
print(`join | {ONLY} | {calls} | {bytes} | {rivet_bench.cast.calls} | {rivet_bench.cast.bytes} | {sends(joiner)}`)
local others = 0
for i = 1, #NAMES do
	local _, sent = tally(players[i])
	others += sent
end
print(`join | {ONLY} | to the others | {others}`)
rivet_bench.weigh_from_now(false)

-- Timed: each moment and a frame with no change, ROUNDS times in turn, the middle time of each.
-- Sends are counted over the timed moments only.
local times = { open = {}, tick = {}, bid = {}, hammer = {}, idle = {} }
local timed_calls = 0
for round = 1, ROUNDS + 20 do
	-- The first moments after a frame run colder on Roblox, the first most: each round plays
	-- the four once untimed, then times them.
	for _, moment in MOMENTS do
		cycle(moment)
	end
	for _, moment in MOMENTS do
		local sent = rivet_bench.calls
		local t0 = os.clock()
		cycle(moment)
		local t = os.clock() - t0
		timed_calls += rivet_bench.calls - sent
		if round > 20 then
			table.insert(times[moment], t)
		end
	end
	local t0 = os.clock()
	settle()
	local t = os.clock() - t0
	if round > 20 then
		table.insert(times.idle, t)
	end
	breathe()
end
for _, moment in { "open", "tick", "bid", "hammer", "idle" } do
	local list = times[moment]
	table.sort(list)
	print(string.format("time | %s | %s | %.2f us", ONLY, moment, list[math.ceil(#list / 2)] * 1e6))
end
print(`time | {ONLY} | sends | {timed_calls / (ROUNDS + 20)} a round of four moments, to {#NAMES + 1} players`)
