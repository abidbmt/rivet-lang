-- Plays the same messages through net.luau (SIDE "blink") and through net.rivet (SIDE "rivet"): the first frame
-- holds three requests to start a run, from two players, and the elapsed time sent to all. Blink packs a frame's
-- requests from one player into one buffer on one remote call, and sends its answers once a frame, on Heartbeat;
-- Rivet's remote is one call a message. Then a hostile client's frame, printed under its own head, where the two
-- differ on purpose (../README.md, "The networking file, read as a bar"). 

local say, counted = world.say, world.counted
local players = world.players
local Ana, Bo = players[1], players[2]
local RELIABLE, UNRELIABLE = "WELCOME_TO_HELL_GAME_BLINK_RELIABLE_REMOTE", "WELCOME_TO_HELL_GAME_BLINK_UNRELIABLE_REMOTE"
local TYPES = { "Standard", "Practice" }

local held = {}
local function heartbeat()
	world.RunService.Heartbeat:Fire()
	table.sort(held, function(a, b) return a[1] < b[1] or (a[1] == b[1] and a[2] < b[2]) end)
	for _, h in held do say(h[3]) end
	table.clear(held)
end

-- What a client is sent, read back and printed the same way on each side.
world.toClient = function(remote, player, a, b)
	if remote == "TowerRunStarted" then
		say(`  to {player.Name}: run {a} gets {if b then b.Name else "nothing"}`)
	elseif remote == "SyncElapsedTime" then
		say(`  to {player.Name}: elapsed {a}`)
	elseif remote == RELIABLE then
		-- Blink sends each player's answers in a walk over a table keyed by player, in no set order: they
		-- are held and printed by player's name after the frame's Heartbeat (`heartbeat` below).
		local say = function(line) table.insert(held, { player.Name, #held, line }) end
		local at, n = 0, 0
		while at < buffer.len(a) do
			local index, invocation, ok = buffer.readu8(a, at), buffer.readu8(a, at + 1), buffer.readu8(a, at + 2)
			at += 3
			n += 1
			local tower = b[n]
			if type(tower) ~= "table" then tower = nil end
			say(`  to {player.Name}: run {invocation} gets {if ok == 1 and tower then tower.Name else "nothing"}`)
			assert(index == 2)
		end
	elseif remote == UNRELIABLE then
		say(`  to {player.Name}: elapsed {buffer.readf32(a, 1)}`)
	end
end

-- A request to start a run, as each side's client sends it: Blink's bytes, or Rivet's values.
local function blinkStart(invocation, typeIndex, name, length)
	local b = buffer.create(5 + #name)
	buffer.writeu8(b, 0, 2)
	buffer.writeu8(b, 1, invocation)
	buffer.writeu8(b, 2, typeIndex)
	buffer.writeu16(b, 3, length or #name)
	buffer.writestring(b, 5, name)
	return b
end
local function joined(parts)
	local size = 0
	for _, p in parts do size += buffer.len(p) end
	local b, at = buffer.create(size), 0
	for _, p in parts do buffer.copy(b, at, p); at += buffer.len(p) end
	return b
end
local reliable = SIDE == "blink" and world.ReplicatedStorage[RELIABLE] or world.ReplicatedStorage.Remotes.StartTowerRun
-- One player's frame of requests, each { invocation, type, name }, the type an index into TYPES.
local function frame(player, requests)
	if SIDE == "blink" then
		local parts = {}
		for _, r in requests do table.insert(parts, blinkStart(r[1], r[2] - 1, r[3])) end
		world.count("received", joined(parts), {})
		reliable.OnServerEvent:Fire(player, joined(parts), {})
	else
		for _, r in requests do
			local kind = { TYPES[r[2]] }
			world.count("received", r[1], kind, r[3])
			reliable.OnServerEvent:Fire(player, r[1], kind, r[3])
		end
	end
end

say("[1] three requests and the elapsed time")
frame(Ana, { { 0, 1, "Tower1" }, { 1, 2, "Nowhere" } })
frame(Bo, { { 0, 1, "Hell" } })
heartbeat()
syncElapsedTime(12.5)

say("[1] bytes, as tools/measure counts them")
say(`  received {counted.received} in {counted.receives} calls; sent {counted.sent} in {counted.sends} calls`)

say("[2] a hostile client")
if SIDE == "blink" then
	say("  (Bo: a type that is no case, then a good request, in one buffer)")
	local bad = blinkStart(1, 7, "Hell")
	reliable.OnServerEvent:Fire(Bo, joined({ bad, blinkStart(2, 0, "Tower1") }), {})
	say("  (Bo: a name whose length says 60000)")
	reliable.OnServerEvent:Fire(Bo, blinkStart(3, 0, "Hell", 60000), {})
	say("  (Bo: a string where the buffer goes)")
	reliable.OnServerEvent:Fire(Bo, "Hell", {})
else
	say("  (Bo: a type that is no case, then a good request)")
	reliable.OnServerEvent:Fire(Bo, 1, { "Expert" }, "Hell")
	reliable.OnServerEvent:Fire(Bo, 2, { "Standard" }, "Tower1")
	say("  (Bo: a name that is a number)")
	reliable.OnServerEvent:Fire(Bo, 3, { "Standard" }, 60000)
	say("  (Bo: a string where the invocation goes)")
	reliable.OnServerEvent:Fire(Bo, "Hell")
end
heartbeat()

