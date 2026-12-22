-- STAND-IN for Roblox's players and their characters, off Roblox and on it, for
-- research/bench/lives.luau. A Luau execution task has no players, so the players here are tables;
-- their characters are Roblox's own Models on Roblox (the stand-in's off it): a Humanoid, a
-- HumanoidRootPart holding a BindableEvent named Hit, which plays a touch, since a task's server
-- steps no physics, and a Head.
-- A life goes as Roblox's server takes it, in the order the engine emulator in the collection
-- measured on Roblox 0.747 (Anime-Vanguards/roblox-engine-emulator, docs/engine.md, "Characters
-- and tools" and "Players leaving"): a spawn fires CharacterRemoving with the old character, takes
-- it out of the Workspace, sets Character, fires CharacterAdded, then puts the new one in the
-- Workspace; a leave fires CharacterRemoving, takes the character out, sets Character to nil, then
-- fires PlayerRemoving. The old character is destroyed right after its removal, as Roblox's
-- PlayerCharacterDestroyBehavior does by default since 2026-11-11 (platform/log.md), and a player
-- who left five seconds on; anvil_bench.DESTROY_LATER destroys the character a frame on instead.
-- A death is the Humanoid's Health set to 0, then HealthChanged and Died fired, off Roblox only:
-- a Humanoid never dies in a Luau execution task (lives.luau asks one first).
-- The players' signals fire deferred, as the test place's SignalBehavior is: a handler runs when
-- the bench lets deferred work run (anvil_bench.settle), which on Roblox lets the engine run its
-- own deferred events too. RunService.Heartbeat fires only when the bench runs a frame.
-- The clock is the bench's, on Roblox as off it: task.delay, task.wait and wait resume when the
-- bench passes time, so a second of a life costs no real second.
-- Players, RunService and task are the bench's for every library in the bundle; every other
-- service is the game's own, and so is `game`. Players and their connections are Instances and
-- RBXScriptConnections to `typeof`, which this file wraps, on Roblox too: a call to it costs a
-- function call more there, alike for every library.
local anvil_bench = {
	RESPAWN_TIME = 3, -- the test place's Players.RespawnTime
	lives = {}, -- [character] = its life: { n, state, alive = runs while alive, after = { [state] = runs } }
	count = 0, -- lives so far
}
local anvil_bench_typeof = typeof
local anvil_bench_game = game
local anvil_bench_real_task = task
local anvil_bench_real_instance = Instance

-- The bench's clock and its deferred work.
local anvil_bench_now = 0
local anvil_bench_deferred = {}
local anvil_bench_timers = {}

local function anvil_bench_resume(thread, ...)
	if coroutine.status(thread) == "suspended" then
		anvil_bench_real_task.spawn(thread, ...)
	end
end

local task = setmetatable({
	defer = function(f, ...)
		local thread = if type(f) == "thread" then f else coroutine.create(f)
		table.insert(anvil_bench_deferred, { thread, table.pack(...) })
		return thread
	end,
	delay = function(seconds, f, ...)
		local thread = if type(f) == "thread" then f else coroutine.create(f)
		table.insert(anvil_bench_timers, { anvil_bench_now + (seconds or 0), thread, table.pack(...) })
		return thread
	end,
	wait = function(seconds)
		local from = anvil_bench_now
		table.insert(anvil_bench_timers, { anvil_bench_now + (seconds or 0), coroutine.running(), nil, from })
		return coroutine.yield()
	end,
	cancel = function(thread)
		for i, t in anvil_bench_timers do
			if t[2] == thread then
				table.remove(anvil_bench_timers, i)
				break
			end
		end
		anvil_bench_real_task.cancel(thread)
	end,
}, { __index = anvil_bench_real_task })
local function wait(seconds)
	local passed = task.wait(seconds)
	return passed, anvil_bench_now
end
local function delay(seconds, f)
	task.delay(seconds, f)
end

local anvil_bench_connection_meta = { __type = "RBXScriptConnection" }
anvil_bench_connection_meta.__index = anvil_bench_connection_meta
function anvil_bench_connection_meta.Disconnect(c)
	if c.Connected then
		c.Connected = false
		local list = c.signal.handlers
		local i = table.find(list, c)
		if i then
			table.remove(list, i)
		end
	end
end
anvil_bench_connection_meta.disconnect = anvil_bench_connection_meta.Disconnect -- Roblox's old lower-case name
-- Roblox's `type` calls a real connection "userdata"; this one is a table, and a library that warns
-- of a table with no Destroy (Nevermore's Maid) finds one.
anvil_bench_connection_meta.Destroy = anvil_bench_connection_meta.Disconnect

local anvil_bench_signal_meta = { __type = "RBXScriptSignal" }
anvil_bench_signal_meta.__index = anvil_bench_signal_meta
function anvil_bench_signal_meta.Connect(signal, f)
	local c = setmetatable({ Connected = true, f = f, signal = signal }, anvil_bench_connection_meta)
	table.insert(signal.handlers, c)
	return c
end
anvil_bench_signal_meta.connect = anvil_bench_signal_meta.Connect
function anvil_bench_signal_meta.Once(signal, f)
	local c
	c = signal:Connect(function(...)
		c:Disconnect()
		f(...)
	end)
	return c
end
function anvil_bench_signal_meta.Wait(signal)
	local thread = coroutine.running()
	signal:Once(function(...)
		anvil_bench_resume(thread, ...)
	end)
	return coroutine.yield()
end
-- Deferred: each handler connected now runs when the bench settles, if it is still connected.
function anvil_bench_signal_meta.Fire(signal, ...)
	for _, c in table.clone(signal.handlers) do
		table.insert(anvil_bench_deferred, { c, table.pack(...) })
	end
end
-- At once, for RunService's frames.
function anvil_bench_signal_meta.FireNow(signal, ...)
	for _, c in table.clone(signal.handlers) do
		if c.Connected then
			c.f(...)
		end
	end
end
local function anvil_bench_signal()
	return setmetatable({ handlers = {} }, anvil_bench_signal_meta)
end

-- Runs what was deferred, and what that defers, then on Roblox lets the engine run its own
-- deferred events, until twice in a row nothing is left. Roblox lets deferred work nest 80 deep
-- within a frame, so the bench lets a real frame pass now and then (anvil_bench.breathe).
anvil_bench.depth = 0
local function anvil_bench_drain()
	while #anvil_bench_deferred > 0 do
		local batch = anvil_bench_deferred
		anvil_bench_deferred = {}
		for _, d in batch do
			local what = d[1]
			if type(what) == "thread" then
				anvil_bench_resume(what, table.unpack(d[2], 1, d[2].n))
			elseif what.Connected then
				anvil_bench_real_task.spawn(what.f, table.unpack(d[2], 1, d[2].n))
			end
		end
	end
end
function anvil_bench.settle()
	anvil_bench_drain()
	if __standin then
		return
	end
	local idle = 0
	while idle < 2 do
		if anvil_bench.depth >= 75 then
			anvil_bench_real_task.wait()
			anvil_bench.depth = 0
		end
		anvil_bench_real_task.defer(coroutine.running())
		coroutine.yield()
		anvil_bench.depth += 1
		if #anvil_bench_deferred > 0 then
			anvil_bench_drain()
			idle = 0
		else
			idle += 1
		end
	end
end
-- On Roblox, a real frame passes once deferred work has nested 60 deep, or when asked.
function anvil_bench.breathe(now: boolean?)
	if not __standin and (now or anvil_bench.depth >= 60) then
		anvil_bench_real_task.wait()
		anvil_bench.depth = 0
	end
end

-- Moves the clock on, running each timer as it comes due, in order.
local function anvil_bench_advance(to: number)
	while true do
		local best, at = nil, math.huge
		for i, t in anvil_bench_timers do
			if t[1] < at then
				best, at = i, t[1]
			end
		end
		if not best or at > to then
			break
		end
		local t = table.remove(anvil_bench_timers, best)
		anvil_bench_now = math.max(anvil_bench_now, t[1])
		if t[4] then
			anvil_bench_resume(t[2], anvil_bench_now - t[4])
		else
			anvil_bench_resume(t[2], table.unpack(t[3], 1, t[3].n))
		end
		anvil_bench.settle()
	end
	anvil_bench_now = math.max(anvil_bench_now, to)
end

-- What is the bench's own to `typeof`.
local anvil_bench_player_meta = { __type = "Instance" }
local function typeof(value: any): string
	local meta = anvil_bench_typeof(value) == "table" and getmetatable(value)
	if meta == anvil_bench_player_meta then
		return "Instance"
	elseif meta == anvil_bench_connection_meta then
		return "RBXScriptConnection"
	elseif meta == anvil_bench_signal_meta then
		return "RBXScriptSignal"
	end
	return anvil_bench_typeof(value)
end

-- RunService: a server, running; frames pass when the bench runs one.
local anvil_bench_run_service = setmetatable({
	Heartbeat = anvil_bench_signal(),
	IsServer = function()
		return true
	end,
	IsClient = function()
		return false
	end,
	IsRunning = function()
		return true
	end,
	IsStudio = function()
		return false
	end,
}, { __index = anvil_bench_game:GetService("RunService") })

-- Players, and each player.
local anvil_bench_players_list = {}
local anvil_bench_players = {
	Name = "Players",
	ClassName = "Players",
	PlayerAdded = anvil_bench_signal(),
	PlayerRemoving = anvil_bench_signal(),
	RespawnTime = anvil_bench.RESPAWN_TIME,
	CharacterAutoLoads = true,
	LocalPlayer = nil,
}
function anvil_bench_players.GetPlayers()
	return table.clone(anvil_bench_players_list)
end
function anvil_bench_players.GetPlayerFromCharacter(_, character)
	for _, player in anvil_bench_players_list do
		if player.Character == character then
			return player
		end
	end
	return nil
end

local anvil_bench_player_data = setmetatable({}, { __mode = "k" })
local anvil_bench_player_methods = {}
anvil_bench_player_meta.__index = function(player, key)
	local method = anvil_bench_player_methods[key]
	if method then
		return method
	end
	local data = anvil_bench_player_data[player]
	local value = data.fields[key]
	if value ~= nil or key == "Parent" or key == "Character" then
		return value
	end
	local signal = data.signals[key]
	if signal then
		return signal
	end
	error(`{key} is not a valid member of Player "{data.fields.Name}"`, 2)
end
anvil_bench_player_meta.__newindex = function(player, key, value)
	local data = anvil_bench_player_data[player]
	if data.fields[key] == value then
		return
	end
	data.fields[key] = value
	local changed = data.changed[key]
	if changed then
		changed:Fire()
	end
	data.signals.Changed:Fire(key)
end
anvil_bench_player_meta.__tostring = function(player)
	return anvil_bench_player_data[player].fields.Name
end
function anvil_bench_player_methods.IsA(_, class: string)
	return class == "Player" or class == "Instance"
end
function anvil_bench_player_methods.IsDescendantOf(player, other)
	return player.Parent ~= nil and (other == anvil_bench_players or other == anvil_bench_game or other == __bench_game)
end
function anvil_bench_player_methods.GetFullName(player)
	return "Players." .. player.Name
end
function anvil_bench_player_methods.GetPropertyChangedSignal(player, name: string)
	local changed = anvil_bench_player_data[player].changed
	changed[name] = changed[name] or anvil_bench_signal()
	return changed[name]
end
function anvil_bench_player_methods.GetAttribute(player, name: string)
	return anvil_bench_player_data[player].attributes[name]
end
function anvil_bench_player_methods.SetAttribute(player, name: string, value: any)
	anvil_bench_player_data[player].attributes[name] = value
end
function anvil_bench_player_methods.FindFirstChild()
	return nil
end
function anvil_bench_player_methods.LoadCharacter(player)
	anvil_bench.spawn(player)
end
anvil_bench_player_methods.LoadCharacterAsync = anvil_bench_player_methods.LoadCharacter
function anvil_bench_player_methods.Destroy(player)
	local data = anvil_bench_player_data[player]
	if data.destroyed then
		return
	end
	data.destroyed = true
	data.signals.Destroying:Fire()
	anvil_bench.settle()
	for _, signal in data.signals do
		table.clear(signal.handlers)
	end
end

local anvil_bench_template = nil
local function anvil_bench_character_template()
	if anvil_bench_template then
		return anvil_bench_template
	end
	local new = if __standin then Instance.new else anvil_bench_real_instance.new
	local model = new("Model")
	model.Name = "Character"
	local humanoid = new("Humanoid")
	if __standin then
		humanoid.Health = 100 -- the stand-in has no defaults
		humanoid.MaxHealth = 100
	end
	humanoid.Parent = model
	local root = new("Part")
	root.Name = "HumanoidRootPart"
	root.Anchored = true
	root.Parent = model
	local hit = new("BindableEvent")
	hit.Name = "Hit"
	hit.Parent = root
	local head = new("Part")
	head.Name = "Head"
	head.Anchored = true
	head.Parent = model
	model.PrimaryPart = root
	anvil_bench_template = model
	return model
end

-- A player joins: they are in Players, then PlayerAdded fires.
function anvil_bench.join(name: string, id: number)
	local player = setmetatable({}, anvil_bench_player_meta)
	anvil_bench_player_data[player] = {
		fields = { Name = name, DisplayName = name, UserId = id, ClassName = "Player", Parent = anvil_bench_players },
		signals = {
			CharacterAdded = anvil_bench_signal(),
			CharacterRemoving = anvil_bench_signal(),
			CharacterAppearanceLoaded = anvil_bench_signal(),
			Destroying = anvil_bench_signal(),
			AncestryChanged = anvil_bench_signal(),
			Changed = anvil_bench_signal(),
		},
		changed = {},
		attributes = {},
	}
	table.insert(anvil_bench_players_list, player)
	anvil_bench_players.PlayerAdded:Fire(player)
	return player
end

local function anvil_bench_remove(player, character)
	local life = anvil_bench.lives[character]
	player.CharacterRemoving:Fire(character)
	if life and life.state == "alive" then
		life.state = "replaced"
	elseif life and life.state == "dead" then
		life.state = "removed after death"
	end
	character.Parent = nil
	anvil_bench.destroy(character)
end

-- A removed character is destroyed in the same moment, or with anvil_bench.DESTROY_LATER a frame
-- on, after the handlers its removal fired have run: Roblox's post says "right after
-- CharacterRemoving handlers run", which a bench without a real player can't time closer.
function anvil_bench.destroy(character)
	if anvil_bench.DESTROY_LATER then
		task.delay(0, function()
			character:Destroy()
		end)
	else
		character:Destroy()
	end
end

-- A spawn, or a respawn: the old character goes, a new one comes.
function anvil_bench.spawn(player)
	local old = player.Character
	if old then
		anvil_bench_remove(player, old)
	end
	local character = anvil_bench_character_template():Clone()
	character.Name = player.Name
	anvil_bench.count += 1
	anvil_bench.lives[character] = { n = anvil_bench.count, state = "alive", alive = 0, after = {} }
	local data = anvil_bench_player_data[player]
	data.fields.Character = character
	player.CharacterAdded:Fire(character)
	if data.changed.Character then
		data.changed.Character:Fire()
	end
	data.signals.Changed:Fire("Character")
	character.Parent = workspace
	return character
end

-- A death, off Roblox: Health to 0, then HealthChanged and Died.
function anvil_bench.die(player)
	local character = player.Character
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	anvil_bench.lives[character].state = "dead"
	humanoid.Health = 0
	humanoid.HealthChanged:Fire(0)
	humanoid.Died:Fire()
end

-- A leave: the character goes, then the player; the player is destroyed five seconds on.
function anvil_bench.leave(player)
	local character = player.Character
	if character then
		local life = anvil_bench.lives[character]
		player.CharacterRemoving:Fire(character)
		if life and life.state == "alive" then
			life.state = "left"
		end
		character.Parent = nil
		player.Character = nil
		anvil_bench.destroy(character)
	end
	anvil_bench_players.PlayerRemoving:Fire(player)
	table.remove(anvil_bench_players_list, table.find(anvil_bench_players_list, player))
	player.Parent = nil
	anvil_bench_player_data[player].signals.AncestryChanged:Fire(player, nil)
	task.delay(5, function()
		player:Destroy()
	end)
end

-- A touch on the character's root, played by its Hit event.
function anvil_bench.touch(character)
	local root = character:FindFirstChild("HumanoidRootPart")
	local hit = root and root:FindFirstChild("Hit")
	if hit then
		hit:Fire()
	end
end

-- One frame: a sixtieth of a second passes, then Heartbeat fires.
function anvil_bench.frame()
	anvil_bench.breathe()
	anvil_bench.settle()
	anvil_bench_advance(anvil_bench_now + 1 / 60)
	anvil_bench_run_service.Heartbeat:FireNow(1 / 60)
	anvil_bench.settle()
end

-- Time passes, frame by frame.
function anvil_bench.pass(seconds: number)
	for _ = 1, math.round(seconds * 60) do
		anvil_bench.frame()
	end
end

-- Time passes with no frame: timers alone.
function anvil_bench.wait(seconds: number)
	anvil_bench.settle()
	anvil_bench_advance(anvil_bench_now + seconds)
	anvil_bench.settle()
end

-- The life a character is, and a run of its work, counted by where the life is now.
function anvil_bench.life_of(character)
	return anvil_bench.lives[character]
end
function anvil_bench.ran(life)
	if life.state == "alive" then
		life.alive += 1
	else
		life.after[life.state] = (life.after[life.state] or 0) + 1
	end
end

-- Handlers on Heartbeat now.
function anvil_bench.heartbeat_handlers(): number
	return #anvil_bench_run_service.Heartbeat.handlers
end

-- A new server, for the next library: no players, no handlers, no timers, the clock at 0.
function anvil_bench.fresh()
	anvil_bench.settle()
	for _, t in anvil_bench_timers do
		if coroutine.status(t[2]) == "suspended" then
			pcall(anvil_bench_real_task.cancel, t[2])
		end
	end
	anvil_bench_timers = {}
	anvil_bench_deferred = {}
	anvil_bench_now = 0
	for character in anvil_bench.lives do
		pcall(character.Destroy, character)
	end
	anvil_bench.lives = {}
	anvil_bench.count = 0
	table.clear(anvil_bench_players_list)
	table.clear(anvil_bench_players.PlayerAdded.handlers)
	table.clear(anvil_bench_players.PlayerRemoving.handlers)
	table.clear(anvil_bench_run_service.Heartbeat.handlers)
end

-- The services the libraries ask for: research/bench/lives.sh builds each library's modules with
-- bundle.py's --game, which sends their `game:GetService` calls here, and leaves `game` itself
-- Roblox's own, so `x:IsDescendantOf(game)` asks the real tree.
__bench_game = {
	GetService = function(_, name: string)
		if name == "Players" then
			return anvil_bench_players
		elseif name == "RunService" then
			return anvil_bench_run_service
		end
		return anvil_bench_game:GetService(name)
	end,
	FindService = function(_, name: string)
		if name == "Players" then
			return anvil_bench_players
		elseif name == "RunService" then
			return anvil_bench_run_service
		end
		return anvil_bench_game:FindService(name)
	end,
}
