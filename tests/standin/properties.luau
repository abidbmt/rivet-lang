-- What a property takes, how far it goes and what it is once it is set, asked of Rivet's stand-in server and of a real one: `python3 tests/standin/check.py` asks both.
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

-- A value of the wrong kind
local kinds = {
	number = 7, text = "7", word = "seven", yes = true, vector = Vector3.new(1, 2, 3), flat = Vector2.new(1, 2), place = CFrame.new(1, 2, 3),
	color = Color3.new(1, 0, 0), brick = BrickColor.new("Really red"), item = Enum.Material.Wood, other = Enum.KeyCode.A, dim = UDim2.new(1, 0, 1, 0),
	table = { 1 }, thing = Instance.new("Folder"), none = "nil",
}
local names = {}
for k in kinds do
	table.insert(names, k)
end
table.sort(names)
for _, of in {
	{ "Part", "Transparency" }, { "Part", "Anchored" }, { "Part", "Size" }, { "Part", "Position" }, { "Part", "CFrame" }, { "Part", "Color" }, { "Part", "BrickColor" }, { "Part", "Material" },
	{ "Part", "Name" }, { "Part", "Parent" }, { "Part", "CollisionGroup" }, { "TextLabel", "Text" }, { "TextLabel", "Size" }, { "TextLabel", "TextSize" }, { "TextLabel", "ZIndex" },
	{ "TextLabel", "AnchorPoint" }, { "TextLabel", "Visible" }, { "IntValue", "Value" }, { "NumberValue", "Value" }, { "StringValue", "Value" }, { "BoolValue", "Value" }, { "ObjectValue", "Value" },
	{ "Vector3Value", "Value" }, { "CFrameValue", "Value" }, { "Color3Value", "Value" }, { "Model", "PrimaryPart" }, { "Sound", "SoundId" }, { "Weld", "Part0" }, { "Humanoid", "Health" },
	{ "Humanoid", "WalkSpeed" }, { "Humanoid", "DisplayName" }, { "ParticleEmitter", "Rate" },
} do
	for _, name in names do
		ask(`{of[1]}.{of[2]} set to {name}`, function()
			local i = Instance.new(of[1])
			local v = kinds[name]
			if name == "none" then
				v = nil
			end
			(i :: any)[of[2]] = v
			return (i :: any)[of[2]]
		end)
	end
end

-- A value too large, too small or not whole
for _, of in {
	{ "Sound", "Volume", { 20, -1, 0.3 } }, { "Sound", "PlaybackSpeed", { 100, -1, 0 } }, { "Sound", "RollOffMaxDistance", { -5, 1e9 } }, { "PointLight", "Range", { 500, -1 } }, { "PointLight", "Brightness", { 1e6, -2 } },
	{ "SpotLight", "Angle", { 500, -1 } }, { "SpotLight", "Range", { 61, 121 } }, { "IntValue", "Value", { 2.7, 2.2, -2.7, -2.2, 2.5, 3.5, 1e12, -1e12 } }, { "TextLabel", "ZIndex", { 2.6, -2.6, 1e12 } }, { "TextLabel", "TextSize", { 14.6, 500, -1, 0 } },
	{ "TextLabel", "TextTransparency", { 3, -1 } }, { "Part", "Transparency", { 3, -1 } }, { "Part", "Reflectance", { 3, -1 } }, { "Humanoid", "WalkSpeed", { -4, 1e9 } }, { "Humanoid", "JumpHeight", { -4, 1e9 } },
	{ "Humanoid", "MaxHealth", { -4, 1e9 } }, { "Humanoid", "HipHeight", { -4 } }, { "ParticleEmitter", "Rate", { -4, 1e9 } }, { "Fire", "Size", { 500, 0 } }, { "Fire", "Heat", { 500, -500 } }, { "Smoke", "Opacity", { 3, -1 } },
	{ "Smoke", "Size", { 500, 0 } }, { "ProximityPrompt", "HoldDuration", { -1 } }, { "ProximityPrompt", "MaxActivationDistance", { -1 } }, { "ClickDetector", "MaxActivationDistance", { -1, 1e9 } },
	{ "Explosion", "BlastPressure", { -1 } }, { "Explosion", "BlastRadius", { 500, -1 } }, { "UICorner", "Name", { 5 } }, { "Beam", "Segments", { 5000, -1, 2.6 } }, { "Trail", "Lifetime", { 500, -1, 0 } },
	{ "SpringConstraint", "Stiffness", { -1 } }, { "Highlight", "FillTransparency", { 3, -1 } }, { "Atmosphere", "Density", { 3, -1 } }, { "BlurEffect", "Size", { 500, -1 } }, { "Camera", "FieldOfView", { 500, 0, -1 } },
	{ "UIStroke", "Thickness", { -1 } }, { "ScrollingFrame", "ScrollBarThickness", { -1, 2.6 } }, { "TextLabel", "BorderSizePixel", { -1, 2.6 } }, { "TextLabel", "MaxVisibleGraphemes", { 2.6, -7 } },
	{ "WedgePart", "Transparency", { 0.123456789 } }, { "NumberValue", "Value", { 0.123456789 } }, { "Decal", "Transparency", { 3, -1 } }, { "Attachment", "Name", { 1 } }, { "Tool", "Name", { 1 } },
} do
	for _, v in of[3] do
		ask(`{of[1]}.{of[2]}, {show(v)}`, function()
			local i = Instance.new(of[1]);
			(i :: any)[of[2]] = v
			return (i :: any)[of[2]]
		end)
	end
end
for _, size in { Vector3.new(5000, 1, 1), Vector3.new(1, 3000, 4000), Vector3.new(0, -5, 0.0001), Vector3.new(0.05, 0.05, 0.05) } do
	ask(`a part's size {size}`, function() return part(nil, size).Size end)
end
ask("a place far away", function() return part(Vector3.new(1e7, 0, 0)).Position end)
ask("a speed far too high", function() local p = part(); p.AssemblyLinearVelocity = Vector3.new(1e6, 0, 0); return p.AssemblyLinearVelocity end)
ask("time of day", function() local l = game:GetService("Lighting"); l.TimeOfDay = "11:30:00"; return l.ClockTime, l.TimeOfDay, l:GetMinutesAfterMidnight() end)
ask("clock time", function() local l = game:GetService("Lighting"); l.ClockTime = 6.5; return l.TimeOfDay, l.ClockTime end)
ask("clock time past a day", function() local l = game:GetService("Lighting"); l.ClockTime = 25; return l.TimeOfDay, l.ClockTime end)
ask("minutes after midnight", function() local l = game:GetService("Lighting"); l:SetMinutesAfterMidnight(90); return l.TimeOfDay, l.ClockTime end)

-- What Roblox fills itself
ask("terrain", function() return workspace.Terrain, workspace.Terrain.ClassName, workspace:FindFirstChildOfClass("Terrain") ~= nil end)
ask("camera", function() return workspace.CurrentCamera, workspace.CurrentCamera and workspace.CurrentCamera.ClassName end)
ask("assembly root", function() local p = part(); return p.AssemblyRootPart == p end)
ask("assembly mass", function() local p = part(); return p.AssemblyMass, p.Mass, p:GetMass() end)
ask("root of a loose part outside", function() local p = Instance.new("Part"); return p.AssemblyRootPart == p end)
ask("humanoid root", function()
	local m = Instance.new("Model"); local h = new("Humanoid", m); local p = part(nil, nil, m); p.Name = "HumanoidRootPart"; m.PrimaryPart = p; m.Parent = workspace
	return h.RootPart
end)
ask("seat occupant", function() return new("Seat", workspace).Occupant end)
ask("primary part of an empty model", function() return Instance.new("Model").PrimaryPart end)
ask("primary part that isn't in it", function() local m = Instance.new("Model"); m.PrimaryPart = part(); return m.PrimaryPart end)
ask("read only", function() local p = part(); (p :: any).AssemblyMass = 3 end)
ask("read only class", function() local p = part(); (p :: any).ClassName = "Part" end)
ask("no such member", function() local p = part(); return (p :: any).Hello end)
ask("set no such member", function() local p = part(); (p :: any).Hello = 3 end)
ask("set an event", function() local p = part(); (p :: any).Touched = 3 end)
ask("set a method", function() local p = part(); (p :: any).Destroy = 3 end)
ask("set a service's parent", function() game:GetService("Lighting").Parent = workspace end)

-- Methods by class
ask("a model moves", function()
	local m = Instance.new("Model"); local p = part(Vector3.new(500, 5, 500), nil, m); m.Parent = workspace; m:MoveTo(Vector3.new(500, 60, 510)); return p.Position
end)
ask("a model moves with its first part", function()
	local m = Instance.new("Model"); local p = part(Vector3.new(500, 5, 500), nil, m); local q = part(Vector3.new(510, 5, 500), nil, m); m.PrimaryPart = q; m.Parent = workspace
	m:MoveTo(Vector3.new(500, 60, 510)); return p.Position, q.Position
end)
ask("a model moves into a wall", function()
	local m = Instance.new("Model"); local p = part(Vector3.new(600, 5, 500), nil, m); m.Parent = workspace; part(Vector3.new(600, 60, 510), Vector3.new(4, 8, 4)); m:MoveTo(Vector3.new(600, 60, 510)); return p.Position
end)
ask("a model is translated", function()
	local m = Instance.new("Model"); local p = part(Vector3.new(500, 5, 500), nil, m); m.Parent = workspace; m:TranslateBy(Vector3.new(1, 2, 3)); return p.Position
end)
ask("a part has no pivot of a model", function() local p = part(); return (p :: any):MoveTo(Vector3.zero) end)
ask("play on a part", function() local p = part(); return (p :: any):Play() end)
ask("take damage on a part", function() local p = part(); return (p :: any):TakeDamage(4) end)
ask("a method without its thing", function() local p = part(); return (p.GetFullName :: any)() end)
ask("get players on workspace", function() return (workspace :: any):GetPlayers() end)

-- Order
local function log_of(f)
	local log = {}
	f(function(what) return function(i) table.insert(log, if typeof(i) == "Instance" then `{what} {i.Name}` else what) end end)
	task.wait(0.2)
	return table.concat(log, ", ")
end
ask("a child comes in", function()
	return log_of(function(say)
		local a, b = new("Folder", workspace, "a"), new("Folder", nil, "b"); new("Folder", b, "c")
		a.ChildAdded:Connect(say("child")); a.DescendantAdded:Connect(say("below")); b.AncestryChanged:Connect(say("moved")); b:GetPropertyChangedSignal("Parent"):Connect(say("parent")); b.Changed:Connect(say("changed"))
		b.Parent = a
	end)
end)
ask("a child goes", function()
	return log_of(function(say)
		local a, b = new("Folder", workspace, "a"), new("Folder", nil, "b"); new("Folder", b, "c"); b.Parent = a
		a.ChildRemoved:Connect(say("child")); a.DescendantRemoving:Connect(say("below")); b.AncestryChanged:Connect(say("moved"))
		b.Parent = nil
	end)
end)
ask("a folder is destroyed", function()
	return log_of(function(say)
		local a, b, c, d = new("Folder", workspace, "a"), new("Folder", nil, "b"), new("Folder", nil, "c"), new("Folder", nil, "d"); b.Parent = a; c.Parent = a; d.Parent = b
		for _, i in { a, b, c, d } do i.Destroying:Connect(say(`gone {i.Name}`)) end
		a:Destroy()
	end)
end)
ask("who comes after one of 25 left", function()
	local a = new("Folder", workspace); for i = 1, 25 do new("Folder", a, `n{i}`) end
	(a :: any).n3:Destroy(); local t = {}; for _, k in a:GetChildren() do table.insert(t, k.Name) end; return table.concat(t, " ")
end)
ask("who comes after one of 8 left", function()
	local a = new("Folder", workspace); for i = 1, 8 do new("Folder", a, `n{i}`) end
	(a :: any).n3:Destroy(); local t = {}; for _, k in a:GetChildren() do table.insert(t, k.Name) end; return table.concat(t, " ")
end)
ask("clear all children", function()
	return log_of(function(say)
		local a = new("Folder", workspace); for i = 1, 4 do new("Folder", a, `n{i}`) end; a.ChildRemoved:Connect(say("out")); a:ClearAllChildren()
	end)
end)
ask("defer in a deferred thread", function()
	return log_of(function(say)
		game:GetService("RunService").Heartbeat:Once(function() say("beat")() end)
		task.defer(function() say("one")(); task.defer(function() say("two")(); task.defer(function() say("three")() end) end) end)
		task.spawn(function() say("spawned")() end); task.delay(0, function() say("delayed")() end)
	end)
end)
ask("three tweens", function()
	return log_of(function(say)
		local TS = game:GetService("TweenService")
		for i = 1, 3 do local p = part(); p.Name = `p{i}`; local t = TS:Create(p, TweenInfo.new(0.05), { Transparency = 1 }); t.Completed:Connect(say(`done {i}`)); t:Play() end
	end)
end)
ask("attributes change", function()
	return log_of(function(say)
		local a = new("Folder", workspace); a.AttributeChanged:Connect(function(n) say(`{n} {show(a:GetAttribute(n))}`)() end); a:GetAttributeChangedSignal("x"):Connect(say("x itself"))
		a:SetAttribute("x", 1); a:SetAttribute("x", 1); a:SetAttribute("x", 2); a:SetAttribute("y", 3)
	end)
end)
ask("a value changes", function()
	return log_of(function(say) local v = new("IntValue", workspace); v.Changed:Connect(function(n) say(`changed {show(n)}`)() end); v:GetPropertyChangedSignal("Value"):Connect(say("signal")); v.Value = 3; v.Value = 3; v.Value = 4 end)
end)
ask("listeners, first or last", function()
	return log_of(function(say) local e = new("BindableEvent", workspace); for i = 1, 3 do e.Event:Connect(say(`{i}`)) end; e:Fire() end)
end)

-- Attributes, tags and names
for _, name in { "a b", "", "a.b", "a-b", "RBXa", "1a", string.rep("a", 101), string.rep("a", 100) } do
	ask(`attribute named {string.sub(name, 1, 12)} {#name}`, function() local a = new("Folder", workspace); a:SetAttribute(name, 1); return a:GetAttribute(name) end)
end
for _, k in names do
	ask(`attribute of {k}`, function() local a = new("Folder", workspace); a:SetAttribute("x", if k == "none" then nil else kinds[k]); return a:GetAttribute("x") end)
end
ask("a name of 200", function() local a = Instance.new("Folder"); a.Name = string.rep("x", 200); return #a.Name end)
ask("an empty name", function() local a = Instance.new("Folder"); a.Name = ""; return #a.Name end)
ask("a number as a name", function() local a = Instance.new("Folder"); (a :: any).Name = 5; return a.Name end)
ask("a text of 300,000", function() local a = Instance.new("StringValue"); a.Value = string.rep("x", 300000); return #a.Value end)

-- JSON
local HS = game:GetService("HttpService")
for k, v in { { 0.1 }, { 1 / 3 }, { 1e20 }, { 1e-7 }, { 123456789012 }, { 0.1 + 0.2 }, { "ä" }, { "\n\t\"\\/" }, { true }, { {} }, { a = 1 }, { math.huge }, { -math.huge }, { [1] = 1, [3] = 3 }, { [1] = 1, a = 2 }, { 100 }, { 1e15 }, { 1e16 }, { -0.0 }, { 3.0 }, { "\0" }, { 5e-324 } } do
	ask(`json {k}`, function() return HS:JSONEncode(v) end)
end
ask("json of a vector", function() return HS:JSONEncode({ Vector3.new(1, 2, 3) }) end)
ask("json of a function", function() return HS:JSONEncode({ function() end }) end)
ask("json of a loop", function() local t = {}; (t :: any).a = t; return HS:JSONEncode(t) end)
ask("json of an item", function() return HS:JSONEncode({ Enum.Material.Wood }) end)
for _, s in { "[1,2", "{\"a\":}", "", "nul", "[1,]", "{\"a\":1,\"a\":2}", "\"x\"", "3", "[1e400]", "// a\n1", "[null,1]", "{\"a\":null}", "'a'" } do
	ask(`json read {(string.gsub(s, "%s", "_"))}`, function() local v = HS:JSONDecode(s); return type(v), if type(v) == "table" then HS:JSONEncode(v) else v end)
end

-- Rays and boxes
local far = part(Vector3.new(0, 900, 0))
ask("a ray of 14,000", function() local r = workspace:Raycast(Vector3.new(0, 900, 13000), Vector3.new(0, 0, -14000)); return r and r.Distance end)
ask("a ray of 20,000", function() local r = workspace:Raycast(Vector3.new(0, 900, 13000), Vector3.new(0, 0, -20000)); return r and r.Distance end)
ask("a ray of no length", function() return workspace:Raycast(Vector3.new(0, 950, 0), Vector3.zero) end)
ask("a ray from inside", function() return workspace:Raycast(Vector3.new(0, 900, 0), Vector3.new(0, 50, 0)) end)
ask("a box with a list of what counts", function()
	local a, b = part(Vector3.new(900, 900, 0)), part(Vector3.new(901, 900, 0)); a.Name = "a"; b.Name = "b"
	local o = OverlapParams.new(); o.FilterType = Enum.RaycastFilterType.Include; o.FilterDescendantsInstances = { a }
	local t = {}; for _, p in workspace:GetPartBoundsInBox(CFrame.new(900, 900, 0), Vector3.new(9, 9, 9), o) do table.insert(t, p.Name) end; return table.concat(t, " ")
end)
ask("a box with an empty list", function()
	local o = OverlapParams.new(); o.FilterType = Enum.RaycastFilterType.Include; o.FilterDescendantsInstances = {}
	return #workspace:GetPartBoundsInBox(CFrame.new(900, 900, 0), Vector3.new(9, 9, 9), o)
end)
ask("a sphere", function() return #workspace:GetPartBoundsInRadius(Vector3.new(900, 900, 0), 3) end)
ask("one part at most", function() local o = OverlapParams.new(); o.MaxParts = 1; return #workspace:GetPartBoundsInBox(CFrame.new(900, 900, 0), Vector3.new(9, 9, 9), o) end)

-- Wrong arguments
ask("wait for a child for no time", function() return new("Folder", workspace):WaitForChild("x", 0.05) end)
ask("new of a class that isn't", function() return Instance.new("Hello") end)
ask("new of a service", function() return Instance.new("Lighting") end)
ask("new of none", function() return (Instance.new :: any)() end)
ask("a service that isn't", function() return game:GetService("Hello") end)
ask("find a service that isn't", function() return game:FindService("Hello") end)
ask("find with a number", function() return (workspace :: any):FindFirstChild(5) end)
ask("find with none", function() return (workspace :: any):FindFirstChild() end)
ask("is a class that isn't", function() return workspace:IsA("Hello") end)
ask("destroyed, then parented", function() local p = part(); p:Destroy(); p.Parent = workspace end)
ask("destroyed twice", function() local p = part(); p:Destroy(); p:Destroy(); return p.Parent end)
ask("a clone of what can't be", function() local p = part(); p.Archivable = false; return p:Clone() end)
ask("a clone's children that can't be", function() local p = part(); new("Folder", p).Archivable = false; new("Decal", p); return #p:Clone():GetChildren() end)
ask("connect to none", function() local p = part(); return (p.Changed :: any):Connect(nil) end)
ask("a color out of range", function() local p = part(); p.Color = Color3.new(2, -1, 0.5); return p.Color end)
ask("an enum's item that isn't", function() return (Enum.Material :: any).Hello end)
ask("an enum that isn't", function() return (Enum :: any).Hello end)
ask("enum from a value", function() return Enum.Material:FromValue(256), Enum.Material:FromValue(1), Enum.Material:FromName("Wood"), Enum.Material:FromName("Hello") end)
print(table.concat(out, "\n"))
end
