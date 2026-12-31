-- What hangs together by joints, welds and motors: which part is the root, in which order the rest is named, where each one is,
-- and what a joint keeps. Bodies and what is done with them are thrown by dice, and none of it was asked while the rules in
-- `compiler/src/standin/together.luau` were found. A task has no steps of physics, so nothing falls in between.
local KINDS = { "Weld", "Weld", "WeldConstraint", "WeldConstraint", "Motor6D", "Motor6D", "Motor", "ManualWeld", "RigidConstraint", "Snap", "Glue" }
local LETTERS = string.split("ABCDEFGH", "")
local function at(r: any, k: number?) local s = k or 10; return C(r:NextInteger(-s, s), 3000 + r:NextInteger(-s, s), r:NextInteger(-s, s)) * A(r:NextInteger(-3, 3) / 4, r:NextInteger(-3, 3) / 4, r:NextInteger(-3, 3) / 4) end
local function near(r: any) return C(r:NextInteger(-4, 4) / 2, r:NextInteger(-4, 4) / 2, r:NextInteger(-4, 4) / 2) * A(0, r:NextInteger(-3, 3) / 4, r:NextInteger(-1, 1) / 4) end
local function some(r: any, l: any): any return l[r:NextInteger(1, #l)] end
-- A joint of any kind between two parts, in one of them.
local function join(r: any, a: any, b: any, kind: string?): any
	local k = kind or some(r, KINDS)
	local j = Instance.new(k :: any) :: any
	j.Name = `{a.Name}{b.Name}`
	if k == "RigidConstraint" then
		local x, y = Instance.new("Attachment"), Instance.new("Attachment")
		x.CFrame, y.CFrame = near(r), near(r)
		x.Parent, y.Parent = a, b
		j.Attachment0, j.Attachment1 = x, y
	else
		if k ~= "WeldConstraint" then j.C0 = near(r); if r:NextInteger(1, 2) == 1 then j.C1 = near(r) end end
		j.Part0, j.Part1 = a, b
	end
	if r:NextInteger(1, 8) == 1 then j.Enabled = false end
	j.Parent = some(r, { a, b })
	return j
end
-- Some parts in a model, joined to a tree with now and then a ring or a second joint.
local function body(r: any, n: number, parent: any, kind: string?): (any, any, any)
	local m, ps, js = new("Model", parent, "m"), {}, {}
	for i = 1, n do
		local p = part(at(r), V(r:NextInteger(1, 4), r:NextInteger(1, 4), r:NextInteger(1, 4)), m, LETTERS[i])
		p.Anchored = r:NextInteger(1, 6) == 1
		if r:NextInteger(1, 8) == 1 then p.Massless = true end
		if r:NextInteger(1, 8) == 1 then p.RootPriority = r:NextInteger(-2, 3) end
		ps[i] = p
	end
	for i = 2, n do js[i - 1] = join(r, ps[r:NextInteger(1, i - 1)], ps[i], kind) end
	for _ = 1, r:NextInteger(0, 2) do
		local a, b = some(r, ps), some(r, ps)
		if a ~= b then table.insert(js, join(r, a, b, kind)) end
	end
	return m, ps, js
end
local function names(l: any): string local t = {}; for i, p in l do t[i] = p.Name end; return table.concat(t) end
local function roots(ps: any): string local t = {}; for i, p in ps do local root = p.AssemblyRootPart; t[i] = if root then root.Name else "-" end; return table.concat(t) end
local function places(ps: any): string
	local t = {}
	for i, p in ps do
		local c = { p.CFrame:GetComponents() }
		for k, x in c do c[k] = if math.abs(x) < 5e-4 then "0" else string.format("%.3f", x) end
		t[i] = p.Name .. " " .. table.concat(c, " ", 1, 7)
	end
	return table.concat(t, " / ")
end
for seed = 1, 60 do
	ask(`roots {seed}`, function()
		local r = Random.new(seed * 101); local _, ps = body(r, r:NextInteger(3, 8), workspace)
		local l = {}; for i, p in ps do l[i] = names(p:GetConnectedParts(true)) end
		local c = ps[#ps].AssemblyCenterOfMass
		return roots(ps), table.concat(l, " "), names(ps[1]:GetConnectedParts()), ps[1].AssemblyMass, string.format("%.2f %.2f %.2f", c.X, c.Y, c.Z)
	end)
	ask(`places {seed}`, function() local r = Random.new(seed * 103); local _, ps = body(r, r:NextInteger(3, 6), workspace); return places(ps) end)
	ask(`comes in {seed}`, function() local r = Random.new(seed * 107); local m, ps = body(r, r:NextInteger(3, 6), nil); m.Parent = workspace; return roots(ps), places(ps) end)
end
-- What is done with a body, one thing after the other.
local DONE: { [string]: any } = {
	moved = function(r, _, ps) some(r, ps).CFrame = at(r) end,
	placed = function(r, _, ps) some(r, ps).Position = V(r:NextInteger(-9, 9), 3000, r:NextInteger(-9, 9)) end,
	turned = function(r, _, ps) some(r, ps).Orientation = V(0, r:NextInteger(0, 7) * 45, 0) end,
	resized = function(r, _, ps) some(r, ps).Size = V(r:NextInteger(1, 5), 2, r:NextInteger(1, 5)) end,
	held = function(r, _, ps) local p = some(r, ps); p.Anchored = not p.Anchored end,
	switched = function(r, _, _, js) local j = some(r, js); j.Enabled = not j.Enabled end,
	bent = function(r, _, _, js) local j = some(r, js); if j:IsA("JointInstance") then j[some(r, { "C0", "C1" })] = near(r) end end,
	named = function(r, _, ps, js) local j = some(r, js); if not j:IsA("Constraint") then j[some(r, { "Part0", "Part1" })] = some(r, ps) end end,
	untied = function(r, _, _, js) some(r, js).Parent = nil end,
	tied = function(r, m, _, js) some(r, js).Parent = m end,
	joined = function(r, _, ps, js) local a, b = some(r, ps), some(r, ps); if a ~= b then table.insert(js, join(r, a, b)) end end,
	left = function(r, _, ps) some(r, ps).Parent = nil end,
	back = function(r, m, ps) some(r, ps).Parent = m end,
	away = function(_, m) m.Parent = nil; m.Parent = workspace end,
	pivoted = function(r, m) m:PivotTo(at(r)) end,
	shifted = function(r, m) m:TranslateBy(V(r:NextInteger(-5, 5), 0, 0)) end,
	bulk = function(r, _, ps) workspace:BulkMoveTo({ ps[1], ps[2] }, { at(r), at(r) }) end,
	swung = function(r, _, _, js) local j = some(r, js); if j:IsA("Motor") then j.CurrentAngle = r:NextInteger(-3, 3) / 2 end end,
}
local ALL = {}; for k in DONE do table.insert(ALL, k) end; table.sort(ALL)
for _, what in ALL do
	for seed = 1, 8 do
		ask(`{what} {seed}`, function()
			local r = Random.new(seed * 109 + #what); local m, ps, js = body(r, r:NextInteger(3, 5), workspace)
			local before = places(ps)
			DONE[what](r, m, ps, js)
			local after = places(ps)
			return roots(ps), if after == before then "stays" else after
		end)
	end
end
for seed = 1, 120 do
	ask(`many things {seed}`, function()
		local r = Random.new(seed * 113); local m, ps, js = body(r, r:NextInteger(3, 6), if seed % 3 == 0 then nil else workspace)
		local said = {}
		for _ = 1, 6 do
			local what = some(r, ALL); DONE[what](r, m, ps, js); table.insert(said, what)
			-- Whether somebody looks in between can make a difference.
			if r:NextInteger(1, 3) == 1 then table.insert(said, `[{roots(ps)}]`) elseif r:NextInteger(1, 3) == 1 then table.insert(said, places({ some(r, ps) })) end
		end
		return table.concat(said, " "), roots(ps), places(ps)
	end)
end
-- A copy, and one that is grown.
for seed = 1, 30 do
	ask(`copied {seed}`, function()
		local r = Random.new(seed * 127); local m, ps = body(r, r:NextInteger(3, 5), workspace)
		local c = m:Clone(); local own = c:GetChildren(); c.Parent = workspace; table.insert(kept, c)
		if r:NextInteger(1, 2) == 1 then own[1].CFrame = at(r) end
		return roots(own), places(own), places(ps) == places(own)
	end)
	ask(`grown {seed}`, function()
		local r = Random.new(seed * 131); local m, ps, js = body(r, r:NextInteger(2, 4), workspace)
		m:ScaleTo(some(r, { 0.5, 2, 3 }))
		local l = {}; for _, j in js do if j:IsA("JointInstance") then table.insert(l, j.C0.Position) end end
		return roots(ps), places(ps), unpack(l)
	end)
end
-- What a joint keeps after a part was written, and which joints a part names.
for seed = 1, 30 do
	ask(`kept {seed}`, function()
		local r = Random.new(seed * 137); local _, ps, js = body(r, 3, workspace, some(r, { "Weld", "Motor6D", "Glue" }))
		some(r, ps).CFrame = at(r); some(r, ps).Position += V(0, 3, 0)
		local l = {}; for _, j in js do table.insert(l, j.C0); table.insert(l, j.C1) end
		return unpack(l)
	end)
	ask(`joints {seed}`, function()
		local r = Random.new(seed * 139); local _, ps = body(r, r:NextInteger(3, 5), workspace)
		local l = {}; for i, p in ps do l[i] = names(p:GetJoints()) end
		return table.concat(l, " / ")
	end)
end
-- Which way round a motor turns, seen from either side.
do
for _, k in { "Motor", "Motor6D" } do for side = 1, 2 do for how = 1, 4 do
	local a, b = part(V(0,3000,0), V(4,4,4), workspace, "A"), part(V(9,3000,0), V(2,2,2), workspace, "B"); a.Anchored = true; b.Anchored = false
	local j = Instance.new(k) :: any; j.C0 = C(1,0,0) * A(0.5,0,0); j.C1 = C(0,1,0) * A(0,0.25,0)
	if side == 1 then j.Part0, j.Part1 = a, b else j.Part0, j.Part1 = b, a end
	if how == 3 then j.CurrentAngle = 0.5 end
	j.Parent = workspace
	local s = if how == 2 then "" else show(b.CFrame)
	if how ~= 3 then j.CurrentAngle = 0.5 end
	if how == 4 then local _ = b.CFrame; j.CurrentAngle = 1 end
	print(`motor {k} {side} {how} = {s} | {show(b.CFrame)}`)
	a:Destroy() b:Destroy() j:Destroy()
end end end
end
-- A joint takes effect when somebody asks where a part is. What else makes it, and what doesn't.
do
local OPS: any = {
	{ "nothing", function() end }, { "B.Size", function(_, b) b.Size = V(3,3,3) end }, { "A.Size", function(a) a.Size = V(3,3,3) end }, { "B.Size big", function(_, b) b.Size = V(9,9,9) end },
	{ "root", function(a) return a.AssemblyRootPart end }, { "root B", function(_, b) return b.AssemblyRootPart end }, { "B anchored", function(_, b) b.Anchored = true end }, { "A anchored", function(a) a.Anchored = true end },
	{ "root, B anchored", function(a, b) local _ = a.AssemblyRootPart; b.Anchored = true end }, { "translated", function(_, _, m) m:TranslateBy(V(0, 0, 5)) end }, { "root, translated", function(a, _, m) local _ = a.AssemblyRootPart; m:TranslateBy(V(0, 0, 5)) end },
	{ "C0", function(_, _, _, j) j.C0 = C(0, 7, 0) end }, { "tied", function(_, _, m, j) j.Parent = m end }, { "B out", function(_, b) b.Parent = nil end }, { "A out", function(a) a.Parent = nil end }, { "off", function(_, _, _, j) j.Enabled = false end }, { "root, off", function(a, _, _, j) local _ = a.AssemblyRootPart; j.Enabled = false end },
	{ "A turned", function(a) a.Orientation = V(0, 90, 0) end }, { "A moved", function(a) a.CFrame = C(0, 3020, 0) end }, { "B turned", function(_, b) b.Orientation = V(0, 90, 0) end }, { "mass", function(a) return a.AssemblyMass end }, { "connected", function(a) return a:GetConnectedParts() end },
	{ "B out and in", function(_, b, m) b.Parent = nil; b.Parent = m end }, { "A out and in", function(a, _, m) a.Parent = nil; a.Parent = m end }, { "another joint", function(a, _, m) local c = part(V(0, 3040, 0), nil, m, "C"); c.Anchored = false; join(Random.new(3), a, c, "Weld") end },
}
for _, op in OPS do for _, after in { "read", "off", "gone", "A out" } do for _, held in { false, true } do
	local m = new("Model", workspace, "m")
	local a, b = part(V(0,3000,0), V(4,4,4), m, "A"), part(V(9,3000,0), V(2,2,2), m, "B"); a.Anchored = held; b.Anchored = false
	local j = Instance.new("Weld") :: any; j.C0 = C(0,5,0); j.Part0, j.Part1 = a, b; j.Parent = b
	op[2](a, b, m, j)
	if after == "off" then j.Enabled = false elseif after == "gone" then j:Destroy() elseif after == "A out" then a.Parent = nil end
	print(`first {op[1]}, then {after}{if held then ", held" else ""} = {show(b.Position)} | {show(a.Position)}`)
	m:Destroy() a:Destroy() b:Destroy()
end end end
end
-- A model that moves takes its parts in their order, and a part of a body whose turn came too early stays behind.
do
for _, tree in { "chain", "fork", "long" } do for _, anch in { false, true } do for _, look in { false, true } do for _, kind in { "Weld", "WeldConstraint", "RigidConstraint" } do for _, order in { "RML", "RLM", "MRL", "MLR", "LRM", "LMR" } do
	local m = new("Model", workspace, "m"); local p = {}
	for _, n in string.split(order, "") do
		p[n] = part(V(if n == "R" then 0 elseif n == "M" then 10 else 20, 3000, 0), if n == "R" then V(6,6,6) else V(2,2,2), m, n); p[n].Anchored = n == "R" and anch
	end
	if tree == "long" then p.X = part(V(30, 3000, 0), V(2,2,2), m, "X"); p.X.Anchored = false end
	local js = {}
	local function tie(a, b)
		local j = Instance.new(kind) :: any
		if kind == "RigidConstraint" then local x, y = Instance.new("Attachment", a), Instance.new("Attachment", b); x.Position = V(10, 0, 0); j.Attachment0, j.Attachment1 = x, y elseif kind == "Weld" then j.C0 = C(10, 0, 0) end
		if kind ~= "RigidConstraint" then j.Part0, j.Part1 = a, b end
		j.Parent = b; table.insert(js, j)
	end
	tie(p.R, p.M); tie(if tree == "fork" then p.R else p.M, p.L); if p.X then tie(p.L, p.X) end
	if look then places({ p.R, p.M, p.L, p.X }) end
	m:TranslateBy(V(0, 0, 5))
	for _, j in js do j:Destroy() end
	local s = ""; for _, n in { "R", "M", "L", "X" } do if p[n] then s ..= n .. (if p[n].Position.Z == 5 then "+" elseif p[n].Position.Z == 0 then "0" else "?") end end
	print(`moved by a model: {tree} {kind} {order}{if anch then " held" else ""}{if look then " looked at" else ""} = {s}`)
	m:Destroy()
end end end end end
end
-- Which joint of a ring holds nothing.
do
for seed = 1, 150 do
	local r = Random.new(seed); local m = new("Model", nil, "m"); local p = {}
	for i, n in { "A", "B", "C", "D", "E" } do local s = r:NextInteger(1, 5); p[n] = part(V(i * 10, 3000, 0), V(s,s,s), m, n); p[n].Anchored = n == "E" end
	local js = {}
	local function tie(kind, a, b, up)
		local j = Instance.new(kind) :: any; j.Name = a.Name .. b.Name
		if kind == "RigidConstraint" then local x, y = Instance.new("Attachment", a), Instance.new("Attachment", b); x.Position = V(0, 10, 0); j.Attachment0, j.Attachment1 = x, y elseif kind ~= "WeldConstraint" then j.C0 = C(0, 10, 0) end
		if kind ~= "RigidConstraint" then j.Part0, j.Part1 = a, b end
		j.Parent = up; js[j.Name] = j
	end
	local K = { "Weld", "WeldConstraint", "WeldConstraint", "RigidConstraint", "Motor6D" }
	local w = {}
	for _, e in { "AB", "AC", "AD", "DE", "BE" } do local k = some(r, K); if e == "BE" and seed % 2 == 0 then k = "RigidConstraint" end; table.insert(w, e .. ":" .. k); tie(k, p[string.sub(e,1,1)], p[string.sub(e,2,2)], p[string.sub(e, r:NextInteger(1,2)) :: any] or p[string.sub(e,2,2)]) end
	m.Parent = workspace
	local l = {}; for _, n in { "A", "B", "C", "D" } do local z = p[n].Position - V(0,3000,0); table.insert(l, `{z.X},{z.Y}`) end
	print(`ring {seed} = {table.concat(l, " ")} | {table.concat(w, " ")}`)
	m:Destroy()
end
end
-- A RigidConstraint keeps where its Attachments were.
do
for how = 1, 9 do
	local a, b = part(V(0,3000,0), V(4,4,4), workspace, "A"), part(V(9,3000,0), V(2,2,2), workspace, "B"); a.Anchored = true; b.Anchored = false
	local x, y = Instance.new("Attachment", a), Instance.new("Attachment", b); x.CFrame = C(1,2,3); y.CFrame = C(0,-1,0)
	local j = Instance.new("RigidConstraint"); j.Attachment0, j.Attachment1 = x, y; j.Parent = workspace
	local s = if how == 7 then "" else show(b.Position - a.Position)
	if how == 1 then x.CFrame += V(0,0,0.5) elseif how == 2 then y.CFrame += V(0,0,0.5) elseif how == 3 then x.Position += V(0,0,0.5) elseif how == 4 then x.WorldPosition += V(0,0,0.5)
	elseif how == 5 then x.CFrame += V(0,0,0.5); a.CFrame += V(0,1,0) elseif how == 6 then x.CFrame += V(0,0,0.5); b.CFrame += V(0,1,0) elseif how == 7 then x.CFrame += V(0,0,0.5) elseif how == 8 then x.CFrame += V(0,0,0.5); b.Position += V(0,1,0) elseif how == 9 then x.CFrame *= A(0,1,0) end
	local s1 = show(b.Position - a.Position)
	j.Parent = nil; j.Parent = workspace
	print(`ends moved {how} = {s} | {s1} | {show(b.Position - a.Position)}`)
	a:Destroy() b:Destroy()
end
for _, by in { 2, 0.5 } do for how = 1, 5 do
	local m = new("Model", workspace, "m")
	local a, b = part(V(0,3000,0), V(4,4,4), m, "A"), part(V(9,3000,0), V(2,2,2), m, "B"); a.Anchored = true; b.Anchored = false
	local x, y = Instance.new("Attachment", a), Instance.new("Attachment", b); x.CFrame = C(1,2,3); y.CFrame = C(0,-1,0)
	local j = Instance.new("RigidConstraint"); j.Attachment0, j.Attachment1 = x, y; j.Parent = m
	local s = show(b.Position - a.Position)
	m:ScaleTo(by)
	local s1 = show(b.Position - a.Position)
	if how == 1 then j.Enabled = false; j.Enabled = true elseif how == 2 then a.CFrame += V(0,0,1) elseif how == 3 then x.CFrame += V(0,0,0.5) elseif how == 4 then a.Size = V(5,5,5) elseif how == 5 then m:ScaleTo(1) end
	print(`ends grown {by} {how} = {s1} | {show(x.Position)} | {show(y.Position)} | {show(b.Position - a.Position)}`)
	m:Destroy()
end end
end
