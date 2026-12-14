-- A stand-in for the Roblox names Vesteria's damage manager reads, so that the original and its port run on
-- Luau's command-line tool with the same world. Every result read from it is the stand-in's, not Roblox's.
-- The line before this file sets VECTORS: "table" for the original, which reads a Vector3's lowercase
-- `.magnitude`, `.unit` and `:Dot` as Roblox did in 2020, and "vector" for the port, whose Luau reads a
-- Vector3 as Luau's `vector`. Each prints a Vector3 the same way.
--
-- An Instance is a userdata, as Roblox's are, so `typeof` names it "Instance". As on Roblox with deferred
-- signals: a connected function runs at the frame's next resumption point, in the order fired, in a thread of
-- its own; an error in it is printed. A BindableFunction's Invoke runs at once. Firing anything prints a
-- line, so the two programs can be compared on what they send. `Random.new()` with no seed takes the next of
-- 101, 102, 103, so the original's three randoms and the port's are the same sequences; it is not Roblox's.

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

local instances = {} -- the fields of each Instance

-- Roblox's `typeof`: a Vector3 is "Vector3" on either side, an Instance "Instance" (Luau's own `typeof` reads
-- no `__type` of a `newproxy`).
local function typeof(v)
	local t = real_typeof(v)
	if t == "vector" then return "Vector3" end
	if t == "userdata" and instances[v] ~= nil then return "Instance" end
	if t == "table" then
		if rawget(v, "_vector3") then return "Vector3" end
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
	if t == "Instance" then return instances[v].Name end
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
local Connection = {}
Connection.__index = Connection
function Connection:Disconnect()
	self.Connected = false
	for i, f in self.signal.handlers do
		if f == self.f then table.remove(self.signal.handlers, i) break end
	end
end
function Signal:Connect(f)
	table.insert(self.handlers, f)
	return setmetatable({ signal = self, f = f, Connected = true }, Connection)
end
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
local os = { time = function() return 1600000000 + clock // 1 end, clock = function() return clock end }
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
			run(s.f, table.unpack(s.args, 1, s.args.n))
		end
	end
end
local function wait(s)
	table.insert(sleeping, { at = clock + (s or 0.03), from = clock, thread = coroutine.running() })
	return coroutine.yield()
end
local function delay(s, f, ...) table.insert(sleeping, { at = clock + s, f = f, args = table.pack(...) }) end
local function spawn(f, ...) run(f, ...) end
local function defer(f, ...) table.insert(deferred, { f = f, n = select("#", ...), ... }) end
local task = { wait = wait, delay = delay, spawn = spawn, defer = defer }

local function warn(...)
	print("  warn: " .. fmtAll(...))
end

-- Instances. A property is a field; a child is read by name after the properties and methods, and a read
-- of a name that is neither errors as Roblox's does.
local above = {
	Part = "BasePart", MeshPart = "BasePart", BasePart = "PVInstance", Model = "PVInstance", PVInstance = "Instance",
	Folder = "Instance", RemoteEvent = "BaseRemoteEvent", BaseRemoteEvent = "Instance", BindableEvent = "Instance",
	BindableFunction = "Instance", ModuleScript = "LuaSourceContainer", LuaSourceContainer = "Instance",
	StringValue = "ValueBase", NumberValue = "ValueBase", IntValue = "ValueBase", ObjectValue = "ValueBase",
	BoolValue = "ValueBase", ValueBase = "Instance", Animation = "Instance", AnimationController = "Instance",
	Animator = "Instance", AnimationTrack = "Instance", Player = "Instance", Players = "Instance",
	ReplicatedStorage = "Instance", Workspace = "Model", StarterPlayer = "Instance",
	StarterPlayerScripts = "Instance", BadgeService = "Instance", DataModel = "ServiceProvider",
	ServiceProvider = "Instance",
}
local methods = {}
local function index(self, k)
	local f = instances[self]
	if k == "Parent" then return f.Parent end
	if k == "DistributedGameTime" and f.ClassName == "Workspace" then return clock end
	local v = f[k]
	if v ~= nil then return v end
	if k == "Value" then return nil end
	local m = methods[k]
	if m ~= nil then return m end
	for _, c in f.children do
		if instances[c].Name == k then return c end
	end
	error(`{k} is not a valid member of {f.ClassName} "{f.Name}"`, 2)
end
local function newindex(self, k, v)
	local f = instances[self]
	if k == "Parent" then
		local old = f.Parent
		if old ~= nil then
			local list = instances[old].children
			for i, c in list do
				if c == self then table.remove(list, i) break end
			end
		end
		f.Parent = v
		if v ~= nil then table.insert(instances[v].children, self) end
		return
	end
	f[k] = v
end
local Instance = {}
function Instance.new(class, parent)
	local i = newproxy(true)
	local meta = getmetatable(i)
	meta.__index, meta.__newindex = index, newindex
	meta.__tostring = function(self) return instances[self].Name end
	instances[i] = { ClassName = class, Name = class, children = {} }
	if class == "RemoteEvent" then instances[i].OnServerEvent = newSignal() end
	if class == "BindableEvent" then instances[i].Event = newSignal() end
	if parent ~= nil then i.Parent = parent end
	return i
end
function methods.FindFirstChild(self, name)
	for _, c in instances[self].children do
		if instances[c].Name == name then return c end
	end
	return nil
end
methods.WaitForChild = methods.FindFirstChild
function methods.GetChildren(self) return table.clone(instances[self].children) end
function methods.IsA(self, class)
	local k = instances[self].ClassName
	while k ~= nil do
		if k == class then return true end
		k = above[k]
	end
	return false
end
function methods.IsDescendantOf(self, other)
	local p = instances[self].Parent
	while p ~= nil do
		if p == other then return true end
		p = instances[p].Parent
	end
	return false
end
function methods.GetFullName(self)
	local p = instances[self].Parent
	if p == nil or instances[p].ClassName == "DataModel" then return self.Name end
	return p:GetFullName() .. "." .. self.Name
end
function methods.Destroy(self) self.Parent = nil end
function methods.SetPrimaryPartCFrame(self, cf) end
methods.PivotTo = methods.SetPrimaryPartCFrame
function methods.Clone(self)
	local c = Instance.new(instances[self].ClassName)
	for k, v in instances[self] do
		if k ~= "children" and k ~= "Parent" then instances[c][k] = v end
	end
	for _, child in instances[self].children do child:Clone().Parent = c end
	return c
end
function methods.FireAllClients(self, ...)
	print(`  to all: {self.Name}: {fmtAll(...)}`)
end
function methods.FireClient(self, player, ...)
	print(`  to {player.Name}: {self.Name}: {fmtAll(...)}`)
end
function methods.Fire(self, ...)
	print(`  fire {self.Name}: {fmtAll(...)}`)
	instances[self].Event:Fire(...)
end
function methods.Invoke(self, ...) return instances[self].OnInvoke(...) end
-- An animation's length and its keyframes' times, by its id: the world sets them (world.luau).
local ANIMATIONS = {}
-- An AnimationController's or an Animator's track: its length is 0 until it plays.
function methods.LoadAnimation(self, animation)
	local track = Instance.new("AnimationTrack")
	instances[track].Length = 0
	instances[track].animation = ANIMATIONS[animation.AnimationId]
	return track
end
function methods.Play(self) instances[self].Length = instances[self].animation.length end
function methods.GetTimeOfKeyframe(self, name) return instances[self].animation.keys[name] end
function methods.Kick(self, text) print(`  {self.Name} is sent away: {text}`) end
function methods.AwardBadge(self, userId, badge) print(`  badge {badge} to {userId}`) end
methods.AwardBadgeAsync = methods.AwardBadge

local CFrame = { new = function(x, y, z) return { _cframe = true, Position = Vector3.new(x, y, z) } end }
local Color3 = { fromRGB = function(r, g, b) return { _text = `rgb({r}, {g}, {b})` } end }
local Enum = { Font = { SourceSansBold = { _text = "Enum.Font.SourceSansBold" } } }

-- The services.
local function service(class, parent)
	local s = Instance.new(class, parent)
	s.Name = class
	return s
end
local game = Instance.new("DataModel")
game.Name = "game"
game.PlaceId = 2061558182
local Players = service("Players", game)
Players.PlayerRemoving = newSignal()
function methods.GetPlayerFromCharacter(self, character)
	for _, p in instances[self].children do
		if instances[p].Character == character and character ~= nil then return p end
	end
	return nil
end
function methods.GetPlayers(self) return table.clone(instances[self].children) end
local ReplicatedStorage = service("ReplicatedStorage", game)
local workspace = service("Workspace", game)
local StarterPlayer = service("StarterPlayer", game)
local BadgeService = service("BadgeService", game)
local services = { ReplicatedStorage = ReplicatedStorage, Players = Players, Workspace = workspace,
	BadgeService = BadgeService, StarterPlayer = StarterPlayer }
function methods.GetService(self, name) return services[name] end

-- A ModuleScript's value, which the world sets: what `require` gives.
local function require(module) return instances[module].value end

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
