do -- sky
	local said: any = {}
	local ask = function(k: string, f: any) said[k] = (said[k] or 0) + 1; ask(`sky: {k}{if said[k] > 1 then " " .. said[k] else ""}`, f) end
local function X(v) return string.format("%.5g", math.round(v * 1e5) / 1e5 + 0) end
local function each(name: string, fs: any) for k, f in fs do ask(`{name}: {k}`, f) end end
local L: any = game:GetService("Lighting")
for _, lat in { 0, 41.733, -30, 23.5, 90 } do for _, h in { 0, 1, 3.25, 6, 9.5, 12, 14, 15.75, 18, 20.1, 22, 23.99 } do
	L.GeographicLatitude = lat; L.ClockTime = h
	local s, m = L:GetSunDirection(), L:GetMoonDirection()
	print(`sun {lat} {h} = {X(s.X)} {X(s.Y)} {X(s.Z)}`); print(`moon {lat} {h} = {X(m.X)} {X(m.Y)} {X(m.Z)} {L:GetMoonPhase()}`)
end end
L.GeographicLatitude = 0
ask("minutes", function() local r = {}; for _, m in { 0.01, 5, 90.5, 1439, 1440, 1500, -30, 0.33 } do L:SetMinutesAfterMidnight(m); table.insert(r, `{X(L.ClockTime)} {L.TimeOfDay} {X(L:GetMinutesAfterMidnight())}`) end; return table.concat(r, " / ") end)
ask("clock", function() local r = {}; for _, m in { 0.01, 5.0001, 12.333333, 23.9999, 24, 25.5, -1, 1/3, 14.2, 7.77777, 0.0001, 1/3600, 2/3600, 59/3600, 23.99999 } do L.ClockTime = m; table.insert(r, `{X(L.ClockTime)} {L.TimeOfDay} {X(L:GetMinutesAfterMidnight())}`) end; return table.concat(r, " / ") end)
ask("tod", function() local r = {}; for _, m in { "14:30:15", "5", "7:30", "24:00:00", "25:10:00", "-1:00:00", "14:30:15.9", "0:0:1", "06:07", "x", "" } do local ok, e = pcall(function() L.TimeOfDay = m end); table.insert(r, `{ok} {X(L.ClockTime)} {L.TimeOfDay} {X(L:GetMinutesAfterMidnight())}`) end; return table.concat(r, " / ") end)
ask("clock events", function() local l = {}; L.ClockTime = 3; local c = L.Changed:Connect(function(k) table.insert(l, k) end); L.ClockTime = 5; task.wait(); L.ClockTime = 5; task.wait(); L.ClockTime = 5.00001; task.wait(); L:SetMinutesAfterMidnight(60); task.wait(); L.TimeOfDay = "02:00:00"; task.wait(); L.GeographicLatitude = 5; task.wait(); c:Disconnect(); return table.concat(l, ", ") end)
ask("clock loop", function() L.ClockTime = 6; local r = {}; for i = 1, 40 do L.ClockTime += 0.01; end; table.insert(r, X(L.ClockTime)); for i = 1, 100 do L.ClockTime += 1 / 600 end; table.insert(r, X(L.ClockTime)); for i = 1, 100 do L:SetMinutesAfterMidnight(L:GetMinutesAfterMidnight() + 0.1) end; table.insert(r, X(L.ClockTime)); for i = 1, 100 do L.ClockTime += 0.0002 end; table.insert(r, X(L.ClockTime)); return table.concat(r, " ") end)
end
do -- tags
	local said: any = {}
	local ask = function(k: string, f: any) said[k] = (said[k] or 0) + 1; ask(`tags: {k}{if said[k] > 1 then " " .. said[k] else ""}`, f) end
local function each(name: string, fs: any) for k, f in fs do ask(`{name}: {k}`, f) end end
for k, x in { num = 0.05, str = "0.05", yes = true, no = false, tbl = {}, neg = -1, zero = 0, nan = 0/0, inf = 1/0, inst = workspace, v3 = V() } :: any do
	ask(`wfc has {k}`, function() return workspace:WaitForChild("Terrain", x) end)
	ask(`wfc none {k}`, function() return workspace:WaitForChild("Nope", x) end)
end
for k, x in { num = 5, str = "x", yes = true, tbl = {}, th = coroutine.running(), enum = Enum.Material.Wood } :: any do
	ask(`cs gettags {k}`, function() return CS:GetTags(x) end)
	ask(`cs addtag {k}`, function() return CS:AddTag(x, "a") end)
	ask(`cs remove {k}`, function() return CS:RemoveTag(x, "a") end)
	ask(`cs has {k}`, function() return CS:HasTag(x, "a") end)
end
ask("cs gettags none", function() return (CS :: any):GetTags() end)
ask("tags sorted", function() local f = new("Folder", workspace); for _, t in { "zeta", "Alpha", "beta", "_x", "10", "9", "Zeta", "alpha", "ä", "a b", "" } do pcall(function() f:AddTag(t) end) end; return f:GetTags() end)
ask("all tags", function() local f = new("Folder", workspace); f:AddTag("onlyone"); local a = table.find(CS:GetAllTags(), "onlyone") ~= nil; f:RemoveTag("onlyone"); local b = table.find(CS:GetAllTags(), "onlyone") ~= nil; f:AddTag("onlyone"); f:Destroy(); local c = table.find(CS:GetAllTags(), "onlyone") ~= nil; local g = new("Folder"); g:AddTag("away"); local d = table.find(CS:GetAllTags(), "away") ~= nil; g.Parent = workspace; local e = table.find(CS:GetAllTags(), "away") ~= nil; g.Parent = nil; return a, b, c, d, e, table.find(CS:GetAllTags(), "away") ~= nil end)
ask("all tags order", function() local f = new("Folder", workspace); for _, t in { "q3", "Q1", "q2", "a1" } do f:AddTag(t) end; local out = {}; for _, t in CS:GetAllTags() do if string.find(string.lower(t), "^[qa]%d$") then table.insert(out, t) end end; return table.concat(out, ",") end)
ask("getattrs order", function() local f = new("Folder"); for i, t in { "zeta", "Alpha", "beta", "x9", "Zeta", "alpha", "x10" } do f:SetAttribute(t, i) end; local o = {}; for k in f:GetAttributes() do table.insert(o, k) end; return table.concat(o, ",") end)
ask("scale inf", function() local m = new("Model"); m:ScaleTo(1/0); return m:GetScale() end)
ask("scale nan", function() local m = new("Model"); m:ScaleTo(0/0); return m:GetScale() end)
ask("filter hole", function() local p = RaycastParams.new(); local a, b, c = part(), part(), part(); p.FilterDescendantsInstances = { a, nil, c } :: any; return #p.FilterDescendantsInstances end)
ask("filter hole 2", function() local p = RaycastParams.new(); local a, b, c = part(), part(), part(); local t: any = { a, b, c }; t[1] = nil; p.FilterDescendantsInstances = t; return #p.FilterDescendantsInstances end)
ask("filter hole 3", function() local p = RaycastParams.new(); local a, b, c = part(), part(), part(); local t: any = { a, b, c }; t[2] = nil; p.FilterDescendantsInstances = t; return #p.FilterDescendantsInstances end)
ask("filter mixed", function() local p = RaycastParams.new(); p.FilterDescendantsInstances = { part(), x = part() } :: any; return #p.FilterDescendantsInstances end)
ask("filter dict bad", function() local p = RaycastParams.new(); p.FilterDescendantsInstances = { x = 5 } :: any; return #p.FilterDescendantsInstances end)
ask("filter nest", function() local p = RaycastParams.new(); p.FilterDescendantsInstances = { part(), { part(), { part() } }, { y = part() } } :: any; return #p.FilterDescendantsInstances end)
ask("filter nil", function() local p = RaycastParams.new(); p.FilterDescendantsInstances = nil :: any; return #p.FilterDescendantsInstances end)
ask("filter add nil", function() local p = RaycastParams.new(); p:AddToFilter(nil :: any); return #p.FilterDescendantsInstances end)
ask("filter add none", function() local p = RaycastParams.new(); (p :: any):AddToFilter(); return #p.FilterDescendantsInstances end)
ask("filter add hole", function() local p = RaycastParams.new(); p:AddToFilter({ part(), nil, part() } :: any); return #p.FilterDescendantsInstances end)
ask("filter tagged", function() local p = RaycastParams.new(); p.FilterDescendantsInstances = CS:GetTagged("nn"); p:AddToFilter(part()); p:AddToFilter({ part(), part() }); return #p.FilterDescendantsInstances end)
ask("filter clone", function() local p = RaycastParams.new(); local t = { part() }; p.FilterDescendantsInstances = t; table.insert(t, part()); return #p.FilterDescendantsInstances end)
ask("group names", function() local PS: any = game:GetService("PhysicsService"); PS:RegisterCollisionGroup(51); return PS:IsCollisionGroupRegistered("51"), pcall(PS.RegisterCollisionGroup, PS, "") end)
ask("group 101", function() local PS: any = game:GetService("PhysicsService"); PS:RegisterCollisionGroup(string.rep("a", 100)); PS:RegisterCollisionGroup(string.rep("a", 101)) end)
ask("group twice", function() local PS: any = game:GetService("PhysicsService"); PS:RegisterCollisionGroup("tw"); PS:RegisterCollisionGroup("tw") end)
ask("group unknown", function() local PS: any = game:GetService("PhysicsService"); return PS:CollisionGroupsAreCollidable("nope", "Default") end)
ask("group unknown 2", function() local PS: any = game:GetService("PhysicsService"); PS:CollisionGroupSetCollidable("nope", "Default", false) end)
ask("group unreg", function() local PS: any = game:GetService("PhysicsService"); PS:UnregisterCollisionGroup("nope") end)
ask("group unreg default", function() local PS: any = game:GetService("PhysicsService"); PS:UnregisterCollisionGroup("Default") end)
ask("part group unknown", function() local p = part(); p.CollisionGroup = "never"; return p.CollisionGroup end)
ask("part group num", function() local p = part(); (p :: any).CollisionGroup = 5; return p.CollisionGroup end)
end
do -- ropes
	local said: any = {}
	local ask = function(k: string, f: any) said[k] = (said[k] or 0) + 1; ask(`ropes: {k}{if said[k] > 1 then " " .. said[k] else ""}`, f) end
local function each(name: string, fs: any) for k, f in fs do ask(`{name}: {k}`, f) end end
local SS = game:GetService("ServerStorage")
local function two(class: string, a: any?, b: any?, where: any?): (any, any, any)
	local p, q = part(a or C(0, 3000, 0)), part(b or C(3, 3004, 0)); if where ~= nil then p.Parent = where; q.Parent = where end
	local x, y = new("Attachment", p), new("Attachment", q)
	local c = Instance.new(class) :: any; c.Attachment0 = x; c.Attachment1 = y; c.Parent = p; return c, p, q
end
local KEY = { RopeConstraint = "CurrentDistance", RodConstraint = "CurrentDistance", SpringConstraint = "CurrentLength", HingeConstraint = "CurrentAngle", PrismaticConstraint = "CurrentPosition", CylindricalConstraint = "CurrentPosition", TorsionSpringConstraint = "CurrentAngle", BallSocketConstraint = "Enabled" }
for class, key in KEY do -- "RopeConstraint" "RodConstraint" "SpringConstraint" "HingeConstraint" "PrismaticConstraint" "CylindricalConstraint" "TorsionSpringConstraint" "BallSocketConstraint"
	ask(`{class} plain`, function() local c = two(class); return c[key] end)
	ask(`{class} turned`, function() local c = two(class, C(0, 3000, 0) * A(0.3, 0.5, 0.7), C(3, 3004, 1) * A(-0.2, 1, 0.1)); return c[key] end)
	ask(`{class} off`, function() local c = two(class); c.Enabled = false; return c[key] end)
	ask(`{class} storage`, function() local c = two(class, nil, nil, SS); return c[key] end)
	ask(`{class} loose`, function() local c, p, q = two(class); c.Parent = nil; return c[key] end)
	ask(`{class} one`, function() local c = two(class); c.Attachment1 = nil; return c[key] end)
	ask(`{class} moved`, function() local c, p, q = two(class); q.Position = V(0, 3010, 0); local a = c[key]; task.wait(0.05); return a, c[key] end)
	ask(`{class} spun`, function() local r = {}; for _, w in { { 1, 0, 0 }, { 0, 1, 0 }, { 0, 0, 1 }, { 3, 0, 0 }, { -2, 0, 0 } } do local c = two(class, nil, C(3, 3004, 0) * A(w[1], w[2], w[3])); table.insert(r, X(c[key])) end; return table.concat(r, " ") end)
	ask(`{class} atts`, function() local c, p, q = two(class); c.Attachment0.CFrame = C(0, 1, 0) * A(0, 0, math.pi / 2); c.Attachment1.CFrame = C(1, 0, 0) * A(0.5, 0, math.pi / 2); return c[key] end)
	ask(`{class} set`, function() local c = two(class); c[key] = 5 end)
end
ask("cyl angle", function() local r = {}; for _, w in { { 1, 0, 0 }, { 0, 1, 0 }, { 0, 0, 1 }, { -2, 0, 0 } } do local c = two("CylindricalConstraint", nil, C(3, 3004, 0) * A(w[1], w[2], w[3])); table.insert(r, X(c.CurrentAngle)) end; return table.concat(r, " ") end)
ask("cyl turned", function() local c = two("CylindricalConstraint", C(0, 3000, 0) * A(0.3, 0.5, 0.7), C(3, 3004, 1) * A(-0.2, 1, 0.1)); return c.CurrentAngle end)
ask("billboard", function() local b = Instance.new("BillboardGui") :: any; b.Adornee = part(); return b.CurrentDistance end)
ask("rope active", function() local c = two("RopeConstraint"); return c.Active, c.Length end)
end
do -- groups
	local said: any = {}
	local ask = function(k: string, f: any) said[k] = (said[k] or 0) + 1; ask(`groups: {k}{if said[k] > 1 then " " .. said[k] else ""}`, f) end
local function each(name: string, fs: any) for k, f in fs do ask(`{name}: {k}`, f) end end
ask("hsv 0", function() local c = Color3.fromHSV(0.747, 0.742, 0.795); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 1", function() local c = Color3.fromHSV(1.131, 0.74, 0.922); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 2", function() local c = Color3.fromHSV(0.035, 0.466, 0.943); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 3", function() local c = Color3.fromHSV(0.779, 0.901, 0.113); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 4", function() local c = Color3.fromHSV(0.563, 0.247, 0.544); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 5", function() local c = Color3.fromHSV(0.689, 0.013, 0.217); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 6", function() local c = Color3.fromHSV(0.335, 0.916, 0.766); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 7", function() local c = Color3.fromHSV(0.192, 0.797, 0.139); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 8", function() local c = Color3.fromHSV(0.741, 0.127, 0.002); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 9", function() local c = Color3.fromHSV(1.046, 0.209, 0.215); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 10", function() local c = Color3.fromHSV(1.179, 0.872, 0.289); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 11", function() local c = Color3.fromHSV(1.154, 0.539, 0.678); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 12", function() local c = Color3.fromHSV(0.246, 0.941, 0.691); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 13", function() local c = Color3.fromHSV(1.16, 0.894, 0.299); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 14", function() local c = Color3.fromHSV(0.433, 0.166, 0.146); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 15", function() local c = Color3.fromHSV(0.078, 0.301, 0.603); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 16", function() local c = Color3.fromHSV(0.004, 0.678, 0.338); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 17", function() local c = Color3.fromHSV(0.372, 0.819, 0.481); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 18", function() local c = Color3.fromHSV(0.379, 0.481, 0.705); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 19", function() local c = Color3.fromHSV(0.068, 0.975, 0.023); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 20", function() local c = Color3.fromHSV(0.9, 0.845, 0.018); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 21", function() local c = Color3.fromHSV(0.945, 0.366, 0.579); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 22", function() local c = Color3.fromHSV(0.011, 0.047, 0.181); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 23", function() local c = Color3.fromHSV(1.146, 0.197, 0.756); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 24", function() local c = Color3.fromHSV(1.116, 0.942, 0.344); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 25", function() local c = Color3.fromHSV(0.426, 0.525, 0.776); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 26", function() local c = Color3.fromHSV(0.13, 0.748, 0.797); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 27", function() local c = Color3.fromHSV(1.032, 0.037, 0.946); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 28", function() local c = Color3.fromHSV(0.109, 0.341, 0.611); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 29", function() local c = Color3.fromHSV(1.102, 0.34, 0.924); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 30", function() local c = Color3.fromHSV(0.654, 0.312, 0.317); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 31", function() local c = Color3.fromHSV(0.213, 0.078, 0.149); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 32", function() local c = Color3.fromHSV(0.827, 0.997, 0.162); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 33", function() local c = Color3.fromHSV(0.058, 0.987, 0.534); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 34", function() local c = Color3.fromHSV(0.487, 0.237, 0.594); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 35", function() local c = Color3.fromHSV(0.992, 0.456, 0.422); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 36", function() local c = Color3.fromHSV(0.067, 0.916, 0.033); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 37", function() local c = Color3.fromHSV(0.592, 0.838, 0.131); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 38", function() local c = Color3.fromHSV(0.878, 0.95, 0.63); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 39", function() local c = Color3.fromHSV(0.946, 0.107, 0.435); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 40", function() local c = Color3.fromHSV(0.179, 0.845, 0.295); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 41", function() local c = Color3.fromHSV(0.544, 0.999, 0.852); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 42", function() local c = Color3.fromHSV(1.171, 0.454, 0.488); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 43", function() local c = Color3.fromHSV(0.875, 0.479, 0.291); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 44", function() local c = Color3.fromHSV(0.485, 0.147, 0.377); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 45", function() local c = Color3.fromHSV(1.186, 0.96, 0.627); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 46", function() local c = Color3.fromHSV(0.599, 0.338, 0.089); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 47", function() local c = Color3.fromHSV(0.327, 0.782, 0.867); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 48", function() local c = Color3.fromHSV(0.434, 0.786, 0.775); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 49", function() local c = Color3.fromHSV(0.834, 0.664, 0.76); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 50", function() local c = Color3.fromHSV(0.436, 0.704, 0.281); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 51", function() local c = Color3.fromHSV(0.583, 0.77, 0.691); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 52", function() local c = Color3.fromHSV(0.353, 0.946, 0.65); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 53", function() local c = Color3.fromHSV(0.697, 0.012, 0.547); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 54", function() local c = Color3.fromHSV(0.301, 0.672, 0.463); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 55", function() local c = Color3.fromHSV(0.98, 0.647, 0.798); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 56", function() local c = Color3.fromHSV(0.417, 0.644, 0.738); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 57", function() local c = Color3.fromHSV(0.994, 0.35, 0.843); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 58", function() local c = Color3.fromHSV(1.044, 0.688, 0.976); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 59", function() local c = Color3.fromHSV(1.148, 0.518, 0.529); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 60", function() local c = Color3.fromHSV(0, 1, 1); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 61", function() local c = Color3.fromHSV(1, 1, 1); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 62", function() local c = Color3.fromHSV(0.999, 1, 1); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 63", function() local c = Color3.fromHSV(0.5, 0.5, 0.5); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 64", function() local c = Color3.fromHSV(0.3333333333333333, 1, 1); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 65", function() local c = Color3.fromHSV(0.6666666666666666, 1, 1); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 66", function() local c = Color3.fromHSV(0.16666666666666666, 1, 1); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 67", function() local c = Color3.fromHSV(0.25, 0.1, 2); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 68", function() local c = Color3.fromHSV(0.1, 1.5, 0.5); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
ask("hsv 69", function() local c = Color3.fromHSV(0.7, -0.5, 0.5); local h, s, v = c:ToHSV(); return X(c.R), X(c.G), X(c.B), X(h), X(s), X(v) end)
for _, x in { "0", "5", "21", "5a", " 21", "21 ", "1e1", "0x15", "21.0", "21.5", "-1", "99999", "nan", "" } do ask(`brick [{x}]`, function() return BrickColor.new(x :: any).Name end) end
for _, x in { 0, 5, 21, 21.5, 21.9, -1, 99999, 0/0, math.huge } do ask(`brick num {x}`, function() return BrickColor.new(x :: any).Name end) end
local PS = game:GetService("PhysicsService")
local function hit(r: any) return r and r.Instance.Name end
ask("groups", function() PS:RegisterCollisionGroup("Qa"); PS:RegisterCollisionGroup("Qb"); PS:CollisionGroupSetCollidable("Qa", "Default", false); PS:CollisionGroupSetCollidable("Qb", "Qa", false); local out = {}
	for _, g in { "Default", "Qa", "Qb", "Nobody" } do local p = part(V(0, 3000, 0)); p.CollisionGroup = g
		for _, q in { "Default", "Qa", "Qb", "Nobody" } do local rp = RaycastParams.new(); rp.CollisionGroup = q; local op = OverlapParams.new(); op.CollisionGroup = q
			table.insert(out, `{g}/{q}:{if hit(workspace:Raycast(V(0, 3010, 0), V(0, -20, 0), rp)) then 1 else 0}{if hit(workspace:Blockcast(C(0, 3010, 0), V(1, 1, 1), V(0, -20, 0), rp)) then 1 else 0}{if hit(workspace:Spherecast(V(0, 3010, 0), 1, V(0, -20, 0), rp)) then 1 else 0}{#workspace:GetPartBoundsInBox(C(0, 3000, 0), V(1, 1, 1), op)}{#workspace:GetPartBoundsInRadius(V(0, 3000, 0), 1, op)}`) end; p:Destroy() end
	PS:CollisionGroupSetCollidable("Qa", "Default", true); PS:CollisionGroupSetCollidable("Qb", "Qa", true); return table.concat(out, " ") end)
ask("moveto turned", function() local m = new("Model", workspace); local h = new("Humanoid", m); local p = part(C(5, 3000, 2) * A(0.3, 0.6, 0.9)); h:MoveTo(V(10, 3001, 5), p); return h.WalkToPoint end)
ask("moveto two", function() local m = new("Model", workspace); local h = new("Humanoid", m); local p = part(V(5, 3000, 2)); h:MoveTo(V(10, 3001, 5), p); h:MoveTo(V(1, 2, 3)); return h.WalkToPoint, tostring(h.WalkToPart) end)
for _, class in { "BoxHandleAdornment", "SphereHandleAdornment", "LineHandleAdornment", "WireframeHandleAdornment", "ImageHandleAdornment", "ConeHandleAdornment" } do ask(`zindex {class}`, function() local b = Instance.new(class) :: any; local t = { b.ZIndex }; for _, x in { 0, 1, 5, 9, 10, 11, 100, -1, -2, -10, -100 } do b.ZIndex = x; table.insert(t, b.ZIndex) end; return t end) end
local Y = 3008
local function box(name: any, x: number, y: number, z: number, s: any, m: any): any
	local p = Instance.new("Part") :: any; p.Anchored = true; p.Name = tostring(name); p.Size = if typeof(s) == "number" then V(s, s, s) else s; p.Position = V(x, y, z); p.Parent = m; return p
end
local function names(l: any): string local t = {}; for _, p in l do table.insert(t, p.Name) end; return table.concat(t, " ") end
for _, s in { 22, 25, 60, 120 } do for _, q in { 3, 8, 12, 20, 30, 60 } do ask(`up {s} {q}`, function() local m = new("Folder", workspace); local o = OverlapParams.new(); o.FilterType = Enum.RaycastFilterType.Include; o.FilterDescendantsInstances = { m }
	for z = 1, -1, -2 do for y = 1, -1, -2 do for x = 1, -1, -2 do local h = s / 2 + 0.7; box((if x > 0 then "X" else "x") .. (if y > 0 then "Y" else "y") .. (if z > 0 then "Z" else "z"), x * h, Y + 64 + y * h, z * h, s, m); box("." .. (if x > 0 then "X" else "x") .. (if y > 0 then "Y" else "y") .. (if z > 0 then "Z" else "z"), x * 1.3, Y + 64 + y * 1.3, z * 1.3, 0.5, m) end end end
	local r = names(workspace:GetPartBoundsInBox(C(0, Y + 64, 0), V(q, q, q), o)); m:Destroy(); return r end) end end
end
do -- stays
	local said: any = {}
	local ask = function(k: string, f: any) said[k] = (said[k] or 0) + 1; ask(`stays: {k}{if said[k] > 1 then " " .. said[k] else ""}`, f) end
local function each(name: string, fs: any) for k, f in fs do ask(`{name}: {k}`, f) end end
ask("zindex stays", function() local b = Instance.new("BoxHandleAdornment"); local t = {}; for _, x in { 5, 11, 3, 1000, 2, 1e9, 10, 4, 10.5, 6, 10.99, 7, 1e12, -1e9, -1e12, 8 } do b.ZIndex = x; table.insert(t, b.ZIndex) end; return t end)
end
do -- empty
	local said: any = {}
	local ask = function(k: string, f: any) said[k] = (said[k] or 0) + 1; ask(`empty: {k}{if said[k] > 1 then " " .. said[k] else ""}`, f) end
local function each(name: string, fs: any) for k, f in fs do ask(`{name}: {k}`, f) end end
ask("tag empty", function() local p = Instance.new("Part"); CS:AddTag(p, ""); local a, b = CS:HasTag(p, ""), #p:GetTags(); p:AddTag(""); p.Parent = workspace; local c = #CS:GetTagged(""); p:Destroy(); return a, b, p:HasTag(""), c end)
ask("tag remove empty", function() local p = Instance.new("Part"); CS:RemoveTag(p, ""); p:RemoveTag(""); return #p:GetTags() end)
ask("tag signal empty", function() return typeof(CS:GetInstanceAddedSignal("")), typeof(CS:GetInstanceRemovedSignal("")) end)
ask("tag same", function() local p = Instance.new("Part"); p:AddTag("a"); p:AddTag("a"); return #p:GetTags() end)
end
do -- kept
	local said: any = {}
	local ask = function(k: string, f: any) said[k] = (said[k] or 0) + 1; ask(`kept: {k}{if said[k] > 1 then " " .. said[k] else ""}`, f) end
local function each(name: string, fs: any) for k, f in fs do ask(`{name}: {k}`, f) end end
local function at() local t = CS:GetAllTags(); table.sort(t); return table.concat(t, ",") end
ask("start", at)
ask("signal keeps", function() local p = part(); p:AddTag("s1"); local c = CS:GetInstanceAddedSignal("s2"):Connect(function() end); p:AddTag("s2"); p:Destroy(); local a = at(); c:Disconnect(); return a, at() end)
ask("after", at)
ask("signal only", function() CS:GetInstanceAddedSignal("s3"); return at() end)
ask("signal tagged", function() local p = part(); p:AddTag("s4"); CS:GetInstanceAddedSignal("s4"); p:Destroy(); return at() end)
ask("signal conn", function() local c = CS:GetInstanceAddedSignal("s5"):Connect(function() end); return at() end)
ask("got", function() local p = part(); p:AddTag("s6"); CS:GetTagged("s6"); p:Destroy(); return at() end)
ask("removed", function() local p = part(); p:AddTag("s7"); p:RemoveTag("s7"); local a = at(); p:Destroy(); return a, at() end)
ask("copies", function() local p = part(); p:AddTag("s8"); local q = p:Clone(); q.Parent = workspace; p:Destroy(); local a = at(); q:Destroy(); return a, at() end)
ask("moved", function() local p = part(); p:AddTag("s9"); p.Parent = game:GetService("ServerStorage"); local a = at(); p.Parent = nil; return a, at(), at() end)
ask("model clone", function() local m = Instance.new("Model"); for i = 1, 3 do local f = new("Folder", m, "f" .. i); f:AddTag("tgC") end; local k = m:Clone(); k.Parent = workspace; local a = at(); k:Destroy(); return a, at() end)
ask("later", function() task.wait(0.1); return at() end)
end
