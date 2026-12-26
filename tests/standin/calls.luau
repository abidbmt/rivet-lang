-- What a game calls on Roblox, asked of Rivet's stand-in server and a real
-- one: `python3 tests/standin/check.py` runs it on both. Only answers that are
-- the same each time are here: a tween's frames are not.
local out = {}
local function show(v)
	return if type(v) == "number" then string.format("%.17g", v) else tostring(v)
end
local function ask(k, f)
	local r = table.pack(pcall(f))
	local t = {}
	for i = 2, r.n do
		t[i - 1] = show(r[i])
	end
	table.insert(out, `{k} = {if r[1] then "" else "stops: "}{table.concat(t, " ")}`)
end

-- Every easing style, to the last digit
local TS = game:GetService("TweenService")
for _, s in { "Linear", "Sine", "Quad", "Cubic", "Quart", "Quint", "Exponential", "Circular", "Back", "Bounce", "Elastic" } do
	for _, d in { "In", "Out", "InOut" } do
		ask(`ease {s} {d}`, function()
			local t = {}
			for i = 0, 20 do
				table.insert(t, show(TS:GetValue(i / 20, Enum.EasingStyle[s], Enum.EasingDirection[d])))
			end
			return table.concat(t, " ")
		end)
	end
end
local function part(at, size)
	local p = Instance.new("Part"); p.Anchored = true; p.Position = at or Vector3.zero; p.Size = size or Vector3.new(4, 4, 4); p.Parent = workspace
	return p
end
local p = part()
ask("tween name", function() local tw = TS:Create(p, TweenInfo.new(), { Transparency = 1 }); return tw.Name, tw.Parent, tw.Instance, tw.PlaybackState, tw.ClassName end)
ask("events in order", function()
	local log, q = {}, part()
	local tw = TS:Create(q, TweenInfo.new(0.05, Enum.EasingStyle.Linear), { Transparency = 1 })
	tw.Completed:Connect(function(s) table.insert(log, `completed {s.Name} at {q.Transparency}, {tw.PlaybackState.Name}`) end)
	tw:GetPropertyChangedSignal("PlaybackState"):Connect(function() table.insert(log, tw.PlaybackState.Name) end)
	tw:Play()
	table.insert(log, `{tw.PlaybackState.Name} at {q.Transparency}`)
	task.wait(0.2)
	return table.concat(log, "; ")
end)
ask("mismatch", function() return TS:Create(p, TweenInfo.new(1), { Transparency = "x" }) end)
ask("no such", function() return TS:Create(p, TweenInfo.new(1), { Nope = 1 }) end)
ask("cannot", function() return TS:Create(p, TweenInfo.new(1), { Name = "a" }) end)
ask("nil instance", function() return TS:Create(nil, TweenInfo.new(1), { Transparency = 1 }) end)
ask("int", function() local v = Instance.new("IntValue"); local t = TS:Create(v, TweenInfo.new(0.1), { Value = 10 }); t:Play(); t.Completed:Wait(); return v.Value end)
ask("bool", function() local v = Instance.new("BoolValue"); local t = TS:Create(v, TweenInfo.new(0.1), { Value = true }); t:Play(); local a = v.Value; task.wait(0.05); local b = v.Value; t.Completed:Wait(); return a, b, v.Value end)
ask("outside the game", function() local q = Instance.new("Part"); local t = TS:Create(q, TweenInfo.new(0.1), { Transparency = 1 }); t:Play(); local s = t.Completed:Wait(); return q.Transparency, s end)
ask("cancel", function() local q = part(); local t = TS:Create(q, TweenInfo.new(0.3, Enum.EasingStyle.Linear), { Transparency = 1 }); local got; t.Completed:Connect(function(s) got = s end); t:Play(); task.wait(0.1); t:Cancel(); local s = t.PlaybackState; local mid = q.Transparency > 0 and q.Transparency < 1; task.wait(0.4); return s, mid, got, q.Transparency < 1, t.PlaybackState end)
ask("pause", function() local q = part(); local t = TS:Create(q, TweenInfo.new(0.2, Enum.EasingStyle.Linear), { Transparency = 1 }); local got; t.Completed:Connect(function(s) got = s end); t:Play(); task.wait(0.1); t:Pause(); local s = t.PlaybackState; task.wait(0.3); local g = got; local half = q.Transparency < 1; t:Play(); t.Completed:Wait(); return s, g, half, q.Transparency, t.PlaybackState end)
ask("overlap", function() local q = part(); local a = TS:Create(q, TweenInfo.new(0.3), { Transparency = 1 }); local b = TS:Create(q, TweenInfo.new(0.1), { Transparency = 0.5 }); local got; a.Completed:Connect(function(s) got = s end); a:Play(); task.wait(0.05); b:Play(); local s0 = a.PlaybackState; b.Completed:Wait(); task.wait(0.4); return s0, got, a.PlaybackState, q.Transparency end)
ask("two properties", function() local q = part(); local a = TS:Create(q, TweenInfo.new(0.3), { Transparency = 1, Reflectance = 1 }); local b = TS:Create(q, TweenInfo.new(0.1), { Transparency = 0.5 }); local got; a.Completed:Connect(function(s) got = s end); a:Play(); task.wait(0.05); b:Play(); b.Completed:Wait(); task.wait(0.4); return got, a.PlaybackState, q.Transparency, q.Reflectance end)
ask("reverses", function() local q = part(); local t = TS:Create(q, TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, true), { Transparency = 1 }); local t0 = os.clock(); t:Play(); local n = 0; local top = 0; local c = q:GetPropertyChangedSignal("Transparency"):Connect(function() top = math.max(top, q.Transparency) end); t.Completed:Wait(); local took = os.clock() - t0; return q.Transparency, top > 0.7, took > 0.18 and took < 0.26 end)
ask("repeats", function() local q = part(); local t = TS:Create(q, TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 2), { Transparency = 1 }); local t0 = os.clock(); t:Play(); t.Completed:Wait(); local took = os.clock() - t0; return q.Transparency, took > 0.28 and took < 0.36 end)
ask("delay", function() local q = part(); local t = TS:Create(q, TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0.2), { Transparency = 1 }); t:Play(); local a = t.PlaybackState; task.wait(0.1); local b, v = t.PlaybackState, q.Transparency; t.Completed:Wait(); return a, b, v, q.Transparency end)
ask("zero", function() local q = part(); local t = TS:Create(q, TweenInfo.new(0), { Transparency = 1 }); t:Play(); local a, v = t.PlaybackState, q.Transparency; t.Completed:Wait(); return a, v, q.Transparency end)
ask("again", function() local q = part(); local t = TS:Create(q, TweenInfo.new(0.05), { Transparency = 1 }); t:Play(); t.Completed:Wait(); q.Transparency = 0; t:Play(); t.Completed:Wait(); return q.Transparency end)
ask("destroyed", function() local q = part(); local t = TS:Create(q, TweenInfo.new(0.1), { Transparency = 1 }); local got; t.Completed:Connect(function(s) got = s end); t:Play(); q:Destroy(); task.wait(0.3); return got, t.PlaybackState, q.Transparency end)
ask("cframe", function() local q = part(); local a, b = CFrame.Angles(0.1, 0.2, 0.3), CFrame.new(3, 4, 5) * CFrame.Angles(1, -0.4, 0.2); q.CFrame = a; local t = TS:Create(q, TweenInfo.new(0.1, Enum.EasingStyle.Linear), { CFrame = b }); t:Play(); t.Completed:Wait(); return q.CFrame == b end)
ask("set while playing", function() local q = part(); local t = TS:Create(q, TweenInfo.new(0.2, Enum.EasingStyle.Linear), { Transparency = 1 }); t:Play(); task.wait(0.05); q.Transparency = 0; task.wait(0.05); local v = q.Transparency; t.Completed:Wait(); return v > 0.3, q.Transparency end)
-- Bindables
ask("bindable", function()
	local b = Instance.new("BindableEvent"); local got = {}
	local tab = setmetatable({ 1, 2 }, { __index = { a = 1 } })
	b.Event:Connect(function(x, t, n) table.insert(got, `{x} {t == tab} {getmetatable(t)} {#t} {n}`) end)
	b:Fire(1, tab, nil); local now = #got; task.wait(); return now, got[1], b.Name
end)
ask("bindable mixed", function() local b = Instance.new("BindableEvent"); local got; b.Event:Connect(function(t) got = t end); b:Fire({ 1, 2, a = 3 }); task.wait(); return got[1], got[2], got.a end)
ask("bindable keys", function() local b = Instance.new("BindableEvent"); local got; b.Event:Connect(function(t) got = t end); b:Fire({ [5] = 1, [Vector3.new(1, 2, 3)] = 2, f = print, i = workspace }); task.wait(); local ks = {}; for k, v in got do table.insert(ks, `{typeof(k)} {k} {typeof(v)}`) end; table.sort(ks); return table.concat(ks, "; ") end)
ask("function", function()
	local f = Instance.new("BindableFunction"); f.OnInvoke = function(a, b) task.wait(0.05) return a + b, "x" end
	return f:Invoke(1, 2)
end)
ask("function stops", function() local f = Instance.new("BindableFunction"); f.OnInvoke = function() error("no") end; return f:Invoke() end)
ask("function none", function() local f = Instance.new("BindableFunction"); local done = false; local th = task.spawn(function() f:Invoke() done = true end); task.wait(0.2); local w = done; f.OnInvoke = function() end; task.wait(0.1); return w, done end)
ask("read OnInvoke", function() local f = Instance.new("BindableFunction"); return f.OnInvoke end)
-- Boxes
local Z = Vector3.new(1000, 500, 1000)
local function box(name, at, size, turn) local q = Instance.new("Part"); q.Name = name; q.Anchored = true; q.Size = size or Vector3.one * 2; q.CFrame = CFrame.new(Z + at) * (turn or CFrame.identity); q.Parent = workspace; return q end
local function names(t) local n = {}; for i, q in t do n[i] = q.Name end; table.sort(n); return `{#t}: ` .. table.concat(n, ",") end
local a = box("a", Vector3.new(0, 0, 0)); local b = box("b", Vector3.new(3, 0, 0)); local c = box("c", Vector3.new(0, 3, 0), nil, CFrame.Angles(0, 0, math.pi / 4)); local d = box("d", Vector3.new(20, 0, 0)); d.CanQuery = false; d.CanCollide = false
local e = box("e", Vector3.new(30, 0, 0)); e.CanCollide = false; local g = box("g", Vector3.new(30, 0, 0)); local ball = box("ball", Vector3.new(40, 0, 0), Vector3.one * 4); ball.Shape = Enum.PartType.Ball
local function at(v, size, params, turn) return names(workspace:GetPartBoundsInBox(CFrame.new(Z + v) * (turn or CFrame.identity), size or Vector3.one * 2, params)) end
ask("box here", function() return at(Vector3.zero) end)
for _, x in { 1.9, 1.99, 1.999, 2, 2.0001, 2.001, 2.01, 2.1 } do ask(`box beside {x}`, function() return at(Vector3.new(-x, 0, 0)) end) end
for _, y in { 5.3, 5.4, 5.41, 5.42, 5.43, 5.5 } do ask(`box over turned {y}`, function() return at(Vector3.new(0, y, 0)) end) end
ask("box all", function() return at(Vector3.new(0, 0, 0), Vector3.one * 100) end)
ask("box no query", function() return at(Vector3.new(20, 0, 0)) end)
ask("box ball corner", function() return at(Vector3.new(41.9, 1.9, 1.9), Vector3.one * 0.1) end)
ask("box flat", function() return at(Vector3.zero, Vector3.zero) end)
ask("box turned", function() return at(Vector3.new(-2.3, 0, 0), nil, nil, CFrame.Angles(0, 0, math.pi / 4)) end)
ask("box negative", function() return at(Vector3.zero, Vector3.new(-2, 2, 2)) end)
local function params(f) local o = OverlapParams.new(); f(o); return o end
ask("overlap defaults", function() local o = OverlapParams.new(); return #o.FilterDescendantsInstances, o.FilterType, o.MaxParts, o.CollisionGroup, o.RespectCanCollide, o.BruteForceAllSlow, o.Tolerance end)
ask("box most 2", function() return #workspace:GetPartBoundsInBox(CFrame.new(Z), Vector3.one * 100, params(function(o) o.MaxParts = 2 end)) end)
ask("box collides", function() return at(Vector3.new(30, 0, 0), nil, params(function(o) o.RespectCanCollide = true end)) end)
ask("box exclude", function() return at(Vector3.zero, Vector3.one * 100, params(function(o) o.FilterDescendantsInstances = { a, b } end)) end)
ask("box include", function() return at(Vector3.zero, Vector3.one * 100, params(function(o) o.FilterType = Enum.RaycastFilterType.Include; o.FilterDescendantsInstances = { a, b } end)) end)
for _, r in { 1.9, 2, 2.0001, 2.01 } do ask(`radius {r}`, function() return names(workspace:GetPartBoundsInRadius(Z + Vector3.new(-3, 0, 0), r)) end) end
ask("radius ball", function() return names(workspace:GetPartBoundsInRadius(Z + Vector3.new(41.9, 1.9, 1.9), 0.1)) end)
-- groups
local PS = game:GetService("PhysicsService")
ask("register", function() PS:RegisterCollisionGroup("X1"); PS:RegisterCollisionGroup("X2"); return PS:IsCollisionGroupRegistered("X1"), PS:IsCollisionGroupRegistered("X3"), PS:CollisionGroupsAreCollidable("X1", "X2"), PS:CollisionGroupsAreCollidable("X1", "X1") end)
ask("register twice", function() PS:RegisterCollisionGroup("X1") end)
ask("not collidable", function() PS:CollisionGroupSetCollidable("X1", "X2", false); return PS:CollisionGroupsAreCollidable("X1", "X2"), PS:CollisionGroupsAreCollidable("X2", "X1") end)
ask("unknown group", function() PS:CollisionGroupSetCollidable("X1", "X9", false) end)
ask("unknown are", function() return PS:CollisionGroupsAreCollidable("X1", "X9") end)
ask("part unknown group", function() local q = part(); q.CollisionGroup = "X9"; return q.CollisionGroup end)
ask("ray by group", function() a.CollisionGroup = "X1"; local r = RaycastParams.new(); r.CollisionGroup = "X2"; local h1 = workspace:Raycast(Z + Vector3.new(0, 0, -10), Vector3.new(0, 0, 20), r); r.CollisionGroup = "X1"; local h2 = workspace:Raycast(Z + Vector3.new(0, 0, -10), Vector3.new(0, 0, 20), r); return h1, h2 and h2.Instance end)
ask("box by group", function() return at(Vector3.zero, nil, params(function(o) o.CollisionGroup = "X2" end)), at(Vector3.zero, nil, params(function(o) o.CollisionGroup = "X1" end)) end)
ask("ray unknown group", function() local r = RaycastParams.new(); r.CollisionGroup = "X9"; return workspace:Raycast(Z + Vector3.new(0, 0, -10), Vector3.new(0, 0, 20), r).Instance end)
-- others
ask("filter", function() local r = game:GetService("TextService"):FilterStringAsync("hello", 4000000123); return r:GetNonChatStringForBroadcastAsync() end)
ask("BrickColor.random", function() return typeof(BrickColor.random()), typeof(BrickColor.Random()) end)
ask("from when", function() local q = Instance.new("NumberValue"); local t = TS:Create(q, TweenInfo.new(0.1, Enum.EasingStyle.Linear), { Value = 10 }); q.Value = 5; t:Play(); RS.Heartbeat:Wait(); return q.Value > 5 end)
ask("cancel before", function() local q = Instance.new("NumberValue"); local t = TS:Create(q, TweenInfo.new(0.1), { Value = 10 }); local got; t.Completed:Connect(function(s) got = s end); t:Cancel(); task.wait(0.1); return t.PlaybackState, got end)
ask("pause before", function() local q = Instance.new("NumberValue"); local t = TS:Create(q, TweenInfo.new(0.1), { Value = 10 }); t:Pause(); return t.PlaybackState end)
ask("cancel after", function() local q = Instance.new("NumberValue"); local t = TS:Create(q, TweenInfo.new(0.05), { Value = 10 }); t:Play(); t.Completed:Wait(); local got; t.Completed:Connect(function(s) got = s end); t:Cancel(); task.wait(0.1); return t.PlaybackState, got end)
ask("no properties", function() local t = TS:Create(Instance.new("Part"), TweenInfo.new(0.1), {}); t:Play(); return t.Completed:Wait() end)
ask("forever", function() local q = Instance.new("NumberValue"); local t = TS:Create(q, TweenInfo.new(0.05, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Value = 1 }); t:Play(); task.wait(0.3); return t.PlaybackState end)
ask("int to number", function() return TS:Create(Instance.new("Part"), TweenInfo.new(0.1), { Position = 3 }) end)
ask("tween info read", function() local t = TS:Create(Instance.new("Part"), TweenInfo.new(0.5), { Transparency = 1 }); return t.TweenInfo.Time, t.TweenInfo.EasingStyle end)
ask("again from here", function() local q = Instance.new("NumberValue"); local t = TS:Create(q, TweenInfo.new(0.2, Enum.EasingStyle.Linear), { Value = 1 }); t:Play(); task.wait(0.1); t:Cancel(); local v = q.Value; t:Play(); task.wait(0.1); return q.Value > v, q.Value < 0.9 end)
ask("delays each round", function() local q = Instance.new("NumberValue"); local t = TS:Create(q, TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 1, true, 0.1), { Value = 1 }); local st = {}; t:GetPropertyChangedSignal("PlaybackState"):Connect(function() table.insert(st, t.PlaybackState.Name) end); t:Play(); t.Completed:Wait(); task.wait(); return table.concat(st, " "), q.Value end)
for _, w in { { "BoolValue", "Value", false, true }, { "BoolValue", "Value", true, false } } do
	ask(`bool from {w[3]}`, function() local v = Instance.new(w[1]); v.Value = w[3]; local t = TS:Create(v, TweenInfo.new(0.2), { Value = w[4] }); t:Play(); task.wait(0.1); local mid = v.Value; t.Completed:Wait(); return mid, v.Value end)
end
-- How each kind of value goes: a second value goes from 0 to 1 beside it.
for _, m in {
	{ "NumberValue", "Value", 0, 10 }, { "Part", "Transparency", 0, 1 }, { "Frame", "ZIndex", 0, 100 },
	{ "Vector3Value", "Value", Vector3.zero, Vector3.new(1, 2, 4) }, { "Color3Value", "Value", Color3.new(), Color3.new(1, 0.5, 0) },
	{ "Frame", "Size", UDim2.new(), UDim2.new(1, 100, 0.5, -100) }, { "UICorner", "CornerRadius", UDim.new(0, 0), UDim.new(1, 100) },
	{ "Frame", "AnchorPoint", Vector2.zero, Vector2.one }, { "CFrameValue", "Value", CFrame.identity, CFrame.Angles(1, 2, 3) + Vector3.one },
} do
	ask(`goes {m[1]} {m[2]}`, function()
		local v, g = Instance.new(m[1]), Instance.new("NumberValue")
		v[m[2]] = m[3]
		TS:Create(v, TweenInfo.new(0.2, Enum.EasingStyle.Linear), { [m[2]] = m[4] }):Play()
		TS:Create(g, TweenInfo.new(0.2, Enum.EasingStyle.Linear), { Value = 1 }):Play()
		task.wait(0.1)
		local t, x = g.Value, v[m[2]]
		local kind = typeof(x)
		if kind == "number" then
			return math.abs(x - m[4] * t) < (if m[2] == "ZIndex" then 0.501 else 1e-6 * m[4]), if m[2] == "ZIndex" then x % 1 else 0
		elseif kind == "UDim2" then
			return math.abs(x.X.Offset - 100 * t) < 0.501, math.abs(x.X.Scale - t) < 1e-6, math.abs(x.Y.Offset + 100 * t) < 0.501
		elseif kind == "UDim" then
			return math.abs(x.Offset - 100 * t) < 0.501, math.abs(x.Scale - t) < 1e-6
		elseif kind == "Color3" then
			return math.abs(x.R - t) < 1e-6, math.abs(x.G - t / 2) < 1e-6
		elseif kind == "CFrame" then
			return x:FuzzyEq(m[4]:Lerp(CFrame.identity, 1 - t), 1e-5)
		end
		return x:FuzzyEq(m[4] * t, 1e-5)
	end)
end
-- What an Instance is called before the game names it
for _, c in { "BindableEvent", "BindableFunction", "RemoteEvent", "IntValue", "StringValue", "ObjectValue", "CFrameValue", "Part", "Attachment", "Sound", "Humanoid", "Frame" } do
	ask(`named {c}`, function() return Instance.new(c).Name end)
end
-- BrickColors
for _, n in { 1, 127, 333, 216, 345, 1032, 1017, 1005, 4, 194 } do
	ask(`brick {n}`, function() local b = BrickColor.new(n); return b.Name, b.Number, b.r, b.g, b.b end)
end
for _, n in { "Gold", "Rust", "Lilac", "Deep orange", "Bright red", "no such", "Institutional white" } do
	ask(`brick called {n}`, function() return BrickColor.new(n).Number end)
end
ask("palette", function() local n = {}; for i = 0, 127 do n[i + 1] = BrickColor.palette(i).Number end; return table.concat(n, " ") end)
ask("nearest bricks", function()
	local n = {}
	for i = 1, 200 do n[i] = BrickColor.new(Color3.fromRGB(i * 37 % 256, i * 91 % 256, i * 153 % 256)).Number end
	return table.concat(n, " ")
end)
ask("brick of three", function() return BrickColor.new(0.9, 0.1, 0.1) end)
-- An ordered data store, only read
ask("ordered, empty", function() local s = game:GetService("DataStoreService"):GetOrderedDataStore("rivet-nothing"); local p = s:GetSortedAsync(false, 10); return #p:GetCurrentPage(), p.IsFinished end)
ask("ordered, past the end", function() local s = game:GetService("DataStoreService"):GetOrderedDataStore("rivet-nothing"); s:GetSortedAsync(false, 10):AdvanceToNextPageAsync() end)
ask("ordered, not whole", function() game:GetService("DataStoreService"):GetOrderedDataStore("rivet-nothing"):SetAsync("a", 1.5) end)
ask("ordered, text", function() game:GetService("DataStoreService"):GetOrderedDataStore("rivet-nothing"):SetAsync("a", "b") end)
ask("ordered, page of 101", function() game:GetService("DataStoreService"):GetOrderedDataStore("rivet-nothing"):GetSortedAsync(false, 101) end)
-- What a prompt and a click detector are before the game sets anything
for _, name in { "MaxActivationDistance", "CursorIcon" } do
	ask(`ClickDetector.{name}`, function() return (Instance.new("ClickDetector") :: any)[name] end)
end
for _, name in {
	"ActionText", "ObjectText", "Enabled", "HoldDuration", "MaxActivationDistance", "RequiresLineOfSight", "ClickablePrompt",
	"KeyboardKeyCode", "GamepadKeyCode", "Exclusivity", "Style", "UIOffset", "AutoLocalize",
} do
	ask(`ProximityPrompt.{name}`, function() return (Instance.new("ProximityPrompt") :: any)[name] end)
end
-- Fonts, by each way to make one
ask("every font", function()
	local t = {}
	for _, item in Enum.Font:GetEnumItems() do
		if item ~= Enum.Font.Unknown then
			local f = Font.fromEnum(item)
			table.insert(t, `{item.Name} {f.Family} {f.Weight.Name} {f.Style.Name} {f.Bold}`)
		end
	end
	return table.concat(t, ", ")
end)
for _, font in {
	{ "by enum", function() return Font.fromEnum(Enum.Font.Garamond) end },
	{ "by family", function() return Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Bold) end },
	{ "by name", function() return Font.fromName("Merriweather") end },
	{ "by name, italic", function() return Font.fromName("SourceSansPro", Enum.FontWeight.Regular, Enum.FontStyle.Italic) end },
	{ "by id", function() return Font.fromId(12187362578, Enum.FontWeight.SemiBold) end },
} :: { { any } } do
	ask(`font {font[1]}`, function()
		local f, label = font[2](), Instance.new("TextLabel")
		label.FontFace = f
		return f, f.Bold, label.Font, label.FontFace == f, f == Font.new(f.Family, f.Weight, f.Style)
	end)
end
ask("font by a wrong name", function() return Font.fromName("No such font!") end)
ask("font by Unknown", function() return Font.fromEnum(Enum.Font.Unknown) end)
-- How many requests to its data stores a server takes: three minutes' worth at most, from the next second on
local DSS = game:GetService("DataStoreService")
for n, kind in { "StandardRead", "StandardWrite", "StandardList", "StandardRemove", "OrderedRead", "OrderedWrite", "OrderedList", "OrderedRemove" } do
	DSS:SetRateLimitForRequestType((Enum.DataStoreRequestType :: any)[kind], 10 + n, 0)
end
task.wait(2.5)
for _, kind in { "StandardRead", "StandardWrite", "StandardList", "StandardRemove", "OrderedRead", "OrderedWrite", "OrderedList", "OrderedRemove" } do
	ask(`budget {kind}`, function()
		return DSS:GetRequestBudgetForRequestType((Enum.DataStoreRequestType :: any)[kind])
	end)
end
for _, limit in { { 10001, 0 }, { -1, 0 }, { 0, 201 }, { 0, -1 } } do
	ask(`limit {limit[1]} {limit[2]}`, function()
		DSS:SetRateLimitForRequestType(Enum.DataStoreRequestType.StandardRead, limit[1], limit[2])
	end)
end
-- A model scaled about its pivot, with what hangs on its parts
ask("a model scaled", function()
	local m, a, b = Instance.new("Model"), Instance.new("Part"), Instance.new("Part")
	a.Size, a.Position, a.PivotOffset = Vector3.new(2, 4, 6), Vector3.new(1, 2, 3), CFrame.new(1, 0, 0)
	b.Size, b.CFrame = Vector3.new(1, 1, 1), CFrame.new(5, 2, 3) * CFrame.Angles(0, math.pi / 2, 0)
	local at, bone, inner, joint = Instance.new("Attachment"), Instance.new("Bone"), Instance.new("Bone"), Instance.new("Motor6D")
	at.Position, bone.Position, inner.Position = Vector3.new(1, 2, 3), Vector3.new(0, 1, 0), Vector3.new(0, 2, 0)
	joint.C0, joint.C1 = CFrame.new(1, 0, 0), CFrame.new(-1, 0, 0)
	at.Parent, bone.Parent, inner.Parent, joint.Parent, a.Parent, b.Parent = a, a, bone, a, m, m
	m.PrimaryPart = a
	local was = m:GetScale()
	m:ScaleTo(0.5)
	local half = m:GetScale()
	m:ScaleTo(0.5)
	return was, half, a.Size, a.Position, a.PivotOffset.Position, b.Size, b.Position, at.Position, bone.Position, inner.Position, joint.C0.Position, joint.C1.Position, m:GetPivot().Position
end)
ask("a model scaled without a primary part", function()
	local m, a, b = Instance.new("Model"), Instance.new("Part"), Instance.new("Part")
	a.Size, b.Size, a.Position, b.Position = Vector3.new(2, 2, 2), Vector3.new(2, 2, 2), Vector3.new(0, 0, 0), Vector3.new(8, 0, 0)
	a.Parent, b.Parent = m, m
	m:ScaleTo(2)
	return a.Position, b.Position, a.Size, m:GetPivot().Position
end)
ask("a joint that nobody has set", function()
	local joint = Instance.new("Motor6D")
	return joint.C0 == CFrame.identity, joint.C1 == CFrame.identity
end)
print(table.concat(out, "\n"))
