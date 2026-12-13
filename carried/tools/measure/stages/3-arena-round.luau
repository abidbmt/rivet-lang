-- How tools/measure.py drives stage 3's game (sketch/stages/3-arena-round/arena.rivet), after its stand-in
-- (tests/stage3/roblox.luau), its Luau and frames.luau. In the round the server's Luau and the client's are each
-- inside a function, as tests/stage3 plays them (`server_main`, `client_main`); in the crowd the server's Luau is
-- at the file's top with no client, so that this driver can call `spawnWave` and read the store. Only the game's
-- own functions and the stand-in are called; `count` alone reads how the game keeps its enemies.
--
-- What each player is sent: every message the server's remotes send is counted for each player it goes to, at the
-- moment it is sent, in bytes as the stand-in counts them (the networking map's model, reference/research/0046:
-- 9 a message, 9 a number, 13 a Vector3, a text's length and 6, 2 a bool, about 6.5 an instance, a table 2 and its
-- keys and values). One shortcut keeps the counting out of the crowd's frame times: a list of more than 1,000
-- values whose first value is a number or a Vector3, with nothing past its end, is counted as its length times
-- one key and that value, which the list's type ([int] or [Vector3]) makes exact. It counts what the server
-- sends, before the stand-in drops an unreliable message over 1,000 bytes, as Roblox would drop it (so the
-- round's play, which prints what arrived, prints less). Not Roblox's bytes on the wire: those are read in Studio
-- (tools/measure/README.md). What a client sends the server is counted the same way.
local _stage = {}
do
	local deliver = true             -- the crowd has no clients: its messages are counted and go nowhere
	local function size_of(v)
		if type(v) == "table" and not isInstance(v) then
			local n = #v
			local t = type(v[1])
			if n > 1000 and next(v, n) == nil and (t == "number" or t == "vector") then
				return 2 + n * (9 + bytes_of(v[1]))
			end
		end
		return bytes_of(v)
	end
	local function message(...)
		local size = 9
		for i = 1, select("#", ...) do size += size_of((select(i, ...))) end
		return size
	end

	-- Each player's bytes, in all and in the frame running; and the most one player was sent in one frame.
	local to_player, this_frame, most_in_frame = {}, {}, 0
	local function send(p, size)
		_measure.sent_counted(size)
		to_player[p] = (to_player[p] or 0) + size
		local f = (this_frame[p] or 0) + size
		this_frame[p] = f
		if f > most_in_frame then most_in_frame = f end
	end
	local function frame_starts()
		for p in this_frame do this_frame[p] = 0 end
	end
	function _measure.extra()
		local most, least, n = 0, math.huge, 0
		for _, b in to_player do
			n += 1
			most = math.max(most, b)
			least = math.min(least, b)
		end
		return { sent_players = n, sent_bytes_player_most = most, sent_bytes_player_least = if n > 0 then least else 0,
			sent_bytes_player_frame_most = most_in_frame }
	end

	local folder = serverServices.ReplicatedStorage.Remotes
	for _, server in folder do
		if not isInstance(server) or not server:IsA("BaseRemoteEvent") then continue end
		local to_all, to_one = server.FireAllClients, server.FireClient
		server.FireAllClients = function(self, ...)
			local size = message(...)
			for _, p in players do
				if p.Parent ~= nil then send(p, size) end
			end
			if deliver then return to_all(self, ...) end
		end
		server.FireClient = function(self, p, ...)
			if p.Parent ~= nil then send(p, message(...)) end
			if deliver then return to_one(self, p, ...) end
		end
		local event = server.OnServerEvent
		local fire = event.Fire
		event.Fire = function(self, player, ...)
			_measure.received_counted(message(...))
			return fire(self, player, ...)
		end
	end

	-- The round (tests/stage3/play.luau): a frame starts at each heartbeat fired.
	function _stage.round()
		local heartbeat = serverServices.RunService.Heartbeat
		local fire = heartbeat.Fire
		heartbeat.Fire = function(self, ...)
			_measure.tick()
			frame_starts()
			return fire(self, ...)
		end
	end

	-- How many enemies the game keeps: its store's list of ids (stage 1's pick for many entities, D).
	function _stage.count() return #ids_1 end

	local function frame(dt)
		clock += dt
		resume_deferred()
		serverServices.RunService.Heartbeat:Fire(dt)
		resume_deferred()
	end

	-- The crowd: four players join through Players, standing where the round's play and the bench put them, their
	-- `TakeDamage` quiet; the lobby ends and the game's `stepRound` starts the first wave; then `spawnWave` fills
	-- it to `n`. Enemies start on the ring 40 studs around the shop, chase a player, bite and die when they reach
	-- them, and are cleared; each frame tops the wave back up, so the field stays full and moving.
	function _stage.crowd(n)
		deliver = false
		local at = { vector.create(0, 0, 5), vector.create(20, 0, 0), vector.create(-10, 0, -10), vector.create(5, 0, -20) }
		for id = 1, 4 do
			local p = newPlayer(`P{id}`, id, at[id])
			p.Character.Humanoid.TakeDamage = function(self, amount)
				self.Health = math.max(0, self.Health - amount)
			end
			table.insert(players, p)
			p.Parent = Players
			Players.PlayerAdded:Fire(p)
		end
		resume_deferred()
		clock = 10
		frame(0)
		local missing = n - _stage.count()
		if missing > 0 then spawnWave(missing) end
	end

	-- A frame of the crowd: the wave topped back up to `n` by `spawnWave`, then the heartbeat as play.luau runs it.
	function _stage.frame(n, dt)
		frame_starts()
		local missing = n - _stage.count()
		if missing > 0 then spawnWave(missing) end
		frame(dt)
	end
end
