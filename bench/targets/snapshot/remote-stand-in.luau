-- STAND-IN, off Roblox and on it. A Luau execution task has no players, so remotes here are
-- Roblox's own in shape only: FireClient runs the client's handlers at once, and FireServer the
-- server's, with the player first. Off Roblox they get the very values sent. On Roblox the values
-- go through a BindableFunction, so Roblox copies them as it does between scripts: part of what
-- a remote costs Roblox, in C++, but not its packing or sending, which no form here is timed with.
-- The first value sent each way is weighed as Roblox sends it, as a show (server to client) or a
-- cast (client to server), by the model of PysephWasntAvailable/RemotePacketSizeCounter (MIT, Copyright (c) 2023
-- PysephRBX), ported here: on Roblox a buffer of 100 bytes or more is weighed as zstd packs it.
local rivet_bench_weighed: { [string]: boolean } = {}
local rivet_bench_weigh
do
	local function vlq(start: number, length: number): number
		return math.max(math.ceil(math.log(length + start, 128)), start)
	end
	local fixed = { ["nil"] = 0, boolean = 1, number = 8, Vector3 = 12, vector = 12, EnumItem = 4 }
	local function size(value: any, seen: { [any]: boolean }): (number, number)
		local kind = typeof(value)
		if fixed[kind] then
			return fixed[kind], fixed[kind]
		elseif kind == "string" then
			return vlq(1, #value) + #value, vlq(1, #value) + #value
		elseif kind == "buffer" then
			local raw = vlq(1, buffer.len(value)) + buffer.len(value)
			local ok, packed = pcall(function()
				local service = (game :: any):GetService("EncodingService")
				return service:CompressBuffer(value, (Enum :: any).CompressionAlgorithm.Zstd, 0)
			end)
			if buffer.len(value) < 100 or not ok then
				return raw, raw
			end
			return vlq(1, buffer.len(packed)) + buffer.len(packed), raw
		elseif kind == "table" then
			if seen[value] then
				return 0, 0
			end
			seen[value] = true
			local total, raw, keys = 0, 0, 1
			local array = value[1] ~= nil
			for key, item in value do
				keys += 1
				if not array then
					local a, b = size(key, seen)
					total += a + 1
					raw += b + 1
				end
				local a, b = size(item, seen)
				total += a + 1
				raw += b + 1
			end
			return vlq(1, keys) + total, vlq(1, keys) + raw
		end
		error(`the stand-in cannot weigh a {kind}`)
	end
	function rivet_bench_weigh(from_client: boolean, ...)
		local name = if from_client then "cast" else "show"
		if rivet_bench_weighed[name] then
			return
		end
		rivet_bench_weighed[name] = true
		local total, raw, seen = 9 + (if from_client then 5 else 0), 9 + (if from_client then 5 else 0), {}
		for i = 1, select("#", ...) do
			local a, b = size((select(i, ...)), seen)
			total += a + 1
			raw += b + 1
		end
		print(`{raw} bytes a {name}, {total} as sent`)
	end
end
local rivet_bench_player = { Name = "one", UserId = 1 }
local rivet_bench_joined = {}
local rivet_bench_signal = function()
	local handlers = {}
	return {
		Connect = function(_, f)
			table.insert(handlers, f)
			return { Disconnect = function() table.remove(handlers, table.find(handlers, f)) end }
		end,
		handlers = handlers,
	}
end
local rivet_bench_storage = { Name = "ReplicatedStorage", children = {} }
local function rivet_bench_child(parent, name: string)
	return parent.children[name] or error(`the stand-in has no {name} in {parent.Name}`)
end
local rivet_bench_roblox = Instance
local Instance = {
	new = function(class: string)
		local object = { Name = class, ClassName = class, children = {} }
		if class == "RemoteEvent" or class == "UnreliableRemoteEvent" then
			local to_client, to_server = rivet_bench_signal(), rivet_bench_signal()
			object.OnClientEvent, object.OnServerEvent = to_client, to_server
			local function client(...)
				for _, f in to_client.handlers do
					f(...)
				end
			end
			local function server(...)
				for _, f in to_server.handlers do
					f(rivet_bench_player, ...)
				end
			end
			if rivet_bench_roblox then
				local copy_client, copy_server = rivet_bench_roblox.new("BindableFunction"), rivet_bench_roblox.new("BindableFunction")
				copy_client.OnInvoke, copy_server.OnInvoke = client, server
				client = function(...)
					copy_client:Invoke(...)
				end
				server = function(...)
					copy_server:Invoke(...)
				end
			end
			function object.FireClient(self, _player, ...)
				rivet_bench_weigh(false, ...)
				client(...)
			end
			function object.FireAllClients(self, ...)
				rivet_bench_weigh(false, ...)
				client(...)
			end
			function object.FireServer(self, ...)
				rivet_bench_weigh(true, ...)
				server(...)
			end
		elseif class ~= "Folder" and class ~= "RemoteFunction" then
			return if rivet_bench_roblox then rivet_bench_roblox.new(class) else error(`the stand-in makes no {class}`)
		end
		function object.WaitForChild(self, name: string)
			return rivet_bench_child(self, name)
		end
		function object.FindFirstChild(self, name: string)
			return self.children[name]
		end
		function object.IsA(self, name: string)
			return self.ClassName == name
		end
		return setmetatable(object, {
			__newindex = function(self, key, value)
				if key == "Parent" then
					value.children[rawget(self, "Name")] = self
				end
				rawset(self, key, value)
			end,
		})
	end,
}
function rivet_bench_storage.WaitForChild(self, name: string)
	return rivet_bench_child(self, name)
end
function rivet_bench_storage.FindFirstChild(self, name: string)
	return self.children[name]
end
local rivet_bench_players = {
	PlayerAdded = rivet_bench_signal(),
	PlayerRemoving = rivet_bench_signal(),
	LocalPlayer = rivet_bench_player,
	GetPlayers = function() return { rivet_bench_player } end,
}
-- One Luau plays both sides here, so it is the server and the client, and running. Frames never
-- pass: a library that sends on Heartbeat is sent by hand.
local rivet_bench_run_service = setmetatable({
	Heartbeat = rivet_bench_signal(),
	IsServer = function() return true end,
	IsClient = function() return true end,
	IsRunning = function() return true end,
	IsStudio = function() return false end,
}, { __index = game:GetService("RunService") })
local rivet_bench_game = game
local game = setmetatable({
	GetService = function(_, name: string)
		if name == "ReplicatedStorage" then
			return rivet_bench_storage
		elseif name == "Players" then
			return rivet_bench_players
		elseif name == "RunService" then
			return rivet_bench_run_service
		end
		return rivet_bench_game:GetService(name)
	end,
}, {
	-- Everything else is the game's own, such as DescendantAdded, which some libraries watch.
	__index = function(_, key: string)
		local value = rivet_bench_game[key]
		if type(value) == "function" then
			return function(_, ...)
				return value(rivet_bench_game, ...)
			end
		end
		return value
	end,
})
-- The players join once every part has loaded.
local function rivet_bench_join()
	for _, f in rivet_bench_players.PlayerAdded.handlers do
		f(rivet_bench_player)
	end
end
