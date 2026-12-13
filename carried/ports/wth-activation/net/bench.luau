-- The timed play (run.py --bench): 60,000 frames, in each of which two players send four requests to start a run,
-- the server answers each, and the elapsed time goes to all. Each client's messages are made before the clock
-- starts: Blink's one buffer a player a frame, Rivet's values. `print` is silenced on both sides (run.py), and what
-- a client is sent is not read. Prints the time the loop took, in seconds, read with os.clock.
local players = world.players
local TYPES = { "Standard", "Practice" }
local NAMES = { "Tower1", "Hell", "Nowhere", "Tower1" }
local function blinkStart(invocation, typeIndex, name)
	local b = buffer.create(5 + #name)
	buffer.writeu8(b, 0, 2)
	buffer.writeu8(b, 1, invocation)
	buffer.writeu8(b, 2, typeIndex)
	buffer.writeu16(b, 3, #name)
	buffer.writestring(b, 5, name)
	return b
end
local remote = if SIDE == "blink"
	then world.ReplicatedStorage.WELCOME_TO_HELL_GAME_BLINK_RELIABLE_REMOTE
	else world.ReplicatedStorage.Remotes.StartTowerRun
local blinkFrame, rivetFrame = {}, {}
for i = 1, 4 do
	local name = NAMES[i]
	local part = blinkStart(i, (i - 1) % 2, name)
	table.insert(rivetFrame, { i, { TYPES[(i - 1) % 2 + 1] }, name })
	blinkFrame[i] = part
end
local size = 0
for _, p in blinkFrame do size += buffer.len(p) end
local joined, at = buffer.create(size), 0
for _, p in blinkFrame do buffer.copy(joined, at, p); at += buffer.len(p) end
local heartbeat = world.RunService.Heartbeat
local started = os.clock()
for frame = 1, 60000 do
	for _, player in players do
		if SIDE == "blink" then
			remote.OnServerEvent:Fire(player, joined, {})
		else
			for _, r in rivetFrame do remote.OnServerEvent:Fire(player, r[1], r[2], r[3]) end
		end
	end
	heartbeat:Fire()
	syncElapsedTime(frame / 60)
end
print(os.clock() - started)
