-- A stand-in for the Roblox names Simple Roblox Game's server uses, so that the original (original/) and the
-- port (server.rivet) run on Luau's command-line tool against the same world and print what they do. Every
-- result read from it is the stand-in's, not Roblox's. Signals run their handlers at once, each in a thread of
-- its own (Roblox's immediate mode, not the deferred mode stage 2's stand-in takes; both programs meet the
-- same one). `task.wait` waits on the stand-in's clock, which play.luau moves and `os.clock` reads. A data store's calls wait until
-- the clock next moves, and may fail. `math.random` is Luau's, seeded once, so both programs draw the same
-- numbers in the same order. What it prints is the world's side of each effect: an instance put in place or
-- destroyed, a save, a sound, a tag, a value set.

local QUIET = QUIET or false
local game -- the DataModel, made below
local function say(...)
	if not QUIET then print(...) end
end

math.randomseed(7)

-- The clock and the threads waiting on it.
local clock = 0
local sleeping = {} -- { thread, at }
local function resume(thread, ...)
	local ok, e = coroutine.resume(thread, ...)
	if not ok then say("  error: " .. tostring(e)) end
end
local function sleep(seconds)
	table.insert(sleeping, { thread = coroutine.running(), at = clock + (seconds or 0), order = #sleeping })
	return coroutine.yield()
end
-- Moves the clock to `to`, waking each thread in the order of its time, then of its sleep.
local function advance_to(to)
	while true do
		local best, at = nil, nil
		for i, s in sleeping do
			if s.at <= to and (best == nil or s.at < sleeping[best].at) then best = i end
		end
		if best == nil then break end
		local s = table.remove(sleeping, best)
		clock = math.max(clock, s.at)
		resume(s.thread, s.at)
	end
	clock = to
end

local task = {
	wait = function(seconds) sleep(seconds or 0); return seconds end,
	spawn = function(f, ...)
		local thread = if type(f) == "thread" then f else coroutine.create(f)
		resume(thread, ...)
		return thread
	end,
}
-- `os.clock()` reads the stand-in's clock, as `task.wait` waits on it.
local os = setmetatable({ clock = function() return clock end }, { __index = os })

-- Data types.
local Vector3 = { new = function(x, y, z) return vector.create(x or 0, y or 0, z or 0) end }
local Vector2 = { new = function(x, y) return { X = x, Y = y } end }
local CFrame = { new = function(p) return { Position = p } end }
local BrickColor = {}
local BRICK = {
	["Really red"] = "255,0,0", ["Bright yellow"] = "245,205,48", ["Dark green"] = "40,127,71",
	["Medium stone grey"] = "163,162,165", ["Deep orange"] = "255,176,0", ["Really black"] = "17,17,17",
}
local BrickColorMeta = { __tostring = function(b) return b.Name end, __eq = function(a, b) return a.Name == b.Name end }
function BrickColor.new(name) return setmetatable({ Name = name, Color = "Color3(" .. BRICK[name] .. ")" }, BrickColorMeta) end
local Color3 = { new = function(r, g, b) return string.format("Color3(%g, %g, %g)", r, g, b) end }
local ColorSequence = { new = function(c) return "ColorSequence(" .. tostring(c) .. ")" end }
local NumberSequenceKeypoint = { new = function(t, v) return { t = t, v = v } end }
local NumberSequence = {
	new = function(a, b)
		if type(a) == "table" then
			local parts = {}
			for _, k in a do table.insert(parts, string.format("%g:%g", k.t, k.v)) end
			return "NumberSequence(" .. table.concat(parts, " ") .. ")"
		end
		return string.format("NumberSequence(0:%g 1:%g)", a, b)
	end,
}
local NumberRange = { new = function(a, b) return string.format("NumberRange(%g, %g)", a, b) end }
local UDim = { new = function(s, o) return string.format("UDim(%g, %g)", s, o) end }
local UDim2 = { new = function(a, b, c, d) return string.format("UDim2(%g, %g, %g, %g)", a, b, c, d) end }
local Enum = setmetatable({}, {
	__index = function(_, kind)
		return setmetatable({}, { __index = function(_, item) return "Enum." .. kind .. "." .. item end })
	end,
})

-- Signals and connections.
local Signal = {}
Signal.__index = Signal
local function newSignal() return setmetatable({ handlers = {} }, Signal) end
local Connection = {}
Connection.__index = Connection
function Signal:Connect(f)
	local c = setmetatable({ signal = self, f = f, Connected = true }, Connection)
	table.insert(self.handlers, c)
	return c
end
function Connection:Disconnect()
	self.Connected = false
	local list = self.signal.handlers
	for i, c in list do
		if c == self then table.remove(list, i) break end
	end
end
function Signal:Fire(...)
	for _, c in table.clone(self.handlers) do
		if c.Connected then resume(coroutine.create(c.f), ...) end
	end
end

-- Instances.
local ABOVE = {
	Part = "BasePart", SpawnLocation = "Part", BasePart = "PVInstance", PVInstance = "Instance", Model = "PVInstance",
	Folder = "Instance", IntValue = "ValueBase", ValueBase = "Instance", Attachment = "Instance",
	ParticleEmitter = "Instance", Sound = "Instance", SurfaceGui = "Instance", TextLabel = "GuiObject",
	ScrollingFrame = "GuiObject", GuiObject = "Instance", UIListLayout = "Instance", ModuleScript = "Instance",
	Humanoid = "Instance", Player = "Instance", Terrain = "BasePart", Workspace = "Instance",
	ServerScriptService = "Instance", ReplicatedStorage = "Instance", Players = "Instance",
	DataStore = "GlobalDataStore", OrderedDataStore = "GlobalDataStore", GlobalDataStore = "Instance",
	DataStorePages = "Instance", RemoteFunction = "Instance",
}
local Inst = {}
local instances = {} -- the fields of each instance
local function described(self)
	local f = instances[self]
	local c = f.ClassName
	if c == "Part" or c == "SpawnLocation" then
		local p, s = f.Position or vector.zero, f.Size or vector.one
		return string.format("%s %s at (%g, %g, %g) size (%g, %g, %g) %s", c, f.Name, p.x, p.y, p.z, s.x, s.y, s.z,
			tostring(f.BrickColor))
	elseif c == "TextLabel" then
		return string.format("TextLabel %q", f.Text or "")
	elseif c == "Sound" then
		return "Sound " .. tostring(f.SoundId)
	end
	return c .. " " .. f.Name
end
local function full_name(self)
	local f = instances[self]
	if f.Parent == nil or f.Parent == game then return f.Name end
	return full_name(f.Parent) .. "." .. f.Name
end
local InstMeta = {
	__index = function(self, key)
		local f = instances[self]
		local v = f[key]
		if v ~= nil then return v end
		if key == "Color" and f.BrickColor then return f.BrickColor.Color end
		local method = Inst[key]
		if method ~= nil then return method end
		return Inst.FindFirstChild(self, key) -- a child read by its name
	end,
	__newindex = function(self, key, value)
		local f = instances[self]
		if key == "Parent" then
			local old = f.Parent
			if old then
				local kids = instances[old].children
				for i, k in kids do
					if k == self then table.remove(kids, i) break end
				end
			end
			f.Parent = value
			if value then
				table.insert(instances[value].children, self)
				if value ~= game then say(string.format("  + %s in %s", described(self), full_name(value))) end
			end
			return
		elseif key == "BrickColor" then
			f.BrickColor = value
			return
		elseif key == "Value" and f.ClassName == "IntValue" then
			f.Value = value
			say(string.format("  %s = %s", full_name(self), tostring(value)))
			return
		end
		f[key] = value
	end,
	__tostring = function(self) return instances[self].Name end,
}
local function make(class, name)
	-- A userdata, as Roblox's Instances are.
	local self = newproxy(true)
	local meta = getmetatable(self)
	meta.__index, meta.__newindex, meta.__tostring = InstMeta.__index, InstMeta.__newindex, InstMeta.__tostring
	instances[self] = { ClassName = class, Name = name or class, children = {}, attributes = {},
		Touched = newSignal(), Destroying = newSignal() }
	if self:IsA("BasePart") then
		instances[self].Size = vector.create(4, 1, 2)
		instances[self].Position = vector.zero
		instances[self].BrickColor = BrickColor.new("Medium stone grey")
	end
	return self
end
function Inst:IsA(class)
	local c = instances[self].ClassName
	while c do
		if c == class then return true end
		c = ABOVE[c]
	end
	return false
end
function Inst:FindFirstChild(name)
	for _, k in instances[self].children do
		if instances[k].Name == name then return k end
	end
	return nil
end
function Inst:WaitForChild(name) return self:FindFirstChild(name) end
function Inst:GetChildren() return table.clone(instances[self].children) end
function Inst:GetFullName() return full_name(self) end
function Inst:Destroy()
	local f = instances[self]
	if f.destroyed then return end
	f.destroyed = true
	for _, k in table.clone(f.children) do k:Destroy() end
	f.Destroying:Fire()
	if f.Parent and f.Parent ~= game then say("  - " .. full_name(self)) end
	InstMeta.__newindex(self, "Parent", nil)
	f.Touched.handlers = {}
end
function Inst:SetAttribute(key, value)
	instances[self].attributes[key] = value
	say(string.format("  %s.%s = %s", full_name(self), key, tostring(value)))
end
function Inst:GetAttribute(key) return instances[self].attributes[key] end
function Inst:Emit(n) say(string.format("  %s emits %d (%s, %s)", full_name(self), n, tostring(self.Color), tostring(self.Size))) end
function Inst:Play() say("  plays " .. tostring(self.SoundId) .. " in " .. full_name(self.Parent)) end

local Instance = { new = function(class) return make(class) end }

-- The world, put in place with nothing printed.
local function place(child, parent)
	instances[child].Parent = parent
	table.insert(instances[parent].children, child)
end
game = make("DataModel", "game")
local Workspace = make("Workspace", "Workspace")
place(Workspace, game)
local Terrain = make("Terrain", "Terrain")
place(Terrain, Workspace)
local ServerScriptService = make("ServerScriptService", "ServerScriptService")
place(ServerScriptService, game)
local ReplicatedStorage = make("ReplicatedStorage", "ReplicatedStorage")
place(ReplicatedStorage, game)
local Players = make("Players", "Players")
place(Players, game)
instances[Players].PlayerAdded = newSignal()
instances[Players].PlayerRemoving = newSignal()

-- A box of `size` around `cframe` meets each part in the Workspace whose box it overlaps.
function Workspace:GetPartBoundsInBox(cframe, size)
	local found = {}
	local function walk(parent)
		for _, k in instances[parent].children do
			local f = instances[k]
			if k:IsA("BasePart") and f.ClassName ~= "Terrain" then
				local d = f.Position - cframe.Position
				local reach = (f.Size + size) / 2
				if math.abs(d.x) < reach.x and math.abs(d.y) < reach.y and math.abs(d.z) < reach.z then
					table.insert(found, k)
				end
			end
			walk(k)
		end
	end
	walk(Workspace)
	return found
end

local Debris = make("Debris", "Debris")
function Debris:AddItem(item, seconds)
	say(string.format("  debris: %s in %g s", full_name(item), seconds))
	task.spawn(function()
		sleep(seconds)
		item:Destroy()
	end)
end
local CollectionService = make("CollectionService", "CollectionService")
function CollectionService:AddTag(item, tag) say(string.format("  tag %s on %s", tag, item.Name)) end

-- The data stores: what each key holds, and how many of the next calls for a key fail.
local stores = {}
local fails = {} -- [store name .. "/" .. key] = how many of the next calls fail
local function store_of(class, name)
	local s = make(class, name)
	instances[s].data = stores[name] or {}
	stores[name] = instances[s].data
	return s
end
local function shown(v)
	if type(v) ~= "table" then return tostring(v) end
	local keys = {}
	for k in v do table.insert(keys, k) end
	table.sort(keys)
	local parts = {}
	for _, k in keys do table.insert(parts, k .. "=" .. tostring(v[k])) end
	return "{" .. table.concat(parts, ", ") .. "}"
end
local function failing(self, key)
	local id = self.Name .. "/" .. tostring(key)
	if (fails[id] or 0) > 0 then
		fails[id] -= 1
		error("the data store is busy", 0)
	end
end
function Inst:GetAsync(key)
	sleep(0)
	failing(self, key)
	return instances[self].data[key]
end
function Inst:SetAsync(key, value)
	sleep(0)
	failing(self, key)
	say(string.format("  saved %s[%s] = %s", self.Name, key, shown(value)))
	instances[self].data[key] = if type(value) == "table" then table.clone(value) else value
end
function Inst:GetSortedAsync(ascending, size)
	sleep(0)
	failing(self, "sorted")
	local all = {}
	for k, v in instances[self].data do table.insert(all, { key = k, value = v }) end
	table.sort(all, function(a, b)
		if a.value ~= b.value then return if ascending then a.value < b.value else a.value > b.value end
		return a.key < b.key
	end)
	local page = make("DataStorePages", "Pages")
	instances[page].page = { table.unpack(all, 1, math.min(size, #all)) }
	return page
end
function Inst:GetCurrentPage() return instances[self].page end

local DataStoreService = make("DataStoreService", "DataStoreService")
function DataStoreService:GetDataStore(name) return store_of("DataStore", name) end
function DataStoreService:GetOrderedDataStore(name) return store_of("OrderedDataStore", name) end

-- Players.
local names = {}
function Players:GetPlayers()
	local list = {}
	for _, k in instances[Players].children do table.insert(list, k) end
	return list
end
function Players:GetPlayerFromCharacter(character)
	for _, p in instances[Players].children do
		if instances[p].Character == character then return p end
	end
	return nil
end
function Players:GetNameFromUserIdAsync(id)
	sleep(0)
	local name = names[id]
	if name == nil then error("Players:GetNameFromUserIdAsync() failed: unknown user", 0) end
	return name
end

local services = {
	Workspace = Workspace, ServerScriptService = ServerScriptService, ReplicatedStorage = ReplicatedStorage,
	Players = Players, Debris = Debris, CollectionService = CollectionService, DataStoreService = DataStoreService,
}
function Inst:GetService(name) return services[name] end

-- Modules: each ModuleScript's body, run once on its first `require`.
local bodies, loaded = {}, {}
local function module(parent, name, body)
	local m = make("ModuleScript", name)
	place(m, parent)
	bodies[m] = body
	return m
end
local function require(m)
	-- `require("@game/ServerScriptService/Modules/ShopManager")`: a path from the DataModel, as Roblox reads one.
	if type(m) == "string" then
		local at = game
		for name in string.gmatch(string.sub(m, #"@game/" + 1), "[^/]+") do
			at = at and at:FindFirstChild(name)
		end
		if at == nil then error("no module " .. m) end
		m = at
	end
	if loaded[m] == nil then loaded[m] = bodies[m](m) end
	return loaded[m]
end
local Modules = make("Folder", "Modules")
place(Modules, ServerScriptService)

-- The two modules of the game's server that are not part of the port: what they are asked is printed.
module(Modules, "ShopManager", function()
	return {
		init = function() say("  shop: init") end,
		applyUpgrades = function(player, character)
			say(string.format("  shop: upgrades for %s, speed %s, jump %s", player.Name,
				tostring(player:GetAttribute("SpeedPurchases") or 0), tostring(player:GetAttribute("JumpPurchases") or 0)))
		end,
	}
end)
module(Modules, "EnvironmentManager", function()
	return { spawnTrees = function() say("  environment: trees") end }
end)

-- Trove (sleitnick/trove 1.3.0), the package the original's CoinManager requires: the part of it the game uses,
-- each object let go in the order it was added.
local Packages = make("Folder", "Packages")
place(Packages, ReplicatedStorage)
module(Packages, "Trove", function()
	local Trove = {}
	Trove.__index = Trove
	function Trove.new() return setmetatable({ objects = {} }, Trove) end
	function Trove:Add(object)
		table.insert(self.objects, object)
		return object
	end
	function Trove:Clean()
		local objects = self.objects
		self.objects = {}
		for _, o in objects do
			if getmetatable(o) == Connection then o:Disconnect() else o:Destroy() end
		end
	end
	function Trove:AttachToInstance(instance)
		return self:Add(instances[instance].Destroying:Connect(function() self:Clean() end))
	end
	return Trove
end)

-- The play's own handles on the world.
local world = {
	advance_to = advance_to,
	now = function() return clock end,
	stores = stores,
	fails = fails,
	names = names,
	instances = instances,
	make = make,
	Players = Players,
	Workspace = Workspace,
	ServerScriptService = ServerScriptService,
	say = say,
}
