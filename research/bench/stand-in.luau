-- STAND-IN for Roblox, off Roblox only, for research/bench. When `game` exists (on Roblox) this
-- whole block steps aside and the real engine is used. Written for these benchmarks: it does what
-- the libraries benchmarked here ask of Roblox, cheaply, and nothing more.
local __standin = game == nil
local __flush = function() end
local __clock = function() return os.clock() end
if __standin then
	_G = setmetatable({}, { __index = _G }) -- the Luau command line freezes its own _G
	local typeofs = setmetatable({}, { __mode = "k" })
	local realtypeof = typeof
	local realtype = type
	typeof = function(v)
		local t = typeofs[v]
		if t then return t end
		local mt = realtype(v) == "table" and getmetatable(v)
		if realtype(mt) == "table" and rawget(mt, "__type") then return rawget(mt, "__type") end
		return realtypeof(v)
	end
	-- Roblox's objects are userdata, and some libraries ask `type(x) == "table"` to tell a list
	-- from one object; the stand-in's objects are tables, so `type` says userdata for them.
	type = function(v)
		local t = realtype(v)
		if t == "table" then
			local mt = getmetatable(v)
			if realtype(mt) == "table" and rawget(mt, "__type") then return "userdata" end
		end
		return t
	end

	-- A virtual clock: task.wait and task.delay move it, never the real one.
	local now = 0
	local deferred = {}
	local timers = {}
	local function resume(thread, ...)
		if coroutine.status(thread) == "suspended" then
			local ok, err = coroutine.resume(thread, ...)
			if not ok then print("stand-in: a thread errored: " .. tostring(err)) end
		end
	end
	local function start(f, ...)
		if type(f) == "thread" then
			resume(f, ...)
			return f
		end
		local thread = coroutine.create(f)
		resume(thread, ...)
		return thread
	end
	task = {
		spawn = start,
		defer = function(f, ...)
			local thread = type(f) == "thread" and f or coroutine.create(f)
			table.insert(deferred, { thread, table.pack(...) })
			return thread
		end,
		delay = function(t, f, ...)
			local thread = type(f) == "thread" and f or coroutine.create(f)
			table.insert(timers, { now + math.max(t or 0, 1 / 60), thread, table.pack(...) }) -- the next frame at the soonest
			return thread
		end,
		wait = function(t)
			local thread = coroutine.running()
			table.insert(timers, { now + math.max(t or 0, 1 / 60), thread, nil, now }) -- at least a frame, as on Roblox
			return coroutine.yield()
		end,
		cancel = function(thread)
			if coroutine.status(thread) ~= "dead" and thread ~= coroutine.running() then
				coroutine.close(thread)
			end
		end,
		synchronize = function() end,
		desynchronize = function() end,
	}
	wait = task.wait
	spawn = task.spawn
	delay = task.delay
	-- Runs what was deferred, then timers due by `upto` (virtual seconds from now), in order.
	__flush = function(upto)
		local limit = now + (upto or 0)
		local rounds = 0
		repeat
			-- Deferred work that defers itself again runs at most 80 rounds deep, Roblox's own
			-- re-entrancy limit; what is left waits for the next flush.
			while #deferred > 0 and rounds < 80 do
				rounds += 1
				local batch = deferred
				deferred = {}
				for _, d in batch do resume(d[1], table.unpack(d[2], 1, d[2].n)) end
			end
			-- A cancelled thread's timer is dropped here, so cancelled timers never pile up.
			local live = {}
			for _, t in timers do
				if coroutine.status(t[2]) ~= "dead" then table.insert(live, t) end
			end
			timers = live
			local best, at = nil, math.huge
			for i, t in timers do
				if t[1] < at then best, at = i, t[1] end
			end
			if best and at <= limit then
				local t = table.remove(timers, best)
				now = math.max(now, t[1])
				if t[4] then
					resume(t[2], now - t[4]) -- task.wait returns the time that passed
				else
					resume(t[2], table.unpack(t[3], 1, t[3].n))
				end
			end
		until (#deferred == 0 or rounds >= 80) and (not best or at > limit)
		now = math.max(now, limit)
	end
	__clock = function() return os.clock() end
	tick = function() return now end
	time = function() return now end
	local realos = os
	os = setmetatable({ time = function(t) if t then return realos.time(t) end return 1765700000 + math.floor(now) end }, { __index = realos })

	local Signal = {}
	Signal.__index = Signal
	Signal.__type = "RBXScriptSignal"
	local Connection = {}
	Connection.__index = Connection
	Connection.__type = "RBXScriptConnection"
	-- Disconnecting marks the connection, and the list drops marked ones once they are half of it,
	-- so a disconnect costs the same however many connections the signal has, as on Roblox.
	function Connection:Disconnect()
		if self.Connected then
			self.Connected = false
			local signal = self._signal
			signal._dead += 1
			if signal._dead * 2 > #signal._list then
				local live = {}
				for _, c in signal._list do if c.Connected then table.insert(live, c) end end
				signal._list = live
				signal._dead = 0
			end
		end
	end
	function Signal.new()
		return setmetatable({ _list = {}, _dead = 0 }, Signal)
	end
	function Signal:Connect(f)
		local c = setmetatable({ Connected = true, _f = f, _signal = self }, Connection)
		table.insert(self._list, c)
		return c
	end
	Signal.ConnectParallel = Signal.Connect
	function Signal:Once(f)
		local c
		c = self:Connect(function(...) c:Disconnect(); f(...) end)
		return c
	end
	function Signal:Wait()
		local thread = coroutine.running()
		self:Once(function(...) task.spawn(thread, ...) end)
		return coroutine.yield()
	end
	function Signal:Fire(...)
		for _, c in table.clone(self._list) do
			if c.Connected then task.spawn(c._f, ...) end
		end
	end

	local Instance_ = {}
	local classes = {}
	local props = setmetatable({}, { __mode = "k" })
	local function newInstance(className)
		local data = { ClassName = className, Name = className, _children = {}, _signals = {}, _attrs = {}, _tags = {} }
		local inst = setmetatable({}, Instance_)
		props[inst] = data
		return inst
	end
	local methods = {}
	function methods.Destroy(self)
		local d = props[self]
		if d._destroyed then return end
		d._destroyed = true
		if d._signals.Destroying then d._signals.Destroying:Fire() end
		for _, child in table.clone(d._children) do child:Destroy() end
		self.Parent = nil
		for _, s in d._signals do
			for _, c in table.clone(s._list) do c:Disconnect() end
		end
	end
	function methods.Clone(self)
		local d = props[self]
		local copy = newInstance(d.ClassName)
		for k, v in d do
			if string.sub(k, 1, 1) ~= "_" and k ~= "Parent" then props[copy][k] = v end
		end
		for _, child in d._children do child:Clone().Parent = copy end
		return copy
	end
	function methods.IsA(self, c) return c == "Instance" or c == props[self].ClassName or c == "GuiObject" or c == "BasePart" or c == "GuiBase2d" end
	function methods.GetChildren(self) return table.clone(props[self]._children) end
	function methods.GetDescendants(self)
		local out = {}
		local function walk(i) for _, c in props[i]._children do table.insert(out, c); walk(c) end end
		walk(self)
		return out
	end
	function methods.FindFirstChild(self, name)
		for _, c in props[self]._children do if props[c].Name == name then return c end end
		return nil
	end
	function methods.FindFirstChildOfClass(self, name)
		for _, c in props[self]._children do if props[c].ClassName == name then return c end end
		return nil
	end
	methods.FindFirstChildWhichIsA = methods.FindFirstChildOfClass
	function methods.WaitForChild(self, name) return methods.FindFirstChild(self, name) end
	function methods.ClearAllChildren(self) for _, c in table.clone(props[self]._children) do c:Destroy() end end
	function methods.GetPropertyChangedSignal(self, name)
		local d = props[self]
		local key = "prop:" .. name
		d._signals[key] = d._signals[key] or Signal.new()
		return d._signals[key]
	end
	function methods.GetAttribute(self, name) return props[self]._attrs[name] end
	function methods.SetAttribute(self, name, value) props[self]._attrs[name] = value end
	function methods.GetAttributes(self) return table.clone(props[self]._attrs) end
	function methods.GetAttributeChangedSignal(self, name) return methods.GetPropertyChangedSignal(self, "@" .. name) end
	function methods.AddTag(self, tag) props[self]._tags[tag] = true end
	function methods.HasTag(self, tag) return props[self]._tags[tag] == true end
	function methods.GetFullName(self) return props[self].Name end
	function methods.IsDescendantOf(self, other)
		local p = props[self].Parent
		while p do if p == other then return true end; p = props[p].Parent end
		return false
	end
	local events = { Destroying = true, Changed = true, ChildAdded = true, ChildRemoved = true, AncestryChanged = true, DescendantAdded = true, DescendantRemoving = true, Activated = true, MouseButton1Click = true, MouseEnter = true, MouseLeave = true, InputBegan = true, InputEnded = true, Touched = true }
	Instance_.__type = "Instance"
	Instance_.__index = function(self, key)
		local d = props[self]
		local m = methods[key]
		if m then return m end
		if events[key] then
			d._signals[key] = d._signals[key] or Signal.new()
			return d._signals[key]
		end
		local v = d[key]
		if v == nil and key ~= "Parent" then
			for _, c in d._children do if props[c].Name == key then return c end end
		end
		return v
	end
	Instance_.__newindex = function(self, key, value)
		local d = props[self]
		if key == "Parent" then
			local old = d.Parent
			if old == value then return end
			if old then
				local list = props[old]._children
				local i = table.find(list, self)
				if i then table.remove(list, i) end
			end
			d.Parent = value
			if value then table.insert(props[value]._children, self) end
			local function ancestry(inst)
				local signal = props[inst]._signals.AncestryChanged
				if signal then signal:Fire(self, value) end
				for _, child in props[inst]._children do ancestry(child) end
			end
			ancestry(self)
		else
			if d[key] == value then return end
			d[key] = value
		end
		local s = d._signals["prop:" .. key]
		if s then s:Fire() end
		if d._signals.Changed then d._signals.Changed:Fire(key) end
	end
	Instance_.__tostring = function(self) return props[self].Name end
	Instance = {
		new = function(className, parent)
			local inst = newInstance(className)
			if parent then inst.Parent = parent end
			return inst
		end,
	}

	local function service(name, extra)
		local s = newInstance(name)
		for k, v in extra or {} do props[s][k] = v end
		return s
	end
	local services = {}
	services.RunService = service("RunService", {
		Heartbeat = Signal.new(), RenderStepped = Signal.new(), Stepped = Signal.new(), PreSimulation = Signal.new(),
		PostSimulation = Signal.new(), PreRender = Signal.new(), PreAnimation = Signal.new(),
	})
	methods.IsServer = function(self) return true end
	methods.IsClient = function(self) return false end
	methods.IsStudio = function(self) return false end
	methods.IsRunning = function(self) return true end
	methods.IsEdit = function(self) return false end
	methods.BindToRenderStep = function() end
	methods.UnbindFromRenderStep = function() end
	services.Players = service("Players", { PlayerAdded = Signal.new(), PlayerRemoving = Signal.new() })
	methods.GetPlayers = function() return {} end
	local guid = 0
	services.HttpService = service("HttpService")
	methods.GenerateGUID = function(_, braces)
		guid += 1
		local s = string.format("%08X-0000-4000-8000-%012X", guid, guid)
		return braces == false and s or "{" .. s .. "}"
	end
	services.ReplicatedStorage = service("ReplicatedStorage")
	services.ServerStorage = service("ServerStorage")
	services.ServerScriptService = service("ServerScriptService")
	services.CollectionService = service("CollectionService")
	services.TweenService = service("TweenService")
	services.UserInputService = service("UserInputService")
	services.Workspace = service("Workspace")
	services.StarterGui = service("StarterGui")
	services.SoundService = service("SoundService")
	services.Lighting = service("Lighting")
	services.TextService = service("TextService")
	services.GuiService = service("GuiService")
	game = service("DataModel", { JobId = "00000000-0000-0000-0000-000000000000", PlaceId = 1, GameId = 1, PlaceVersion = 1 })
	methods.GetService = function(_, name)
		services[name] = services[name] or service(name)
		return services[name]
	end
	methods.BindToClose = function() end
	workspace = services.Workspace
	props[workspace].CurrentCamera = Instance.new("Camera")
	props[props[workspace].CurrentCamera].ViewportSize = vector.create(1920, 1080, 0)

	local function valueType(name, ctor)
		local mt = { __type = name }
		mt.__index = mt
		mt.__eq = function(a, b) for k, v in a do if b[k] ~= v then return false end end; return true end
		return mt, function(...) return setmetatable(ctor(...), mt) end
	end
	Vector3 = { new = function(x, y, z) return vector.create(x or 0, y or 0, z or 0) end, zero = vector.create(0, 0, 0), one = vector.create(1, 1, 1),
		xAxis = vector.create(1, 0, 0), yAxis = vector.create(0, 1, 0), zAxis = vector.create(0, 0, 1) }
	local _, v2 = valueType("Vector2", function(x, y) return { X = x or 0, Y = y or 0 } end)
	Vector2 = { new = v2, zero = v2(0, 0), one = v2(1, 1) }
	local _, udim = valueType("UDim", function(s, o) return { Scale = s or 0, Offset = o or 0 } end)
	UDim = { new = udim }
	local _, udim2 = valueType("UDim2", function(xs, xo, ys, yo) return { X = udim(xs, xo), Y = udim(ys, yo) } end)
	UDim2 = { new = udim2, fromScale = function(x, y) return udim2(x, 0, y, 0) end, fromOffset = function(x, y) return udim2(0, x, 0, y) end }
	local _, c3 = valueType("Color3", function(r, g, b) return { R = r or 0, G = g or 0, B = b or 0 } end)
	Color3 = { new = c3, fromRGB = function(r, g, b) return c3((r or 0) / 255, (g or 0) / 255, (b or 0) / 255) end, fromHSV = function(h, s, v) return c3(v, v, v) end }
	local _, cf = valueType("CFrame", function(x, y, z) return { Position = vector.create(x or 0, y or 0, z or 0) } end)
	CFrame = { new = cf, identity = cf(0, 0, 0) }
	local _, ti = valueType("TweenInfo", function(...) return { ... } end)
	TweenInfo = { new = ti }
	local _, rect = valueType("Rect", function(...) return { ... } end)
	Rect = { new = rect }
	local _, ns = valueType("NumberSequence", function(...) return { ... } end)
	NumberSequence = { new = ns }
	local _, cs = valueType("ColorSequence", function(...) return { ... } end)
	ColorSequence = { new = cs }
	local _, nr = valueType("NumberRange", function(a, b) return { Min = a, Max = b or a } end)
	NumberRange = { new = nr }
	local enumMeta = { __type = "EnumItem" }
	enumMeta.__index = enumMeta
	local enumItems = {}
	Enum = setmetatable({}, { __index = function(_, enumName)
		local e = setmetatable({}, { __type = "Enum", __index = function(t, item)
			local key = enumName .. "." .. item
			enumItems[key] = enumItems[key] or setmetatable({ Name = item, Value = 0, EnumType = enumName }, enumMeta)
			return enumItems[key]
		end })
		rawset(Enum, enumName, e)
		return e
	end })
	warn = function(...) end
	settings = function() return {} end
	DateTime = { now = function() return { UnixTimestamp = 1765700000 + math.floor(now), UnixTimestampMillis = (1765700000 + now) * 1000 } end }
	local realdebug = debug
	debug = setmetatable({ profilebegin = function() end, profileend = function() end, setmemorycategory = function() end,
		resetmemorycategory = function() end }, { __index = realdebug })
	__newSignal = Signal.new
	__newInstance = Instance.new
else
	-- Lets the engine run what was deferred: this thread queues itself behind it, three times over
	-- for work that defers more work, all inside the same frame.
	__flush = function(upto)
		if upto and upto > 0 then task.wait(upto) return end
		for _ = 1, 3 do
			task.defer(coroutine.running())
			coroutine.yield()
		end
	end
	__clock = os.clock
end

-- Times each candidate in turn, `rounds` times, and prints the middle timing of each, in
-- microseconds per call of `f`, which runs `n` operations. Taking turns means a busy spell on the
-- machine slows every candidate alike.
local function __bench(title, n, rounds, candidates)
	local times = {}
	for _, c in candidates do times[c[1]] = {} end
	for _ = 1, rounds do
		for _, c in candidates do
			local f = c[2]
			if c[3] then c[3]() end
			local t0 = __clock()
			f(n)
			local t = __clock() - t0
			table.insert(times[c[1]], t)
			-- On Roblox a frame passes between runs, untimed, so deferred work that __flush runs
			-- inside a run never nests deeper than the engine allows (80).
			if not __standin then task.wait() end
		end
	end
	for _, c in candidates do
		local list = times[c[1]]
		table.sort(list)
		print(string.format("%s | %s | %.3f us", title, c[1], list[math.ceil(#list / 2)] / n * 1e6))
	end
end
