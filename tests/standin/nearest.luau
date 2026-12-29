do -- cubes
	local said: any = {}
	local ask = function(k: string, f: any) said[k] = (said[k] or 0) + 1; ask(`cubes: {k}{if said[k] > 1 then " " .. said[k] else ""}`, f) end
local function each(name: string, fs: any) for k, f in fs do ask(`{name}: {k}`, f) end end
local Y = 3004
local function box(name: any, x: number, y: number, z: number, s: any, m: any): any
	local p = Instance.new("Part") :: any; p.Anchored = true; p.Name = tostring(name); p.Size = if typeof(s) == "number" then V(s, s, s) else s; p.Position = V(x, y, z); p.Parent = m; return p
end
local function names(l: any): string local t = {}; for _, p in l do table.insert(t, p.Name) end; return table.concat(t, " ") end
local function all(at: any, size: any, m: any): string local o = OverlapParams.new(); o.FilterType = Enum.RaycastFilterType.Include; o.FilterDescendantsInstances = { m }; return names(workspace:GetPartBoundsInBox(C(at), size, o)) end
local function world(f: any) local m = new("Folder", workspace); local r = table.pack(f(m)); m:Destroy(); return table.unpack(r, 1, r.n) end
ask("axes", function() return world(function(m) for _, z in { 12, 4 } do for _, y in { 12, 4 } do for _, x in { 12, 4 } do box(x // 8 .. y // 8 .. z // 8, x, 3000 + y, z, 1, m) end end end; return all(V(8, 3008, 8), V(20, 20, 20), m) end) end)
ask("axes 3", function() return world(function(m) for _, z in { 20, 12, 4 } do for _, y in { 20, 12, 4 } do for _, x in { 20, 12, 4 } do box(x // 8 .. y // 8 .. z // 8, x, 3000 + y, z, 1, m) end end end; return all(V(12, 3012, 12), V(30, 30, 30), m) end) end)
ask("cells small", function() return world(function(m) for i = 24, 0, -1 do box(i, 1 + 2 * i, Y, 4, 0.5, m) end; return all(V(25, Y, 4), V(60, 2, 2), m) end) end)
ask("cells neg", function() return world(function(m) for i = 12, -12, -1 do box(i, 1 + 2 * i, Y, 4, 0.5, m) end; return all(V(0, Y, 4), V(60, 2, 2), m) end) end)
ask("cells wide", function() return world(function(m) for i = 60, 0, -1 do box(i, 4 + 8 * i, Y, 4, 0.5, m) end; return all(V(250, Y, 4), V(600, 2, 2), m) end) end)
for _, s in { 1, 2, 3, 4, 5, 6, 8, 10, 12, 16, 20, 32, 40, 64, 100, 200 } do
	ask(`size {s}`, function() return world(function(m) for i = 16, 0, -1 do box(i, 1 + 4 * i, Y, 4, s, m) end; return all(V(33, Y, 4), V(100, 1, 1), m) end) end)
end
ask("mixed", function() return world(function(m) box("b100", 0, Y, 4, 100, m); box("b1", 4, Y, 4, 1, m); box("b20", 4, Y, 4, 20, m); box("b4", 4, Y, 4, 4, m); box("b2", 12, Y, 4, 2, m); box("b50", 0, Y, 4, 50, m); box("b0", 4, Y, 4, 0.5, m); return all(V(0, Y, 4), V(30, 2, 2), m) end) end)
ask("mixed back", function() return world(function(m) box("b0", 4, Y, 4, 0.5, m); box("b50", 0, Y, 4, 50, m); box("b2", 12, Y, 4, 2, m); box("b4", 4, Y, 4, 4, m); box("b20", 4, Y, 4, 20, m); box("b1", 4, Y, 4, 1, m); box("b100", 0, Y, 4, 100, m); return all(V(0, Y, 4), V(30, 2, 2), m) end) end)
ask("floor", function() return world(function(m) box("a", 4, Y, 4, 1, m); box("floor", 0, Y - 1, 0, V(200, 1, 200), m); box("b", 5, Y, 4, 1, m); return all(V(4, Y, 4), V(6, 6, 6), m) end) end)
ask("floor first", function() return world(function(m) box("floor", 0, Y - 1, 0, V(200, 1, 200), m); box("b", 5, Y, 4, 1, m); box("a", 4, Y, 4, 1, m); return all(V(4, Y, 4), V(6, 6, 6), m) end) end)
ask("moved in", function() return world(function(m) local a = box("a", 2, Y, 4, 1, m); box("b", 4, Y, 4, 1, m); box("c", 6, Y, 4, 1, m); a.Position = V(3, Y, 4); return all(V(4, Y, 4), V(6, 6, 6), m) end) end)
ask("moved out", function() return world(function(m) local a = box("a", 2, Y, 4, 1, m); box("b", 4, Y, 4, 1, m); box("c", 6, Y, 4, 1, m); a.Position = V(50, Y, 4); a.Position = V(2, Y, 4); return all(V(4, Y, 4), V(6, 6, 6), m) end) end)
ask("moved out asked", function() return world(function(m) local a = box("a", 2, Y, 4, 1, m); box("b", 4, Y, 4, 1, m); box("c", 6, Y, 4, 1, m); a.Position = V(50, Y, 4); local x = all(V(4, Y, 4), V(6, 6, 6), m); a.Position = V(2, Y, 4); return x, all(V(4, Y, 4), V(6, 6, 6), m) end) end)
ask("moved b out", function() return world(function(m) box("a", 2, Y, 4, 1, m); local b = box("b", 4, Y, 4, 1, m); box("c", 6, Y, 4, 1, m); b.Position = V(50, Y, 4); local x = all(V(4, Y, 4), V(6, 6, 6), m); b.Position = V(2, Y, 4); return x, all(V(4, Y, 4), V(6, 6, 6), m) end) end)
ask("gone", function() return world(function(m) local a = box("a", 2, Y, 4, 1, m); box("b", 4, Y, 4, 1, m); box("c", 6, Y, 4, 1, m); box("d", 6, Y, 4, 1, m); a:Destroy(); local x = all(V(4, Y, 4), V(6, 6, 6), m); box("e", 3, Y, 4, 1, m); return x, all(V(4, Y, 4), V(6, 6, 6), m) end) end)
ask("resized", function() return world(function(m) local a = box("a", 2, Y, 4, 1, m); box("b", 4, Y, 4, 1, m); box("c", 6, Y, 4, 1, m); a.Size = V(2, 2, 2); return all(V(4, Y, 4), V(6, 6, 6), m) end) end)
ask("model in", function() return world(function(m) local k = Instance.new("Model"); for _, n in { "c", "a", "d", "b" } do box(n, 4, Y, 4, 1, k) end; k.Parent = m; return all(V(4, Y, 4), V(6, 6, 6), m) end) end)
ask("model clone", function() return world(function(m) local k = Instance.new("Model"); for _, n in { "c", "a", "d", "b" } do box(n, 4, Y, 4, 1, k) end; k:Clone().Parent = m; return all(V(4, Y, 4), V(6, 6, 6), m) end) end)
ask("big query", function() return world(function(m) for _, i in { 4, 1, 3, 2, 5 } do box(i, i * 100, Y, 4, 1, m) end; return all(V(0, Y, 4), V(2000, 2000, 2000), m) end) end)
ask("big query near", function() return world(function(m) for _, i in { 4, 1, 3, 2, 5 } do box(i, i * 3, Y, 4, 1, m) end; return all(V(0, Y, 4), V(2000, 2000, 2000), m), all(V(0, Y, 4), V(200, 200, 200), m), all(V(0, Y, 4), V(100, 40, 40), m) end) end)
ask("turned", function() return world(function(m) local a = box("a", 12, Y, 4, V(8, 1, 1), m); local b = box("b", 6, Y, 4, 1, m); a.CFrame *= A(0, 0.5, 0); return all(V(8, Y, 4), V(30, 6, 6), m) end) end)
end
do -- levels
	local said: any = {}
	local ask = function(k: string, f: any) said[k] = (said[k] or 0) + 1; ask(`levels: {k}{if said[k] > 1 then " " .. said[k] else ""}`, f) end
local function each(name: string, fs: any) for k, f in fs do ask(`{name}: {k}`, f) end end
local Y = 3004
local function box(name: any, x: number, y: number, z: number, s: any, m: any): any
	local p = Instance.new("Part") :: any; p.Anchored = true; p.Name = tostring(name); p.Size = if typeof(s) == "number" then V(s, s, s) else s; p.Position = V(x, y, z); p.Parent = m; return p
end
local function names(l: any): string local t = {}; for _, p in l do table.insert(t, p.Name) end; return table.concat(t, " ") end
local function all(at: any, size: any, m: any): string local o = OverlapParams.new(); o.FilterType = Enum.RaycastFilterType.Include; o.FilterDescendantsInstances = { m }; return names(workspace:GetPartBoundsInBox(C(at), size, o)) end
local function world(f: any) local m = new("Folder", workspace); local r = table.pack(f(m)); m:Destroy(); return table.unpack(r, 1, r.n) end
local function row(size: any, step: number?, n: number?, from: number?): string
	return world(function(m) for i = n or 16, 0, -1 do box(i, (from or 1) + (step or 4) * i, Y, 4, size, m) end; return all(V(33, Y, 4), V(120, 1, 1), m) end)
end
for _, s in { V(200, 1, 200), V(100, 1, 100), V(50, 1, 50), V(30, 1, 30), V(20, 1, 20), V(200, 1, 1), V(100, 1, 1), V(50, 1, 1), V(30, 1, 1), V(200, 200, 1), V(1, 200, 1), V(1, 50, 1), V(1, 1, 50), V(100, 20, 20), V(400, 1, 400), V(2048, 1, 2048), V(16, 1, 16) } do ask(`row {s}`, function() return row(s) end) end
for _, s in { 21, 22, 23, 23.9, 24, 24.1, 25, 26, 28, 30, 31, 44, 46, 47, 48, 49, 50, 52 } do ask(`cube {s}`, function() return row(s) end) end
for _, d in { -0.01, 0, 0.0001, 0.001, 0.005, 0.01, 0.02, 0.05, 0.1, 0.2, 0.5 } do
	ask(`edge {d}`, function() return world(function(m) box("Q", 12, Y, 4, 1, m); box("P", 8 + d + 0.5, Y, 4, 1, m); return all(V(8, Y, 4), V(12, 2, 2), m) end) end)
	ask(`high edge {d}`, function() return world(function(m) box("Q", 4, Y, 4, 1, m); box("P", 8 - d - 0.5, Y, 4, 1, m); box("R", 12, Y, 4, 1, m); local p = m:FindFirstChild("Q"); p:Destroy(); return all(V(8, Y, 4), V(12, 2, 2), m) end) end)
	ask(`clip {d}`, function() return world(function(m) box("Q", 12, Y, 4, 1, m); box("P", 8, Y, 4, 2, m); return all(V(13 + d, Y, 4), V(10, 2, 2), m) end) end)
	ask(`clip radius {d}`, function() return world(function(m) box("Q", 12, Y, 4, 1, m); box("P", 8, Y, 4, 2, m); return names(workspace:GetPartBoundsInRadius(V(13 + d, Y, 4), 5)) end) end)
end
for _, q in { 0.5, 1, 2, 6, 10, 30, 100, 300, 2000 } do
	ask(`levels {q}`, function() return world(function(m) for _, s in { 1, 20, 50, 100, 200, 400 } do box(s, 4, Y, 4, s, m); box("f" .. s, 4, Y, 4, V(s, 1, s), m); box("l" .. s, 4, Y, 4, V(s, 1, 1), m) end; return all(V(4, Y, 4), V(q, q, q), m) end) end)
	ask(`levels back {q}`, function() return world(function(m) for _, s in { 400, 200, 100, 50, 20, 1 } do box(s, 4, Y, 4, s, m); box("f" .. s, 4, Y, 4, V(s, 1, s), m); box("l" .. s, 4, Y, 4, V(s, 1, 1), m) end; return all(V(4, Y, 4), V(q, q, q), m) end) end)
end
end
do -- sizes
	local said: any = {}
	local ask = function(k: string, f: any) said[k] = (said[k] or 0) + 1; ask(`sizes: {k}{if said[k] > 1 then " " .. said[k] else ""}`, f) end
local function each(name: string, fs: any) for k, f in fs do ask(`{name}: {k}`, f) end end
local Y = 3004
local function box(name: any, x: number, y: number, z: number, s: any, m: any): any
	local p = Instance.new("Part") :: any; p.Anchored = true; p.Name = tostring(name); p.Size = if typeof(s) == "number" then V(s, s, s) else s; p.Position = V(x, y, z); p.Parent = m; return p
end
local function names(l: any): string local t = {}; for _, p in l do table.insert(t, p.Name) end; return table.concat(t, " ") end
local function all(at: any, size: any, m: any): string local o = OverlapParams.new(); o.FilterType = Enum.RaycastFilterType.Include; o.FilterDescendantsInstances = { m }; return names(workspace:GetPartBoundsInBox(C(at), size, o)) end
local function world(f: any) local m = new("Folder", workspace); local r = table.pack(f(m)); m:Destroy(); return table.unpack(r, 1, r.n) end
local M = new("Folder", workspace)
local MARK = { 1, 40, 90, 200, 400, 800, 1600 }
for k, s in MARK do box("m" .. (k - 1), 4, Y, 4, s, M) end
ask("marks", function() return all(V(4, Y, 4), V(0.5, 0.5, 0.5), M) end)
local function level(size: any, turn: any?): number
	local p = box("T", 4, Y, 4, size, M); if turn then p.CFrame *= turn end
	local n = 0
	local o = OverlapParams.new(); o.FilterType = Enum.RaycastFilterType.Include; o.FilterDescendantsInstances = { M }
	for k, q in workspace:GetPartBoundsInBox(C(4, Y, 4), V(0.5, 0.5, 0.5), o) do if q == p then n = k - 2 end end
	p:Destroy(); return n
end
local function limits(f: any): string
	local t = {}
	for want = 0, 6 do
		if level(f(2048)) <= want then table.insert(t, "max"); break end
		local lo, hi = 0.05, 2048
		if level(f(lo)) > want then table.insert(t, "none") continue end
		while hi - lo > 0.004 do local mid = (lo + hi) / 2; if level(f(mid)) <= want then lo = mid else hi = mid end end
		table.insert(t, string.format("%.2f", lo))
	end
	return table.concat(t, " ")
end
ask("cube", function() return limits(function(s) return V(s, s, s) end) end)
for _, c in { 0.05, 1, 4, 8, 12, 16, 20, 30, 50, 100, 200, 400 } do
	ask(`floor {c}`, function() return limits(function(s) return V(s, c, s) end) end)
	ask(`line {c}`, function() return limits(function(s) return V(s, c, c) end) end)
end
ask("line y", function() return limits(function(s) return V(1, s, 1) end) end)
ask("line z", function() return limits(function(s) return V(1, 1, s) end) end)
ask("wall x", function() return limits(function(s) return V(s, s, 1) end) end)
ask("wall z", function() return limits(function(s) return V(1, s, s) end) end)
for _, b in { 10, 20, 30, 50, 100, 200 } do ask(`strip {b}`, function() return limits(function(s) return V(s, 1, b) end) end) end
ask("turned levels", function() return level(V(20, 20, 20), A(0, 0.5, 0)), level(V(20, 20, 20), A(0.5, 0.5, 0.5)), level(V(100, 1, 1), A(0, 0.78, 0)), level(V(100, 1, 1), A(0.6, 0.78, 0)), level(V(30, 1, 30), A(0, 0.78, 0)) end)
M:Destroy()
end
do -- begins
	local said: any = {}
	local ask = function(k: string, f: any) said[k] = (said[k] or 0) + 1; ask(`begins: {k}{if said[k] > 1 then " " .. said[k] else ""}`, f) end
local function each(name: string, fs: any) for k, f in fs do ask(`{name}: {k}`, f) end end
local Y = 3004
local function box(name: any, x: number, y: number, z: number, s: any, m: any): any
	local p = Instance.new("Part") :: any; p.Anchored = true; p.Name = tostring(name); p.Size = if typeof(s) == "number" then V(s, s, s) else s; p.Position = V(x, y, z); p.Parent = m; return p
end
local function names(l: any): string local t = {}; for _, p in l do table.insert(t, p.Name) end; return table.concat(t, " ") end
local function all(at: any, size: any, m: any): string local o = OverlapParams.new(); o.FilterType = Enum.RaycastFilterType.Include; o.FilterDescendantsInstances = { m }; return names(workspace:GetPartBoundsInBox(C(at), size, o)) end
local function world(f: any) local m = new("Folder", workspace); local r = table.pack(f(m)); m:Destroy(); return table.unpack(r, 1, r.n) end
local MARK = { 1, 40, 90, 200, 400, 800, 1600 }
local M = new("Folder", workspace)
local function marks(at: any) M:ClearAllChildren(); for k, s in MARK do box("m" .. (k - 1), at.X, at.Y, at.Z, s, M) end end
local function start(corner: any, size: any): number
	local l = all(corner + size / 2, size, M)
	return tonumber(string.match(l, "^m(%d)")) or -1
end
local function limits(corner: any, f: any): string
	local t = {}
	for want = 0, 6 do
		if start(corner, f(2000)) <= want then table.insert(t, "max"); break end
		local lo, hi = 0.05, 2000
		if start(corner, f(lo)) > want then table.insert(t, "none") continue end
		while hi - lo > 0.004 do local mid = (lo + hi) / 2; if start(corner, f(mid)) <= want then lo = mid else hi = mid end end
		table.insert(t, string.format("%.2f", lo))
	end
	return table.concat(t, " ")
end
for _, c in { V(4, 3004, 4), V(0.5, 3000.5, 0.5), V(7.5, 3007.5, 7.5), V(1, 3007.5, 1), V(-4, 3004, -4), V(4, 3076, 4), V(4, 3140, 4) } do
	marks(c)
	ask(`start cube {c}`, function() return limits(c, function(s) return V(s, s, s) end) end)
	ask(`start x {c}`, function() return limits(c, function(s) return V(s, 0.1, 0.1) end) end)
	ask(`start y {c}`, function() return limits(c, function(s) return V(0.1, s, 0.1) end) end)
	ask(`start z {c}`, function() return limits(c, function(s) return V(0.1, 0.1, s) end) end)
	ask(`start xz {c}`, function() return limits(c, function(s) return V(s, 0.1, s) end) end)
end
M:Destroy()
local function look(m: any): string return all(V(4, Y, 4), V(7, 6, 6), m) end
local function some(m: any, l: string, k: any?) local t = {}; for n in string.gmatch(l, "%S+") do t[n] = box(n, 4, Y, 4, 1, k or m) end; return t end
ask("placed later", function() return world(function(m) local t = {}; for _, n in { "a", "b", "c" } do local p = Instance.new("Part") :: any; p.Anchored = true; p.Size = V(1, 1, 1); p.Name = n; p.Parent = m; t[n] = p end; for _, n in { "c", "b", "a" } do t[n].Position = V(4, Y, 4) end; return look(m) end) end)
ask("placed later asked", function() return world(function(m) local t = {}; for _, n in { "a", "b", "c" } do local p = Instance.new("Part") :: any; p.Anchored = true; p.Size = V(1, 1, 1); p.Name = n; p.Parent = m; t[n] = p end; look(m); for _, n in { "c", "b", "a" } do t[n].Position = V(4, Y, 4) end; return look(m) end) end)
ask("placed later ray", function() return world(function(m) local t = {}; for _, n in { "a", "b", "c" } do local p = Instance.new("Part") :: any; p.Anchored = true; p.Size = V(1, 1, 1); p.Name = n; p.Parent = m; t[n] = p end; workspace:Raycast(V(0, 5000, 0), V(0, 1, 0)); for _, n in { "c", "b", "a" } do t[n].Position = V(4, Y, 4) end; return look(m) end) end)
ask("placed later wait", function() return world(function(m) local t = {}; for _, n in { "a", "b", "c" } do local p = Instance.new("Part") :: any; p.Anchored = true; p.Size = V(1, 1, 1); p.Name = n; p.Parent = m; t[n] = p end; task.wait(0.1); for _, n in { "c", "b", "a" } do t[n].Position = V(4, Y, 4) end; return look(m) end) end)
ask("spread", function() return world(function(m) local t = some(m, "a b c"); look(m); t.a.Position = V(8, Y, 4); return look(m) end) end)
ask("spread b", function() return world(function(m) local t = some(m, "a b c"); look(m); t.a.Size = V(9, 1, 1); return look(m) end) end)
ask("spread level", function() return world(function(m) local t = some(m, "a b c"); look(m); t.a.Size = V(40, 40, 40); local x = look(m); t.a.Size = V(1, 1, 1); return x, look(m) end) end)
ask("no query", function() return world(function(m) local t = some(m, "a b c d"); t.a.CanQuery = false; t.a.CanCollide = false; look(m); t.a:Destroy(); return look(m) end) end)
ask("no query touch", function() return world(function(m) local t = some(m, "a b c d"); t.a.CanQuery = false; t.a.CanCollide = false; t.a.CanTouch = false; look(m); t.a:Destroy(); return look(m) end) end)
ask("no query back", function() return world(function(m) local t = some(m, "a b c d"); look(m); t.a.CanQuery = false; t.a.CanCollide = false; t.a.CanTouch = false; look(m); t.a.CanQuery = true; return look(m) end) end)
ask("collide off", function() return world(function(m) local t = some(m, "a b c d"); look(m); t.a.CanCollide = false; return look(m) end) end)
ask("reparent", function() return world(function(m) local t = some(m, "a b c d"); look(m); local f = new("Folder", m); t.a.Parent = f; return look(m) end) end)
ask("out and in", function() return world(function(m) local t = some(m, "a b c d"); look(m); t.a.Parent = nil; t.a.Parent = m; return look(m) end) end)
ask("model gone", function() return world(function(m) local k = new("Model", m); local t = {}; for _, n in { "a", "B", "c", "D", "e", "F", "g", "h", "i" } do box(n, 4, Y, 4, 1, if n == string.upper(n) then k else m) end; look(m); k:Destroy(); return look(m) end) end)
ask("model gone 2", function() return world(function(m) local k = new("Model", m); local t = {}; for _, n in { "a", "B", "C", "D", "E", "f", "g", "h", "i" } do box(n, 4, Y, 4, 1, if n == string.upper(n) then k else m) end; look(m); k:Destroy(); return look(m) end) end)
ask("model out", function() return world(function(m) local k = new("Model", m); local t = {}; for _, n in { "a", "B", "C", "D", "E", "f", "g", "h", "i" } do box(n, 4, Y, 4, 1, if n == string.upper(n) then k else m) end; look(m); k.Parent = nil; return look(m) end) end)
ask("clear", function() return world(function(m) local k = new("Model", m); local t = {}; for _, n in { "a", "B", "C", "D", "E", "f", "g", "h", "i" } do box(n, 4, Y, 4, 1, if n == string.upper(n) then k else m) end; look(m); k:ClearAllChildren(); return look(m) end) end)
ask("model pivot", function() return world(function(m) local k = new("Model", m); for _, n in { "c", "a", "d", "b" } do box(n, 54, Y, 4, 1, k) end; look(m); k:PivotTo(C(4, Y, 4)); return look(m) end) end)
ask("bulk", function() return world(function(m) local t = {}; for _, n in { "c", "a", "d", "b" } do table.insert(t, box(n, 54, Y, 4, 1, m)) end; look(m); workspace:BulkMoveTo({ t[4], t[1], t[3], t[2] }, { C(4, Y, 4), C(4, Y, 4), C(4, Y, 4), C(4, Y, 4) }); return look(m) end) end)
ask("nested in", function() return world(function(m) local k = Instance.new("Model") :: any; local g = Instance.new("Model") :: any; box("c", 4, Y, 4, 1, k); g.Parent = k; box("a", 4, Y, 4, 1, k); box("d", 4, Y, 4, 1, g); box("e", 4, Y, 4, 1, g); local q = box("q", 4, Y, 4, 1, k); box("r", 4, Y, 4, 1, q); box("b", 4, Y, 4, 1, k); k.Parent = m; return look(m) end) end)
ask("fuzz", function() return world(function(m) local out = {}; for _, d in { 0.2, 0.25, 0.29, 0.299, 0.301, 0.31, 0.35, 0.4 } do local f = new("Folder", m); box("Q", 12, Y, 4, 1, f); box("P", 8 + d + 0.5, Y, 4, 1, f); table.insert(out, string.sub(all(V(8, Y, 4), V(12, 2, 2), f), 1, 1)); f:Destroy() end; return table.concat(out) end) end)
ask("fuzz turned", function() return world(function(m) local out = {}; for _, d in { 0.2, 0.25, 0.29, 0.299, 0.301, 0.31, 0.35, 0.4 } do local f = new("Folder", m); box("Q", 12, Y, 4, 1, f); local p = box("P", 8 + d + 0.5 * math.sqrt(2), Y, 4, 1, f); p.CFrame *= A(0, math.pi / 4, 0); table.insert(out, string.sub(all(V(8, Y, 4), V(12, 2, 2), f), 1, 1)); f:Destroy() end; return table.concat(out) end) end)
ask("fuzz ball", function() return world(function(m) local out = {}; for _, d in { 0.2, 0.25, 0.29, 0.299, 0.301, 0.31, 0.35, 0.4 } do local f = new("Folder", m); box("Q", 12, Y, 4, 1, f); local p = box("P", 8 + d + 0.5, Y, 4, 1, f); p.Shape = Enum.PartType.Ball; p.CFrame *= A(0, math.pi / 4, 0); table.insert(out, string.sub(all(V(8, Y, 4), V(12, 2, 2), f), 1, 1)); f:Destroy() end; return table.concat(out) end) end)
end
do -- turned
	local said: any = {}
	local ask = function(k: string, f: any) said[k] = (said[k] or 0) + 1; ask(`turned: {k}{if said[k] > 1 then " " .. said[k] else ""}`, f) end
local function each(name: string, fs: any) for k, f in fs do ask(`{name}: {k}`, f) end end
local Y = 3004
local function box(name: any, x: number, y: number, z: number, s: any, m: any): any
	local p = Instance.new("Part") :: any; p.Anchored = true; p.Name = tostring(name); p.Size = if typeof(s) == "number" then V(s, s, s) else s; p.Position = V(x, y, z); p.Parent = m; return p
end
local function names(l: any): string local t = {}; for _, p in l do table.insert(t, p.Name) end; return table.concat(t, " ") end
local function all(at: any, size: any, m: any): string local o = OverlapParams.new(); o.FilterType = Enum.RaycastFilterType.Include; o.FilterDescendantsInstances = { m }; return names(workspace:GetPartBoundsInBox(C(at), size, o)) end
local function world(f: any) local m = new("Folder", workspace); local r = table.pack(f(m)); m:Destroy(); return table.unpack(r, 1, r.n) end
local MARK = { 1, 40, 90, 200, 400, 800, 1600 }
local M = new("Folder", workspace)
local function marks(at: any) M:ClearAllChildren(); for k, s in MARK do box("m" .. (k - 1), at.X, at.Y, at.Z, s, M) end end
local function start(corner: any, size: any): number
	local l = all(corner + size / 2, size, M)
	return tonumber(string.match(l, "^m(%d)")) or -1
end
local function limits(corner: any, f: any): string
	local t = {}
	for want = 0, 6 do
		if start(corner, f(2000)) <= want then table.insert(t, "max"); break end
		local lo, hi = 0.05, 2000
		if start(corner, f(lo)) > want then table.insert(t, "none") continue end
		while hi - lo > 0.004 do local mid = (lo + hi) / 2; if start(corner, f(mid)) <= want then lo = mid else hi = mid end end
		table.insert(t, string.format("%.2f", lo))
	end
	return table.concat(t, " ")
end
local function search(f: any): string local lo, hi = 0, 8; if not f(lo) then return "none" end; while hi - lo > 0.0005 do local mid = (lo + hi) / 2; if f(mid) then lo = mid else hi = mid end end; return string.format("%.3f", lo) end
-- How far from the line at x = 8 the middle of a part of this size and turn may be, to be in the cell before it.
local function out(size: any, turn: any, shape: any?): string
	return world(function(m) return search(function(d) local f = new("Folder", m); box("Q", 12, Y, 4, 1, f); local p = box("P", 8, Y, 4, size, f); if shape then p.Shape = shape end; p.CFrame = C(8 + d, Y, 4) * turn; local r = string.sub(all(V(4, Y, 4), V(24, 12, 12), f), 1, 1); f:Destroy(); return r == "P" end) end)
end
ask("out plain", function() return out(V(2, 2, 2), A(0, 0, 0)) end)
ask("out plain ball", function() return out(V(2, 2, 2), A(0, 0, 0), Enum.PartType.Ball) end)
ask("out plain cylinder", function() return out(V(2, 3, 2), A(0, 0, math.pi / 2), Enum.PartType.Cylinder) end)
ask("out y45", function() return out(V(2, 2, 2), A(0, math.pi / 4, 0)) end)
ask("out y45 1", function() return out(V(1, 1, 1), A(0, math.pi / 4, 0)) end)
ask("out y30", function() return out(V(2, 1, 1), A(0, math.pi / 6, 0)) end)
ask("out all", function() return out(V(2, 1, 1.5), A(0.4, 0.7, 1.1)), select(2, math.modf(0)) end)
ask("out all parts", function() local c = A(0.4, 0.7, 1.1); return (vector.magnitude(vector.one)), math.abs((c :: any).XVector.X) * 1 + math.abs((c :: any).YVector.X) * 0.5 + math.abs((c :: any).ZVector.X) * 0.75, math.abs((c :: any).XVector.X) + math.abs((c :: any).YVector.X) + math.abs((c :: any).ZVector.X) end)
ask("out x90", function() return out(V(1, 2, 3), A(0, math.pi / 2, 0)) end)
ask("out quarter", function() return out(V(1, 2, 3), A(math.pi / 2, math.pi / 2, 0)) end)
for k, s in { 1, 40, 90, 200, 400, 800, 1600 } do box("m" .. (k - 1), 4, Y, 4, s, M) end
local function level(size: any, turn: any?): number
	local p = box("T", 4, Y, 4, size, M); if turn then p.CFrame *= turn end
	local n = 0
	local o = OverlapParams.new(); o.FilterType = Enum.RaycastFilterType.Include; o.FilterDescendantsInstances = { M }
	for k, q in workspace:GetPartBoundsInBox(C(4, Y, 4), V(0.5, 0.5, 0.5), o) do if q == p then n = k - 2 end end
	p:Destroy(); return n
end
local function first(f: any): string local lo, hi = 0.05, 2000; while hi - lo > 0.003 do local mid = (lo + hi) / 2; if f(mid) then lo = mid else hi = mid end end; return string.format("%.2f", lo) end
ask("turned level cube y45", function() return first(function(s) return level(V(s, s, s), A(0, math.pi / 4, 0)) <= 0 end), first(function(s) return level(V(s, s, s), A(0, math.pi / 4, 0)) <= 1 end) end)
ask("turned level line y45", function() return first(function(s) return level(V(s, 1, 1), A(0, math.pi / 4, 0)) <= 0 end) end)
ask("turned level line all", function() return first(function(s) return level(V(s, 1, 1), A(0.4, 0.7, 1.1)) <= 0 end) end)
ask("ball level", function() return first(function(s) return world(function(m) return true end) and level(V(s, s, s)) <= 0 end) end)
local function start(size: any, turn: any): number
	local o = OverlapParams.new(); o.FilterType = Enum.RaycastFilterType.Include; o.FilterDescendantsInstances = { M }
	return tonumber(string.match(names(workspace:GetPartBoundsInBox(C(4, Y, 4) * turn, size, o)), "^m(%d)")) or -1
end
ask("start turned", function() return first(function(s) return start(V(s, 0.1, 0.1), A(0, math.pi / 4, 0)) <= 0 end), first(function(s) return start(V(s, s, s), A(0, math.pi / 4, 0)) <= 0 end), first(function(s) return start(V(s, 1, 2), A(0.4, 0.7, 1.1)) <= 0 end) end)
ask("start radius", function() local o = OverlapParams.new(); o.FilterType = Enum.RaycastFilterType.Include; o.FilterDescendantsInstances = { M }; return first(function(s) return string.match(names(workspace:GetPartBoundsInRadius(V(4, Y, 4), s, o)), "^m(%d)") == "0" end) end)
M:Destroy()
local function look(m: any): string return all(V(4, Y, 4), V(7, 6, 6), m) end
local function some(m: any, l: string, k: any?) local t = {}; for n in string.gmatch(l, "%S+") do t[n] = box(n, 4, Y, 4, 1, k or m) end; return t end
ask("gone dirty", function() return world(function(m) local t = some(m, "a b c d"); look(m); for _, n in { "a", "b", "c", "d" } do t[n].Position = V(12, Y, 4) end; t.a:Destroy(); return all(V(12, Y, 4), V(7, 6, 6), m) end) end)
ask("mix pending", function() return world(function(m) local t = some(m, "a b c d"); look(m); t.c.Position = V(12, Y, 4); local e = box("e", 12, Y, 4, 1, m); t.a.Position = V(12, Y, 4); return all(V(12, Y, 4), V(7, 6, 6), m) end) end)
ask("moved twice", function() return world(function(m) local t = some(m, "a b c d"); look(m); t.c.Position = V(12, Y, 4); t.a.Position = V(12, Y, 4); t.c.Position = V(13, Y, 4); return all(V(12, Y, 4), V(7, 6, 6), m) end) end)
ask("other change", function() return world(function(m) local t = some(m, "a b c d"); look(m); t.c.Color = Color3.new(); t.c.CanCollide = false; t.a.Position = V(12, Y, 4); t.c.Position = V(13, Y, 4); return all(V(12, Y, 4), V(7, 6, 6), m) end) end)
ask("anchor", function() return world(function(m) local t = some(m, "a b c d"); look(m); t.a.Anchored = false; t.a.Anchored = true; return look(m) end) end)
ask("loose", function() return world(function(m) local t = some(m, "a b c d"); look(m); t.a.Anchored = false; return look(m) end) end)
ask("welded", function() return world(function(m) local t = some(m, "a b c d"); look(m); t.b.Anchored = false; local w = new("WeldConstraint", t.a); w.Part0 = t.a; w.Part1 = t.b; t.a.Position = V(12, Y, 4); return look(m), all(V(12, Y, 4), V(7, 6, 6), m) end) end)
ask("transparent", function() return world(function(m) local t = some(m, "a b c d"); look(m); t.a.Shape = Enum.PartType.Ball; return look(m) end) end)
ask("clone model", function() return world(function(m) local t = some(m, "a b c d"); local n = m:Clone(); n.Parent = workspace; local r = look(n); n:Destroy(); return r end) end)
ask("destroy cells", function() return world(function(m) local t = some(m, "a b c d e f"); look(m); t.b:Destroy(); t.d:Destroy(); return look(m) end) end)
end
do -- places
	local said: any = {}
	local ask = function(k: string, f: any) said[k] = (said[k] or 0) + 1; ask(`places: {k}{if said[k] > 1 then " " .. said[k] else ""}`, f) end
local function each(name: string, fs: any) for k, f in fs do ask(`{name}: {k}`, f) end end
local Y = 3004
local function box(name: any, x: number, y: number, z: number, s: any, m: any): any
	local p = Instance.new("Part") :: any; p.Anchored = true; p.Name = tostring(name); p.Size = if typeof(s) == "number" then V(s, s, s) else s; p.Position = V(x, y, z); p.Parent = m; return p
end
local function names(l: any): string local t = {}; for _, p in l do table.insert(t, p.Name) end; return table.concat(t, " ") end
local function all(at: any, size: any, m: any): string local o = OverlapParams.new(); o.FilterType = Enum.RaycastFilterType.Include; o.FilterDescendantsInstances = { m }; return names(workspace:GetPartBoundsInBox(C(at), size, o)) end
local function world(f: any) local m = new("Folder", workspace); local r = table.pack(f(m)); m:Destroy(); return table.unpack(r, 1, r.n) end
local function scene(k: string, text: string, at: any, size: any)
	ask("scene " .. k, function() return world(function(m)
		for one in string.gmatch(text, "%S+") do local t = string.split(one, ","); local n = {}; for i = 2, 7 do n[i] = tonumber(t[i]) end; box(t[1], n[2], n[3] + 3000, n[4], V(n[5], n[6], n[7]), m) end
		return all(at + V(0, 3000, 0), size, m)
	end) end)
end
scene("0", "a,16.0,-16.0,-4.0,4,4,4 b,10.0,4.0,-7.0,0.5,0.5,0.5 c,4.5,7.5,18.5,1,60,10 d,-3.0,-5.5,17.5,40,40,40 e,-18.5,-19.0,-18.5,1,10,60 f,-6.5,7.0,-18.5,10,10,20 g,-5.5,2.0,-5.5,10,4,1 h,6.5,15.5,-14.0,8,8,8 i,-1.5,-12.5,1.0,150,150,150 j,7.0,12.0,-8.0,6,6,6 k,11.5,12.0,5.0,1,10,2 l,5.5,6.5,-9.0,8,8,8 m,3.5,-14.5,8.0,1,2,20 n,5.0,3.5,11.0,10,1,4", V(8.75, 8.75, 2.75), V(40.0, 40.0, 40.0))
scene("1", "a,-9.5,12.0,-5.5,20,20,20 b,14.5,15.0,-5.5,2,2,2 c,16.5,2.5,9.0,150,150,150 d,18.5,-20.0,4.5,60,20,2 e,13.0,15.5,-7.0,0.5,0.5,0.5 f,10.5,3.0,16.0,20,10,10 g,2.5,6.5,2.0,6,6,6 h,19.5,19.0,1.0,0.5,0.5,0.5 i,-5.5,-9.0,15.0,1,20,4 j,-18.0,-15.5,-15.0,80,80,80 k,-19.5,-2.5,-4.5,6,6,6 l,-8.5,2.0,-1.5,1,1,1 m,-4.0,13.5,-9.5,60,60,4 n,9.0,0.5,11.5,0.5,0.5,0.5", V(-3.75, -1.75, -6.75), V(10.0, 20.0, 160.0))
scene("2", "a,25.0,-13.5,37.5,0.5,0.5,0.5 b,-11.5,-38.0,10.5,8,8,8 c,-19.5,17.0,24.5,20,2,60 d,26.0,17.5,-11.5,1,10,60 e,33.5,1.0,14.5,2,2,2 f,-24.0,-13.0,-34.0,0.5,0.5,0.5 g,-0.5,-2.0,-20.0,2,2,2 h,-23.5,-39.0,31.5,10,10,10 i,35.5,-12.5,32.5,8,8,8 j,39.5,25.0,-35.5,2,2,2 k,-27.5,-14.0,33.0,10,20,2 l,23.0,-27.0,9.5,4,4,4 m,-38.0,1.5,38.0,40,40,40 n,-38.0,-20.0,-14.5,150,150,150", V(7.25, -6.25, -2.75), V(10.0, 10.0, 10.0))
scene("3", "a,2.0,7.5,1.0,150,150,150 b,5.5,7.0,-2.5,0.5,0.5,0.5 c,-7.5,-6.0,-5.0,6,6,6 d,-3.5,-1.5,0.5,4,4,4 e,0.5,-6.5,-1.0,6,6,6 f,5.5,-6.0,8.5,1,4,1 g,3.0,-8.0,2.0,20,20,20 h,-6.0,0.5,-6.5,10,1,20 i,7.5,-3.0,8.0,2,2,2 j,1.5,-1.0,8.0,1,10,4 k,-7.0,-9.0,-1.0,8,8,8 l,-10.0,-7.5,3.0,0.5,0.5,0.5 m,-4.0,-2.5,8.5,0.5,0.5,0.5 n,4.0,-5.0,-2.5,0.5,0.5,0.5", V(-0.25, 3.75, -0.75), V(20.0, 160.0, 40.0))
scene("4", "a,0.5,-54.5,-27.0,1,1,1 b,-4.5,72.5,1.5,2,2,2 c,22.0,-64.0,-64.0,150,150,150 d,36.5,-51.5,-16.0,6,6,6 e,58.5,40.0,11.0,6,6,6 f,-27.0,-1.5,-29.5,0.5,0.5,0.5 g,-8.5,-57.5,34.5,6,6,6 h,6.5,-22.0,19.5,10,10,10 i,3.5,-32.5,1.0,20,4,2 j,5.5,-54.5,59.0,20,1,2 k,-24.0,-75.0,-18.0,2,2,2 l,61.0,-62.0,-61.0,0.5,0.5,0.5 m,-6.0,11.5,46.0,1,1,1 n,-54.5,48.0,3.5,8,8,8", V(0.75, -0.75, -26.25), V(160.0, 7.0, 7.0))
scene("5", "a,0.0,-85.5,-44.5,8,8,8 b,-134.0,11.5,133.0,20,20,20 c,-59.0,3.0,71.5,1,60,60 d,-23.5,-21.0,-117.5,10,10,20 e,-22.0,127.0,74.5,80,80,80 f,-144.5,52.5,23.0,4,4,4 g,-138.0,63.0,142.0,8,8,8 h,31.5,146.5,-79.5,2,4,4 i,53.5,138.5,55.0,0.5,0.5,0.5 j,-30.5,98.5,-146.5,2,2,2 k,106.0,74.0,-34.5,4,4,4 l,95.0,-35.0,61.0,6,6,6 m,-9.5,-38.0,-125.5,150,150,150 n,38.5,-68.5,111.5,2,4,4", V(66.25, 20.25, -32.75), V(160.0, 160.0, 160.0))
scene("6", "a,72.0,-58.5,-48.5,150,150,150 b,66.0,16.5,-35.0,4,4,4 c,-24.5,65.5,-67.0,4,4,4 d,9.0,18.0,51.5,150,150,150 e,-70.0,54.0,-57.0,10,10,10 f,-12.0,-59.0,-44.5,150,150,150 g,-59.5,33.5,-18.5,80,80,80 h,30.5,21.5,-38.0,80,80,80 i,-48.0,79.0,44.5,10,10,10 j,30.0,73.5,56.5,0.5,0.5,0.5 k,-4.5,-9.0,-16.5,6,6,6 l,-79.0,-31.5,55.0,0.5,0.5,0.5 m,-72.5,75.0,-18.0,20,20,20 n,-36.0,-7.5,-42.5,4,4,20", V(17.25, -18.25, 29.75), V(160.0, 160.0, 160.0))
scene("7", "a,22.5,13.5,-24.5,20,10,2 b,-4.0,-26.5,-37.0,8,8,8 c,-38.5,29.5,-2.5,20,20,20 d,-30.5,24.0,7.5,4,10,20 e,5.5,27.5,1.0,4,4,4 f,17.5,4.5,-1.0,4,60,60 g,33.0,23.0,-26.0,10,10,2 h,31.0,-40.0,-4.5,60,60,60 i,25.0,-15.0,19.0,20,10,60 j,-1.0,-18.5,17.5,20,2,4 k,27.0,-40.0,9.5,10,4,20 l,34.5,-31.5,23.0,20,20,20 m,-3.0,-37.5,12.0,2,60,10 n,-5.5,-17.5,-31.0,150,150,150", V(6.25, 14.75, -0.75), V(10.0, 160.0, 80.0))
scene("8", "a,9.5,-3.5,11.0,6,6,6 b,-17.5,-3.0,12.5,6,6,6 c,7.0,-16.0,2.5,4,4,4 d,-19.0,-9.5,12.0,2,60,1 e,5.5,-2.5,18.5,6,6,6 f,-7.0,-5.0,1.0,0.5,0.5,0.5 g,13.0,3.5,9.5,60,1,2 h,-1.0,15.5,-3.0,8,8,8 i,-5.5,5.0,15.5,4,4,4 j,-3.5,19.0,1.0,4,20,60 k,-4.5,-18.5,19.5,4,4,4 l,-4.5,-3.0,-8.0,8,8,8 m,-9.5,17.0,8.0,60,2,20 n,-3.5,9.0,13.5,1,1,1", V(1.75, -0.25, 2.75), V(20.0, 20.0, 20.0))
scene("9", "a,-13.0,-7.0,-0.5,1,1,1 b,5.0,0.5,11.5,20,20,20 c,-17.5,-16.5,18.0,1,1,1 d,-18.0,11.5,13.5,150,150,150 e,8.0,1.5,-2.5,8,8,8 f,-9.0,-14.0,-6.0,4,4,4 g,8.5,4.0,-9.5,20,20,20 h,-2.0,9.5,15.0,2,10,60 i,-3.5,1.0,11.5,2,1,1 j,-19.5,-20.0,10.5,4,4,4 k,17.0,-2.0,-7.5,8,8,8 l,-10.5,-18.5,-19.5,8,8,8 m,14.5,-16.5,16.0,1,1,1 n,-15.0,9.5,-1.0,10,10,10", V(-5.75, -8.75, -1.25), V(40.0, 40.0, 40.0))
scene("10", "a,3.5,-7.5,-4.0,8,8,8 b,-6.0,-1.5,-4.0,10,4,60 c,-1.5,-2.0,10.0,0.5,0.5,0.5 d,8.5,8.5,-4.5,6,6,6 e,7.5,10.0,6.5,40,40,40 f,7.5,3.0,7.0,6,6,6 g,3.5,-8.0,-1.5,60,1,4 h,-4.5,-7.0,-5.5,1,1,1 i,3.5,-9.0,-8.5,20,10,20 j,1.5,-7.0,0.0,6,6,6 k,-9.0,4.0,-6.0,80,80,80 l,-9.5,6.5,-1.5,2,2,2 m,-7.5,-0.5,-9.0,10,10,10 n,-2.0,0.0,-6.0,4,4,4", V(-0.25, -3.25, 1.75), V(160.0, 160.0, 160.0))
scene("11", "a,12.0,15.5,-7.0,2,2,2 b,12.5,5.0,17.0,1,1,1 c,8.5,13.5,15.5,20,60,20 d,14.0,-18.5,-1.5,2,4,10 e,13.0,0.5,-14.0,1,1,1 f,16.5,-16.0,-17.5,8,8,8 g,14.0,0.0,6.5,2,2,2 h,-3.0,0.5,13.0,20,1,2 i,0.0,0.5,0.5,10,4,10 j,9.0,3.0,4.0,10,10,10 k,17.0,-16.5,-11.5,4,4,4 l,16.5,-4.0,-4.5,60,4,4 m,3.5,5.5,-0.5,2,2,2 n,14.0,12.0,-9.5,2,2,2", V(-5.75, -6.25, -4.25), V(40.0, 40.0, 40.0))
scene("12", "a,78.5,-67.5,-55.0,40,40,40 b,-53.0,-28.0,-13.5,6,6,6 c,54.5,-60.0,-61.5,2,60,2 d,50.5,30.5,-74.5,10,60,4 e,-24.0,-29.0,73.0,1,1,1 f,28.5,35.5,13.5,2,10,60 g,-61.5,-14.5,24.0,8,8,8 h,56.0,17.0,51.5,10,10,10 i,23.0,77.5,50.5,20,10,1 j,10.0,37.0,-78.5,2,2,2 k,-79.0,58.0,-49.5,150,150,150 l,0.5,59.0,66.0,40,40,40 m,54.5,25.0,58.5,150,150,150 n,24.5,74.0,68.5,2,2,2", V(30.25, -19.25, -7.75), V(20.0, 40.0, 7.0))
scene("13", "a,3.5,8.0,-9.0,4,4,4 b,-1.0,-9.5,-7.5,10,10,10 c,2.0,-1.5,4.5,2,2,2 d,10.0,5.0,0.5,0.5,0.5,0.5 e,5.0,1.0,-5.5,0.5,0.5,0.5 f,-4.5,-2.0,1.5,150,150,150 g,-1.0,3.0,-2.0,40,40,40 h,3.0,-1.5,3.5,4,4,4 i,-3.5,5.5,2.5,1,1,2 j,-3.5,-5.5,-3.0,1,4,2 k,5.0,-7.0,2.5,2,1,1 l,3.5,9.5,-8.5,20,10,4 m,-8.5,-7.0,7.5,60,60,1 n,-2.0,-1.5,-4.5,8,8,8", V(-1.75, 5.25, -3.75), V(160.0, 160.0, 160.0))
scene("14", "a,-48.5,34.5,-5.0,10,10,1 b,75.0,42.5,-53.0,6,6,6 c,-28.5,-37.5,53.0,8,8,8 d,57.0,-6.5,46.0,20,2,20 e,6.0,44.0,-54.0,8,8,8 f,8.5,-12.0,-66.0,10,4,1 g,-21.5,50.0,-10.0,1,1,1 h,25.0,-42.5,-47.0,4,4,4 i,63.5,73.0,-65.5,20,20,2 j,25.5,-11.0,-8.5,2,2,2 k,-12.0,45.5,-25.5,6,6,6 l,40.0,-18.5,6.5,1,1,1 m,68.5,35.0,56.5,6,6,6 n,3.0,55.0,-45.5,2,4,20", V(-22.25, -7.25, -11.25), V(10.0, 4.0, 7.0))
scene("15", "a,10.0,7.0,-8.5,60,1,2 b,8.0,-4.0,6.0,4,10,4 c,-10.0,-9.5,-0.5,20,20,20 d,-7.5,-3.0,-1.5,4,4,20 e,6.5,2.0,-9.5,2,2,2 f,-6.0,-6.5,-2.0,20,20,20 g,8.0,-9.0,1.0,8,8,8 h,-7.0,-0.5,0.0,6,6,6 i,-8.5,1.5,-9.5,4,4,4 j,1.5,10.0,-2.5,2,2,2 k,-1.5,-10.0,6.0,10,10,10 l,1.0,-6.0,9.0,40,40,40 m,2.5,-7.5,8.0,20,10,20 n,3.0,7.0,2.5,1,1,1", V(-2.75, -4.25, 4.75), V(40.0, 40.0, 40.0))
scene("16", "a,-94.0,-60.5,-27.0,4,4,4 b,-9.5,129.5,-140.0,2,2,2 c,121.0,-16.0,92.0,8,8,8 d,-97.0,41.0,-115.0,20,4,20 e,134.0,109.5,147.0,2,2,2 f,78.0,-82.5,-70.5,6,6,6 g,-77.5,-39.5,97.5,40,40,40 h,36.5,-0.5,-68.5,4,4,4 i,75.0,57.5,-90.0,20,20,20 j,-12.0,1.0,-146.0,1,60,2 k,44.0,137.5,-98.5,4,4,4 l,66.0,-9.0,39.5,6,6,6 m,86.5,-123.0,-99.5,0.5,0.5,0.5 n,-150.0,-128.5,-93.5,20,20,4", V(70.25, 16.25, 46.25), V(160.0, 160.0, 160.0))
scene("17", "a,19.5,-5.0,-13.5,4,2,1 b,-17.5,0.0,7.0,40,40,40 c,-4.0,20.0,-16.5,10,10,4 d,-1.5,1.5,8.0,2,60,20 e,13.0,-11.0,-16.5,0.5,0.5,0.5 f,12.5,-9.0,14.5,10,4,60 g,-12.5,17.0,-19.0,1,1,1 h,4.5,20.0,-9.0,1,1,1 i,-14.0,-4.5,1.0,40,40,40 j,-4.5,9.5,10.0,8,8,8 k,-8.0,7.5,8.0,0.5,0.5,0.5 l,16.5,11.0,-3.0,20,20,20 m,-19.5,4.0,6.5,0.5,0.5,0.5 n,-15.5,-8.5,9.0,60,20,4", V(6.75, -6.75, -1.75), V(8.0, 8.0, 8.0))
scene("18", "a,4.5,2.5,10.0,2,20,60 b,2.5,-10.0,7.0,80,80,80 c,-5.0,-4.5,0.5,1,20,20 d,-5.0,-4.5,2.0,20,2,10 e,-2.5,-9.0,6.5,60,20,60 f,9.5,7.0,-8.0,4,4,4 g,-6.5,8.0,-8.5,6,6,6 h,-7.0,5.0,-9.0,20,20,20 i,-10.0,-9.5,-0.5,8,8,8 j,3.0,-5.0,9.0,6,6,6 k,0.0,7.0,10.0,6,6,6 l,3.0,7.5,-5.0,60,10,2 m,5.5,-1.5,1.5,40,40,40 n,8.0,-1.5,-4.5,20,1,60", V(-0.75, 0.75, 1.25), V(7.0, 10.0, 10.0))
scene("19", "a,32.0,19.5,-38.5,1,1,1 b,-8.0,-11.5,-15.0,6,6,6 c,28.5,39.0,-15.0,60,2,20 d,-22.5,30.5,18.5,1,1,1 e,-29.5,40.0,-30.5,8,8,8 f,-33.0,-36.5,11.5,8,8,8 g,-22.5,35.5,36.0,6,6,6 h,29.5,-31.0,-9.5,20,20,20 i,-3.5,-14.5,10.5,1,1,1 j,-11.5,-2.0,-22.0,6,6,6 k,-3.0,-29.0,25.5,20,20,20 l,19.0,-37.5,-3.0,150,150,150 m,35.5,-27.0,38.5,4,4,4 n,-7.5,39.0,-33.0,2,2,2", V(-13.25, -12.75, 7.75), V(7.0, 80.0, 160.0))
scene("20", "a,-24.5,-44.0,108.0,1,60,2 b,46.5,114.5,-81.5,150,150,150 c,-20.0,-148.5,-88.5,150,150,150 d,43.5,96.5,129.0,4,1,60 e,-64.5,133.5,107.0,4,4,4 f,-10.0,65.5,54.0,0.5,0.5,0.5 g,-84.0,-54.5,136.0,0.5,0.5,0.5 h,100.0,-40.5,51.5,150,150,150 i,22.0,-25.5,-102.0,8,8,8 j,-128.5,66.0,76.0,1,1,1 k,107.0,-53.0,110.5,2,2,2 l,-49.5,-31.0,34.0,20,1,4 m,-123.5,84.5,-127.5,20,20,20 n,-74.5,-4.0,90.0,6,6,6", V(26.25, -51.25, 27.25), V(160.0, 160.0, 40.0))
scene("21", "a,143.0,4.0,51.5,2,2,2 b,90.5,-125.0,132.5,80,80,80 c,-141.5,68.5,5.5,4,2,20 d,134.5,-8.0,-116.5,40,40,40 e,62.5,50.0,116.0,20,20,1 f,-131.5,143.5,121.0,2,2,2 g,22.0,38.5,132.0,2,2,2 h,148.0,-112.5,98.0,10,10,10 i,126.0,78.0,21.0,20,1,2 j,16.0,34.5,-40.5,6,6,6 k,-74.5,-95.0,56.5,6,6,6 l,65.0,34.0,24.5,150,150,150 m,38.5,-131.0,-118.0,2,4,10 n,131.5,-5.0,143.5,1,1,60", V(-42.75, -2.75, 66.25), V(10.0, 20.0, 4.0))
scene("22", "a,-10.0,-13.5,-27.5,4,4,4 b,-34.0,25.5,-1.5,2,20,1 c,30.0,0.0,3.0,150,150,150 d,-23.0,-35.5,16.5,10,10,10 e,-36.5,0.0,13.0,20,1,60 f,35.0,27.0,14.0,1,1,1 g,-10.5,-25.5,35.0,6,6,6 h,24.5,-24.5,-6.0,0.5,0.5,0.5 i,6.0,18.0,2.5,150,150,150 j,5.0,-12.0,-39.0,4,4,4 k,-36.0,-19.0,-8.0,10,10,10 l,-39.0,-11.0,-29.5,2,1,20 m,-14.5,-13.5,16.5,4,4,4 n,24.5,7.5,1.5,8,8,8", V(19.75, -0.75, 17.25), V(40.0, 7.0, 7.0))
scene("23", "a,77.0,41.0,13.0,0.5,0.5,0.5 b,-53.5,80.0,67.5,10,60,20 c,7.5,6.5,-61.5,2,60,20 d,46.5,75.5,64.0,20,10,20 e,67.0,35.0,74.5,2,2,2 f,54.0,-3.0,64.0,10,20,20 g,-14.0,-15.0,-1.0,0.5,0.5,0.5 h,37.0,37.0,11.0,4,4,4 i,-26.5,41.5,5.5,60,2,10 j,31.5,-66.5,-52.0,0.5,0.5,0.5 k,-15.0,58.5,-66.5,0.5,0.5,0.5 l,3.0,6.5,-1.0,1,2,60 m,-59.5,4.0,-49.5,60,1,2 n,-5.0,24.5,75.5,0.5,0.5,0.5", V(-16.75, 24.75, 33.25), V(80.0, 80.0, 80.0))
scene("24", "a,-1.5,-2.5,8.0,6,6,6 b,19.0,-31.0,-15.0,1,1,1 c,37.5,-35.0,39.0,1,1,1 d,-9.0,10.5,8.5,1,1,1 e,-2.0,6.0,-40.0,60,4,10 f,23.5,-18.5,-21.5,2,2,2 g,15.5,30.5,3.5,150,150,150 h,22.5,0.5,37.0,8,8,8 i,-3.0,30.0,-5.0,2,2,2 j,-29.0,22.5,-25.5,20,60,60 k,-6.5,15.5,7.5,1,1,20 l,25.5,25.5,25.0,2,2,2 m,-34.0,-31.5,-12.5,0.5,0.5,0.5 n,14.0,-37.5,-32.0,0.5,0.5,0.5", V(-18.75, 19.25, -19.25), V(10.0, 10.0, 10.0))
scene("25", "a,-42.0,90.0,-48.0,6,6,6 b,131.5,117.0,-21.5,20,20,20 c,-42.5,50.0,-119.5,6,6,6 d,81.5,-132.0,19.5,0.5,0.5,0.5 e,-142.0,138.0,-55.5,1,2,2 f,-35.0,-60.0,5.5,10,10,10 g,-120.0,10.5,-75.5,4,4,4 h,-73.5,-32.0,-128.0,4,1,20 i,-104.5,76.5,-47.5,60,2,1 j,-121.0,-46.5,-122.5,1,1,60 k,-37.5,-4.0,-21.0,2,60,1 l,-21.5,-50.5,16.5,4,4,4 m,45.5,47.5,-104.5,1,1,1 n,100.5,25.5,-59.0,1,2,1", V(-4.25, 61.25, 2.75), V(20.0, 20.0, 20.0))
scene("26", "a,7.0,12.0,18.0,2,2,2 b,10.5,20.0,25.0,1,1,1 c,-1.5,-18.5,-1.5,20,60,60 d,-21.0,-19.0,18.5,2,2,2 e,-30.0,38.0,-8.0,8,8,8 f,0.0,-18.5,-5.0,40,40,40 g,-30.5,14.5,-20.5,10,1,2 h,0.0,-31.5,-16.5,0.5,0.5,0.5 i,-34.5,-15.5,5.5,4,20,4 j,24.0,40.0,7.5,0.5,0.5,0.5 k,-16.5,8.0,-36.0,150,150,150 l,-13.5,-32.5,-8.5,40,40,40 m,1.5,32.0,11.5,0.5,0.5,0.5 n,-10.5,-3.0,32.5,0.5,0.5,0.5", V(3.75, 12.25, -2.75), V(8.0, 8.0, 8.0))
scene("27", "a,-10.0,-5.5,-15.5,6,6,6 b,12.5,14.5,18.0,150,150,150 c,7.5,8.0,17.0,2,20,4 d,-7.5,7.5,-15.5,1,1,1 e,-11.0,-11.5,-7.0,4,4,4 f,3.0,-8.5,-17.0,1,20,2 g,-6.5,-14.5,8.0,2,20,4 h,-9.5,16.5,-19.0,4,4,4 i,15.0,-18.0,-17.0,80,80,80 j,15.5,2.0,-11.5,6,6,6 k,0.0,16.0,-0.5,20,1,10 l,1.5,6.5,-15.5,8,8,8 m,0.5,-19.0,-8.5,20,20,20 n,0.0,-3.5,-4.0,80,80,80", V(10.25, -0.75, -8.25), V(4.0, 10.0, 7.0))
scene("28", "a,3.5,3.5,9.5,2,2,2 b,8.0,5.5,8.0,2,2,2 c,-4.5,0.0,-5.5,4,4,4 d,1.0,6.5,8.0,2,10,10 e,-5.5,5.0,-2.5,8,8,8 f,-2.5,-7.5,-8.0,6,6,6 g,5.0,8.0,5.0,20,2,20 h,5.5,2.5,-10.0,8,8,8 i,7.5,4.0,-5.0,4,1,60 j,1.5,1.0,4.0,8,8,8 k,7.0,-0.5,-7.5,2,2,2 l,-4.0,-5.0,-6.0,0.5,0.5,0.5 m,1.5,8.0,0.5,20,20,20 n,8.0,5.5,5.0,1,1,1", V(-4.25, 2.25, 5.25), V(40.0, 40.0, 40.0))
scene("29", "a,12.5,-7.0,5.5,10,10,10 b,0.0,-3.5,-11.5,40,40,40 c,-12.0,-8.5,19.5,2,20,60 d,7.0,9.5,9.0,4,2,20 e,19.0,12.0,-0.5,2,4,60 f,-10.5,-20.0,1.5,4,4,4 g,12.5,-9.0,19.5,80,80,80 h,14.0,8.0,3.0,10,10,10 i,-15.0,-13.5,-14.0,2,10,10 j,-8.5,10.0,8.5,20,1,20 k,-8.0,17.5,8.5,2,2,2 l,2.0,-9.0,18.0,0.5,0.5,0.5 m,15.5,-16.5,-16.0,150,150,150 n,-5.5,8.5,0.0,8,8,8", V(-1.25, 3.25, 4.75), V(4.0, 80.0, 20.0))
scene("30", "a,24.5,-28.0,-19.0,4,4,4 b,38.5,21.0,24.5,1,1,1 c,4.5,-22.5,38.0,1,1,1 d,18.0,-20.5,-27.0,10,1,10 e,-21.0,7.5,31.5,2,2,2 f,10.5,-38.5,9.5,4,4,4 g,-1.5,-1.5,34.0,2,2,2 h,-18.0,-27.5,22.5,1,1,1 i,18.5,-26.5,28.5,2,2,2 j,0.0,23.0,31.5,40,40,40 k,34.0,0.5,31.5,10,4,10 l,10.0,28.5,-12.5,6,6,6 m,-14.5,36.0,-9.0,2,2,2 n,39.0,-32.5,2.0,0.5,0.5,0.5", V(6.25, -6.75, -1.75), V(10.0, 40.0, 40.0))
scene("31", "a,0.0,5.0,4.5,2,1,10 b,2.0,18.5,19.0,20,20,20 c,-5.5,-16.0,19.0,1,1,1 d,-1.5,-14.0,7.5,2,2,2 e,-14.5,6.0,-10.5,8,8,8 f,-9.0,1.5,-11.0,2,2,2 g,14.5,13.0,-2.5,20,20,20 h,-8.0,-10.0,-9.5,20,20,20 i,-11.0,-12.5,8.0,2,10,2 j,1.0,18.5,0.0,1,4,2 k,-6.0,-5.0,11.5,1,60,1 l,-11.5,14.0,10.0,2,2,4 m,-11.5,-2.5,2.0,80,80,80 n,10.0,-18.5,13.5,1,1,1", V(-9.75, -0.25, -8.75), V(8.0, 8.0, 8.0))
scene("32", "a,26.0,-16.0,-31.0,1,10,4 b,-27.0,17.0,33.5,60,10,60 c,-4.5,-22.0,15.0,2,2,2 d,9.0,12.5,15.5,6,6,6 e,-14.0,-15.0,-32.0,1,1,1 f,-37.5,-9.5,10.0,6,6,6 g,16.0,32.5,-28.0,6,6,6 h,-39.5,-34.5,15.0,40,40,40 i,13.0,-23.5,-10.0,60,4,10 j,3.5,34.5,-34.0,2,60,20 k,6.5,34.5,-32.5,1,1,1 l,-24.5,15.5,-21.0,40,40,40 m,-23.5,-21.0,-3.5,8,8,8 n,-37.0,21.5,-31.5,20,10,1", V(-11.75, 14.25, 5.25), V(40.0, 40.0, 4.0))
scene("33", "a,128.5,59.5,-26.5,150,150,150 b,44.0,94.5,12.0,0.5,0.5,0.5 c,-42.5,39.0,-97.0,0.5,0.5,0.5 d,-50.0,-93.5,-105.5,4,4,4 e,-30.0,-103.5,7.0,0.5,0.5,0.5 f,143.5,69.5,136.5,8,8,8 g,-129.5,-135.5,-8.5,80,80,80 h,74.0,-38.0,-12.5,40,40,40 i,94.5,76.0,123.0,6,6,6 j,-61.5,74.0,83.0,6,6,6 k,-57.0,14.0,111.0,80,80,80 l,61.5,136.5,53.5,8,8,8 m,-37.5,6.5,-141.5,1,1,1 n,102.5,-91.0,34.0,2,2,2", V(2.75, -39.75, -47.75), V(40.0, 40.0, 40.0))
scene("34", "a,-79.5,83.0,-131.0,8,8,8 b,141.5,16.5,127.0,8,8,8 c,-143.0,125.0,-47.0,20,1,10 d,-5.0,-144.0,-14.0,20,60,1 e,139.5,55.5,-93.0,2,2,2 f,143.0,79.0,-103.5,20,4,20 g,-128.0,-54.0,-63.5,0.5,0.5,0.5 h,-128.5,-90.0,134.0,2,2,20 i,-73.5,-33.5,-39.0,2,2,2 j,138.0,72.5,-13.5,4,20,2 k,-114.5,-14.5,-121.0,10,10,10 l,71.0,-5.5,93.0,0.5,0.5,0.5 m,-55.5,-40.5,-133.0,80,80,80 n,62.0,31.5,31.5,2,2,2", V(39.25, 7.25, -19.25), V(4.0, 10.0, 4.0))
scene("35", "a,-4.0,-10.5,13.0,4,4,4 b,19.0,-20.0,10.0,8,8,8 c,-1.5,-7.0,-12.0,10,60,1 d,4.0,9.0,14.0,20,20,20 e,-5.5,11.5,-14.0,150,150,150 f,7.5,-7.5,13.0,1,1,1 g,-4.5,11.0,16.5,4,4,4 h,2.5,18.0,19.5,6,6,6 i,6.5,-18.5,20.0,1,1,1 j,7.0,-12.0,-16.5,6,6,6 k,7.5,-14.0,-7.5,10,20,10 l,-3.5,12.5,-13.5,1,1,1 m,15.5,14.0,-3.5,10,10,10 n,15.5,-14.0,3.5,0.5,0.5,0.5", V(2.25, -9.25, 5.25), V(160.0, 4.0, 20.0))
scene("36", "a,-83.5,136.5,50.0,1,1,1 b,110.5,-136.0,42.5,80,80,80 c,-107.0,-22.5,-130.0,10,10,10 d,0.0,-130.0,27.5,1,1,1 e,149.0,7.0,31.0,6,6,6 f,90.5,33.0,17.0,20,20,20 g,31.5,119.0,-22.5,1,1,1 h,-23.0,-39.0,9.0,40,40,40 i,124.5,15.0,4.5,60,10,4 j,-32.5,-74.5,-26.5,10,10,10 k,-17.5,54.0,-46.5,6,6,6 l,-112.5,11.5,47.5,20,20,20 m,-69.0,-130.5,78.0,0.5,0.5,0.5 n,9.0,-37.5,-2.0,60,10,4", V(-44.25, 59.25, 43.75), V(4.0, 160.0, 7.0))
scene("37", "a,84.5,-145.0,-64.5,6,6,6 b,-94.0,-52.0,-142.5,1,1,1 c,115.5,0.5,7.5,2,2,2 d,-14.0,-3.0,-126.0,0.5,0.5,0.5 e,75.5,-128.5,-44.5,4,4,4 f,5.5,-91.5,-24.0,1,2,1 g,-50.5,-81.0,-137.0,8,8,8 h,-135.5,136.0,-34.0,20,20,20 i,122.0,-145.5,-35.5,0.5,0.5,0.5 j,-80.0,14.0,145.0,6,6,6 k,-16.5,-50.5,53.5,2,2,2 l,30.0,-17.5,127.5,4,4,4 m,121.0,120.5,123.0,0.5,0.5,0.5 n,-58.0,95.0,138.0,6,6,6", V(6.25, -37.75, -18.75), V(4.0, 40.0, 4.0))
scene("38", "a,10.5,-35.0,12.0,20,10,20 b,-32.0,-36.0,-23.5,20,10,20 c,-5.5,35.5,-34.5,2,2,2 d,8.5,-2.0,26.0,6,6,6 e,-6.0,-16.0,28.5,20,2,2 f,-29.0,-13.5,21.0,8,8,8 g,11.5,-4.0,-38.5,0.5,0.5,0.5 h,-35.0,35.0,15.0,1,1,1 i,-12.5,32.0,19.5,10,10,10 j,11.5,-11.5,-32.0,6,6,6 k,20.5,23.0,25.5,10,20,2 l,16.5,-7.0,11.5,6,6,6 m,-11.0,8.0,39.0,20,20,20 n,36.5,4.0,-30.5,6,6,6", V(20.25, -5.25, 9.25), V(160.0, 20.0, 4.0))
scene("39", "a,25.5,-28.5,2.5,4,20,20 b,38.5,2.5,-23.5,10,60,4 c,16.5,-9.0,22.5,1,20,4 d,-25.0,-3.5,-7.0,0.5,0.5,0.5 e,1.5,40.0,25.5,2,4,60 f,-30.0,-18.5,18.0,8,8,8 g,17.5,20.0,-27.0,20,1,60 h,-36.0,-32.5,-38.0,2,2,2 i,-0.5,-17.5,28.5,8,8,8 j,3.0,-38.0,18.0,20,20,20 k,-11.5,4.0,-33.0,6,6,6 l,-15.0,10.0,-20.5,20,20,20 m,-30.0,10.5,-35.0,0.5,0.5,0.5 n,18.0,28.5,39.0,1,10,2", V(13.25, 8.25, -7.75), V(10.0, 10.0, 10.0))
scene("40", "a,9.0,2.0,3.0,4,4,4 b,-1.5,4.0,0.5,1,1,10 c,3.0,-5.0,3.5,6,6,6 d,6.0,6.0,6.0,4,10,60 e,5.0,-1.0,1.0,80,80,80 f,2.5,7.5,2.0,2,2,2 g,7.0,7.0,6.5,0.5,0.5,0.5 h,-8.0,-2.0,2.0,6,6,6 i,-2.0,5.5,-9.5,4,4,4 j,-6.5,-3.0,-5.5,0.5,0.5,0.5 k,-4.5,-8.0,-7.0,8,8,8 l,4.5,-9.5,-8.5,6,6,6 m,5.0,-3.5,1.0,1,4,4 n,2.0,2.0,-1.0,8,8,8", V(1.75, 4.25, -0.75), V(10.0, 20.0, 20.0))
scene("41", "a,-10.5,-17.0,1.0,80,80,80 b,-16.0,20.0,17.5,4,20,2 c,-11.0,20.0,-13.0,10,60,2 d,2.5,19.0,13.5,20,20,20 e,-7.0,-1.0,-9.5,20,20,20 f,5.5,7.0,11.0,0.5,0.5,0.5 g,14.0,-15.5,-18.5,1,1,1 h,-6.5,5.0,8.0,4,10,20 i,1.5,10.5,1.5,6,6,6 j,-16.5,-11.5,15.5,2,1,1 k,-16.0,-18.5,-8.5,8,8,8 l,9.0,5.5,14.5,60,60,4 m,15.5,4.5,-13.5,10,2,1 n,0.0,-11.5,18.5,8,8,8", V(-9.25, 9.75, 4.25), V(4.0, 10.0, 10.0))
scene("42", "a,34.5,-39.0,28.0,8,8,8 b,10.0,-33.5,34.5,80,80,80 c,-28.0,14.0,11.5,20,1,1 d,31.0,36.0,12.0,4,2,10 e,-35.0,-22.0,-3.5,20,10,60 f,-19.0,32.5,20.0,20,20,4 g,-36.0,10.0,29.0,80,80,80 h,-21.5,1.0,-18.5,6,6,6 i,31.0,-24.0,24.0,10,10,10 j,37.0,35.0,38.5,4,4,4 k,22.5,-36.0,40.0,2,60,4 l,9.5,-5.0,-24.5,0.5,0.5,0.5 m,-25.0,-26.5,19.5,80,80,80 n,-9.5,-10.0,-35.0,0.5,0.5,0.5", V(-17.75, 17.25, -12.75), V(4.0, 4.0, 4.0))
scene("43", "a,-2.0,3.0,-5.5,10,10,10 b,-8.5,2.0,9.5,2,2,20 c,8.0,5.5,-5.0,6,6,6 d,2.5,6.0,8.0,4,20,1 e,10.0,-8.5,-10.0,40,40,40 f,-7.0,4.0,-7.5,8,8,8 g,-8.5,-1.5,7.5,6,6,6 h,-2.0,4.5,2.0,8,8,8 i,-3.0,-0.5,-6.0,60,1,4 j,4.0,-7.0,3.5,20,20,20 k,-1.5,-6.5,1.5,1,1,1 l,0.5,9.5,-5.5,20,1,2 m,5.0,1.0,-6.0,2,2,2 n,3.5,9.5,4.0,0.5,0.5,0.5", V(3.25, 0.25, -1.75), V(80.0, 80.0, 80.0))
scene("44", "a,-5.5,-5.0,4.0,0.5,0.5,0.5 b,11.0,12.0,-11.5,4,4,4 c,-14.5,13.0,-2.5,0.5,0.5,0.5 d,7.0,5.5,-11.0,4,4,4 e,13.0,-6.5,-10.0,2,2,2 f,0.5,2.0,-4.0,2,1,2 g,-4.0,10.5,18.0,4,1,2 h,-7.5,-3.5,-5.5,8,8,8 i,3.5,3.5,-8.0,0.5,0.5,0.5 j,5.0,1.5,16.5,4,4,4 k,1.5,17.5,-4.0,150,150,150 l,-2.5,2.5,19.0,4,4,4 m,-6.0,19.0,10.0,40,40,40 n,-18.5,-13.5,18.0,1,2,20", V(7.25, 4.25, -0.75), V(160.0, 160.0, 160.0))
scene("45", "a,22.0,79.0,-79.0,1,1,1 b,70.0,-27.0,41.0,10,10,1 c,24.5,-38.0,46.0,2,2,2 d,62.5,-71.0,-4.0,1,1,1 e,-16.0,51.5,-2.5,4,4,4 f,5.0,53.0,2.0,0.5,0.5,0.5 g,-0.5,48.5,67.0,2,2,2 h,-12.5,-39.5,-6.0,2,2,2 i,-42.0,-14.0,19.0,80,80,80 j,46.5,-37.0,18.0,6,6,6 k,-27.5,1.0,-67.0,4,1,10 l,-52.5,78.0,80.0,2,1,4 m,-18.5,79.5,10.5,60,2,20 n,-59.0,-72.0,5.5,4,4,4", V(38.75, -13.25, 14.75), V(160.0, 80.0, 10.0))
scene("46", "a,-19.0,-34.5,-35.5,6,6,6 b,-26.0,8.5,-3.5,0.5,0.5,0.5 c,-11.0,2.5,13.5,10,20,2 d,34.0,25.0,-29.0,8,8,8 e,11.5,-17.5,-10.0,10,1,60 f,13.5,10.5,-12.5,0.5,0.5,0.5 g,-4.0,-36.0,-7.0,2,20,4 h,17.0,15.5,-1.0,0.5,0.5,0.5 i,21.0,-18.0,-7.5,2,1,60 j,11.0,30.5,-39.0,4,1,60 k,8.5,3.5,-28.0,6,6,6 l,-14.5,-31.0,-18.0,60,20,60 m,8.0,27.5,32.5,2,10,60 n,-38.0,-39.5,27.5,6,6,6", V(-8.75, -16.75, 5.25), V(160.0, 160.0, 160.0))
scene("47", "a,-31.5,-39.5,-23.5,4,4,4 b,58.0,59.0,5.5,40,40,40 c,-31.0,49.5,72.5,4,4,4 d,-17.0,-5.5,78.5,8,8,8 e,-42.5,-12.0,12.5,4,20,60 f,-24.0,-32.0,57.0,1,2,4 g,-37.0,2.0,-24.0,8,8,8 h,-72.0,75.5,-24.0,2,2,2 i,-26.0,-13.5,16.0,0.5,0.5,0.5 j,-41.0,47.0,31.5,2,2,2 k,23.5,11.0,78.0,2,2,2 l,-12.5,43.5,78.0,6,6,6 m,11.0,-44.0,19.5,2,2,2 n,-61.0,46.0,-27.0,2,2,2", V(38.75, 23.25, 15.25), V(10.0, 160.0, 4.0))
scene("48", "a,28.0,13.5,75.5,2,60,10 b,20.0,-6.0,-55.5,8,8,8 c,-39.0,6.0,13.5,60,10,1 d,16.0,-67.0,31.0,1,2,60 e,42.0,18.0,-36.0,2,20,1 f,8.5,2.5,49.0,1,1,1 g,16.5,43.5,64.0,10,10,10 h,48.5,-29.5,-16.5,1,4,20 i,-77.0,-79.0,15.0,1,1,1 j,-66.5,-0.5,-42.5,8,8,8 k,-40.0,70.5,27.0,1,1,1 l,-61.5,-31.0,-39.0,2,10,20 m,45.0,-36.0,74.0,4,4,4 n,-18.0,-28.0,-61.5,2,2,20", V(30.25, -6.75, -31.75), V(8.0, 8.0, 8.0))
scene("49", "a,40.5,-110.0,32.0,2,60,20 b,90.0,71.5,135.0,150,150,150 c,-37.0,-85.5,133.5,10,60,10 d,38.0,-35.5,77.0,10,4,60 e,140.0,-56.5,-123.5,1,4,20 f,87.0,-67.5,88.5,4,2,10 g,-47.5,129.5,94.0,20,2,2 h,-37.5,-5.5,-96.0,10,10,10 i,-34.0,67.0,112.0,2,2,2 j,102.0,-118.5,42.0,8,8,8 k,-123.0,8.0,3.0,10,1,10 l,16.5,64.5,-25.5,2,20,1 m,45.5,-67.0,-141.5,10,4,20 n,68.0,-135.5,73.0,1,1,1", V(68.25, -63.75, -23.75), V(4.0, 4.0, 4.0))
scene("50", "a,-35.5,-23.0,16.0,20,20,20 b,17.5,-21.5,-22.0,6,6,6 c,8.5,-28.5,25.5,8,8,8 d,9.0,21.5,6.5,6,6,6 e,12.0,-12.0,21.5,20,20,20 f,-10.0,-15.0,27.5,40,40,40 g,-2.0,21.0,38.0,20,2,2 h,-4.0,-24.5,32.5,10,10,10 i,39.5,0.0,-29.0,60,2,10 j,29.0,-30.0,12.0,20,1,60 k,-22.5,0.5,5.5,8,8,8 l,-16.0,11.0,19.0,10,10,10 m,10.0,6.5,-39.0,6,6,6 n,5.5,7.5,40.0,4,4,4", V(5.75, -0.25, -8.75), V(160.0, 160.0, 160.0))
scene("51", "a,-12.0,2.0,2.5,0.5,0.5,0.5 b,-33.5,-38.0,-17.0,4,60,1 c,-6.0,35.5,27.0,40,40,40 d,-32.0,-8.5,-38.5,4,4,4 e,4.0,-5.5,23.5,0.5,0.5,0.5 f,-1.0,13.5,-8.5,6,6,6 g,15.5,32.5,-6.5,1,1,1 h,20.5,-21.0,4.5,6,6,6 i,-8.5,31.0,30.0,1,1,1 j,11.0,-22.5,38.0,4,2,2 k,-22.5,37.5,-25.5,0.5,0.5,0.5 l,36.0,-4.5,-5.5,1,1,1 m,-39.0,-32.0,18.0,80,80,80 n,10.5,-0.5,-23.0,2,2,2", V(-1.25, 10.25, -8.25), V(10.0, 10.0, 10.0))
scene("52", "a,-39.0,-0.5,-11.0,1,10,1 b,-39.5,-30.0,36.0,10,10,10 c,-9.0,-23.5,10.0,150,150,150 d,9.5,-12.0,35.5,150,150,150 e,-5.0,-17.0,-12.5,2,2,2 f,4.0,-29.0,-24.5,150,150,150 g,-10.5,-14.0,2.0,20,10,60 h,-29.5,15.0,33.0,1,1,1 i,-17.0,39.0,-27.0,1,1,1 j,23.0,38.0,-30.0,80,80,80 k,-12.5,-32.0,-31.5,4,4,10 l,7.0,34.0,1.5,6,6,6 m,36.5,-31.0,-16.0,40,40,40 n,27.0,23.5,4.0,10,4,1", V(-11.25, -7.75, -2.25), V(10.0, 20.0, 80.0))
scene("53", "a,-126.5,-67.0,146.5,8,8,8 b,-93.5,-14.0,-93.0,150,150,150 c,81.5,141.5,-23.5,80,80,80 d,-122.5,-78.0,102.0,40,40,40 e,107.5,-1.0,42.0,150,150,150 f,73.5,-84.0,110.5,4,4,4 g,-118.0,35.0,122.0,1,60,2 h,-53.0,-140.5,27.5,8,8,8 i,119.5,119.5,60.0,2,2,1 j,-38.0,111.0,122.5,20,20,20 k,130.5,-104.0,-137.5,2,2,2 l,-32.5,34.5,20.0,20,20,20 m,-102.0,-19.5,61.0,0.5,0.5,0.5 n,130.5,-118.5,84.5,8,8,8", V(24.75, 3.75, 23.75), V(10.0, 80.0, 80.0))
scene("54", "a,-5.0,-49.5,69.5,10,10,10 b,-53.0,28.5,-61.5,8,8,8 c,-78.0,-17.5,40.0,20,20,20 d,7.0,-25.5,-4.5,4,4,4 e,39.0,62.5,66.5,2,60,10 f,16.0,-59.0,-72.5,2,2,2 g,79.0,35.0,-28.0,10,2,60 h,75.0,21.0,16.0,80,80,80 i,-23.5,-17.0,46.0,2,2,2 j,41.0,46.0,10.0,20,60,60 k,-49.5,-25.5,34.0,4,4,4 l,-64.5,-35.0,18.5,6,6,6 m,-44.0,-63.0,51.0,1,20,2 n,48.5,59.0,39.0,4,4,10", V(34.25, 4.25, 15.75), V(80.0, 20.0, 20.0))
scene("55", "a,-12.5,-5.5,-14.0,20,10,4 b,39.5,13.0,-4.0,4,4,4 c,-32.0,-26.0,1.5,8,8,8 d,-3.5,26.0,-11.0,4,2,2 e,-20.0,-7.5,-8.5,0.5,0.5,0.5 f,14.5,10.5,-11.5,0.5,0.5,0.5 g,-19.0,19.5,37.0,2,4,20 h,10.0,-6.0,-39.0,1,1,1 i,-25.0,15.0,-4.0,4,60,10 j,30.5,-32.5,-21.0,1,1,1 k,26.0,22.0,15.0,0.5,0.5,0.5 l,5.5,0.5,-1.0,2,2,2 m,17.5,-36.0,4.0,8,8,8 n,-13.0,-6.5,-5.0,2,2,2", V(15.75, -14.25, -17.75), V(10.0, 10.0, 10.0))
scene("56", "a,-12.0,4.5,0.5,4,4,4 b,-9.5,-1.5,-18.5,4,1,20 c,19.0,16.0,-19.0,4,4,4 d,-18.5,19.5,12.5,80,80,80 e,-13.5,-12.5,16.5,10,1,10 f,-6.5,2.5,17.0,4,4,4 g,10.0,14.5,0.0,0.5,0.5,0.5 h,-12.0,10.0,10.0,8,8,8 i,12.5,-14.0,6.5,6,6,6 j,-1.5,-14.5,-17.0,80,80,80 k,-10.5,2.0,-7.5,2,2,2 l,-13.0,17.5,18.5,8,8,8 m,-14.0,-7.0,18.5,1,1,1 n,1.0,-15.0,-7.0,4,20,20", V(8.25, 4.75, 6.25), V(20.0, 20.0, 20.0))
scene("57", "a,18.5,13.0,53.5,20,10,2 b,-44.0,-80.0,-35.5,8,8,8 c,-42.0,-27.0,-46.0,10,2,1 d,44.0,49.5,60.0,6,6,6 e,28.5,59.0,49.0,10,10,4 f,42.0,-48.0,-29.5,2,2,2 g,76.0,-44.5,32.5,4,4,4 h,33.0,-64.5,8.5,60,2,4 i,71.5,65.5,45.0,20,20,20 j,73.5,-63.5,78.0,8,8,8 k,-61.5,-61.5,-80.0,10,10,10 l,-58.0,-46.5,60.0,1,1,1 m,30.0,6.0,-9.0,4,2,60 n,-39.5,24.5,-59.5,4,4,4", V(-38.75, -32.75, -21.25), V(10.0, 40.0, 4.0))
scene("58", "a,73.5,-26.0,-28.5,8,8,8 b,-39.0,36.5,51.5,8,8,8 c,78.0,-5.0,-1.0,10,1,1 d,-6.5,-39.5,-74.0,1,2,4 e,-53.0,-20.5,-14.5,20,10,10 f,-31.0,-60.5,-46.5,0.5,0.5,0.5 g,-20.0,-40.0,-35.5,6,6,6 h,37.5,-52.5,-79.5,20,20,20 i,65.0,13.5,-36.5,0.5,0.5,0.5 j,-59.5,-3.5,-21.0,2,2,2 k,59.5,-45.5,-3.0,6,6,6 l,-49.5,-3.5,53.5,1,1,1 m,32.5,22.0,-55.0,4,4,4 n,42.0,-78.5,-5.0,10,4,2", V(-14.25, 26.25, 28.25), V(160.0, 40.0, 160.0))
scene("59", "a,-11.5,7.5,-7.5,10,2,1 b,-4.5,-13.0,3.0,0.5,0.5,0.5 c,-6.5,7.5,1.0,10,10,10 d,18.0,19.0,8.5,1,1,1 e,-3.5,-12.0,13.0,1,10,2 f,0.5,-13.5,-20.0,20,20,20 g,-7.5,4.5,-8.0,2,2,2 h,3.5,-5.5,-18.5,2,20,4 i,-0.5,-8.5,-13.0,40,40,40 j,-10.5,16.0,4.5,80,80,80 k,-13.0,-6.0,18.0,0.5,0.5,0.5 l,-5.0,-9.5,-7.5,8,8,8 m,4.0,5.5,17.5,0.5,0.5,0.5 n,-18.0,15.0,9.0,150,150,150", V(0.75, 1.75, -9.75), V(80.0, 10.0, 80.0))
end
do -- flat
	local said: any = {}
	local ask = function(k: string, f: any) said[k] = (said[k] or 0) + 1; ask(`flat: {k}{if said[k] > 1 then " " .. said[k] else ""}`, f) end
local RS = game:GetService("RunService"); local TS = game:GetService("TweenService"); local CS = game:GetService("CollectionService"); local Debris = game:GetService("Debris")
local function each(name: string, fs: any) for k, f in fs do ask(`{name}: {k}`, f) end end
local function put(at, size) local p = Instance.new("Part"); p.Anchored = true; p.Size = size; p.CFrame = CFrame.new(at); p.Parent = workspace; return p end
local function n(at, size) return #workspace:GetPartBoundsInBox(CFrame.new(at), size) end
for _, at in { Vector3.new(0, 3010, 0), Vector3.new(1000, 500, 1000), Vector3.new(3, 3010, 0), Vector3.new(0, 3010, 3), Vector3.new(3, 3010, 3), Vector3.new(0, 3008, 0), Vector3.new(1000, 3010, 1000), Vector3.new(0, 500, 0), Vector3.new(-8, 3010, 8), Vector3.new(8, 3010, 8), Vector3.new(16, 3010, 0), Vector3.new(-1000, 500, 1000), Vector3.new(1000, 500, 3), Vector3.new(1000.5, 500.25, 1000.125) } do
	for _, size in { Vector3.new(2, 2, 2), Vector3.new(4, 2, 4), Vector3.new(30, 30, 30) } do
		ask(`{at} in {size}`, function()
			local p = put(at, size)
			local o = {}
			for _, q in { Vector3.zero, Vector3.new(0, 2, 2), Vector3.new(2, 0, 2), Vector3.new(2, 2, 0), Vector3.new(0, 0, 2), Vector3.new(-2, 2, 2), Vector3.new(2, -2, 2), Vector3.new(-2, -2, -2), Vector3.new(-2, 0, 0), Vector3.one * 1e-6, Vector3.one * 1e-3 } do table.insert(o, n(at, q)) end
			for _, off in { Vector3.new(0.5, 0, 0), Vector3.new(0, 0.5, 0), Vector3.new(0, 0, 0.5), Vector3.new(-0.5, -0.5, -0.5), Vector3.one * 0.5 } do table.insert(o, `{n(at + off, Vector3.zero)}{n(at + off, Vector3.one * -1)}`) end
			for _, r in { 0, -1, 1e-6, 0.01 } do table.insert(o, `r{#workspace:GetPartBoundsInRadius(at, r)}`) end
			table.insert(o, `r{#workspace:GetPartBoundsInRadius(at + Vector3.one * 0.5, 0)}`)
			p:Destroy()
			return table.concat(o, " ")
		end)
	end
end
end
do -- edges
	local said: any = {}
	local ask = function(k: string, f: any) said[k] = (said[k] or 0) + 1; ask(`edges: {k}{if said[k] > 1 then " " .. said[k] else ""}`, f) end
local RS = game:GetService("RunService"); local TS = game:GetService("TweenService"); local CS = game:GetService("CollectionService"); local Debris = game:GetService("Debris")
local function each(name: string, fs: any) for k, f in fs do ask(`{name}: {k}`, f) end end
local function put(name, at, size, m) local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.Size = size; p.CFrame = CFrame.new(at); p.Parent = m; return p end
local mid = 4 + 640
for axis = 1, 3 do
	local function way(v, w) local t = { 4, mid, 4 }; if axis == 2 then t[1] = 4 end; t[axis] = v; return Vector3.new(t[1], t[2], t[3]) end
	local function wide(v) local t = { 1, 1, 1 }; t[axis] = v; return Vector3.new(t[1], t[2], t[3]) end
	for _, L in { -64, -32, -24, -16, -8, 0, 8, 16, 24, 32, 64, 640, 1000, -1000, 4000, -4000 } do
		ask(`{({ "x", "y", "z" })[axis]} from {L}`, function()
			local o = {}
			for _, wideness in { 0.5, 2, 4, 8, 12, 16, 24, 32, 64 } do
				local m = Instance.new("Folder"); m.Parent = workspace
				local ps = OverlapParams.new(); ps.FilterType = Enum.RaycastFilterType.Include; ps.FilterDescendantsInstances = { m }
				put("Q", way(L + 1.2), wide(1), m); put("P", way(L), wide(1.6), m)
				local s = ""; for _, p in workspace:GetPartBoundsInBox(CFrame.new(way(L + wideness / 2)), wide(wideness), ps) do s ..= p.Name end
				table.insert(o, `{wideness}:{s}`)
				m:Destroy()
			end
			return table.concat(o, " ")
		end)
	end
end
end
do -- lines
	local said: any = {}
	local ask = function(k: string, f: any) said[k] = (said[k] or 0) + 1; ask(`lines: {k}{if said[k] > 1 then " " .. said[k] else ""}`, f) end
local RS = game:GetService("RunService"); local TS = game:GetService("TweenService"); local CS = game:GetService("CollectionService"); local Debris = game:GetService("Debris")
local function each(name: string, fs: any) for k, f in fs do ask(`{name}: {k}`, f) end end
local function put(name, at, size, m) local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.Size = size; p.CFrame = CFrame.new(at); p.Parent = m; return p end
local rnd = Random.new(7)
for scene = 1, 110 do
	ask(`on the lines {scene}`, function()
		local m = Instance.new("Folder"); m.Parent = workspace
		local o = OverlapParams.new(); o.FilterType = Enum.RaycastFilterType.Include; o.FilterDescendantsInstances = { m }
		local base = ({ Vector3.zero, Vector3.new(0, 640, 0), Vector3.new(-128, 0, 64), Vector3.new(1024, 8, -512), Vector3.new(-40, 24, -8) })[scene % 5 + 1]
		local function whole(most, by) return Vector3.new(rnd:NextInteger(-most, most), rnd:NextInteger(-most, most), rnd:NextInteger(-most, most)) * by end
		local all = {}
		for k = 1, 16 do
			local s = ({ 1, 2, 4, 8, 16, 32, 64, 128 })[rnd:NextInteger(1, 8)]
			table.insert(all, put(string.char(64 + k), base + whole(if s < 16 then 6 else 3, if s < 16 then 2 else 8), Vector3.new(s, if rnd:NextInteger(0, 1) == 1 then 1 else s, if rnd:NextInteger(0, 1) == 1 then 1 else s), m))
		end
		local out = {}
		for turn = 1, 3 do
			local s = ({ 1, 2, 4, 8, 16, 32, 48, 64 })[rnd:NextInteger(1, 8)]
			local at = base + whole(3, 4)
			local t = {}
			for _, p in workspace:GetPartBoundsInBox(CFrame.new(at), Vector3.new(s, if turn == 2 then 4 else s, s), o) do table.insert(t, p.Name) end
			table.insert(out, table.concat(t)); t = {}
			for _, p in workspace:GetPartBoundsInRadius(at, s / 2, o) do table.insert(t, p.Name) end
			table.insert(out, table.concat(t))
			if turn == 1 then for k = 1, 5 do local p = all[rnd:NextInteger(1, 16)]; p.Position = base + whole(3, 4) end end
			if turn == 2 then all[rnd:NextInteger(1, 16)]:Destroy() end
		end
		m:Destroy(); return table.concat(out, " ")
	end)
end
end
