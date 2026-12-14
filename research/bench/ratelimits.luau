-- Pain 16: every rate limiter in the collection that runs on its own, each set to "4 calls a
-- second per player", on the same calls. Each entry is the code a game writes around the library
-- to get that limit, as the library's docs or its own use show it; `lines` counts those lines.
-- Off Roblox the clock is virtual, in frames of 1/64 s so every time is exact in binary, and five
-- traces print what each limiter lets through:
--   spam    one player calls 16 times a second for 3 s: 48 calls
--   burst   10 calls in one frame, after a quiet spell
--   fair    one player calls 4 times a second for 3 s, right at the limit: 12 calls
--   others  a second player calls 4 times a second for 3 s while the first spams: what the second gets
--   left    10,000 players each call once and leave: the bytes still held per player 2 s later,
--           and how many of them the limiter keeps alive
-- Then, off Roblox and on Roblox, the time of one check with the real clock: 100 players calling
-- in turn as fast as the loop goes, so most calls are dropped, as under spam.
-- Rivet is the limiter `@limit(per_second: 4)` writes (ratelimits.rivet at -O1).
-- Built and run by research/bench/ratelimits.sh.

local TS = require(Packages.rbxts_include.RuntimeLib)
local function rbxts(name, ...)
	return TS.import(Packages, Packages.node_modules["@rbxts"][name].out, ...)
end
local Players = game:GetService("Players")

-- What each library is given, and what the game writes around it.
local limiters = {}
local function define(name, lines, make)
	if __only and not string.find("," .. __only .. ",", "," .. name .. ",", 1, true) then return end
	table.insert(limiters, { name = name, lines = lines, make = make })
end

define("Rivet @limit", 1, function()
	return require(Packages.RivetLimit)(4)
end)

define("Replica RateLimit", 2, function()
	local limit = require(Packages.Replica).New(4)
	return function(player) return limit:CheckRate(player) end
end)

define("Replica RateLimit, full wait", 2, function()
	local limit = require(Packages.Replica).New(4, true)
	return function(player) return limit:CheckRate(player) end
end)

define("ReplicaService RateLimiter", 2, function()
	local limit = require(Packages.ReplicaService).NewRateLimiter(4)
	return function(player) return limit:CheckRate(player) end
end)

local channels = 0
define("networking (charliekendle)", 3, function()
	local RateLimiter = require(Packages.Networking.Security.RateLimiter)
	channels += 1
	local channel = "hit" .. channels
	RateLimiter.setChannelLimits(channel, { MaxPacketsPerSecond = 4, BurstAllowance = 0 })
	return function(player) return RateLimiter.check(player, channel) end
end)

define("Remotes (Distracted Games)", 2, function()
	local limit = require(Packages.DistractedRateLimit)(0.25)
	return function(player) return (limit(player)) end
end)

define("remo throttleMiddleware", 4, function()
	local passed = false
	local remote = { type = "event", name = "hit" }
	local handler = require(Packages.remo.middleware.throttleMiddleware)(0.25)(function() passed = true end, remote)
	return function(player)
		passed = false
		handler(player)
		return passed
	end
end)

define("Praxis RateLimiter", 11, function()
	local RateLimiter = require(Packages.Praxis)
	local limits = {}
	Players.PlayerRemoving:Connect(function(player) limits[player] = nil end)
	return function(player)
		local limit = limits[player]
		if limit == nil then
			limit = RateLimiter.new(0.25)
			limits[player] = limit
		end
		if not limit:IsReady() then return false end
		limit:Trigger()
		return true
	end
end)

define("create-throttle", 9, function()
	local createThrottle = require(Packages.createThrottle)
	local throttles = {}
	Players.PlayerRemoving:Connect(function(player) throttles[player] = nil end)
	return function(player)
		local throttle = throttles[player]
		if throttle == nil then
			throttle = createThrottle(0.25)
			throttles[player] = throttle
		end
		return throttle()
	end
end)

define("red-blox Ratelimit", 1, function()
	return require(Packages.RedBloxRatelimit)(4, 1)
end)

define("Red Ratelimit (synpixel)", 1, function()
	return require(Packages.RedRatelimit)(4, 1)
end)

define("ReplicatedRegistry2 rate_limit", 1, function()
	return require(Packages.RR2).filters.rate_limit(4)
end)

define("omeganet rateLimit", 6, function()
	local middleware = rbxts("omeganet", "middleware", "builtins", "rateLimit").rateLimit({ perSecond = 4, burst = 4 })
	return function(player)
		local passed = false
		middleware.handler({ sender = player, abort = function() end }, function() passed = true end)
		return passed
	end
end)

define("omeganet throttle", 6, function()
	local middleware = rbxts("omeganet", "middleware", "builtins", "throttle").throttle({ interval = 0.25 })
	return function(player)
		local passed = false
		middleware.handler({ sender = player, abort = function() end }, function() passed = true end)
		return passed
	end
end)

local remotes = 0
define("rbx-net RateLimit", 4, function()
	remotes += 1
	local remote = Instance.new("RemoteEvent")
	remote.Name = "hit" .. remotes
	local passed = false
	local middleware = rbxts("net", "middleware", "RateLimitMiddleware").default({ MaxRequestsPerMinute = 240, ErrorHandler = function() end })
	local handler = middleware(function() passed = true end, { GetInstance = function() return remote end })
	return function(player)
		passed = false
		handler(player)
		return passed
	end
end)

define("netweave Budget", 1, function()
	-- netweave's Driver makes one Budget, admits each packet through it and forgets a player who
	-- leaves; the game writes `rate = 4` in the channel's declaration.
	local budget = require(Packages.NetweaveBudget).new()
	local channel = { rate = 4 }
	Players.PlayerRemoving:Connect(function(player) budget.forget(player) end)
	return function(player) return budget.admit(channel, player, 1) == nil end
end)

define("tether rateLimit", 2, function()
	local DropRequest = rbxts("tether", "middleware").DropRequest
	local middleware = rbxts("tether", "builtin-middlewares").BuiltinMiddlewares.rateLimit(0.25)
	return function(player) return middleware({ player = player }) ~= DropRequest end
end)

define("wispr WisprRateLimiter", 2, function()
	local limit = rbxts("wispr", "WisprRateLimiter").WisprRateLimiter.new(4, 1)
	return function(player) return limit:canRequest(tostring(player.UserId)) end
end)

-- Players. Off Roblox each is a stand-in Player that joins and can leave. On Roblox no Player can
-- be made, so the timing there uses a table that says it is one.
local made = 0
local function join()
	made += 1
	if __standin then
		local player = Instance.new("Player")
		player.Name = "Player" .. made
		player.UserId = made
		Players.PlayerAdded:Fire(player)
		return player
	end
	return { Name = "Player" .. made, UserId = made, ClassName = "Player" }
end
local function leave(player)
	Players.PlayerRemoving:Fire(player)
end

local FRAME = 1 / 64
local function frames(n)
	for _ = 1, n do __frame(FRAME) end
end

if __standin then
	-- The virtual clock: os.clock and tick both read the stand-in's time while the traces run.
	os.clock = function() return tick() end

	-- Runs `calls`, a list of { frame, player }, in frame order, and counts what passed for each player.
	local function play(check, calls)
		local passed = {}
		local frame = 0
		for _, call in calls do
			if call[1] > frame then
				frames(call[1] - frame)
				frame = call[1]
			end
			if check(call[2]) == true then passed[call[2]] = (passed[call[2]] or 0) + 1 end
		end
		return passed
	end
	local function every(player, step, count, calls)
		for i = 0, count - 1 do table.insert(calls, { 1 + i * step, player }) end
		return calls
	end
	local function sorted(calls)
		table.sort(calls, function(a, b) return a[1] < b[1] end)
		return calls
	end

	local traces = {
		{ "spam", function(check)
			local a = join()
			return play(check, every(a, 4, 48, {}))[a] or 0
		end },
		{ "burst", function(check)
			local a = join()
			frames(64 * 5)
			local calls = {}
			for _ = 1, 10 do table.insert(calls, { 1, a }) end
			return play(check, calls)[a] or 0
		end },
		{ "fair", function(check)
			local a = join()
			return play(check, every(a, 16, 12, {}))[a] or 0
		end },
		{ "others", function(check)
			local a, b = join(), join()
			return play(check, sorted(every(b, 16, 12, every(a, 4, 48, {}))))[b] or 0
		end },
	}

	-- Left: 10,000 players each call once and leave, twice over; the first round lets every table
	-- grow. After the second: the bytes still held per player, beside the same loop with no limiter,
	-- and how many of those players are still kept alive.
	local function left(check)
		local alive = setmetatable({}, { __mode = "k" })
		local function round()
			for _ = 1, 10000 do
				local player = join()
				alive[player] = true
				check(player)
				leave(player)
			end
			frames(64 * 2)
			collectgarbage("collect")
			collectgarbage("collect")
		end
		round()
		table.clear(alive)
		local before = collectgarbage("count")
		round()
		local count = 0
		for _ in alive do count += 1 end
		return (collectgarbage("count") - before) * 1024 / 10000, count
	end
	local baseline, baseAlive = left(function() return true end)
	print(string.format("left | no limiter | %.0f B a player, %d kept", baseline, baseAlive))

	for _, limiter in limiters do
		local results = {}
		for _, trace in traces do
			frames(64 * 5) -- what the last trace left behind has time to expire
			local ok, n = pcall(function() return trace[2](limiter.make()) end)
			table.insert(results, if ok then tostring(n) else "error: " .. tostring(n))
		end
		frames(64 * 5)
		local ok, bytes, alive = pcall(left, limiter.make())
		table.insert(results, if ok then string.format("%.0f B, %d kept", bytes - baseline, alive) else "error: " .. tostring(bytes))
		print(string.format("traces | %s | %d | %s", limiter.name, limiter.lines, table.concat(results, " | ")))
	end

	os.clock = nil -- the real clock again, for the timing
end

-- The time of one check, with the real clock: 100 players call in turn.
local players = {}
for i = 1, 100 do players[i] = join() end
local candidates = {}
for _, limiter in limiters do
	-- On Roblox a table stands for each player, and this one takes only a real Player.
	if not __standin and limiter.name == "Remotes (Distracted Games)" then
		print("check | Remotes (Distracted Games) | needs a real Player, and a Luau execution task has none")
		continue
	end
	local check
	table.insert(candidates, { limiter.name, function(n)
		for i = 1, n do check(players[i % 100 + 1]) end
	end, function() check = limiter.make() end })
end
__bench("check", 100000, 9, candidates)
