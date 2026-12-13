-- A stand-in for the Roblox names Vesteria's damage manager reads, so that the original and its port run on
-- Luau's command-line tool with the same world. Every result read from it is the stand-in's, not Roblox's.
-- The line before this file sets VECTORS: "table" for the original, which reads a Vector3's lowercase
-- `.magnitude`, `.unit` and `:Dot` as Roblox did in 2020, and "vector" for the port, whose Luau reads a
-- Vector3 as Luau's `vector` (release 650, platform/log.md). Each prints a Vector3 the same way.
--
-- As on Roblox with deferred signals (as tests/stage2/roblox.luau takes them): a connected function runs at
-- the frame's next resumption point, in the order fired, in a thread of its own; an error in it is printed.
-- A BindableFunction's Invoke runs at once. Firing anything prints a line, so the two programs can be
-- compared on what they send. `Random.new()` with no seed takes the next of 101, 102, 103, so the
-- original's three randoms and the port's are the same sequences; it is not Roblox's sequence.

local real_typeof = typeof
local Vector3
if VECTORS == "vector" then
	Vector3 = { new = function(x, y, z) return vector.create(x or 0, y or 0, z or 0) end }
else
	local V = {}
	V.__index = function(v, k)
		if k == "magnitude" or k == "Magnitude" then return math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z) end
		if k == "unit" or k == "Unit" then
			local m = math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z)
			return Vector3.new(v.X / m, v.Y / m, v.Z / m)
		end
		if k == "Dot" then return function(a, b) return a.X * b.X + a.Y * b.Y + a.Z * b.Z end end
		return nil
	end
	V.__add = function(a, b) return Vector3.new(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
	V.__sub = function(a, b) return Vector3.new(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
	V.__mul = function(a, b)
		if type(b) == "number" then return Vector3.new(a.X * b, a.Y * b, a.Z * b) end
		if type(a) == "number" then return Vector3.new(b.X * a, b.Y * a, b.Z * a) end
		return Vector3.new(a.X * b.X, a.Y * b.Y, a.Z * b.Z)
	end
	V.__eq = function(a, b) return a.X == b.X and a.Y == b.Y and a.Z == b.Z end
	Vector3 = { new = function(x, y, z) return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0, _vector3 = true }, V) end }
end

local Instance = {}
local function typeof(v)
	local t = real_typeof(v)
	if t == "vector" then return "Vector3" end
	if t == "table" then
		if rawget(v, "_vector3") then return "Vector3" end
		if rawget(v, "_instance") then return "Instance" end
		if rawget(v, "_cframe") then return "CFrame" end
	end
	return t
end

local function fmt(v)
	local t = typeof(v)
	if v == nil then return "nil" end
	if t == "number" then return string.format("%.10g", v) end
	if t == "string" then return v end
	if t == "boolean" then return tostring(v) end
	if t == "Vector3" then return `({fmt(v.X)}, {fmt(v.Y)}, {fmt(v.Z)})` end
	if t == "Instance" then return v.Name end
	if t == "table" and rawget(v, "_text") then return v._text end
	if t == "table" then
		local keys = {}
		for k, x in v do
			if type(x) ~= "function" then table.insert(keys, tostring(k)) end
		end
		table.sort(keys)
		local parts = {}
		for _, k in keys do
			local x = v[k]
			if x == nil then x = v[tonumber(k)] end
			table.insert(parts, k .. "=" .. fmt(x))
		end
		return "{" .. table.concat(parts, " ") .. "}"
	end
	return t
end
local function fmtAll(...)
	local parts = {}
	for i = 1, select("#", ...) do
		table.insert(parts, fmt((select(i, ...))))
	end
	return table.concat(parts, ", ")
end

-- Signals, deferred.
local function run(f, ...)
	local thread = coroutine.create(f)
	local ok, e = coroutine.resume(thread, ...)
	if not ok then print("  error: " .. tostring(e)) end
end
local Signal = {}
Signal.__index = Signal
local function newSignal() return setmetatable({ handlers = {} }, Signal) end
function Signal:Connect(f) table.insert(self.handlers, f) end
Signal.connect = Signal.Connect
local deferred = {}
function Signal:Fire(...)
	for _, f in self.handlers do
		table.insert(deferred, { f = f, n = select("#", ...), ... })
	end
end
local function resume_deferred()
	local i = 1
	while i <= #deferred do
		local call = deferred[i]
		run(call.f, table.unpack(call, 1, call.n))
		i += 1
	end
	deferred = {}
end

-- The clock, which play.luau moves, and what waits on it.
local clock = 0
local function tick() return clock end
local function time() return clock end
local os = { time = function() return 1600000000 + clock // 1 end }
local sleeping = {}
local function wake_due()
	local due = {}
	local rest = {}
	for _, s in sleeping do
		if clock >= s.at then table.insert(due, s) else table.insert(rest, s) end
	end
	sleeping = rest
	for _, s in due do
		if s.thread then
			local ok, e = coroutine.resume(s.thread, clock - s.from)
			if not ok then print("  error: " .. tostring(e)) end
		else
			run(s.f)
		end
	end
end
local function wait(s)
	table.insert(sleeping, { at = clock + (s or 0.03), from = clock, thread = coroutine.running() })
	return coroutine.yield()
end
local function delay(s, f) table.insert(sleeping, { at = clock + s, f = f }) end
local function spawn(f) run(f) end
local task = { wait = wait, delay = delay, spawn = spawn }

local function warn(...)
	if not BENCH then print("  warn: " .. fmtAll(...)) end
end

-- Instances. A property is a field; a child is read by name after the properties and methods, and a read
-- of a name that is neither errors as Roblox's does.
local above = {
	Part = "BasePart", MeshPart = "BasePart", BasePart = "PVInstance", Model = "PVInstance", PVInstance = "Instance",
	Folder = "Instance", RemoteEvent = "Instance", BindableEvent = "Instance", BindableFunction = "Instance",
	ModuleScript = "Instance", StringValue = "ValueBase", NumberValue = "ValueBase", IntValue = "ValueBase",
	ObjectValue = "ValueBase", BoolValue = "ValueBase", ValueBase = "Instance", Animation = "Instance",
	AnimationController = "Instance", Animator = "Instance", AnimationTrack = "Instance", Player = "Instance", Players = "Instance",
	ReplicatedStorage = "Instance", Workspace = "Instance", StarterPlayer = "Instance",
	StarterPlayerScripts = "Instance", BadgeService = "Instance", DataModel = "Instance",
}
local methods = {}
local IMeta = {}
IMeta.__index = function(self, k)
	local m = methods[k]
	if m ~= nil then return m end
	for _, c in rawget(self, "_children") do
		if c.Name == k then return c end
	end
	error(`{k} is not a valid member of {rawget(self, "ClassName")} "{rawget(self, "Name")}"`, 2)
end
IMeta.__newindex = function(self, k, v)
	if k == "Parent" then
		local old = rawget(self, "_parent")
		if old ~= nil then
			local list = rawget(old, "_children")
			for i, c in list do
				if c == self then table.remove(list, i) break end
			end
		end
		rawset(self, "_parent", v)
		if v ~= nil then table.insert(rawget(v, "_children"), self) end
		return
	end
	rawset(self, k, v)
end
function Instance.new(class, parent)
	local i = setmetatable({ _instance = true, ClassName = class, Name = class, _children = {} }, IMeta)
	if class == "RemoteEvent" then rawset(i, "OnServerEvent", newSignal()) end
	if class == "BindableEvent" then rawset(i, "Event", newSignal()) end
	if parent ~= nil then i.Parent = parent end
	return i
end
-- `Parent` is kept apart so that setting it runs __newindex; reading it goes through here.
local plainIndex = IMeta.__index
IMeta.__index = function(self, k)
	if k == "Parent" then return rawget(self, "_parent") end
	if k == "Value" then return nil end
	return plainIndex(self, k)
end
function methods.FindFirstChild(self, name)
	for _, c in rawget(self, "_children") do
		if c.Name == name then return c end
	end
	return nil
end
methods.WaitForChild = methods.FindFirstChild
function methods.GetChildren(self) return table.clone(rawget(self, "_children")) end
function methods.IsA(self, class)
	local k = rawget(self, "ClassName")
	while k ~= nil do
		if k == class then return true end
		k = above[k]
	end
	return false
end
function methods.IsDescendantOf(self, other)
	local p = rawget(self, "_parent")
	while p ~= nil do
		if p == other then return true end
		p = rawget(p, "_parent")
	end
	return false
end
function methods.GetFullName(self)
	local p = rawget(self, "_parent")
	if p == nil or rawget(p, "ClassName") == "DataModel" then return self.Name end
	return p:GetFullName() .. "." .. self.Name
end
function methods.Destroy(self) self.Parent = nil end
function methods.SetPrimaryPartCFrame(self, cf) end
methods.PivotTo = methods.SetPrimaryPartCFrame
function methods.Clone(self)
	local c = Instance.new(rawget(self, "ClassName"))
	for k, v in self do
		if k ~= "_children" and k ~= "_parent" then rawset(c, k, v) end
	end
	for _, child in rawget(self, "_children") do child:Clone().Parent = c end
	return c
end
-- Under the bench (bench.py sets BENCH), nothing is written out, so that the bench times the game.
function methods.FireAllClients(self, ...)
	if not BENCH then print(`  to all: {self.Name}: {fmtAll(...)}`) end
end
function methods.FireClient(self, player, ...)
	if not BENCH then print(`  to {player.Name}: {self.Name}: {fmtAll(...)}`) end
end
function methods.Fire(self, ...)
	if not BENCH then print(`  fire {self.Name}: {fmtAll(...)}`) end
	rawget(self, "Event"):Fire(...)
end
function methods.Invoke(self, ...) return rawget(self, "OnInvoke")(...) end
-- An animation's length and its keyframes' times, by its id: the world sets them (world.luau).
local ANIMATIONS = {}
-- An AnimationController's or an Animator's track: its length is 0 until it plays.
function methods.LoadAnimation(self, animation)
	local track = Instance.new("AnimationTrack")
	rawset(track, "Length", 0)
	rawset(track, "_animation", ANIMATIONS[animation.AnimationId])
	return track
end
function methods.Play(self) rawset(self, "Length", rawget(self, "_animation").length) end
function methods.GetTimeOfKeyframe(self, name) return rawget(self, "_animation").keys[name] end
function methods.Kick(self, text) print(`  {self.Name} is sent away: {text}`) end
function methods.AwardBadge(self, userId, badge) print(`  badge {badge} to {userId}`) end
methods.AwardBadgeAsync = methods.AwardBadge

local CFrame = { new = function(x, y, z) return { _cframe = true, Position = Vector3.new(x, y, z) } end }
local Color3 = { fromRGB = function(r, g, b) return { _text = `rgb({r}, {g}, {b})` } end }
local Enum = { Font = { SourceSansBold = { _text = "Enum.Font.SourceSansBold" } } }

-- The services.
local game = Instance.new("DataModel")
rawset(game, "Name", "game")
rawset(game, "PlaceId", 2061558182)
local Players = Instance.new("Players", game)
rawset(Players, "Name", "Players")
rawset(Players, "PlayerRemoving", newSignal())
function methods.GetPlayerFromCharacter(self, character)
	for _, p in rawget(self, "_children") do
		if rawget(p, "Character") == character and character ~= nil then return p end
	end
	return nil
end
function methods.GetPlayers(self) return table.clone(rawget(self, "_children")) end
local ReplicatedStorage = Instance.new("ReplicatedStorage", game)
rawset(ReplicatedStorage, "Name", "ReplicatedStorage")
local workspace = Instance.new("Workspace", game)
rawset(workspace, "Name", "Workspace")
local StarterPlayer = Instance.new("StarterPlayer", game)
rawset(StarterPlayer, "Name", "StarterPlayer")
local BadgeService = Instance.new("BadgeService", game)
rawset(BadgeService, "Name", "BadgeService")
local services = { ReplicatedStorage = ReplicatedStorage, Players = Players, Workspace = workspace,
	BadgeService = BadgeService, StarterPlayer = StarterPlayer }
function methods.GetService(self, name) return services[name] end

local function require(module) return rawget(module, "_module") end

local Random = {}
Random.__index = Random
local unseeded = 100
function Random.new(seed)
	if seed == nil then
		unseeded += 1
		seed = unseeded
	end
	return setmetatable({ seed = seed }, Random)
end
function Random:next()
	self.seed = (self.seed * 1103515245 + 12345) % 2147483648
	return self.seed
end
function Random:NextInteger(a, b) return a + self:next() * (b - a + 1) // 2147483648 end
function Random:NextNumber() return self:next() / 2147483648 end
math.randomseed(7)
