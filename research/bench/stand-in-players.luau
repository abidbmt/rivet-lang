-- STAND-IN for Roblox's players and remotes, off Roblox and on it, for research/bench/synced.luau.
-- A Luau execution task has no players, so the players here are tables and the remotes are
-- Roblox's own in shape only: what a server fires is counted and weighed, and goes nowhere; what a
-- player's client sends is played by the bench. Players, ReplicatedStorage and RunService are the
-- stand-in's, so a library's sends and frames are the bench's to drive; every other service is the
-- game's own. RunService.Heartbeat fires only when the bench fires it.
-- Players are Instances to `typeof`, which this file wraps for every library in the bundle, on
-- Roblox too: a call to it costs a function call more there, alike for each library. task.defer
-- is the stand-in's too, so the end of a moment runs in the bench's own time, with no frame.
-- Sends are weighed by the model of PysephWasntAvailable/RemotePacketSizeCounter (MIT, Copyright
-- (c) 2023 PysephRBX), as bench/targets/snapshot/remote-stand-in.luau ports it: 9 bytes a call (14
-- from a client), and each value by its kind; on Roblox a buffer of 100 bytes or more is weighed as
-- zstd packs it.
local rivet_bench = {
	weighing = false, -- when on, every send is weighed and kept; when off, only counted
	calls = 0, -- sends to clients, counted always
	tally = {}, -- [player] = { calls, bytes }, while weighing
	kept = {}, -- [player] = { { remote name, values } }, while weighing
	cast = { calls = 0, bytes = 0 }, -- what clients sent, while weighing
	remotes = {}, -- [name] = the stand-in remote
}
local rivet_bench_typeof = typeof
local rivet_bench_roblox_instance = Instance
local rivet_bench_game = game

do
	local function vlq(start: number, length: number): number
		return math.max(math.ceil(math.log(length + start, 128)), start)
	end
	-- A userdata here is Blink's own stand-in for nil (`newproxy()`), weighed as nil.
	local fixed = { ["nil"] = 0, userdata = 0, boolean = 1, number = 8, Vector3 = 12, vector = 12, EnumItem = 4 }
	local function size(value: any, seen: { [any]: boolean }): number
		local kind = rivet_bench_typeof(value)
		if fixed[kind] then
			return fixed[kind]
		elseif kind == "string" then
			return vlq(1, #value) + #value
		elseif kind == "buffer" then
			local raw = vlq(1, buffer.len(value)) + buffer.len(value)
			if buffer.len(value) < 100 or __standin then
				return raw
			end
			local packed = rivet_bench_game:GetService("EncodingService"):CompressBuffer(value, Enum.CompressionAlgorithm.Zstd, 0)
			return vlq(1, buffer.len(packed)) + buffer.len(packed)
		elseif kind == "table" then
			if seen[value] then
				return 0
			end
			seen[value] = true
			local total, keys = 0, 1
			local array = value[1] ~= nil
			for key, item in value do
				keys += 1
				if not array then
					total += size(key, seen) + 1
				end
				total += size(item, seen) + 1
			end
			return vlq(1, keys) + total
		end
		error(`the stand-in cannot weigh a {kind}`)
	end
	-- The bytes of one remote call carrying these values.
	function rivet_bench.weigh(from_client: boolean, ...): number
		local total, seen = 9 + (if from_client then 5 else 0), {}
		for i = 1, select("#", ...) do
			total += size((select(i, ...)), seen) + 1
		end
		return total
	end
end

local function rivet_bench_signal()
	local handlers = {}
	local signal = { handlers = handlers }
	function signal.Connect(_, f)
		table.insert(handlers, f)
		local connection = { Connected = true }
		function connection.Disconnect(c)
			c.Connected = false
			local i = table.find(handlers, f)
			if i then
				table.remove(handlers, i)
			end
		end
		connection.disconnect = connection.Disconnect -- Roblox's old lower-case names, which its own scripts still use
		return connection
	end
	signal.connect = signal.Connect
	function signal.Once(self, f)
		local connection
		connection = self:Connect(function(...)
			connection:Disconnect()
			f(...)
		end)
		return connection
	end
	function signal.Fire(_, ...)
		for _, f in table.clone(handlers) do
			f(...)
		end
	end
	return signal
end

-- Children by parent, for the stand-in's own objects and anything they are parented to.
local rivet_bench_children = setmetatable({}, { __mode = "k" })
local function rivet_bench_child_of(parent: any, name: string)
	local children = rivet_bench_children[parent]
	return children and children[name]
end

local rivet_bench_storage = { Name = "ReplicatedStorage", ClassName = "ReplicatedStorage" }
local rivet_bench_players_list = {}
local rivet_bench_players = {
	Name = "Players",
	ClassName = "Players",
	PlayerAdded = rivet_bench_signal(),
	PlayerRemoving = rivet_bench_signal(),
	LocalPlayer = nil,
}
function rivet_bench_players.GetPlayers()
	return table.clone(rivet_bench_players_list)
end
function rivet_bench_players.GetPlayerFromCharacter(_, character)
	for _, player in rivet_bench_players_list do
		if player.Character == character then
			return player
		end
	end
	return nil
end

local rivet_bench_player_meta = { __type = "Instance" }
local rivet_bench_remote_meta
local rivet_bench_player_methods = {}
rivet_bench_player_meta.__index = rivet_bench_player_methods
rivet_bench_player_meta.__tostring = function(p)
	return p.Name
end
function rivet_bench_player_methods.IsA(_, class: string)
	return class == "Player" or class == "Instance"
end
function rivet_bench_player_methods.IsDescendantOf(p, other)
	return other == rivet_bench_players and table.find(rivet_bench_players_list, p) ~= nil
end
function rivet_bench_player_methods.GetFullName(p)
	return "Players." .. p.Name
end

local function typeof(value: any): string
	local meta = rivet_bench_typeof(value) == "table" and getmetatable(value)
	if meta == rivet_bench_player_meta or meta == rivet_bench_remote_meta then
		return "Instance"
	end
	return rivet_bench_typeof(value)
end

-- What the server fires: counted, and weighed per player while weighing.
local function rivet_bench_send(remote, player, ...)
	rivet_bench.calls += 1
	if not rivet_bench.weighing then
		return
	end
	local tally = rivet_bench.tally[player]
	if not tally then
		tally = { calls = 0, bytes = 0 }
		rivet_bench.tally[player] = tally
	end
	tally.calls += 1
	tally.bytes += rivet_bench.weigh(false, ...)
	local kept = rivet_bench.kept[player]
	if not kept then
		kept = {}
		rivet_bench.kept[player] = kept
	end
	table.insert(kept, { remote.Name, table.pack(...) })
end

-- The stand-in's own objects: remotes and folders. Setting Parent files the object under its parent,
-- and a remote by its name, for the bench to find.
local rivet_bench_object_meta = {
	__type = "Instance",
	__index = function(self, key)
		if key == "Parent" then
			return nil
		end
		return rivet_bench_child_of(self, key) or error(`{key} is not a valid member of {rawget(self, "Name")}`, 2)
	end,
	__newindex = function(self, key, value)
		if key == "Parent" and value ~= nil then
			local children = rivet_bench_children[value]
			if not children then
				children = {}
				rivet_bench_children[value] = children
			end
			children[rawget(self, "Name")] = self
			if rawget(self, "ClassName") ~= "Folder" then
				rivet_bench.remotes[rawget(self, "Name")] = self
			end
		end
		rawset(self, key, value)
	end,
}
rivet_bench_remote_meta = rivet_bench_object_meta

-- A Folder is the stand-in's, to hold remotes, unless the bench asks for Roblox's own
-- (rivet_bench.real_folders), for a library that parents real Instances to its folder.
local function rivet_bench_new(class: string)
	if class == "Folder" and rivet_bench.real_folders then
		return rivet_bench_roblox_instance.new(class)
	end
	if class ~= "RemoteEvent" and class ~= "UnreliableRemoteEvent" and class ~= "RemoteFunction" and class ~= "Folder" then
		return rivet_bench_roblox_instance.new(class)
	end
	local object = { Name = class, ClassName = class, attributes = {} }
	if class == "RemoteEvent" or class == "UnreliableRemoteEvent" then
		object.OnServerEvent = rivet_bench_signal()
		object.OnClientEvent = rivet_bench_signal()
		function object.FireClient(self, player, ...)
			rivet_bench_send(self, player, ...)
		end
		function object.FireAllClients(self, ...)
			for _, player in rivet_bench_players_list do
				rivet_bench_send(self, player, ...)
			end
		end
	end
	function object.IsA(self, name: string)
		return self.ClassName == name or name == "Instance"
	end
	function object.SetAttribute(self, name: string, value: any)
		self.attributes[name] = value
	end
	function object.GetAttribute(self, name: string)
		return self.attributes[name]
	end
	function object.FindFirstChild(self, name: string)
		return rivet_bench_child_of(self, name)
	end
	function object.WaitForChild(self, name: string)
		return rivet_bench_child_of(self, name) or error(`the stand-in has no {name} in {self.Name}`)
	end
	function object.GetChildren(self)
		local list = {}
		for _, child in rivet_bench_children[self] or {} do
			table.insert(list, child)
		end
		return list
	end
	object.ChildAdded = rivet_bench_signal()
	function object.Destroy() end
	return setmetatable(object, rivet_bench_object_meta)
end
local Instance = { new = rivet_bench_new }

function rivet_bench_storage.FindFirstChild(self, name: string)
	return rivet_bench_child_of(self, name)
end
function rivet_bench_storage.WaitForChild(self, name: string)
	return rivet_bench_child_of(self, name) or error(`the stand-in has no {name} in ReplicatedStorage`)
end
function rivet_bench_storage.GetChildren(self)
	local list = {}
	for _, child in rivet_bench_children[self] or {} do
		table.insert(list, child)
	end
	return list
end
setmetatable(rivet_bench_storage, {
	__index = function(self, key)
		return rivet_bench_child_of(self, key) or error(`{key} is not a valid member of ReplicatedStorage`, 2)
	end,
})
-- Puts something under ReplicatedStorage, as Rojo would have it, for a library that looks there.
function rivet_bench.adopt(name: string, object: any)
	local children = rivet_bench_children[rivet_bench_storage] or {}
	rivet_bench_children[rivet_bench_storage] = children
	children[name] = object
end

-- A server, and running; frames pass when the bench fires Heartbeat.
local rivet_bench_run_service = setmetatable({
	Heartbeat = rivet_bench_signal(),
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
}, { __index = rivet_bench_game:GetService("RunService") })

-- Off Roblox, tags as a server keeps them, for a library that watches a tag.
local rivet_bench_collection = nil
if __standin then
	local tagged = {}
	local added, removed = {}, {}
	local function on(list, tag)
		list[tag] = list[tag] or rivet_bench_signal()
		return list[tag]
	end
	rivet_bench_collection = {
		AddTag = function(_, instance, tag)
			tagged[tag] = tagged[tag] or {}
			if not tagged[tag][instance] then
				tagged[tag][instance] = true
				on(added, tag):Fire(instance)
			end
		end,
		RemoveTag = function(_, instance, tag)
			if tagged[tag] and tagged[tag][instance] then
				tagged[tag][instance] = nil
				on(removed, tag):Fire(instance)
			end
		end,
		HasTag = function(_, instance, tag)
			return tagged[tag] ~= nil and tagged[tag][instance] == true
		end,
		GetTagged = function(_, tag)
			local list = {}
			for instance in tagged[tag] or {} do
				table.insert(list, instance)
			end
			return list
		end,
		GetInstanceAddedSignal = function(_, tag)
			return on(added, tag)
		end,
		GetInstanceRemovedSignal = function(_, tag)
			return on(removed, tag)
		end,
	}
end

local game = setmetatable({
	GetService = function(_, name: string)
		if name == "CollectionService" and rivet_bench_collection then
			return rivet_bench_collection
		elseif name == "ReplicatedStorage" then
			return rivet_bench_storage
		elseif name == "Players" then
			return rivet_bench_players
		elseif name == "RunService" then
			return rivet_bench_run_service
		end
		return rivet_bench_game:GetService(name)
	end,
}, {
	__index = function(_, key: string)
		if key == "ReplicatedStorage" then
			return rivet_bench_storage
		elseif key == "Players" then
			return rivet_bench_players
		end
		local value = rivet_bench_game[key]
		if type(value) == "function" then
			return function(_, ...)
				return value(rivet_bench_game, ...)
			end
		end
		return value
	end,
})

-- task.defer is the bench's: what a library defers waits until the bench runs it at the end of the
-- moment, with no frame passing, on Roblox as off it. The rest of `task` is the engine's.
local rivet_bench_task = task
local rivet_bench_deferred = {}
local task = setmetatable({
	defer = function(f, ...)
		local thread = if type(f) == "thread" then f else coroutine.create(f)
		table.insert(rivet_bench_deferred, { thread, table.pack(...) })
		return thread
	end,
}, { __index = rivet_bench_task })
-- Runs what was deferred, and what that defers, 80 deep at most, as Roblox allows.
function rivet_bench.drain()
	local depth = 0
	while #rivet_bench_deferred > 0 do
		depth += 1
		if depth > 80 then
			error("deferred work nested more than 80 deep")
		end
		local batch = rivet_bench_deferred
		rivet_bench_deferred = {}
		for _, d in batch do
			rivet_bench_task.spawn(d[1], table.unpack(d[2], 1, d[2].n))
		end
	end
end

-- A player joins: they are in Players, then PlayerAdded fires.
function rivet_bench.join(name: string, id: number)
	local player = setmetatable({ Name = name, DisplayName = name, UserId = id }, rivet_bench_player_meta)
	table.insert(rivet_bench_players_list, player)
	rivet_bench_players.PlayerAdded:Fire(player)
	return player
end

-- A player's client sends on a remote, by its name: weighed while weighing, then the server's
-- handlers run with the player first.
function rivet_bench.fire_server(name: string, player: any, ...)
	local remote = rivet_bench.remotes[name] or error(`the stand-in has no remote {name}`)
	if rivet_bench.weighing then
		rivet_bench.cast.calls += 1
		rivet_bench.cast.bytes += rivet_bench.weigh(true, ...)
	end
	remote.OnServerEvent:Fire(player, ...)
end

-- A player's client invokes a RemoteFunction; the answer is a send to that player.
function rivet_bench.invoke_server(name: string, player: any, ...)
	local remote = rivet_bench.remotes[name] or error(`the stand-in has no remote {name}`)
	if rivet_bench.weighing then
		rivet_bench.cast.calls += 1
		rivet_bench.cast.bytes += rivet_bench.weigh(true, ...)
	end
	local answer = table.pack(remote.OnServerInvoke(player, ...))
	rivet_bench_send(remote, player, table.unpack(answer, 1, answer.n))
	return table.unpack(answer, 1, answer.n)
end

-- A frame: RunService.Heartbeat fires, with a sixtieth of a second unless told otherwise.
function rivet_bench.heartbeat(dt: number?)
	rivet_bench_run_service.Heartbeat:Fire(dt or 1 / 60)
end

-- Starts weighing afresh, or stops.
function rivet_bench.weigh_from_now(on: boolean)
	rivet_bench.weighing = on
	rivet_bench.tally = {}
	rivet_bench.kept = {}
	rivet_bench.cast = { calls = 0, bytes = 0 }
end
