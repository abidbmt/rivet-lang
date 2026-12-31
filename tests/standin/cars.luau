-- What makers do with a model whose parts hang on one: copy it, place it whole or part by part, scale it, take parts out,
-- hitch another on. `together.luau` throws dice at the same rules; this was written by somebody who hadn't read them.
local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local function v(x: Vector3) return string.format("%.2f %.2f %.2f", x.X + 0.0001, x.Y + 0.0001, x.Z + 0.0001) end
local function cf(c: CFrame)
	local x, y, z = c:ToOrientation()
	-- Half a turn is written with either sign.
	return `{v(c.Position)} @ {v(V(math.deg(x), (math.deg(y) + 180.0001) % 360, math.deg(z)))}`
end
local function part(name, size, at, parent)
	local p = Instance.new("Part"); p.Name = name; p.Size = size; p.CFrame = at; p.Parent = parent; return p
end
local function all(m) local t = {}; for _, p in m:GetDescendants() do if p:IsA("BasePart") then table.insert(t, `{p.Name} {cf(p.CFrame)}`) end end; return table.concat(t, " / ") end
local function root(p) local r = p.AssemblyRootPart; return if r then r.Name else "nil" end
local function car(r, kind, parent, anchored)
	local m = Instance.new("Model"); m.Name = "Car"
	local base = part("Base", V(6, 1, 12), C(r:NextInteger(-20, 20), 900, r:NextInteger(-20, 20)) * A(0, r:NextInteger(0, 7) * math.pi / 4, 0), m)
	base.Anchored = anchored
	local ps = { base }
	for i, off in { V(-3, -1, 4), V(3, -1, 4), V(-3, -1, -4), V(3, -1, -4), V(0, 2, 0) } do
		local p = part(if i == 5 then "Roof" else "Wheel" .. i, if i == 5 then V(5, 3, 5) else V(1, 2, 2), base.CFrame * C(off), m)
		p.Massless = i == 5 and r:NextInteger(1, 2) == 1
		local w = Instance.new(kind) :: any
		w.Name = "To" .. p.Name
		if kind ~= "WeldConstraint" then w.C0 = C(off) end
		w.Part0, w.Part1 = base, p
		w.Parent = if r:NextInteger(1, 2) == 1 then base else p
		table.insert(ps, p)
	end
	m.PrimaryPart = base
	m.Parent = parent
	return m, ps
end
local KINDS = { "Weld", "WeldConstraint", "Motor6D" }
for s = 1, 9 do
	local kind = KINDS[(s - 1) % 3 + 1]
	local function with(n, parent, anchored, f)
		ask(`{n} {kind} {s}`, function() local r = Random.new(s * 31 + #n); local m, ps = car(r, kind, parent, anchored); local t = table.pack(pcall(f, r, m, ps)); m:Destroy(); if not t[1] then error(t[2], 0) end; return table.unpack(t, 2, t.n) end)
	end
	local ws = workspace
	with("clone", nil, false, function(r, m) local c = m:Clone(); c.Parent = ws; local a = all(c); c:PivotTo(C(5, 950, 5) * A(0, 1, 0)); local b = all(c); local k = c.Base:GetConnectedParts(true); c:Destroy(); return a, b, #k end)
	with("each by hand", ws, s % 2 == 0, function(r, m, ps) local d = C(10, 3, 0) * A(0, 0.5, 0); for _, p in ps do p.CFrame = d * p.CFrame end; return all(m) end)
	with("each back to front", ws, false, function(r, m, ps) for i = #ps, 1, -1 do ps[i].CFrame += V(0, 5, 1) end; return all(m) end)
	with("each position", ws, false, function(r, m, ps) for _, p in ps do p.Position += V(0, 5, 1) end; return all(m) end)
	with("primary only", ws, true, function(r, m, ps) ps[1].CFrame *= A(0, 1, 0); return all(m) end)
	with("wheel only", ws, true, function(r, m, ps) ps[3].CFrame *= C(0, 2, 0) * A(1, 0, 0); return all(m) end)
	with("move to", ws, false, function(r, m) m:MoveTo(V(7, 930, 7)); return all(m), cf(m:GetPivot()) end)
	with("scaled", ws, false, function(r, m, ps) m:ScaleTo(1.5); return all(m), ps[1].AssemblyMass // 0.01, ps[2].AssemblyMass // 0.01 end)
	with("scaled away", nil, false, function(r, m, ps) m:ScaleTo(0.5); m.Parent = ws; return all(m) end)
	with("roof off", ws, false, function(r, m, ps) ps[6]:Destroy(); m:PivotTo(C(0, 940, 0)); return all(m), root(ps[2]), #ps[1]:GetConnectedParts(true) end)
	with("base off", ws, false, function(r, m, ps) ps[1]:Destroy(); m:PivotTo(C(0, 940, 0)); return all(m), root(ps[2]), root(ps[6]), #ps[2]:GetConnectedParts(true), tostring(m.PrimaryPart) end)
	with("base away", ws, false, function(r, m, ps) ps[1].Parent = nil; ps[2].CFrame += V(0, 9, 0); ps[1].Parent = m; return all(m), root(ps[2]) end)
	with("welds gone", ws, false, function(r, m, ps) for _, w in m:GetDescendants() do if not w:IsA("BasePart") and r:NextInteger(1, 2) == 1 then w:Destroy() end end; ps[1].CFrame += V(0, 9, 0); return all(m) end)
	with("speed", ws, false, function(r, m, ps) ps[4].AssemblyLinearVelocity = V(1, 2, 3); ps[2].AssemblyAngularVelocity = V(0, 1, 0); return v(ps[1].AssemblyLinearVelocity), v(ps[1].AssemblyAngularVelocity), v(ps[4].AssemblyLinearVelocity), v(ps[1]:GetVelocityAtPosition(ps[4].Position)) end)
	with("speed held", ws, true, function(r, m, ps) ps[4].AssemblyLinearVelocity = V(1, 2, 3); return v(ps[1].AssemblyLinearVelocity), v(ps[4].AssemblyLinearVelocity) end)
	with("mass", ws, s % 2 == 0, function(r, m, ps) local t = {}; for i, p in ps do t[i] = `{root(p)} {p.AssemblyMass // 0.01} {p.Mass // 0.01} {v(p.AssemblyCenterOfMass)}` end; return table.concat(t, " / ") end)
	with("box", ws, s % 2 == 0, function(r, m) local c, size = m:GetBoundingBox(); return cf(c), v(size), v(m:GetExtentsSize()), cf(m:GetPivot()) end)
	with("no primary", ws, false, function(r, m) m.PrimaryPart = nil; local a = cf(m:GetPivot()); m:PivotTo(C(0, 940, 0)); return a, all(m) end)
	with("own pivot", ws, false, function(r, m, ps) ps[1].PivotOffset = C(0, 0, 6) * A(0, 1, 0); m:PivotTo(C(0, 940, 0)); ps[2]:PivotTo(C(0, 950, 0)); return all(m), cf(ps[1]:GetPivot()) end)
	with("heard", ws, false, function(r, m, ps) local n = {}; for i, p in ps do n[i] = 0; p:GetPropertyChangedSignal("CFrame"):Connect(function() n[i] += 1 end); p.Changed:Connect(function(x) if x == "Position" then n[i] += 10 end end) end; m:PivotTo(C(0, 940, 0)); ps[3].CFrame += V(0, 1, 0); task.wait(); return table.concat(n, " ") end)
	with("found", ws, true, function(r, m, ps) ps[1].CFrame = C(400, 960, 400); local t = {}; for _, p in ws:GetPartBoundsInBox(C(400, 960, 400), V(30, 30, 30)) do table.insert(t, p.Name) end; table.sort(t); local h = ws:Raycast(V(400, 990, 400), V(0, -60, 0)); local h2 = ws:Raycast(V(403, 990, 404), V(0, -60, 0)); return table.concat(t, " "), h and h.Instance.Name, h and v(h.Position), h2 and h2.Instance.Name, h2 and v(h2.Position) end)
	with("hitched", ws, true, function(r, m, ps) local o, os = car(r, kind, ws, false); local w = Instance.new("WeldConstraint"); w.Part0, w.Part1 = ps[1], os[1]; w.Parent = m; ps[1].CFrame += V(0, 7, 0); local a = all(o); local b = root(os[4]); w.Enabled = false; ps[1].CFrame += V(0, 7, 0); local c = all(o); local d = root(os[4]); o:Destroy(); return a, b, c, d end)
	with("in a folder", nil, false, function(r, m, ps) local f = Instance.new("Folder"); f.Parent = ws; m.Parent = f; ps[1].CFrame += V(0, 3, 0); local a = all(m); m.Parent = game:GetService("ReplicatedStorage"); ps[1].CFrame += V(0, 3, 0); local b = all(m); m.Parent = f; local c = all(m); f:Destroy(); return a, b, c, root(ps[2]) end)
	with("stored", game:GetService("ServerStorage"), false, function(r, m, ps) ps[1].CFrame += V(0, 3, 0); return all(m), root(ps[2]), #ps[1]:GetConnectedParts(true), ps[1].AssemblyMass // 0.01 end)
	with("bent", ws, false, function(r, m, ps) local w = m:FindFirstChild("ToWheel1", true); if kind == "WeldConstraint" then w.Part1 = ps[3] else w.C1 = C(0, 1, 0) * A(0, 0, 1); w.C0 *= A(0.5, 0, 0) end; return all(m), root(ps[2]) end)
	with("root by hand", ws, false, function(r, m, ps) ps[4].RootPriority = 5; ps[4].CFrame += V(0, 4, 0); return all(m), root(ps[1]) end)
	with("held wheel", ws, false, function(r, m, ps) ps[4].Anchored = true; local a = root(ps[1]); ps[1].CFrame += V(0, 4, 0); return a, all(m) end)
	with("sizes", ws, false, function(r, m, ps) ps[1].Size = V(8, 2, 14); ps[2].Size *= 2; return all(m), root(ps[1]), ps[1].AssemblyMass // 0.01 end)
end
