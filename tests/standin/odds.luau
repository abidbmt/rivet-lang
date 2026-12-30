-- What the second look at others' questions (`outside.py`) found wrong, with what is next to each.
-- One box let straight down on another that lies the same way: a corner, or the middle, by the sizes and by the sign of a zero.
for _, at in { V(300, 3000, 300), V(-100, 3000, 0) } do
	for _, case in {
		{ "even", V(10, 1, 10), V(0, 10, 0), V(10, 1, 10), V(0, -20, 0) }, { "one off", V(10, 1, 10), V(1, 10, 0), V(10, 1, 10), V(0, -20, 0) },
		{ "small below", V(3, 1, 2), V(1.5, 10, -1), V(4, 1, 4), V(0, -20, 0) }, { "even, by a zero below 0", V(10, 1, 10), V(0, 10, 0), V(10, 1, 10), V(-0, -20, -0) },
		{ "even, by one zero below 0", V(10, 1, 10), V(0, 10, 0), V(10, 1, 10), V(-0, -20, 0) }, { "small above", V(10, 1, 10), V(0, 10, 0), V(4, 1, 4), V(0, -20, 0) },
		{ "both off", V(10, 1, 10), V(1, 10, 2), V(10, 1, 10), V(0, -20, 0) }, { "up", V(10, 1, 10), V(0, -10, 0), V(10, 1, 10), V(0, 20, 0) },
		{ "east", V(10, 1, 10), V(-30, 0, 0), V(10, 1, 10), V(40, 0, 0) }, { "west", V(10, 1, 10), V(30, 0, 0), V(10, 1, 10), V(-40, 0, 0) },
		{ "south, higher", V(10, 4, 10), V(0, 1, -30), V(10, 4, 10), V(0, 0, 40) }, { "near", V(10, 1, 10), V(0, 2, 0), V(10, 1, 10), V(0, -20, 0) },
		{ "one side even", V(10, 1, 10), V(0, 10, 0), V(10, 1, 4), V(0, -20, 0) }, { "a turned one", V(10, 1, 10), V(0, 10, 0), V(10, 1, 10), -Vector3.yAxis * 20 },
	} :: { any } do
		ask(`flat {case[1]}, {at.X}`, function()
			part(at, case[2])
			local hit = workspace:Blockcast(C(at + case[3]), case[4], case[5])
			return if hit then hit.Position - at else "nothing", hit and hit.Distance
		end)
	end
end
-- Whether two places that no number says are near each other.
local inf, nan = math.huge, 0 / 0
for n, p in { { V(inf, 0, 0), V(inf, 0, 0) }, { V(inf, 0, 0), V(0, 0, 0) }, { V(0, 0, 0), V(inf, 0, 0) }, { V(nan, 0, 0), V(0, 0, 0) }, { V(1e10, 0, 0), V(1e10 + 1000, 0, 0) }, { V(-inf, 0, 0), V(inf, 0, 0) } } do
	ask(`far and near {n}`, function() return p[1]:FuzzyEq(p[2]), p[1]:FuzzyEq(p[2], 0.1), C(p[1]):FuzzyEq(C(p[2])), C(p[1]):FuzzyEq(C(p[2]), 0.1), Vector2.new(p[1].X, 0):FuzzyEq(Vector2.new(p[2].X, 0)) end)
end
-- What a vector has, in a file that isn't Rivet's.
ask("a vector's own", function() local v = V(1, 2, 3) :: any; return v.Unit, v.Magnitude, v.unit, v.magnitude, v:Dot(v), v:Cross(V(3, 2, 1)), v:Lerp(V(5, 5, 5), 0.5), v:Max(V(2, 2, 2)), v:Min(V(2, 2, 2)), v:Angle(V(0, 1, 0)), v:FuzzyEq(v) end)
ask("a vector's own, by a name", function() local v, out = V(1, 2, 3) :: any, {}; for _, k in { "X", "y", "Unit", "Magnitude" } do table.insert(out, tostring(v[k])) end; return table.concat(out, " ") end)
for _, k in { "Nope", "X", "x", "Unit", "" } do
	ask(`a vector written, {k}`, function() local v = V(1, 2, 3) :: any; v[k] = 1 end)
	ask(`a vector asked, {k} of zero`, function() local v = Vector3.zero :: any; return v[k] end)
end
ask("collectgarbage", function() return (collectgarbage :: any)() end)
ask("collectgarbage of a number", function() return (collectgarbage :: any)(5) end)
ask("collectgarbage of nothing", function() return (collectgarbage :: any)(nil) end)
-- The ground says of its BrickColor that it changed, though it is always the same.
for _, p in { "Color", "BrickColor" } do
	ask(`the ground's {p}`, function()
		local t, was, l = workspace.Terrain :: any, workspace.Terrain.Color, {}
		local on = t.Changed:Connect(function(k) table.insert(l, k) end)
		t[p] = if p == "Color" then Color3.new(0, 0, 1) else BrickColor.new("Bright red")
		task.wait(); on:Disconnect(); t.Color = was
		return table.concat(l, " ")
	end)
end
-- How many values a method gives back that gives none.
local function gives(o: any, m: string, ...) return select("#", o[m](o, ...)) end
for class, ways in { AudioPlayer = { "Play", "Stop" }, AudioTextToSpeech = { "Play", "Pause" }, Sound = { "Play", "Stop", "Pause", "Resume" }, ParticleEmitter = { "Clear" }, BindableEvent = { "Fire" }, Part = { "ClearAllChildren", "Destroy" } } do
	for _, m in ways do ask(`{class}:{m} gives`, function() return gives(Instance.new(class :: any), m) end) end
end
-- A mesh or a picture makes a part's shape a file's, and stays so when it is taken away.
local K = Enum.MeshType
for name, f in {
	id = function(s) s.MeshId = "rbxassetid://111" end, texture = function(s) s.TextureId = "rbxassetid://111" end,
	["id away"] = function(s) s.MeshId = "rbxassetid://111"; s.MeshId = "" end, ["id then brick"] = function(s) s.MeshId = "rbxassetid://111"; s.MeshType = K.Brick end,
	["brick then id"] = function(s) s.MeshType = K.Brick; s.MeshId = "rbxassetid://111" end, ["brick then no id"] = function(s) s.MeshType = K.Brick; s.MeshId = "" end,
	["the same id again"] = function(s) s.MeshId = "rbxassetid://111"; s.MeshType = K.Brick; s.MeshId = "rbxassetid://111" end,
	content = function(s) s.MeshContent = Content.fromUri("rbxassetid://222") end, ["texture's content"] = function(s) s.TextureContent = Content.fromUri("rbxassetid://222") end,
	["sphere, texture, id"] = function(s) s.MeshType = K.Sphere; s.TextureId = "rbxassetid://222"; s.MeshId = "rbxassetid://3" end,
} :: { [string]: (any) -> () } do
	ask(`a mesh's kind: {name}`, function()
		local s, l = Instance.new("SpecialMesh") :: any, {}
		s.Changed:Connect(function(k) table.insert(l, k) end)
		f(s)
		task.wait()
		return s.MeshType, s:Clone().MeshType, s.MeshId, s.TextureId, table.concat(l, " ")
	end)
end
-- A slot of the ground that was emptied.
ask("a slot emptied", function()
	local t = workspace.Terrain
	local function slot(i) return select("#", t:GetMaterialSlot(i)), (t:GetMaterialSlot(i)) end
	local a, b = slot(5); t:SetMaterialSlot(5, Enum.Material.Rock, "", Color3.new(1, 0, 0)); local c, d = slot(5); t:ResetMaterialSlot(5); local e, f = slot(5)
	return a, b, c, d, e, f == nil
end)
-- A tween that rests before each round, and what it shows meanwhile. Of each stretch one number, since the frames aren't alike.
for name, info in { ["again after a rest"] = TweenInfo.new(0.2, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 1, false, 0.2), ["back, and again after a rest"] = TweenInfo.new(0.2, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 1, true, 0.2) } do
	ask(`a tween: {name}`, function()
		local v = Instance.new("NumberValue")
		local t, l = TS:Create(v, info, { Value = 1 }), {}
		local on = RS.Heartbeat:Connect(function()
			local s = `{t.PlaybackState.Name} {if v.Value == 0 then "0" elseif v.Value == 1 then "1" else "between"}`
			if l[#l] ~= s and (t.PlaybackState ~= Enum.PlaybackState.Playing or string.find(s, "between")) then table.insert(l, s) end
		end)
		t:Play(); t.Completed:Wait(); on:Disconnect()
		return table.concat(l, ", "), v.Value
	end)
end
-- A name that Roblox knows from somewhere is no error for `game`, and any other is.
for _, name in { "Transparency", "Raycast", "Red", "Part", "workspace", "x", "name", "AnimationId3", "WatermarkHash", "Lol", "Enum", "Class", "Field", "CompletionItemKind", "Heartbeat", "hello" } do
	ask(`game's {name}`, function() return game:FindService(name :: any) end)
	ask(`game's {name}, wanted`, function() return game:GetService(name :: any) end)
end
-- A value's methods asked wrongly: with nothing, with another kind in each place, and as a function of something else.
for kind, own in { Vector3 = V(1, 2, 3), Vector2 = Vector2.new(1, 2), CFrame = C(1, 2, 3) } :: { [string]: any } do
	for _, m in if kind == "CFrame"
		then { "Inverse", "Lerp", "Orthonormalize", "ToWorldSpace", "ToObjectSpace", "PointToWorldSpace", "PointToObjectSpace", "VectorToWorldSpace", "VectorToObjectSpace", "GetComponents", "ToEulerAngles", "ToEulerAnglesXYZ", "ToEulerAnglesYXZ", "ToOrientation", "ToAxisAngle", "FuzzyEq", "AngleBetween" }
		else { "Abs", "Ceil", "Floor", "Sign", "Dot", "Cross", "Lerp", "Min", "Max", "Angle", "FuzzyEq" } do
		local f = own[m]
		for name, call in {
			["of nothing"] = function() return f() end, ["of nil"] = function() return f(nil) end, ["of a number"] = function() return f(5) end, ["of a text"] = function() return f("x") end,
			["of a part"] = function() return f(workspace, own) end, ["with nothing"] = function() return own[m](own) end, ["with nil"] = function() return own[m](own, nil) end,
			["with a number"] = function() return own[m](own, 5) end, ["with a text"] = function() return own[m](own, "x") end, ["with a table"] = function() return own[m](own, {}) end,
			["with itself, then nil"] = function() return own[m](own, own, nil) end, ["with itself, then a text"] = function() return own[m](own, own, "x") end,
			["with itself, then a table"] = function() return own[m](own, own, {}) end, ["with too much"] = function() return own[m](own, own, 0.5, 1, 2) end,
		} do
			ask(`{kind}'s {m} {name}`, call)
		end
	end
	for op, f in { add = function(a, b) return a + b end, sub = function(a, b) return a - b end, mul = function(a, b) return a * b end, div = function(a, b) return a / b end, idiv = function(a, b) return a // b end, mod = function(a, b) return a % b end, pow = function(a, b) return a ^ b end, less = function(a, b) return a < b end, concat = function(a, b) return a .. b end } :: { [string]: any } do
		for name, v in { ["nothing"] = nil :: any, ["a part"] = workspace, ["a UDim"] = UDim.new(1, 2), ["a UDim2"] = UDim2.new(1, 2, 3, 4), ["a color"] = Color3.new(1, 0, 0), ["a table"] = {}, ["a text"] = "x", ["a number's text"] = "2", ["yes"] = true } :: { [string]: any } do
			ask(`{kind} {op} {name}`, function() return f(own, v) end)
			ask(`{name} {op} {kind}`, function() return f(v, own) end)
		end
		ask(`{kind} {op} nil`, function() return f(own, nil) end)
		ask(`nil {op} {kind}`, function() return f(nil, own) end)
	end
	ask(`{kind}'s minus`, function() return -own end)
	ask(`{kind}'s length`, function() return #own end)
	ask(`{kind} called`, function() return own() end)
end
-- Called as `value:method()`, where Roblox leaves the method's name out.
do
	local c, v, w = CFrame.new(1, 2, 3) :: any, Vector3.new(1, 2, 3) :: any, Vector2.new(1, 2) :: any
	for _, bad in { { "nil" }, { "number", 5 }, { "vector", v }, { "frame", c }, { "text", "x" } } do
		local n, b = bad[1], bad[2]
		ask(`called on a value: ToWorldSpace {n}`, function() return c:ToWorldSpace(b) end)
		ask(`called on a value: ToObjectSpace {n}`, function() return c:ToObjectSpace(b) end)
		ask(`called on a value: PointToWorldSpace {n}`, function() return c:PointToWorldSpace(b) end)
		ask(`called on a value: PointToObjectSpace {n}`, function() return c:PointToObjectSpace(b) end)
		ask(`called on a value: VectorToWorldSpace {n}`, function() return c:VectorToWorldSpace(b) end)
		ask(`called on a value: VectorToObjectSpace {n}`, function() return c:VectorToObjectSpace(b) end)
		ask(`called on a value: FuzzyEq {n}`, function() return c:FuzzyEq(b) end)
		ask(`called on a value: FuzzyEq eps {n}`, function() return c:FuzzyEq(c, b) end)
		ask(`called on a value: AngleBetween {n}`, function() return c:AngleBetween(b) end)
		ask(`called on a value: Lerp {n}`, function() return c:Lerp(b, 1) end)
		ask(`called on a value: Dot {n}`, function() return v:Dot(b) end)
		ask(`called on a value: Angle {n}`, function() return v:Angle(b) end)
		ask(`called on a value: Lerp3 {n}`, function() return v:Lerp(b, 1) end)
		ask(`called on a value: Lerp3 t {n}`, function() return v:Lerp(v, b) end)
		ask(`called on a value: Max {n}`, function() return v:Max(b) end)
		ask(`called on a value: Fuzzy3 {n}`, function() return v:FuzzyEq(b) end)
		ask(`called on a value: Fuzzy2 {n}`, function() return w:FuzzyEq(b) end)
		ask(`called on a value: Dot2 {n}`, function() return w:Dot(b) end)
		ask(`called on a value: Max2 {n}`, function() return w:Max(b) end)
	end
	ask("called on a value: ToWorldSpace none", function() return c:ToWorldSpace() end)
	ask("called on a value: PointToWorldSpace none", function() return c:PointToWorldSpace() end)
	ask("called on a value: number text", function() return v:Lerp(v, "0.5") end)
	ask("called on a value: number text 2", function() return w:FuzzyEq(w, "0.05") end)
	ask("called on a value: number text 3", function() return c:FuzzyEq(c, "0.05") end)
	ask("called on a value: number text 4", function() return w:Lerp(w, "0.05") end)
end
-- The BrickColor nearest to a colour halfway between two of them, by itself and as a part's.
for _, first in { 0, 7, 31, 64, 90, 120 } do
	ask(`BrickColors between {first} and the later ones`, function()
		local own, parts, p, a = {}, {}, Instance.new("Part"), BrickColor.palette(first).Color
		for second = first + 1, 127 do
			local b = BrickColor.palette(second).Color
			local middle = Color3.new((a.R + b.R) / 2, (a.G + b.G) / 2, (a.B + b.B) / 2)
			p.Color = middle
			table.insert(own, tostring(BrickColor.new(middle).Number)); table.insert(parts, tostring(p.BrickColor.Number))
		end
		return table.concat(own, " "), table.concat(parts, " ")
	end)
end
ask("BrickColors of colours by dice", function()
	local dice, out, p = Random.new(7), {}, Instance.new("Part")
	for _ = 1, 150 do
		p.Color = Color3.new(dice:NextNumber(), dice:NextNumber(), dice:NextNumber())
		table.insert(out, `{p.BrickColor.Number} {BrickColor.new(p.Color).Number}`)
	end
	return table.concat(out, ",")
end)
