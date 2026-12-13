-- A stand-in for the Roblox names Welcome To Hell's networking file uses (original/net/net.luau, written by Blink
-- 0.17.2) and the same messages written in Rivet (net.rivet), so both run on Luau's command-line tool against the
-- same world. Every result read from it is the stand-in's, not Roblox's. Handlers run at once, as Roblox's
-- immediate mode. A remote's call towards a client is handed to `world.toClient`, which play.luau sets, and its
-- bytes are counted as tools/measure counts them (stage 3's model): 9 a message, a string or buffer its length, a
-- number or an instance 8, a boolean or nil 1, a table its keys and values.

local QUIET = QUIET or false
local function say(...)
	if not QUIET then print(...) end
end
local function warn(...)
	say("  warn: " .. table.concat(table.pack(...), " "))
end

local function bytes(v)
	local t = type(v)
	if t == "string" then return #v end
	if t == "buffer" then return buffer.len(v) end
	if t == "number" then return 8 end
	if t == "boolean" or v == nil then return 1 end
	if t == "table" and getmetatable(v) == nil then
		local n = 0
		for k, x in v do n += bytes(k) + bytes(x) end
		return n
	end
	return 8 -- an instance, or Blink's Null
end
local counted = { sent = 0, received = 0, sends = 0, receives = 0 }
local function count(dir, ...)
	local n = 9
	for i = 1, select("#", ...) do n += bytes((select(i, ...))) end
	counted[dir] += n
	counted[dir == "sent" and "sends" or "receives"] += 1
end

local task = {
	spawn = function(f, ...)
		local ok, e = coroutine.resume(coroutine.create(f), ...)
		if not ok then say("  error: " .. tostring(e):gsub("^[^:]*:%d+: ", "")) end
	end,
}

local Signal = {}
Signal.__index = Signal
local function newSignal() return setmetatable({ handlers = {} }, Signal) end
function Signal:Connect(f)
	table.insert(self.handlers, f)
	return { Disconnect = function() end }
end
function Signal:Fire(...)
	for _, f in self.handlers do
		local ok, e = coroutine.resume(coroutine.create(f), ...)
		if not ok then say("  error: " .. tostring(e):gsub("^[^:]*:%d+: ", "")) end
	end
end

local ABOVE = { RemoteEvent = "BaseRemoteEvent", UnreliableRemoteEvent = "BaseRemoteEvent",
	BaseRemoteEvent = "Instance", Folder = "Instance", Part = "Instance", Player = "Instance" }
local Inst = {}
Inst.__index = function(self, key)
	local method = Inst[key]
	if method ~= nil then return method end
	for _, k in rawget(self, "children") do
		if k.Name == key then return k end
	end
	return nil
end
local world
local function make(class, name, parent)
	local self = setmetatable({ ClassName = class, Name = name or class, children = {} }, Inst)
	if class == "RemoteEvent" or class == "UnreliableRemoteEvent" then self.OnServerEvent = newSignal() end
	if parent then self.Parent = parent end
	return self
end
Inst.__newindex = function(self, key, value)
	if key == "Parent" then table.insert(value.children, self) end
	rawset(self, key, value)
end
function Inst:IsA(class)
	local c = self.ClassName
	while c do
		if c == class then return true end
		c = ABOVE[c]
	end
	return false
end
function Inst:FindFirstChild(name)
	for _, k in self.children do
		if k.Name == name then return k end
	end
	return nil
end
function Inst:GetFullName() return self.Name end
function Inst:FireClient(player, ...)
	count("sent", ...)
	world.toClient(self.Name, player, ...)
end
function Inst:FireAllClients(...)
	for _, player in world.players do
		count("sent", ...)
		world.toClient(self.Name, player, ...)
	end
end
local Instance = { new = function(class) return make(class) end }

local game = make("DataModel", "game")
local ReplicatedStorage = make("ReplicatedStorage", "ReplicatedStorage", game)
local Workspace = make("Workspace", "Workspace", game)
local Players = make("Players", "Players", game)
Players.PlayerRemoving = newSignal()
local RunService = make("RunService", "RunService", game)
RunService.Heartbeat = newSignal()
function RunService:IsRunning() return true end
function RunService:IsServer() return true end
local SERVICES = { ReplicatedStorage = ReplicatedStorage, Workspace = Workspace, Players = Players,
	RunService = RunService }
function Inst:GetService(name) return SERVICES[name] end
function Players:GetPlayers() return table.clone(world.players) end

-- The remotes the Rivet file's shape names, and the towers.
local Remotes = make("Folder", "Remotes", ReplicatedStorage)
make("RemoteEvent", "StartTowerRun", Remotes)
make("RemoteEvent", "TowerRunStarted", Remotes)
make("UnreliableRemoteEvent", "SyncElapsedTime", Remotes)
make("Part", "Tower1", Workspace)
make("Part", "Hell", Workspace)
-- Where net.luau requires its promise library from; nothing here calls it.
make("ModuleScript", "Promise", make("Folder", "include", make("Folder", "WTHSharedCore", ReplicatedStorage)))
local function require() return {} end

world = {
	say = say, counted = counted, count = count, ReplicatedStorage = ReplicatedStorage, RunService = RunService,
	players = { make("Player", "Ana", Players), make("Player", "Bo", Players) },
	toClient = function() end,
}
