-- Roblox's restart notice on real Roblox: one server, a copy of
-- tests/cases/restart.rivet's Luau with its own Players, and the real data
-- store. No script can fire the notice itself. In part one the server's
-- stand-in fires it, as Roblox would, with a restart 30 minutes ahead. In
-- part notice, run.py schedules a real restart of the test place through
-- Open Cloud, and Roblox's own notice is passed on to the server.
local real = game
local PART = "{{PART}}"
local store = real:GetService("DataStoreService"):GetDataStore("Record")

{{SERVERS}}
local function program(game, Instance, expose)
{{PROGRAM}}
end

local A = server()
local GA
program(A.game, A.Instance, function(g) GA = g end)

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

if PART == "one" or PART == "notice" then
	for _, id in { 9011, 9012 } do
		store:RemoveAsync("player_" .. id)
	end
	local ana, bo = A.player(9011, "Ana"), A.player(9012, "Bo")
	A.join(ana)
	A.join(bo)
	check("both players load", wait_for(function() return GA.saves[ana] ~= nil and GA.saves[bo] ~= nil end, 15))
	GA.saves[ana].rounds = 7
	GA.saves[bo].rounds = 3
	local before = read(9011)
	check("nothing saved yet", before == nil or before.rounds ~= 7)

	local started = os.clock()
	if PART == "one" then
		local at = DateTime.fromUnixTimestamp(DateTime.now().UnixTimestamp + 1800)
		A.notice(at, Enum.CloseReason.RobloxMaintenance, {})
	else
		print("ready for the notice")
		local heard = nil
		real.ServerRestartScheduled:Connect(function(at, source, attributes)
			heard = { at, source, attributes }
		end)
		check("Roblox's notice came", wait_for(function() return heard ~= nil end, 100))
		if heard == nil then
			print(if failed == 0 then "all passed" else `{failed} failed`)
			return
		end
		print(`after {math.floor(os.clock() - started)} s: restart at {heard[1]:ToIsoDate()}, {heard[2]}, rivet = {heard[3].rivet}`)
		check("with the restart time ahead", heard[1].UnixTimestamp > DateTime.now().UnixTimestamp)
		started = os.clock()
		A.notice(heard[1], heard[2], heard[3])
	end
	check("the game's handler ran for each player", GA.saves[ana].warned == 1 and GA.saves[bo].warned == 1)
	local saved = wait_for(function()
		local a, b = read(9011), read(9012)
		return a ~= nil and a.rounds == 7 and b ~= nil and b.rounds == 3
	end, 20)
	check("every player's save is written at the notice", saved)
	print(string.format("written within %.1f s", os.clock() - started))
	local v, meta = read(9011)
	check("with what the handler changed", v ~= nil and v.warned == 1)
	check("and the save stays locked, since the player is still here", meta.rivet_lock ~= nil)

	-- The players stay, and leaving still saves and lets go.
	GA.saves[ana].rounds = 8
	A.leave(ana)
	A.leave(bo)
	wait_for(function()
		local _, m = read(9011)
		return m.rivet_lock == nil
	end, 20)
	v, meta = read(9011)
	check("leaving after the notice saves and lets go", v.rounds == 8 and meta.rivet_lock == nil)
end
print(if failed == 0 then "all passed" else `{failed} failed`)
