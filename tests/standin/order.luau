-- In which order things happen, who hears of them, and when what is gone is gone, asked of Rivet's stand-in server and of a real one: `python3 tests/standin/check.py` asks both.
-- Roblox's answers of 0.751 are beside this file. Of these the stand-in may also say that it doesn't know (README.md).
-- An answer on a line of its own, with no line breaks in it and no addresses.
local put = print
local function print(k: string, ...)
	local t = table.pack(...)
	for i = 1, t.n do
		t[i] = string.gsub(string.gsub(tostring(t[i]), "\n", " / "), "0x%x+", "0x")
	end
	put(if t.n == 0 then k else `{if string.sub(k, -1) == "=" then k else k .. " ="} {table.concat(t, " ")}`)
end
do
local out = {}
local function show(v)
	if type(v) == "number" then
		return string.format("%.9g", v)
	elseif typeof(v) == "Instance" then
		return v.Name
	end
	return tostring(v)
end
local function ask(k, f)
	local r = table.pack(pcall(f))
	local t = {}
	for i = 2, r.n do
		t[i - 1] = show(r[i])
	end
	table.insert(out, `{k} = {if r[1] then "" else "stops: "}{table.concat(t, " ")}`)
end
local function new(class, parent, name)
	local i = Instance.new(class)
	i.Name = name or class
	i.Parent = parent
	return i
end
local function part(at, size, parent)
	local p = Instance.new("Part")
	p.Anchored = true
	p.Size = size or Vector3.new(4, 4, 4)
	p.Position = at or Vector3.zero
	p.Parent = parent or workspace
	return p
end
local function log_of(f, wait: number?)
	local log = {}
	f(function(what) return function(i) table.insert(log, if typeof(i) == "Instance" then `{what} {i.Name}` else what) end end)
	task.wait(wait or 0.2)
	return table.concat(log, ", ")
end
local RS = game:GetService("RunService")
local function names(list) local t = {}; for i, k in list do t[i] = k.Name end; return table.concat(t, " ") end

-- Coming, going and moving
ask("moved from one to another", function()
	return log_of(function(say)
		local w, a, b, c, d = new("Folder", workspace, "w"), nil, nil, nil, nil; a = new("Folder", w, "a"); b = new("Folder", w, "b"); c = new("Folder", a, "c"); d = new("Folder", c, "d")
		task.wait()
		for _, i in { w, a, b } do i.ChildAdded:Connect(say(`{i.Name} child`)); i.ChildRemoved:Connect(say(`{i.Name} lost`)); i.DescendantAdded:Connect(say(`{i.Name} below`)); i.DescendantRemoving:Connect(say(`{i.Name} losing`)) end
		c.AncestryChanged:Connect(say("c moved")); d.AncestryChanged:Connect(say("d moved")); c:GetPropertyChangedSignal("Parent"):Connect(say("c parent"))
		c.Parent = b
	end)
end)
ask("destroyed with two in it", function()
	return log_of(function(say)
		local w = new("Folder", workspace, "w"); local a = new("Folder", w, "a"); local b = new("Folder", a, "b"); local c = new("Folder", a, "c"); local d = new("Folder", b, "d")
		task.wait()
		for _, i in { w, a, b } do i.ChildRemoved:Connect(say(`{i.Name} lost`)); i.DescendantRemoving:Connect(say(`{i.Name} losing`)) end
		for _, i in { a, b, c, d } do i.Destroying:Connect(say(`gone {i.Name}`)); i.AncestryChanged:Connect(say(`{i.Name} moved`)) end
		a:Destroy()
	end)
end)
for _, n in { 5, 19, 20, 21, 22, 30 } do
	ask(`the third of {n} goes`, function() local a = new("Folder", workspace); for i = 1, n do new("Folder", a, `{i}`) end; (a :: any)["3"].Parent = nil; return names(a:GetChildren()) end)
end
ask("three of 24 go", function() local a = new("Folder", workspace); for i = 1, 24 do new("Folder", a, `{i}`) end; for _, k in { "3", "5", "1" } do (a :: any)[k]:Destroy() end; return names(a:GetChildren()) end)
ask("eight of 24 go, one after the other", function() local a = new("Folder", workspace); for i = 1, 24 do new("Folder", a, `{i}`) end; for i = 2, 9 do (a :: any)[`{i}`]:Destroy() end; return names(a:GetChildren()) end)
ask("the last of 24 goes", function() local a = new("Folder", workspace); for i = 1, 24 do new("Folder", a, `{i}`) end; (a :: any)["24"]:Destroy(); return names(a:GetChildren()) end)
ask("30 are cleared", function() return log_of(function(say) local a = new("Folder", workspace); for i = 1, 24 do new("Folder", a, `{i}`) end; a.ChildRemoved:Connect(say("")); a:ClearAllChildren() end) end)
ask("30 are destroyed", function() return log_of(function(say) local a = new("Folder", workspace); for i = 1, 24 do new("Folder", a, `{i}`).Destroying:Connect(say(`{i}`)) end; a:Destroy() end) end)
ask("a clone of 24", function() local a = new("Folder", workspace); for i = 1, 24 do new("Folder", a, `{i}`) end; (a :: any)["3"]:Destroy(); return names(a:Clone():GetChildren()) end)
ask("two of one name", function() local a = new("Folder", workspace); local x = new("IntValue", a, "x"); x.Value = 1; local y = new("IntValue", a, "x"); y.Value = 2; return (a :: any).x.Value, (a:FindFirstChild("x") :: any).Value end)
ask("in the world", function() local t = {}; for _, k in workspace:GetChildren() do if k:IsA("Terrain") or k:IsA("Camera") then table.insert(t, k.ClassName) end end; table.sort(t); return table.concat(t, " ") end) -- sorted: one server in four has the ground first (31 December 2026, 0.753)

-- Who hears of a change first
ask("a property and all changes", function()
	return log_of(function(say) local v = new("IntValue", workspace); v:GetPropertyChangedSignal("Value"):Connect(say("one")); v.Changed:Connect(function() say("all")() end); v:GetPropertyChangedSignal("Value"):Connect(say("two")); v.Changed:Connect(function() say("all two")() end); v:GetPropertyChangedSignal("Value"):Connect(say("three")); v.Value = 3 end)
end)
ask("an attribute and all of them", function()
	return log_of(function(say) local v = new("IntValue", workspace); v:GetAttributeChangedSignal("x"):Connect(say("one")); v.AttributeChanged:Connect(function() say("all")() end); v:GetAttributeChangedSignal("x"):Connect(say("two")); v:SetAttribute("x", 3) end)
end)
ask("health", function()
	return log_of(function(say) local v = new("Humanoid", new("Model", workspace)); v:GetPropertyChangedSignal("Health"):Connect(say("one")); v.HealthChanged:Connect(function(n) say(`health {show(n)}`)() end); v.Changed:Connect(function(n) say(`all {n}`)() end); v:GetPropertyChangedSignal("Health"):Connect(say("two")); v.Health = 40 end)
end)
local function heard(class, set, inside)
	return function()
		local i = Instance.new(class) :: any
		if inside then if i:IsA("BasePart") then i.Anchored = true end; i.Parent = workspace end
		task.wait(0.1)
		local t = {}
		i.Changed:Connect(function(n) table.insert(t, show(n)) end)
		set(i)
		task.wait(0.1)
		table.sort(t)
		return table.concat(t, " ")
	end
end
ask("told: CFrame", heard("Part", function(p) p.CFrame = CFrame.new(1, 2, 3) * CFrame.Angles(0, 1, 0) end, true))
ask("told: CFrame moved only", heard("Part", function(p) p.CFrame = CFrame.new(1, 2, 3) end, true))
ask("told: Position", heard("Part", function(p) p.Position = Vector3.new(1, 2, 3) end, true))
ask("told: Orientation", heard("Part", function(p) p.Orientation = Vector3.new(10, 20, 30) end, true))
ask("told: PivotTo", heard("Part", function(p) p:PivotTo(CFrame.new(1, 2, 3)) end, true))
ask("told: Size", heard("Part", function(p) p.Size = Vector3.new(1, 2, 3) end, true))
ask("told: Color", heard("Part", function(p) p.Color = Color3.new(1, 0, 0) end, true))
ask("told: BrickColor", heard("Part", function(p) p.BrickColor = BrickColor.new("Really red") end, true))
ask("told: Anchored", heard("Part", function(p) p.Anchored = false end, true))
ask("told: Velocity", heard("Part", function(p) p.AssemblyLinearVelocity = Vector3.new(0, 1, 0) end, true))
ask("told: the same", heard("Part", function(p) p.Transparency = 0 end, true))
ask("told: too large", heard("PointLight", function(p) p.Range = 500; p.Range = 600 end))
ask("told: SoundId", heard("Sound", function(p) p.SoundId = "rbxassetid://1" end))
ask("told: Playing", heard("Sound", function(p) p.Playing = true end))
ask("told: Image", heard("ImageLabel", function(p) p.Image = "rbxassetid://1" end))
ask("told: TextScaled", heard("TextLabel", function(p) p.TextScaled = true end))
ask("told: Font", heard("TextLabel", function(p) p.Font = Enum.Font.Arial end))
ask("told: Text", heard("TextLabel", function(p) p.Text = "a" end))
ask("told: Health", heard("Humanoid", function(p) p.Health = 5 end))
ask("told: MaxHealth", heard("Humanoid", function(p) p.MaxHealth = 5 end))
ask("told: IgnoreGuiInset", heard("ScreenGui", function(p) p.IgnoreGuiInset = true end))
ask("told: attachment", heard("Attachment", function(p) p.Position = Vector3.new(1, 2, 3) end))
ask("told: attachment CFrame", heard("Attachment", function(p) p.CFrame = CFrame.new(1, 2, 3) * CFrame.Angles(0, 1, 0) end))
ask("told: attachment WorldPosition", heard("Attachment", function(p) p.WorldPosition = Vector3.new(1, 2, 3) end))
ask("told: corner", heard("UICorner", function(p) p.CornerRadius = UDim.new(0, 1) end))
ask("told: ClockTime", function() local t = {}; local c = game:GetService("Lighting").Changed:Connect(function(n) table.insert(t, n) end); game:GetService("Lighting").ClockTime = 3; task.wait(0.1); c:Disconnect(); table.sort(t); return table.concat(t, " ") end)
ask("told: Name", heard("Part", function(p) p.Name = "x" end))
ask("told: Parent", heard("Folder", function(p) p.Parent = workspace end))
ask("told: PrimaryPart", heard("Model", function(p) local q = Instance.new("Part"); q.Parent = p; p.PrimaryPart = q end))
ask("told: primary part goes", heard("Model", function(p) local q = Instance.new("Part"); q.Parent = p; p.PrimaryPart = q; q.Parent = nil; q = p.PrimaryPart end))
ask("told: Enabled", heard("Script", function(p) p.Enabled = false end))

-- Frames
local function phases(say, frames)
	for _, n in { "Heartbeat" } do
		local left = frames
		local c; c = (RS :: any)[n]:Connect(function() say(n)(); left -= 1; if left <= 0 then c:Disconnect() end end)
	end
end
ask("a chain of defers", function() return log_of(function(say) phases(say, 3); local function on(n) say(`d{n}`)(); if n < 12 then task.defer(on, n + 1) end end; task.defer(on, 1); say("end")() end) end)
ask("defers from a heartbeat", function() return log_of(function(say) RS.Heartbeat:Wait(); phases(say, 3); local function on(n) say(`d{n}`)(); if n < 6 then task.defer(on, n + 1) end end; RS.Heartbeat:Once(function() say("beat")(); task.defer(on, 1); say("beat end")() end) end) end)
ask("a chain of events", function() return log_of(function(say) phases(say, 2); local e = new("BindableEvent", workspace); local n = 0; e.Event:Connect(function() n += 1; say(`e{n}`)(); if n < 12 then e:Fire() end end); e:Fire(); say("end")() end) end)
ask("a defer in an event", function() return log_of(function(say) phases(say, 2); local e = new("BindableEvent", workspace); e.Event:Connect(function() say("event")(); task.defer(function() say("deferred")(); task.defer(function() say("deferred again")() end); end); say("event end")() end); e:Fire(); say("end")() end) end)
ask("an event in a defer", function() return log_of(function(say) phases(say, 2); local e = new("BindableEvent", workspace); e.Event:Connect(function() say("event")() end); task.defer(function() say("deferred")(); e:Fire(); say("deferred end")() end); say("end")() end) end)
ask("defers and events in a row", function() return log_of(function(say) phases(say, 1); local e = new("BindableEvent", workspace); e.Event:Connect(function(n) say(`event {n}`)() end); task.defer(say("d1")); e:Fire(1); task.defer(say("d2")); e:Fire(2); say("end")() end) end)
ask("spawn in a defer", function() return log_of(function(say) phases(say, 1); task.defer(function() task.spawn(function() say("in")(); task.defer(function() say("later")() end) end); say("out")() end) end) end)
ask("a wait ends, then defers", function() return log_of(function(say) task.wait(); phases(say, 2); say("woke")(); task.defer(function() say("d1")(); task.defer(function() say("d2")() end) end); say("end")() end) end)
ask("waits and delays of nothing", function() return log_of(function(say) phases(say, 2); task.delay(0, function() say("delay")() end); task.spawn(function() task.wait(); say("wait")() end); task.delay(0, function() say("delay two")(); task.delay(0, function() say("delay in delay")() end) end); task.defer(function() say("defer")() end) end) end)
ask("tweens and waits", function() return log_of(function(say) local TS = game:GetService("TweenService"); local p = part(); phases(say, 3); local t = TS:Create(p, TweenInfo.new(0.02), { Transparency = 1 }); t.Completed:Connect(function() say("done")() end); p:GetPropertyChangedSignal("Transparency"):Connect(function() say(`t {string.format("%.1g", p.Transparency)}`)() end); t:Play(); task.spawn(function() for i = 1, 3 do task.wait(); say(`wait {i}`)() end end) end) end)
print(table.concat(out, "\n"))
end
do
local out = {}
local function show(v)
	if type(v) == "number" then
		return string.format("%.9g", v)
	elseif typeof(v) == "Instance" then
		return v.Name
	end
	return tostring(v)
end
local function ask(k, f)
	local r = table.pack(pcall(f))
	local t = {}
	for i = 2, r.n do
		t[i - 1] = show(r[i])
	end
	table.insert(out, `{k} = {if r[1] then "" else "stops: "}{table.concat(t, " ")}`)
end
local function new(class, parent, name)
	local i = Instance.new(class)
	i.Name = name or class
	i.Parent = parent
	return i
end
local function part(at, size, parent)
	local p = Instance.new("Part")
	p.Anchored = true
	p.Size = size or Vector3.new(4, 4, 4)
	p.Position = at or Vector3.zero
	p.Parent = parent or workspace
	return p
end
local function log_of(f, wait: number?)
	local log = {}
	f(function(what) return function(i) table.insert(log, if typeof(i) == "Instance" then `{what} {i.Name}` else what) end end)
	task.wait(wait or 0.2)
	return table.concat(log, ", ")
end
local RS = game:GetService("RunService")
local function names(list) local t = {}; for i, k in list do t[i] = k.Name end; return table.concat(t, " ") end
-- (no physics here)
task.wait(0.5)
local function phases(say, frames)
	for _, n in { "Heartbeat" } do
		local left = frames
		local c; c = (RS :: any)[n]:Connect(function() say(n)(); left -= 1; if left <= 0 then c:Disconnect() end end)
	end
end
ask("primary part leaves", function() local m = new("Model", workspace); local q = part(nil, nil, m); m.PrimaryPart = q; q.Parent = workspace; return m.PrimaryPart end)
ask("primary part is destroyed", function() local m = new("Model", workspace); local q = part(nil, nil, m); m.PrimaryPart = q; q:Destroy(); return m.PrimaryPart end)
ask("primary part of another", function() local m = new("Model", workspace); m.PrimaryPart = part(); local a = m.PrimaryPart; return a end)
ask("primary part, outside", function() local m = Instance.new("Model"); local q = Instance.new("Part"); q.Parent = m; m.PrimaryPart = q; q.Parent = nil; return m.PrimaryPart end)
ask("primary part, then in", function() local m = Instance.new("Model"); local q = Instance.new("Part"); m.PrimaryPart = q; q.Parent = m; return m.PrimaryPart end)
ask("a model moved without a primary part", function() local m = new("Model", workspace); local a, b = part(Vector3.new(0, 700, 0), nil, m), part(Vector3.new(20, 710, 0), nil, m); m:MoveTo(Vector3.new(100, 800, 100)); return a.Position, b.Position, m:GetPivot() end)
ask("a turned model moved", function() local m = new("Model", workspace); local a, b = part(Vector3.new(0, 700, 0), nil, m), part(Vector3.new(20, 710, 0), nil, m); a.CFrame = CFrame.new(0, 700, 0) * CFrame.Angles(0, 1, 0); m.PrimaryPart = a; m:MoveTo(Vector3.new(200, 800, 100)); return a.CFrame, b.Position end)
ask("a model moved with its pivot off", function() local m = new("Model", workspace); local a = part(Vector3.new(0, 700, 0), nil, m); a.PivotOffset = CFrame.new(0, 1, 0); m.PrimaryPart = a; m:MoveTo(Vector3.new(300, 800, 100)); return a.Position end)
ask("a model moved by a part", function() part(Vector3.new(400, 800, 100)); local m = new("Model", workspace); local a = part(Vector3.new(0, 700, 0), nil, m); m:MoveTo(Vector3.new(403, 798, 100)); local x = a.Position; a.Position = Vector3.new(0, 700, 0); m:MoveTo(Vector3.new(404, 800, 100)); return x, a.Position end)
ask("a model moved where a ghost is", function() local g = part(Vector3.new(500, 800, 100)); g.CanCollide = false; local m = new("Model", workspace); local a = part(Vector3.new(0, 700, 0), nil, m); m:MoveTo(Vector3.new(500, 800, 100)); return a.Position end)
ask("a model moved, of two parts, the other in the way", function() part(Vector3.new(620, 800, 100)); local m = new("Model", workspace); local a, b = part(Vector3.new(0, 700, 0), nil, m), part(Vector3.new(20, 700, 0), nil, m); m.PrimaryPart = a; m:MoveTo(Vector3.new(600, 800, 100)); return a.Position, b.Position end)
ask("an empty model moved", function() local m = new("Model", workspace); m:MoveTo(Vector3.new(1, 2, 3)); return m:GetPivot() end)
ask("a model moved outside", function() local m = Instance.new("Model"); local a = Instance.new("Part"); a.Parent = m; m:MoveTo(Vector3.new(1, 2, 3)); return a.Position end)
ask("a model translated, primary", function() local m = new("Model", workspace); local a = part(Vector3.new(0, 700, 0), nil, m); m.PrimaryPart = a; m:TranslateBy(Vector3.new(1, 2, 3)); return a.Position, m:GetPivot() end)
ask("root of a body", function() local m = Instance.new("Model"); local h = new("Humanoid", m); local a = h.RootPart; local p = part(nil, nil, m); p.Name = "HumanoidRootPart"; local b = h.RootPart; m.Parent = workspace; local c = h.RootPart; m.PrimaryPart = p; local d = h.RootPart; p.Name = "x"; return a, b, c, d, h.RootPart end)
ask("root of a body, by primary", function() local m = Instance.new("Model"); local h = new("Humanoid", m); local p = part(nil, nil, m); m.PrimaryPart = p; m.Parent = workspace; return h.RootPart end)
ask("root of a body, torso", function() local m = Instance.new("Model"); local h = new("Humanoid", m); local p = part(nil, nil, m); p.Name = "Torso"; m.Parent = workspace; return h.RootPart end)
ask("assembly of two", function() local a, b = part(Vector3.new(0, 950, 0)), part(Vector3.new(0, 954, 0), Vector3.new(8, 4, 4)); local w = new("WeldConstraint", a) :: any; w.Part0 = a; w.Part1 = b; return a.AssemblyRootPart == a, b.AssemblyRootPart == b, a.AssemblyMass, a.AssemblyCenterOfMass end)
ask("assembly of two loose", function() local a, b = part(Vector3.new(0, 970, 0)), part(Vector3.new(0, 974, 0), Vector3.new(8, 4, 4)); local w = new("WeldConstraint", a) :: any; w.Part0 = a; w.Part1 = b; a.Anchored = false; b.Anchored = false; return a.AssemblyRootPart == a, b.AssemblyRootPart == b, a.AssemblyMass end)
ask("root outside", function() local p = Instance.new("Part"); return p.AssemblyRootPart, p.AssemblyMass, p.AssemblyCenterOfMass end)
ask("root in storage", function() local p = part(nil, nil, game:GetService("ReplicatedStorage")); return p.AssemblyRootPart, p.AssemblyMass end)
for _, long in { 14999, 15000, 15000.1, 15001 } do
	ask(`a ray {long} long`, function() return workspace:Raycast(Vector3.new(0, 3000, 0), Vector3.new(0, -long, 0)) ~= nil end)
end
for _, long in { 1000, 1024, 1025, 2000 } do
	ask(`a ball {long} far`, function() return workspace:Spherecast(Vector3.new(0, 900, 0), 1, Vector3.new(0, -long, 0)) ~= nil end)
end
ask("a ball too large", function() return workspace:Spherecast(Vector3.new(0, 900, 0), 300, Vector3.new(0, -10, 0)) end)
ask("a box too large", function() return workspace:Blockcast(CFrame.new(0, 900, 0), Vector3.new(600, 1, 1), Vector3.new(0, -10, 0)) end)
ask("overlaps, given by name", function()
	local a, b = part(Vector3.new(900, 900, 0)), part(Vector3.new(901, 900, 0)); a.Name = "a"; b.Name = "b"
	local o = OverlapParams.new() :: any; o.IncludeInstances = { a }
	local t = {}; for _, p in workspace:GetPartBoundsInBox(CFrame.new(900, 900, 0), Vector3.new(9, 9, 9), o) do table.insert(t, p.Name) end; return table.concat(t, " ")
end)
ask("overlaps, both", function()
	local o = OverlapParams.new() :: any; local a = workspace:FindFirstChild("a"); o.IncludeInstances = { a }; o.ExcludeInstances = { a }
	return #workspace:GetPartBoundsInBox(CFrame.new(900, 900, 0), Vector3.new(9, 9, 9), o)
end)
ask("overlaps, ball by name", function() local o = OverlapParams.new() :: any; o.ExcludeInstances = { workspace:FindFirstChild("a") }; return #workspace:GetPartBoundsInRadius(Vector3.new(900, 900, 0), 3, o) end)
ask("overlaps, none", function() local o = OverlapParams.new() :: any; o.IncludeInstances = {}; return #workspace:GetPartBoundsInBox(CFrame.new(900, 900, 0), Vector3.new(9, 9, 9), o) end)
ask("a text of 200,000", function() local a = Instance.new("StringValue"); a.Value = string.rep("x", 199999); local n = #a.Value; a.Value = string.rep("x", 200000); return n end)
ask("a label of 300,000", function() local a = Instance.new("TextLabel"); a.Text = string.rep("x", 300000); return #a.Text end)
ask("an attribute of 300,000", function() local a = Instance.new("TextLabel"); a:SetAttribute("x", string.rep("x", 300000)); return #a:GetAttribute("x") end)
ask("a dictionary as an attribute", function() local a = Instance.new("TextLabel"); a:SetAttribute("x", { a = 1 } :: any) end)
ask("an empty table as an attribute", function() local a = Instance.new("TextLabel"); a:SetAttribute("x", {} :: any) end)
ask("a mixed table as an attribute", function() local a = Instance.new("TextLabel"); a:SetAttribute("x", { 1, a = 2 } :: any) end)
ask("connect a number", function() return (workspace.Changed :: any):Connect(5) end)
ask("connect nothing", function() return typeof((workspace.Changed :: any):Connect()) end)
ask("parent of a service", function() (game:GetService("Players") :: any).Parent = nil end)
ask("parent of a service, same", function() (game:GetService("Players") :: any).Parent = game end)
ask("parent of workspace", function() (workspace :: any).Parent = game:GetService("Lighting") end)
ask("destroy a service", function() game:GetService("Lighting"):Destroy() end)
ask("destroy the ground", function() workspace.Terrain:Destroy() end)
ask("move the ground", function() workspace.Terrain.Parent = game:GetService("Lighting") end)
ask("clone the ground", function() return workspace.Terrain:Clone() end)
ask("the ground", function() local t = workspace.Terrain; return t.Position, t.Size, t.Anchored, t.CFrame, t.CanCollide, t.Transparency, t.Material, t.Parent, t.WaterWaveSize, t.WaterTransparency, t.WaterColor, t.Decoration end)
ask("a method without its thing, others", function() return (workspace.Destroy :: any)() end)
ask("a method on another thing", function() return (workspace.GetFullName :: any)(5) end)
ask("a method on a table", function() return (workspace.GetFullName :: any)({}) end)
ask("minutes", function() local l = game:GetService("Lighting"); l:SetMinutesAfterMidnight(1500); return l.ClockTime, l.TimeOfDay, l:GetMinutesAfterMidnight() end)
for _, s in { "7", "07:30", "7:5:3", "25:00:00", "12:61:00", "abc", "", "-01:00:00", "24:00:00", "12.5" } do ask(`time {s}`, function() local l = game:GetService("Lighting"); l.TimeOfDay = "03:00:00"; l.TimeOfDay = s; return l.ClockTime, l.TimeOfDay end) end
for _, n in { 6.51234, 23.99999, 24, -1, 12.0001, 0.0125 } do ask(`clock {n}`, function() local l = game:GetService("Lighting"); l.ClockTime = n; return l.ClockTime, l.TimeOfDay, l:GetMinutesAfterMidnight() end) end
for _, c in { Color3.new(2, -1, 0.3), Color3.new(1.5, 1.004, -0.5), Color3.new(3, 100, -7) } do ask(`colour {c}`, function() local p = Instance.new("Part"); p.Color = c; return p.Color end) end
print(table.concat(out, "\n"))
end
do
local out = {}
local function show(v)
	if type(v) == "number" then return string.format("%.9g", v) elseif typeof(v) == "Instance" then return v.Name end
	return tostring(v)
end
local function ask(k, f)
	local r = table.pack(pcall(f)); local t = {}
	for i = 2, r.n do t[i - 1] = show(r[i]) end
	table.insert(out, `{k} = {if r[1] then "" else "stops: "}{table.concat(t, " ")}`)
end
local function new(class, parent, name) local i = Instance.new(class); i.Name = name or class; i.Parent = parent; return i end
local function part(at, size, parent) local p = Instance.new("Part"); p.Anchored = true; p.Size = size or Vector3.new(4, 4, 4); p.Position = at or Vector3.zero; p.Parent = parent or workspace; return p end
local function log_of(f, wait: number?)
	local log = {}
	f(function(what) return function(i) table.insert(log, if typeof(i) == "Instance" then `{what} {i.Name}` else what) end end)
	task.wait(wait or 0.2)
	return table.concat(log, ", ")
end
local CS = game:GetService("CollectionService")
local function tree(say)
	local w = new("Folder", workspace, "w"); local m = new("Folder", w, "m"); local a = new("Folder", m, "a"); local b = new("Folder", a, "b"); local c = new("Folder", b, "c"); local d = new("Folder", a, "d"); local n = new("Folder", w, "n"); local o = new("Folder", n, "o")
	task.wait()
	for _, i in { w, m, a, b, n, o } do
		i.ChildAdded:Connect(say(`{i.Name} child`)); i.ChildRemoved:Connect(say(`{i.Name} lost`)); i.DescendantAdded:Connect(say(`{i.Name} below`)); i.DescendantRemoving:Connect(say(`{i.Name} losing`))
	end
	for _, i in { a, b, c, d } do i.AncestryChanged:Connect(function(x, p) say(`{i.Name} moved {x.Name} {if p then p.Name else "nil"}`)() end); i.Changed:Connect(function(k) say(`{i.Name}.{k}`)() end); i:GetPropertyChangedSignal("Parent"):Connect(say(`<{i.Name}.Parent>`)) end
	return w, m, a, b, c, d, n, o
end
ask("out", function() return log_of(function(say) local w, m, a = tree(say); a.Parent = nil end) end)
ask("out and in", function() return log_of(function(say) local w, m, a = tree(say); a.Parent = nil; a.Parent = m end) end)
ask("over", function() return log_of(function(say) local w, m, a, b, c, d, n, o = tree(say); a.Parent = o end) end)
ask("up", function() return log_of(function(say) local w, m, a = tree(say); a.Parent = w end) end)
ask("down", function() return log_of(function(say) local w, m, a, b, c, d = tree(say); d.Parent = b end) end)
ask("gone", function() return log_of(function(say) local w, m, a = tree(say); a:Destroy() end) end)
ask("tags", function() return log_of(function(say)
	local w, m, a, b, c, d, n = tree(say); for _, i in { a, b, c, d } do i:AddTag("odd6") end; task.wait(0.1)
	CS:GetInstanceAddedSignal("odd6"):Connect(say("tag in")); CS:GetInstanceRemovedSignal("odd6"):Connect(say("tag out")); a.Parent = nil; a.Parent = n; a:Destroy() end) end)
ask("a tag alone", function() return log_of(function(say) local a = new("Folder", workspace, "a"); CS:GetInstanceAddedSignal("odd7"):Connect(say("tag in")); CS:GetInstanceRemovedSignal("odd7"):Connect(say("tag out")); a.Changed:Connect(function(k) say(k)() end); a:AddTag("odd7"); a:AddTag("odd7"); a:RemoveTag("odd7"); a:AddTag("odd7"); a:Destroy() end) end)
ask("let go before it is told", function() return log_of(function(say) local a = new("Folder", workspace, "a"); local c = a.ChildAdded:Connect(say("child")); new("Folder", a); c:Disconnect() end) end)
ask("let go by one before", function() return log_of(function(say) local a = new("Folder", workspace, "a"); local c = a.ChildAdded:Connect(say("child")); a.ChildAdded:Connect(function() say("two")(); c:Disconnect() end); new("Folder", a) end) end)
ask("listens after", function() return log_of(function(say) local a = new("Folder", workspace, "a"); new("Folder", a); a.ChildAdded:Connect(say("child")) end) end)
ask("destroyed before it is told", function() return log_of(function(say) local a = new("Folder", workspace, "a"); local c = a.ChildAdded:Connect(say("child")); a.Changed:Connect(function(k) say(k)() end); new("Folder", a); a.Name = "x"; a:Destroy(); say(`{c.Connected}`)() end) end)
ask("fired after it is destroyed", function() return log_of(function(say) local e = new("BindableEvent", workspace); e.Event:Connect(function(n) say(`event {n}`)() end); e:Fire(1); e:Destroy(); e:Fire(2); e.Event:Connect(function(n) say(`new {n}`)() end); e:Fire(3) end) end)
ask("changed after it is destroyed", function() return log_of(function(say) local a = new("Folder", workspace, "a"); a:Destroy(); a.Changed:Connect(function(k) say(k)() end); a.Name = "y"; a:SetAttribute("z", 1) end) end)
ask("a child of what is destroyed", function() local a = new("Folder", workspace, "a"); a:Destroy(); local b = new("Folder", a, "b"); return b.Parent, #a:GetChildren() end)
ask("a value's name", function() return log_of(function(say) local v = new("IntValue", workspace); v.Changed:Connect(function(k) say(`changed {k}`)() end); v:GetPropertyChangedSignal("Name"):Connect(say("name")); v.Name = "x"; v.Value = 2 end) end)
ask("once", function() return log_of(function(say) local e = new("BindableEvent", workspace); e.Event:Once(function(n) say(`once {n}`)() end); e:Fire(1); e:Fire(2) end) end)
ask("wait for an event", function() return log_of(function(say) local e = new("BindableEvent", workspace); task.spawn(function() say(`got {e.Event:Wait()}`)(); say(`got {e.Event:Wait()}`)() end); e.Event:Connect(function(n) say(`event {n}`)() end); e:Fire(1); e:Fire(2); say("end")() end) end)
ask("a model on the ground, touching", function() part(Vector3.new(0, 1000, 0), Vector3.new(50, 4, 50)); local m = new("Model", workspace); local p = part(Vector3.new(0, 1100, 0), nil, m); m:MoveTo(Vector3.new(0, 1004, 0)); local a = p.Position.Y; m.WorldPivot = p.CFrame; m:MoveTo(Vector3.new(0, 1003.99, 0)); return a, p.Position.Y end)
ask("a model that doesn't collide", function() local m = new("Model", workspace); local p = part(Vector3.new(0, 1100, 0), nil, m); p.CanCollide = false; m:MoveTo(Vector3.new(0, 1000, 0)); return p.Position.Y end)
ask("a loose model", function() local m = new("Model", workspace); local p = part(Vector3.new(0, 1100, 0), nil, m); p.Anchored = false; m:MoveTo(Vector3.new(0, 1200, 0)); return p.Position.Y end)
ask("a model translated, none first", function() local m = new("Model", workspace); local p = part(Vector3.new(0, 700, 0), nil, m); m:TranslateBy(Vector3.new(1, 2, 3)); return p.Position, m:GetPivot().Position, m.WorldPivot.Position end)
ask("a model translated, outside", function() local m = Instance.new("Model"); local p = part(Vector3.new(0, 700, 0), nil, m); m:TranslateBy(Vector3.new(1, 2, 3)); return p.Position end)
ask("the first part leaves", function() local m = new("Model", workspace); local p = part(Vector3.new(5, 700, 0), nil, m); local q = part(Vector3.new(50, 700, 0), nil, m); m.PrimaryPart = p; local s = {}; m.Changed:Connect(function(k) table.insert(s, k) end); p.Parent = workspace; local now = m.PrimaryPart; local at = m.WorldPivot.Position; task.wait(0.1); return now, at, m:GetPivot().Position, table.concat(s, " ") end)
ask("the first part's folder leaves", function() local m = new("Model", workspace); local f = new("Folder", m); local p = part(Vector3.new(5, 700, 0), nil, f); m.PrimaryPart = p; f.Parent = nil; return m.PrimaryPart end)
ask("a model in a model, first part of both", function() local m = new("Model", workspace); local n = new("Model", m); local p = part(Vector3.new(5, 700, 0), nil, n); m.PrimaryPart = p; n.PrimaryPart = p; n.Parent = workspace; return m.PrimaryPart, n.PrimaryPart end)
ask("the server's camera", function() local c = workspace.CurrentCamera; return c.FieldOfView, c.ViewportSize, c.CameraType, c.Parent, c == workspace:FindFirstChildOfClass("Camera") end)
ask("a camera that goes", function() local c = workspace.CurrentCamera; c:Destroy(); local a = workspace.CurrentCamera; task.wait(0.1); return a, workspace.CurrentCamera, workspace:FindFirstChildOfClass("Camera") end)
ask("the ground's kind", function() local t = workspace.Terrain; return t.ClassName, t.Name, #t:GetChildren(), t.Archivable, t.Color, t.CastShadow, t.CanQuery, t.CanTouch, t.Locked, t.CollisionGroup, t.WaterReflectance, t.WaterWaveSpeed, t.WaterColor, t.MaxExtents, t:GetFullName() end)
ask("the ground's other settings", function() local t = workspace.Terrain :: any; return t.GrassLength end)
ask("the ground filled", function() local t = workspace.Terrain; t:FillBlock(CFrame.new(3000, 0, 0), Vector3.new(16, 16, 16), Enum.Material.Grass); local r = workspace:Raycast(Vector3.new(3000, 50, 0), Vector3.new(0, -100, 0)); return r and r.Instance, r and r.Material, r and r.Position.Y, t:CountCells() end)
ask("the ground cleared", function() local t = workspace.Terrain; t:Clear(); return t:CountCells() end)
ask("a query over the ground", function() return workspace:Raycast(Vector3.new(3000, 50, 0), Vector3.new(0, -100, 0)), #workspace:GetPartBoundsInBox(CFrame.new(3000, 0, 0), Vector3.new(9, 9, 9)) end)
ask("the world is cleared", function() workspace:ClearAllChildren(); local t = {}; for _, k in workspace:GetChildren() do table.insert(t, k.ClassName) end; return table.concat(t, " ") end)
print(table.concat(out, "\n"))
end
do
local W = workspace
local function s(c) return if c == nil then "nil" else `{c.Name} {c.Parent and c.Parent.Name} {c.CameraType.Name}` end
local first = W.CurrentCamera
first.Name = "First"
first.CameraType = Enum.CameraType.Custom
print("camera, start 1 =", s(first))
first:Destroy()
print("camera, destroyed 2 =", s(W.CurrentCamera), W.CurrentCamera == first, W:FindFirstChildWhichIsA("Camera") == nil)
task.wait(0.5)
print("camera, later 3 =", s(W.CurrentCamera), W.CurrentCamera == first)
local second = W.CurrentCamera
second.Name = "Second"
second.Parent = nil
print("camera, taken out 4 =", s(W.CurrentCamera), W.CurrentCamera == second)
task.wait(0.5)
print("camera, later 5 =", s(W.CurrentCamera), W.CurrentCamera == second)
W.CurrentCamera = nil :: any
print("camera, nil 6 =", s(W.CurrentCamera))
task.wait(0.5)
print("camera, later 7 =", s(W.CurrentCamera))
local c = Instance.new("Camera")
c.Name = "Mine"
W.CurrentCamera = c
print("camera, mine 8 =", s(W.CurrentCamera))
task.wait(0.5)
print("camera, later 9 =", s(W.CurrentCamera))
local n = 0; for _, k in W:GetChildren() do if k:IsA("Camera") then n += 1 end end
print("camera, cameras 10 =", n)
end
do
local W = workspace
local function s(c) return if c == nil then "nil" else `{c.Name} {c.Parent and c.Parent.Name} {c.CameraType.Name}` end
local function dead(c) return not pcall(function() c.Parent = W end) end
local function cams() local t = {}; for _, k in W:GetChildren() do if k:IsA("Camera") then table.insert(t, k.Name) end end; return table.concat(t, ",") end
local first = W.CurrentCamera
first.Name = "First"
local other = Instance.new("Camera"); other.Name = "Other"; other.Parent = W
local deep = Instance.new("Camera"); deep.Name = "Deep"; deep.Parent = Instance.new("Folder", W)
print("camera, with other 11 =", cams())
task.wait(0.2)
print("camera, with other later 12 =", cams())
W.CurrentCamera = other
print("camera, other set 13 =", cams(), s(first), s(W.CurrentCamera))
task.wait(0.2)
print("camera, other set later 14 =", cams(), s(first), s(deep), s(W.CurrentCamera), dead(first))
W.CurrentCamera = nil :: any
print("camera, nil 15 =", cams(), s(other))
task.wait(0.2)
print("camera, nil later 16 =", cams(), s(other), dead(other), s(W.CurrentCamera))
local mine = Instance.new("Camera"); mine.Name = "Mine"
local was = W.CurrentCamera
W.CurrentCamera = mine
print("camera, mine 17 =", cams(), s(was))
task.wait(0.2)
print("camera, mine later 18 =", cams(), s(was), s(mine), dead(mine), s(W.CurrentCamera), W.CurrentCamera == mine)
local third = Instance.new("Camera"); third.Name = "Third"; third.Parent = W
W.CurrentCamera = deep
print("camera, deep 19 =", cams(), s(deep), s(third))
task.wait(0.2)
print("camera, deep later 20 =", cams(), s(deep), W.CurrentCamera == deep, s(W.CurrentCamera))
print("camera, text 21 =", pcall(function() W.CurrentCamera = Instance.new("Part") :: any end))
end
