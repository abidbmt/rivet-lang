-- STAND-IN for Roblox, off Roblox only, for research/bench. When `game` exists (on Roblox) this
-- whole block steps aside and the real engine is used. Written for these benchmarks: it does what
-- the libraries benchmarked here ask of Roblox, cheaply, and nothing more.
local __standin = game == nil
local __flush = function() end
local __frame = function() end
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
		local t = realtypeof(v)
		if t == "vector" then return "Vector3" end -- Vector3.new below makes Luau vectors
		return t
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
	-- Drops every thread waiting on a timer or deferred, as if the server had shut down.
	__drop = function() deferred = {}; timers = {} end
	__clock = function() return os.clock() end
	tick = function() return now end
	time = function() return now end
	local realos = os
	-- The clock starts at 1765700000 (2025-12-14); a benchmark sets `__epochBase` for another start.
	os = setmetatable({ time = function(t) if t then return realos.time(t) end return (__epochBase or 1765700000) + math.floor(now) end }, { __index = realos })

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
	-- The defaults of GUI objects that libraries read before they set them (as Roblox has them).
	local guiClasses = { Frame = true, TextLabel = true, TextButton = true, TextBox = true, ImageLabel = true,
		ImageButton = true, ScrollingFrame = true, CanvasGroup = true, ViewportFrame = true }
	local textDefaults = { TextLabel = "Label", TextButton = "Button", TextBox = "" }
	local function guiDefaults(data, className)
		data.Visible = true
		data.ZIndex = 1
		data.LayoutOrder = 0
		data.BackgroundTransparency = 0
		data.BorderSizePixel = 1
		data.Size = UDim2.new(0, 100, 0, 100)
		data.Position = UDim2.new(0, 0, 0, 0)
		data.AnchorPoint = Vector2.new(0, 0)
		data.AbsoluteSize = Vector2.new(100, 100)
		data.AbsolutePosition = Vector2.new(0, 0)
		data.BackgroundColor3 = Color3.new(1, 1, 1)
		data.AutomaticSize = Enum.AutomaticSize.None
		if textDefaults[className] then
			data.Text = textDefaults[className]
			data.TextSize = 14
			data.TextColor3 = Color3.new(0, 0, 0)
			data.TextBounds = Vector2.new(0, 0)
			data.TextTransparency = 0
			data.RichText = false
			data.TextWrapped = false
			data.FontFace = Font.new("rbxasset://fonts/families/LegacyArial.json")
		end
	end
	local function newInstance(className)
		local data = { ClassName = className, Name = className, _children = {}, _signals = {}, _attrs = {}, _tags = {} }
		if guiClasses[className] then guiDefaults(data, className) end
		if className == "UIListLayout" or className == "UIGridLayout" then data.AbsoluteContentSize = Vector2.new(0, 0) end
		if className == "ScreenGui" then data.AbsoluteSize = Vector2.new(1920, 1080); data.Enabled = true end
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
	local kinds = {
		GuiObject = guiClasses, GuiBase2d = setmetatable({ ScreenGui = true, BillboardGui = true, SurfaceGui = true }, { __index = guiClasses }),
		GuiButton = { TextButton = true, ImageButton = true }, LayerCollector = { ScreenGui = true, BillboardGui = true, SurfaceGui = true },
		UIGridStyleLayout = { UIListLayout = true, UIGridLayout = true, UITableLayout = true, UIPageLayout = true },
		BasePart = { Part = true, MeshPart = true, WedgePart = true, CornerWedgePart = true, TrussPart = true, SpawnLocation = true, Seat = true, VehicleSeat = true, UnionOperation = true },
		ValueBase = { IntValue = true, NumberValue = true, StringValue = true, BoolValue = true, ObjectValue = true, Vector3Value = true, CFrameValue = true, Color3Value = true },
		LuaSourceContainer = { Script = true, LocalScript = true, ModuleScript = true },
	}
	function methods.IsA(self, c)
		local class = props[self].ClassName
		return c == "Instance" or c == class or (kinds[c] ~= nil and kinds[c][class] == true)
	end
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
	function methods.RemoveTag(self, tag) props[self]._tags[tag] = nil end
	function methods.GetTags(self) local t = {}; for k in props[self]._tags do table.insert(t, k) end; return t end
	function methods.GetFullName(self) return props[self].Name end
	function methods.IsDescendantOf(self, other)
		local p = props[self].Parent
		while p do if p == other then return true end; p = props[p].Parent end
		return false
	end
	local events = { Destroying = true, Changed = true, ChildAdded = true, ChildRemoved = true, AncestryChanged = true, DescendantAdded = true, DescendantRemoving = true, Activated = true, MouseButton1Click = true, MouseEnter = true, MouseLeave = true, InputBegan = true, InputEnded = true, Touched = true,
		InputChanged = true, TouchStarted = true, TouchEnded = true, TouchMoved = true, TouchTap = true, TextBoxFocused = true, TextBoxFocusReleased = true,
		WindowFocused = true, WindowFocusReleased = true, LastInputTypeChanged = true, MouseMoved = true, MouseButton1Down = true, MouseButton1Up = true,
		MouseButton2Click = true, MouseButton2Down = true, MouseButton2Up = true, MouseWheelForward = true, MouseWheelBackward = true, FocusLost = true,
		Focused = true, SelectionGained = true, SelectionLost = true, TouchTapInWorld = true, Event = true, Died = true, HealthChanged = true,
		OnServerEvent = true, OnClientEvent = true }
	function methods.Fire(self, ...) -- a BindableEvent's
		local s = props[self]._signals.Event
		if s then s:Fire(...) end
	end
	-- A server with no players: what is sent to clients reaches nobody.
	function methods.FireAllClients() end
	function methods.FireClient() end
	Instance_.__type = "Instance"
	Instance_.__index = function(self, key)
		if type(key) ~= "string" then error(`invalid argument #2 (string expected, got {type(key)})`, 2) end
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
		if type(key) ~= "string" then error(`invalid argument #2 (string expected, got {type(key)})`, 2) end
		local d = props[self]
		if key == "Parent" then
			local old = d.Parent
			if old == value then return end
			-- A parent may be a bundle's folder, which does not list what is put under it.
			if old and props[old] then
				local list = props[old]._children
				local i = table.find(list, self)
				if i then table.remove(list, i) end
			end
			d.Parent = value
			if value and props[value] then table.insert(props[value]._children, self) end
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
			if type(className) ~= "string" then error(`invalid argument #1 to 'new' (string expected, got {type(className)})`, 2) end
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
	-- A server's answer; a benchmark sets __standin_client to load a library made for a client.
	methods.IsServer = function(self) return __standin_client ~= true end
	methods.IsClient = function(self) return __standin_client == true end
	-- A live server's answer; a benchmark sets __standin_studio to play a Studio playtest.
	methods.IsStudio = function(self) return __standin_studio == true end
	methods.IsRunning = function(self) return true end
	-- Roblox's server time: Unix seconds, moving with the stand-in's clock.
	methods.GetServerTimeNow = function(self) return (__epochBase or 1765700000) + now end
	methods.IsLoaded = function(self) return true end -- the DataModel's, as a client asks
	methods.IsRunMode = function(self) return false end -- a live server's answer
	methods.IsEdit = function(self) return false end
	methods.BindToRenderStep = function() end
	methods.UnbindFromRenderStep = function() end
	services.Players = service("Players", { PlayerAdded = Signal.new(), PlayerRemoving = Signal.new() })
	methods.GetPlayers = function() return {} end
	local guid = 0
	services.HttpService = service("HttpService")
	-- What a profiler reads of the server; no instance is counted.
	services.Stats = service("Stats", { InstanceCount = 0, DataReceiveKbps = 0, DataSendKbps = 0, HeartbeatTimeMs = 0, PhysicsStepTimeMs = 0 })
	-- Nothing leaves the machine: a request is answered at once, as if a local server took it.
	methods.RequestAsync = function(_, request) return { Success = true, StatusCode = 200, StatusMessage = "OK", Headers = {}, Body = "" } end
	-- A benchmark that runs servers in processes of their own numbers each with `__guidServer`.
	methods.GenerateGUID = function(_, braces)
		guid += 1
		local s = string.format("%08X-%04X-4000-8000-%012X", guid, __guidServer or 0, guid)
		return braces == false and s or "{" .. s .. "}"
	end
	local function json(v)
		local t = type(v)
		if t == "string" then
			return '"' .. string.gsub(v, '[%c"\\]', function(c) return string.format("\\u%04x", string.byte(c)) end) .. '"'
		elseif t == "number" or t == "boolean" then
			return tostring(v)
		elseif t == "table" then
			local parts = {}
			if #v > 0 or next(v) == nil then
				for _, x in v do table.insert(parts, json(x)) end
				return "[" .. table.concat(parts, ",") .. "]"
			end
			for k, x in v do table.insert(parts, json(tostring(k)) .. ":" .. json(x)) end
			table.sort(parts)
			return "{" .. table.concat(parts, ",") .. "}"
		end
		return "null"
	end
	methods.JSONEncode = function(_, v) return json(v) end
	services.ReplicatedStorage = service("ReplicatedStorage")
	services.ServerStorage = service("ServerStorage")
	-- The classes a UI library may ask about by name (Vide's jsx lists them through ReflectionService).
	services.ReflectionService = service("ReflectionService", { GetClasses = function()
		local list = {}
		for _, name in { "Frame", "TextLabel", "TextButton", "TextBox", "ImageLabel", "ImageButton", "ScrollingFrame",
			"ScreenGui", "BillboardGui", "SurfaceGui", "CanvasGroup", "ViewportFrame", "UIListLayout", "UIGridLayout",
			"UIPadding", "UICorner", "UIStroke", "UIGradient", "UIScale", "UISizeConstraint", "UIAspectRatioConstraint", "Folder" } do
			table.insert(list, { Name = name })
		end
		return list
	end })
	services.ServerScriptService = service("ServerScriptService")
	services.CollectionService = service("CollectionService")
	services.TweenService = service("TweenService")
	services.UserInputService = service("UserInputService", { GetMouseLocation = function() return Vector2.new(0, 0) end, IsKeyDown = function() return false end, IsMouseButtonPressed = function() return false end, GetFocusedTextBox = function() return nil end, GetKeysPressed = function() return {} end, GetMouseButtonsPressed = function() return {} end, MouseEnabled = true, KeyboardEnabled = true, TouchEnabled = false, GamepadEnabled = false })
	services.Workspace = service("Workspace")
	services.StarterGui = service("StarterGui")
	services.SoundService = service("SoundService")
	services.Lighting = service("Lighting")
	-- A character is half as wide as the text is tall, and a line is as tall as the text.
	services.TextService = service("TextService", { GetTextSize = function(_, text, size, _, frame)
		local width = math.min(#text * size / 2, frame and frame.X or math.huge)
		return Vector2.new(width, size)
	end })
	services.GuiService = service("GuiService", { GetGuiInset = function() return Vector2.new(0, 0), Vector2.new(0, 0) end })
	-- ServerRestartScheduled (in Roblox's API, compiler/roblox/api.txt) never fires here: Anvil's saves listen to it.
	game = service("DataModel", {
		JobId = "00000000-0000-0000-0000-000000000000",
		PlaceId = 1,
		GameId = 1,
		PlaceVersion = 1,
		ServerRestartScheduled = Signal.new(),
	})
	-- Services sit under game, so IsDescendantOf(game) holds for what is parented into them.
	local function adopt(s) props[s].Parent = game; table.insert(props[game]._children, s) end
	for _, s in services do adopt(s) end
	methods.GetService = function(_, name)
		if not services[name] then services[name] = service(name); adopt(services[name]) end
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
	local v2mt, v2 = valueType("Vector2", function(x, y) return { X = x or 0, Y = y or 0 } end)
	local function num2(v) if typeof(v) == "number" then return v, v end return v.X, v.Y end
	v2mt.__add = function(a, b) local bx, by = num2(b); return v2(a.X + bx, a.Y + by) end
	v2mt.__sub = function(a, b) local bx, by = num2(b); return v2(a.X - bx, a.Y - by) end
	v2mt.__mul = function(a, b) if type(a) == "number" then a, b = b, a end local bx, by = num2(b); return v2(a.X * bx, a.Y * by) end
	v2mt.__div = function(a, b) local bx, by = num2(b); return v2(a.X / bx, a.Y / by) end
	v2mt.__unm = function(a) return v2(-a.X, -a.Y) end
	v2mt.Max = function(a, b) return v2(math.max(a.X, b.X), math.max(a.Y, b.Y)) end
	v2mt.Min = function(a, b) return v2(math.min(a.X, b.X), math.min(a.Y, b.Y)) end
	v2mt.Abs = function(a) return v2(math.abs(a.X), math.abs(a.Y)) end
	v2mt.Lerp = function(a, b, t) return v2(a.X + (b.X - a.X) * t, a.Y + (b.Y - a.Y) * t) end
	v2mt.Dot = function(a, b) return a.X * b.X + a.Y * b.Y end
	v2mt.__index = function(v, k)
		if k == "Magnitude" then return math.sqrt(v.X * v.X + v.Y * v.Y) end
		if k == "Unit" then local m = math.sqrt(v.X * v.X + v.Y * v.Y); return if m == 0 then v2(0 / 0, 0 / 0) else v2(v.X / m, v.Y / m) end
		return rawget(v2mt, k)
	end
	Vector2 = { new = v2, zero = v2(0, 0), one = v2(1, 1), xAxis = v2(1, 0), yAxis = v2(0, 1) }
	local udmt, udim = valueType("UDim", function(s, o) return { Scale = s or 0, Offset = o or 0 } end)
	udmt.__add = function(a, b) return udim(a.Scale + b.Scale, a.Offset + b.Offset) end
	udmt.__sub = function(a, b) return udim(a.Scale - b.Scale, a.Offset - b.Offset) end
	UDim = { new = udim }
	local ud2mt, udim2 = valueType("UDim2", function(xs, xo, ys, yo)
		if typeof(xs) == "UDim" then return { X = xs, Y = xo } end
		return { X = udim(xs, xo), Y = udim(ys, yo) }
	end)
	ud2mt.__add = function(a, b) return udim2(a.X + b.X, a.Y + b.Y) end
	ud2mt.__sub = function(a, b) return udim2(a.X - b.X, a.Y - b.Y) end
	ud2mt.Lerp = function(a, b, t) return udim2(a.X.Scale + (b.X.Scale - a.X.Scale) * t, a.X.Offset + (b.X.Offset - a.X.Offset) * t, a.Y.Scale + (b.Y.Scale - a.Y.Scale) * t, a.Y.Offset + (b.Y.Offset - a.Y.Offset) * t) end
	UDim2 = { new = udim2, fromScale = function(x, y) return udim2(x, 0, y, 0) end, fromOffset = function(x, y) return udim2(0, x, 0, y) end }
	local c3mt, c3 = valueType("Color3", function(r, g, b) return { R = r or 0, G = g or 0, B = b or 0 } end)
	c3mt.Lerp = function(a, b, t) return c3(a.R + (b.R - a.R) * t, a.G + (b.G - a.G) * t, a.B + (b.B - a.B) * t) end
	c3mt.ToHSV = function(a) return 0, 0, math.max(a.R, a.G, a.B) end
	c3mt.ToHex = function(a) return string.format("%02x%02x%02x", a.R * 255, a.G * 255, a.B * 255) end
	Color3 = { new = c3, fromRGB = function(r, g, b) return c3((r or 0) / 255, (g or 0) / 255, (b or 0) / 255) end, fromHSV = function(h, s, v) return c3(v, v, v) end,
		fromHex = function() return c3(0, 0, 0) end }
	local _, font = valueType("Font", function(family, weight, style) return { Family = family, Weight = weight, Style = style } end)
	Font = { new = font, fromEnum = function(e) return font(tostring(e)) end, fromName = function(n) return font(n) end, fromId = function(id) return font(tostring(id)) end }
	local _, brick = valueType("BrickColor", function(n) return { Name = tostring(n), Color = c3(0, 0, 0) } end)
	BrickColor = { new = brick }
	local cfmt, cf = valueType("CFrame", function(x, y, z) return { Position = vector.create(x or 0, y or 0, z or 0) } end)
	cfmt.__mul = function(a, b) return if typeof(b) == "CFrame" then cf(0, 0, 0) else b end
	-- What a library asks of a CFrame as it loads: rotations as numbers, all 0 here.
	setmetatable(cfmt, { __index = function() return function() return 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 end end })
	-- A library may make CFrames as it loads, as tables of rotations (packing); none is read here.
	CFrame = setmetatable({ new = cf, identity = cf(0, 0, 0) }, { __index = function() return function() return cf(0, 0, 0) end end })
	local _, ti = valueType("TweenInfo", function(...) return { ... } end)
	TweenInfo = { new = ti }
	local _, rect = valueType("Rect", function(a, b, c, d)
		local min, max
		if typeof(a) == "Vector2" then min, max = a, b
		else min, max = v2(a or 0, b or 0), v2(c or 0, d or 0) end
		return { Min = min, Max = max, Width = max.X - min.X, Height = max.Y - min.Y }
	end)
	Rect = { new = rect }
	-- Types a library names but these benchmarks never use: made, never read.
	local function unused(name) local _, make = valueType(name, function(...) return { ... } end); return { new = make } end
	Axes, Faces, PhysicalProperties, Ray = unused("Axes"), unused("Faces"), unused("PhysicalProperties"), unused("Ray")
	Region3, Region3int16, Vector2int16, Vector3int16 = unused("Region3"), unused("Region3int16"), unused("Vector2int16"), unused("Vector3int16")
	ColorSequenceKeypoint, NumberSequenceKeypoint = unused("ColorSequenceKeypoint"), unused("NumberSequenceKeypoint")
	FloatCurveKey, RotationCurveKey, PathWaypoint, CatalogSearchParams = unused("FloatCurveKey"), unused("RotationCurveKey"), unused("PathWaypoint"), unused("CatalogSearchParams")
	OverlapParams, RaycastParams, Content = OverlapParams or unused("OverlapParams"), RaycastParams or unused("RaycastParams"), unused("Content")
	-- One VM, so a shared table is a table, and SharedTableRegistry keeps one by name.
	SharedTable = {
		new = function(t) return if t then table.clone(t) else {} end,
		increment = function(t, k, d) local old = t[k]; t[k] = old + d; return old end,
		update = function(t, k, f) t[k] = f(t[k]) end,
		clear = table.clear, clone = function(t) return table.clone(t) end,
		size = function(t) local n = 0; for _ in t do n += 1 end; return n end,
	}
	local sharedTables = {}
	methods.GetSharedTable = function(_, name) sharedTables[name] = sharedTables[name] or {}; return sharedTables[name] end
	methods.SetSharedTable = function(_, name, t) sharedTables[name] = t end
	local _, ns = valueType("NumberSequence", function(...) return { ... } end)
	NumberSequence = { new = ns }
	local _, cs = valueType("ColorSequence", function(...) return { ... } end)
	ColorSequence = { new = cs }
	local _, nr = valueType("NumberRange", function(a, b) return { Min = a, Max = b or a } end)
	NumberRange = { new = nr }
	local enumMeta = { __type = "EnumItem" }
	enumMeta.__index = enumMeta
	local enumItems = {}
	-- The values that a library compares; every other item's Value is 0.
	local enumValues = { AnalyticsLogLevel = { Trace = 0, Debug = 1, Information = 2, Warning = 3, Error = 4, Fatal = 5 } }
	Enum = setmetatable({}, { __index = function(_, enumName)
		if enumName == "GetEnums" then return function() return {} end end
		local e = setmetatable({}, { __type = "Enum", __index = function(t, item)
			if item == "FromName" then return function(_, name) return t[name] end end
			if item == "GetEnumItems" then return function() return {} end end
			local key = enumName .. "." .. item
			enumItems[key] = enumItems[key] or setmetatable({ Name = item, Value = enumValues[enumName] and enumValues[enumName][item] or 0, EnumType = enumName }, enumMeta)
			return enumItems[key]
		end })
		rawset(Enum, enumName, e)
		return e
	end })
	warn = function(...) end
	-- One frame off Roblox: time moves a sixtieth of a second, deferred work runs, and the frame's
	-- RunService events fire, as a server's would.
	__frame = function(dt)
		dt = dt or 1 / 60
		__flush(dt)
		local RunService = game:GetService("RunService")
		RunService.Stepped:Fire(time(), dt)
		RunService.PreSimulation:Fire(dt)
		RunService.PostSimulation:Fire(dt)
		RunService.Heartbeat:Fire(dt)
		__flush()
	end
	settings = function() return {} end
	Random = { new = function()
		return {
			NextNumber = function(_, a, b) return (a or 0) + math.random() * ((b or 1) - (a or 0)) end,
			-- math.random takes ints only, and Roblox's Random takes any whole number.
			NextInteger = function(_, a, b) return a + math.floor(math.random() * (b - a + 1)) end,
		}
	end }
	local dateTime = {}
	dateTime.__index = dateTime
	function dateTime.ToUniversalTime(self)
		local t = realos.date("!*t", self.UnixTimestamp)
		return { Year = t.year, Month = t.month, Day = t.day, Hour = t.hour, Minute = t.min, Second = t.sec, Millisecond = self.UnixTimestampMillis % 1000 }
	end
	dateTime.ToLocalTime = dateTime.ToUniversalTime -- a server's clock is UTC
	function dateTime.ToIsoDate(self)
		return realos.date("!%Y-%m-%dT%H:%M:%SZ", self.UnixTimestamp)
	end
	function dateTime.FormatUniversalTime(self, format)
		local t = self:ToUniversalTime()
		local out = string.gsub(format, "YYYY", string.format("%04d", t.Year))
		for token, value in { MM = t.Month, DD = t.Day, HH = t.Hour, mm = t.Minute, ss = t.Second } do
			out = string.gsub(out, token, string.format("%02d", value))
		end
		return out
	end
	dateTime.FormatLocalTime = dateTime.FormatUniversalTime
	local function fromMillis(ms)
		return setmetatable({ UnixTimestamp = ms // 1000, UnixTimestampMillis = ms }, dateTime)
	end
	DateTime = {
		now = function() return fromMillis(math.floor(((__epochBase or 1765700000) + now) * 1000)) end,
		fromUnixTimestampMillis = fromMillis,
		fromUnixTimestamp = function(s) return fromMillis(s * 1000) end,
		fromIsoDate = function(text)
			local y, mo, d, h, mi, s = string.match(text, "^(%d+)-(%d+)-(%d+)T(%d+):(%d+):(%d+)")
			if not y then return nil end
			local days = realos.time({ year = tonumber(y), month = tonumber(mo), day = tonumber(d), hour = 12 }) // 86400
			return fromMillis((days * 86400 + tonumber(h) * 3600 + tonumber(mi) * 60 + tonumber(s)) * 1000)
		end,
	}
	local realdebug = debug
	debug = setmetatable({ profilebegin = function() end, profileend = function() end, setmemorycategory = function() end,
		resetmemorycategory = function() end, getmemorycategory = function() return "" end }, { __index = realdebug })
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
