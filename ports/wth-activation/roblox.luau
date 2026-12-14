-- A stand-in for the Roblox names Welcome To Hell's activation uses, so that the original (original/, put
-- together by drive.luau) and the port (the .rivet files, run by stand-in.luau) run on Luau's command-line
-- tool against the same world and print what they do. Every result read from it is the stand-in's, not
-- Roblox's. Instances and enum items are userdata, as Roblox's are. Signals run their handlers at once, each
-- in a thread of its own (Roblox's immediate mode). `task.delay` and `task.wait` wait on the stand-in's clock,
-- which play.luau moves. What it prints is the world's side of each effect: an instance put in place, renamed
-- or destroyed, a prompt switched on or off, an attribute set. `Destroy` drops every connection to the
-- destroyed instances' events, as Roblox does. `world.live()` counts the connections still held to the
-- world's events, so a leak shows in both programs alike; it leaves out `Destroying`, which each program
-- uses its own way to tie what it holds to an instance's life (a Trove's connection, Rivet's `until`).

local QUIET = QUIET or false
local function say(...)
	if not QUIET then print(...) end
end

-- The clock and the threads waiting on it.
local clock = 0
local sleeping = {} -- { thread, at, order }
local order = 0
local function resume(thread, ...)
	local ok, e = coroutine.resume(thread, ...)
	if not ok then say("  error: " .. tostring(e)) end
end
local function advance_to(to)
	while true do
		local best = nil
		for i, s in sleeping do
			if s.at <= to and (best == nil or s.at < sleeping[best].at
				or (s.at == sleeping[best].at and s.order < sleeping[best].order)) then
				best = i
			end
		end
		if best == nil then break end
		local s = table.remove(sleeping, best)
		clock = math.max(clock, s.at)
		resume(s.thread)
	end
	clock = to
end
local task = {
	spawn = function(f, ...)
		local thread = if type(f) == "thread" then f else coroutine.create(f)
		resume(thread, ...)
		return thread
	end,
	delay = function(seconds, f, ...)
		order += 1
		local args = table.pack(...)
		table.insert(sleeping, { thread = coroutine.create(function() f(table.unpack(args, 1, args.n)) end),
			at = clock + seconds, order = order })
	end,
	wait = function(seconds)
		order += 1
		table.insert(sleeping, { thread = coroutine.running(), at = clock + (seconds or 0), order = order })
		coroutine.yield()
		return seconds
	end,
	cancel = function(thread)
		for i, s in sleeping do
			if s.thread == thread then table.remove(sleeping, i) break end
		end
		coroutine.close(thread)
	end,
}
task.defer = task.spawn

-- What Roblox's `typeof` says of each of the stand-in's userdata.
local kinds = setmetatable({}, { __mode = "k" })
-- A userdata, as Roblox's values are, whose fields are `fields` and which shows as `shown`.
local function userdata(kind, fields, shown)
	local self = newproxy(true)
	local meta = getmetatable(self)
	meta.__index = fields
	meta.__tostring = function() return shown end
	kinds[self] = kind
	return self
end

-- Enums: each item knows its type, as Roblox's do.
local enum_types = {}
local Enum = setmetatable({}, {
	__index = function(_, kind)
		local e = enum_types[kind]
		if e == nil then
			local items = {}
			e = newproxy(true)
			kinds[e] = "Enum"
			local meta = getmetatable(e)
			meta.__tostring = function() return "Enum." .. kind end
			meta.__index = function(_, name)
				if name == "Name" then return kind end
				local item = items[name]
				if item == nil then
					item = userdata("EnumItem", { Name = name, EnumType = e }, "Enum." .. kind .. "." .. name)
					items[name] = item
				end
				return item
			end
			enum_types[kind] = e
		end
		return e
	end,
})

-- Signals and connections. `live` counts connections not yet let go.
local live = 0
local Signal = {}
Signal.__index = Signal
local Connection = {}
Connection.__index = Connection
local signals = {} -- every signal made, for `live`
local function newSignal(name)
	local s = setmetatable({ handlers = {}, name = name }, Signal)
	return s
end
function Signal:Connect(f)
	local c = setmetatable({ signal = self, f = f, Connected = true }, Connection)
	table.insert(self.handlers, c)
	if self.name ~= "Destroying" then live += 1 end
	return c
end
function Connection:Disconnect()
	if not self.Connected then return end
	self.Connected = false
	if self.signal.name ~= "Destroying" then live -= 1 end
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
	Part = "BasePart", BasePart = "PVInstance", PVInstance = "Instance", Model = "PVInstance",
	Folder = "Instance", ClickDetector = "Instance", ProximityPrompt = "Instance", Player = "Instance",
	Workspace = "Model", Players = "Instance", UserInputService = "Instance", CollectionService = "Instance",
	InputObject = "Instance", DataModel = "Instance", Humanoid = "Instance",
}
local SIGNALS = {
	BasePart = { "Touched" }, ClickDetector = { "MouseClick" }, ProximityPrompt = { "Triggered" },
	UserInputService = { "InputBegan" },
}
local Inst = {}
local instances = {} -- the fields of each instance
local game -- the DataModel, made below
local function full_name(self)
	local f = instances[self]
	if f.Parent == nil or f.Parent == game then return f.Name end
	return full_name(f.Parent) .. "." .. f.Name
end
local SHOWN = { Enabled = true, MaxActivationDistance = true, ActionText = true, RequiresLineOfSight = true }
local InstMeta = {
	__index = function(self, key)
		local f = instances[self]
		local v = f[key]
		if v ~= nil then return v end
		local method = Inst[key]
		if method ~= nil then return method end
		if key == "Parent" or key == "Character" then return nil end
		error(key .. " is not a valid member of " .. f.ClassName .. ' "' .. full_name(self) .. '"', 2)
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
				say(string.format("  + %s %s in %s", f.ClassName, f.Name, full_name(value)))
			end
			return
		elseif key == "Name" and f.Parent ~= nil then
			say(string.format("  %s renamed %s", full_name(self), value))
		elseif SHOWN[key] and f.Parent ~= nil then
			say(string.format("  %s.%s = %s", full_name(self), key, tostring(value)))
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
	kinds[self] = "Instance"
	local f = { ClassName = class, Name = name or class, children = {}, attributes = {}, changed = {},
		Destroying = newSignal("Destroying") }
	instances[self] = f
	local c = class
	while c do
		for _, s in SIGNALS[c] or {} do f[s] = newSignal(s) end
		c = ABOVE[c]
	end
	if class == "ClickDetector" then f.MaxActivationDistance = 32 end
	if class == "ProximityPrompt" then
		f.MaxActivationDistance = 10
		f.Enabled = true
		f.ActionText = "Interact"
		f.RequiresLineOfSight = true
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
function Inst:GetChildren() return table.clone(instances[self].children) end
function Inst:GetFullName() return full_name(self) end
function Inst:IsAncestorOf(other)
	local p = instances[other].Parent
	while p do
		if p == self then return true end
		p = instances[p].Parent
	end
	return false
end
-- Each signal of an instance, to drop its connections when it is destroyed.
local function signals_of(f)
	local all = { f.Destroying }
	for _, v in f do
		if getmetatable(v) == Signal and v ~= f.Destroying then table.insert(all, v) end
	end
	for _, s in f.changed do table.insert(all, s) end
	return all
end
function Inst:Destroy()
	local f = instances[self]
	if f.destroyed then return end
	f.destroyed = true
	if f.Parent ~= nil then say("  - " .. full_name(self)) end
	f.Destroying:Fire()
	for _, k in table.clone(f.children) do k:Destroy() end
	InstMeta.__newindex(self, "Parent", nil)
	for _, s in signals_of(f) do
		for _, c in table.clone(s.handlers) do c:Disconnect() end
	end
end
function Inst:SetAttribute(key, value)
	local f = instances[self]
	local old = f.attributes[key]
	f.attributes[key] = value
	say(string.format("  %s.%s = %s", full_name(self), key, tostring(value)))
	if old ~= value and f.changed[key] then f.changed[key]:Fire() end
end
function Inst:GetAttribute(key) return instances[self].attributes[key] end
function Inst:GetAttributeChangedSignal(key)
	local f = instances[self]
	f.changed[key] = f.changed[key] or newSignal("AttributeChanged")
	return f.changed[key]
end

local Instance = { new = function(class) return make(class) end }

-- Roblox's `typeof`, for the stand-in's instances, enums, signals and connections.
local luau_typeof = typeof
local function typeof(v)
	local kind = kinds[v]
	if kind ~= nil then return kind end
	if type(v) == "table" then
		local mt = getmetatable(v)
		if mt == Connection then return "RBXScriptConnection" end
		if mt == Signal then return "RBXScriptSignal" end
	end
	return luau_typeof(v)
end

-- The world, put in place with nothing printed.
local function place(child, parent)
	instances[child].Parent = parent
	table.insert(instances[parent].children, child)
end
game = make("DataModel", "game")
local Workspace = make("Workspace", "Workspace")
place(Workspace, game)
local Players = make("Players", "Players")
place(Players, game)
local UserInputService = make("UserInputService", "UserInputService")
place(UserInputService, game)
local CollectionService = make("CollectionService", "CollectionService")
place(CollectionService, game)
local tags = {} -- [tag] = { instance }
function CollectionService:GetTagged(tag) return table.clone(tags[tag] or {}) end
local function tag(item, name)
	tags[name] = tags[name] or {}
	table.insert(tags[name], item)
end
local SERVICES = { Workspace = Workspace, Players = Players, UserInputService = UserInputService,
	CollectionService = CollectionService }
function Inst:GetService(name) return SERVICES[name] end
local workspace = Workspace

-- The local player, a character, and another player.
local localPlayer = make("Player", "Ana")
place(localPlayer, Players)
local otherPlayer = make("Player", "Bo")
place(otherPlayer, Players)
local character = make("Model", "Ana")
place(character, Workspace)
local leg = make("Part", "LeftFoot")
place(leg, character)
place(make("Humanoid", "Humanoid"), character)
place(make("Part", "HumanoidRootPart"), character)
instances[localPlayer].Character = character
instances[Players].LocalPlayer = localPlayer

local world = {
	say = say, instances = instances, make = make, place = place, tag = tag, task = task,
	advance_to = advance_to, typeof = typeof, Enum = Enum, Instance = Instance, game = game, Workspace = Workspace, localPlayer = localPlayer, otherPlayer = otherPlayer,
	leg = leg, UserInputService = UserInputService, newSignal = newSignal,
	live = function() return live end,
	input = function(key) local i = make("InputObject", "InputObject"); instances[i].KeyCode = key; return i end,
}

-- The tower: one part a way of switching on, each tagged "Button", put in place with nothing printed.
local Tower = make("Folder", "Tower")
place(Tower, Workspace)
local function part(name, attributes, class)
	local p = make(class or "Part", name)
	place(p, Tower)
	for k, v in attributes do instances[p].attributes[k] = v end
	tag(p, "Button")
	return p
end
local function kid(parent, class, name)
	local k = make(class, name)
	place(k, parent)
	return k
end
local tower = {}
tower.TouchPad = part("TouchPad", { Activatable = true, ActivationBehavior = "Touch", SupportsCharacter = true })
tower.TouchPlain = part("TouchPlain", { Activatable = true, ActivationBehavior = "Touch" })
tower.PromptPad = part("PromptPad", { Activatable = true, ActivationBehavior = "Prompt", MaxActivationDistance = 12 })
local holder = part("Holder", {})
tower.PromptSelf = kid(holder, "ProximityPrompt", "PromptSelf")
instances[tower.PromptSelf].attributes = { Activatable = true, ActivationBehavior = "Prompt" }
tag(tower.PromptSelf, "Button")
tower.ClickTroll = part("ClickTroll", { Activatable = true, ActivationBehavior = "Click", MaxActivationDistance = -5 })
kid(tower.ClickTroll, "Folder", "ActivationClickDetector")
tower.ClickKept = part("ClickKept", { Activatable = true, ActivationBehavior = "Click", MaxActivationDistance = 20 })
kid(tower.ClickKept, "ClickDetector", "ActivationClickDetector")
tower.KeyPad = part("KeyPad", { Activatable = true, ActivationBehavior = "KeyCode", ActivationKeyCode = Enum.KeyCode.E })
tower.TouchModel = part("TouchModel", { Activatable = true, ActivationBehavior = "Touch" }, "Model")
tower.Waiting = part("Waiting", { Activatable = true, ActivationBehavior = "Interval" })
tower.Teleport = part("Teleport", { Activatable = true, ActivationBehavior = "Teleport" })
tower.Off = part("Off", { Activatable = false, ActivationBehavior = "Click" })
tower.Yes = part("Yes", { Activatable = "yes", ActivationBehavior = "Click" })
tower.Numbered = part("Numbered", { Activatable = true, ActivationBehavior = 5 })
local brick = make("Part", "Brick")
place(brick, Workspace)
world.tower = tower
world.brick = brick
