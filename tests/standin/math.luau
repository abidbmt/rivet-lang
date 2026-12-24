-- The math of CFrame, Vector3 and Vector2, asked digit by digit of Rivet's
-- stand-in server and of a real one (`python3 tests/standin/check.py`): each
-- line is a call on made-up values and what it gives, to the last digit of
-- the 32-bit floats Roblox keeps them in.
local out = {}
local function f(n: any): string
	if type(n) ~= "number" then
		return tostring(n)
	elseif n ~= n then
		return "nan"
	elseif math.abs(n) == math.huge then
		return if n > 0 then "inf" else "-inf"
	end
	-- Without telling -0 from 0, which no game can see but by dividing.
	return string.format("%.9g", n + 0)
end
local function shown(v: any): string
	if typeof(v) == "CFrame" then
		local t = { v:GetComponents() }
		for i, x in t do
			t[i] = f(x)
		end
		return table.concat(t, " ")
	elseif typeof(v) == "Vector3" then
		return `{f(v.X)} {f(v.Y)} {f(v.Z)}`
	elseif typeof(v) == "Vector2" then
		return `{f(v.X)} {f(v.Y)}`
	end
	return f(v)
end
local function ask(name: string, g: () -> ...any)
	local t = table.pack(pcall(g))
	if not t[1] then
		table.insert(out, `{name} = stops: {tostring(t[2])}`)
		return
	end
	local parts = {}
	for i = 2, t.n do
		table.insert(parts, shown(t[i]))
	end
	table.insert(out, `{name} = {table.concat(parts, " | ")}`)
end

-- Made-up numbers, the same on both: only whole numbers and square roots.
local seed = 12345
local function dice(): number
	seed = (seed * 48271) % 2147483647
	return seed / 2147483647
end
local function about(most: number): number
	return (dice() * 2 - 1) * most
end
local function some_vector(most: number): Vector3
	return Vector3.new(about(most), about(most), about(most))
end
local function some_cframe(): CFrame
	local x, y, z, w = about(1), about(1), about(1), about(1)
	local m = math.sqrt(x * x + y * y + z * z + w * w)
	x, y, z, w = x / m, y / m, z / m, w / m
	return CFrame.new(
		about(50), about(50), about(50),
		1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w),
		2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w),
		2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)
	)
end

local ORDERS = { "XYZ", "XZY", "YZX", "YXZ", "ZXY", "ZYX" }

for n = 1, 24 do
	local a, b = some_cframe(), some_cframe()
	local u, v, w = some_vector(10), some_vector(10), some_vector(1)
	local x, y, z, t = about(3), about(3), about(3), dice()
	local order = Enum.RotationOrder[ORDERS[n % 6 + 1]]
	local p, q = Vector2.new(about(9), about(9)), Vector2.new(about(9), about(9))
	-- What an f32 matrix a little off a rotation holds.
	local bent = CFrame.new(
		1, 2, 3,
		1 + about(0.2), about(0.2), about(0.2),
		about(0.2), 1 + about(0.2), about(0.2),
		about(0.2), about(0.2), 1 + about(0.2)
	)

	ask(`{n} lookAt`, function() return CFrame.lookAt(u, v) end)
	ask(`{n} lookAt up`, function() return CFrame.lookAt(u, v, w) end)
	ask(`{n} lookAlong`, function() return CFrame.lookAlong(u, v) end)
	ask(`{n} lookAlong up`, function() return CFrame.lookAlong(u, w, v) end)
	ask(`{n} new at`, function() return CFrame.new(u, v) end)
	ask(`{n} new quaternion`, function() return CFrame.new(1, 2, 3, x, y, z, t) end)
	ask(`{n} Angles`, function() return CFrame.Angles(x, y, z) end)
	ask(`{n} fromOrientation`, function() return CFrame.fromOrientation(x, y, z) end)
	ask(`{n} fromEulerAngles {order.Name}`, function() return CFrame.fromEulerAngles(x, y, z, order) end)
	ask(`{n} fromAxisAngle`, function() return CFrame.fromAxisAngle(u, x) end)
	ask(`{n} fromMatrix`, function() return CFrame.fromMatrix(u, v, w) end)
	ask(`{n} fromMatrix three`, function() return CFrame.fromMatrix(u, a.XVector, a.YVector, a.ZVector) end)
	ask(`{n} fromRotationBetweenVectors`, function() return CFrame.fromRotationBetweenVectors(u, v) end)
	ask(`{n} times`, function() return a * b end)
	ask(`{n} times vector`, function() return a * u end)
	ask(`{n} Inverse`, function() return a:Inverse() end)
	ask(`{n} Inverse bent`, function() return bent:Inverse() end)
	ask(`{n} Lerp`, function() return a:Lerp(b, t) end)
	ask(`{n} Orthonormalize`, function() return a:Orthonormalize() end)
	ask(`{n} Orthonormalize bent`, function() return bent:Orthonormalize() end)
	ask(`{n} ToObjectSpace`, function() return a:ToObjectSpace(b) end)
	ask(`{n} PointToObjectSpace`, function() return a:PointToObjectSpace(u) end)
	ask(`{n} VectorToObjectSpace`, function() return a:VectorToObjectSpace(u) end)
	ask(`{n} VectorToWorldSpace`, function() return a:VectorToWorldSpace(u) end)
	ask(`{n} ToOrientation`, function() return a:ToOrientation() end)
	ask(`{n} ToEulerAnglesXYZ`, function() return a:ToEulerAnglesXYZ() end)
	ask(`{n} ToEulerAngles {order.Name}`, function() return a:ToEulerAngles(order) end)
	ask(`{n} ToAxisAngle`, function() return a:ToAxisAngle() end)
	ask(`{n} AngleBetween`, function() return a:AngleBetween(b) end)
	ask(`{n} FuzzyEq`, function()
		local near = a + Vector3.new(0.00001, 0, 0)
		return a:FuzzyEq(b), a:FuzzyEq(near), a:FuzzyEq(near, 0.001), a:FuzzyEq(CFrame.Angles(0, 0.0001, 0) * a, 0.001)
	end)
	ask(`{n} Vector3 Min Max`, function() return u:Min(v), u:Max(v), u:Min(v, w), u:Max(v, w) end)
	ask(`{n} Vector3 Angle`, function() return u:Angle(v), u:Angle(v, w), u:Angle(v, -w) end)
	ask(`{n} Vector3 Lerp`, function() return u:Lerp(v, t), u:Lerp(v, 0), u:Lerp(v, 1) end)
	ask(`{n} Vector3 Unit`, function() return vector.normalize(u), vector.magnitude(u) end)
	ask(`{n} Vector3 Cross Dot`, function() return u:Cross(v), u:Dot(v) end)
	ask(`{n} Vector2`, function() return p:Min(q), p:Max(q), p:Dot(q), p:Cross(q), p.Unit, p.Magnitude end)
	ask(`{n} Vector2 more`, function() return p:Abs(), p:Ceil(), p:Floor(), p:Sign(), p:Lerp(q, t) end)
	ask(`{n} Vector2 Angle`, function() return p:Angle(q), p:Angle(q, true), p:Angle(q, false) end)
end

-- The edges, where a rule of Roblox's own decides.
local x, y, z, o = Vector3.xAxis, Vector3.yAxis, Vector3.zAxis, Vector3.zero
local nan = Vector3.new(0 / 0, 1, 2)
local turned = CFrame.Angles(0, math.pi, 0)
ask("lookAt itself", function() return CFrame.lookAt(x, x) end)
ask("lookAt straight up", function() return CFrame.lookAt(o, y) end)
ask("lookAt straight down", function() return CFrame.lookAt(o, -y) end)
ask("lookAt nearly up", function() return CFrame.lookAt(o, Vector3.new(0.0001, 1, 0)) end)
ask("lookAt up along", function() return CFrame.lookAt(o, x, x) end)
ask("lookAt up along z", function() return CFrame.lookAt(o, z, z) end)
ask("lookAlong nothing", function() return CFrame.lookAlong(x, o) end)
ask("lookAlong straight up", function() return CFrame.lookAlong(x, y) end)
ask("lookAlong up nothing", function() return CFrame.lookAlong(x, z, o) end)
ask("new at itself", function() return CFrame.new(x, x) end)
ask("new at straight up", function() return CFrame.new(o, y) end)
ask("new at straight down", function() return CFrame.new(o, -y) end)
ask("new quaternion nothing", function() return CFrame.new(1, 2, 3, 0, 0, 0, 0) end)
ask("fromAxisAngle nothing", function() return CFrame.fromAxisAngle(o, 1) end)
ask("between the same", function() return CFrame.fromRotationBetweenVectors(x, x) end)
ask("between opposite x", function() return CFrame.fromRotationBetweenVectors(x, -x) end)
ask("between opposite y", function() return CFrame.fromRotationBetweenVectors(y, -y) end)
ask("between opposite z", function() return CFrame.fromRotationBetweenVectors(z, -z) end)
ask("between opposite", function() return CFrame.fromRotationBetweenVectors(Vector3.new(1, 2, 3), Vector3.new(-1, -2, -3)) end)
ask("between nothing", function() return CFrame.fromRotationBetweenVectors(o, x) end)
ask("Orthonormalize of nothing", function() return CFrame.new(1, 2, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0):Orthonormalize() end)
ask("Orthonormalize scaled", function() return CFrame.new(1, 2, 3, 2, 0, 0, 0, 3, 0, 0, 0, 4):Orthonormalize() end)
ask("Orthonormalize mirrored", function() return CFrame.new(1, 2, 3, 1, 0, 0, 0, 1, 0, 0, 0, -1):Orthonormalize() end)
ask("ToAxisAngle none", function() return CFrame.identity:ToAxisAngle() end)
ask("ToAxisAngle half x", function() return CFrame.new(0, 0, 0, 1, 0, 0, 0, -1, 0, 0, 0, -1):ToAxisAngle() end)
ask("ToAxisAngle half y", function() return CFrame.new(0, 0, 0, -1, 0, 0, 0, 1, 0, 0, 0, -1):ToAxisAngle() end)
ask("ToAxisAngle half z", function() return CFrame.new(0, 0, 0, -1, 0, 0, 0, -1, 0, 0, 0, 1):ToAxisAngle() end)
ask("ToAxisAngle small", function() return CFrame.new(0, 0, 0, 1, -0.0001, 0, 0.0001, 1, 0, 0, 0, 1):ToAxisAngle() end)
ask("Lerp apart", function() return CFrame.identity:Lerp(CFrame.new(4, 0, 0, -1, 0, 0, 0, 1, 0, 0, 0, -1), 0.25) end)
ask("Lerp apart x", function() return CFrame.identity:Lerp(CFrame.new(4, 0, 0, 1, 0, 0, 0, -1, 0, 0, 0, -1), 0.25) end)
ask("Lerp apart z", function() return CFrame.identity:Lerp(CFrame.new(4, 0, 0, -1, 0, 0, 0, -1, 0, 0, 0, 1), 0.25) end)
ask("Lerp nearly apart", function() return CFrame.identity:Lerp(turned, 0.25) end)
ask("Lerp the same", function() return turned:Lerp(turned, 0.3) end)
ask("Lerp past", function() return CFrame.identity:Lerp(CFrame.Angles(0, 1, 0), 1.5), CFrame.identity:Lerp(CFrame.Angles(0, 1, 0), -0.5) end)
ask("Lerp ends", function() return CFrame.identity:Lerp(CFrame.Angles(0.3, 1, 0), 0), CFrame.identity:Lerp(CFrame.Angles(0.3, 1, 0), 1) end)
ask("Euler locked", function()
	local c = CFrame.fromOrientation(math.pi / 2, 0.5, 0.2)
	return c, c:ToOrientation()
end)
ask("Euler XYZ locked", function()
	local c = CFrame.Angles(0.5, math.pi / 2, 0.2)
	return c, c:ToEulerAnglesXYZ()
end)
ask("ToEulerAngles", function() return CFrame.Angles(0.1, 0.2, 0.3):ToEulerAngles() end)
ask("fromEulerAngles", function() return CFrame.fromEulerAngles(0.1, 0.2, 0.3) end)
ask("Vector3 nan", function() return nan:Min(x), x:Min(nan), nan:Max(x), x:Max(nan) end)
ask("Vector3 Min alone", function() return x:Min(), x:Max() end)
ask("Vector3 Angle edges", function() return x:Angle(x), x:Angle(-x), x:Angle(o), x:Angle(y, o) end)
ask("Vector3 FuzzyEq", function()
	return x:FuzzyEq(x + Vector3.new(0.000009, 0, 0)), x:FuzzyEq(x + Vector3.new(0.00002, 0, 0)),
		(x * 1000):FuzzyEq(x * 1000 + Vector3.new(0.005, 0, 0)), (x * 1000):FuzzyEq(x * 1000 + Vector3.new(0.05, 0, 0)),
		x:FuzzyEq(x * 1.05, 0.1), x:FuzzyEq(x * 1.3, 0.1), (x * 1000):FuzzyEq(x * 1050, 0.1), (x * 1000):FuzzyEq(x * 1101, 0.1),
		o:FuzzyEq(x * 0.05, 0.1), o:FuzzyEq(x * 0.2, 0.1), o:FuzzyEq(Vector3.new(0.000009, 0, 0)), nan:FuzzyEq(nan)
end)
ask("Vector2 FuzzyEq", function()
	local e = Vector2.new(1000, 0)
	return e:FuzzyEq(Vector2.new(1000.005, 0)), e:FuzzyEq(Vector2.new(1000.05, 0)), Vector2.one:FuzzyEq(Vector2.one * 1.05, 0.1), Vector2.one:FuzzyEq(Vector2.one * 1.2, 0.1)
end)
ask("FuzzyEq too wide", function() return x:FuzzyEq(y, 1) end)
ask("Vector2 edges", function() return Vector2.zero.Unit, Vector2.xAxis, Vector2.yAxis, Vector2.xAxis:Angle(Vector2.zero), Vector2.one:Min() end)
ask("Vector2 floor", function() return Vector2.new(7, -7) // 2, Vector2.new(7, -7) // Vector2.new(2, 3), 2 * Vector2.one end)
ask("Vector3 of", function() return Vector3.FromNormalId(Enum.NormalId.Front), Vector3.FromAxis(Enum.Axis.Y) end)
ask("components", function() return CFrame.new(1, 2, 3):components() end)
-- Where a rule turns over.
for _, e in { 0.05, 0.03899, 0.037, 0.01 } do
	ask(`Lerp near {e}`, function() return turned:Lerp(turned * CFrame.Angles(e * 0.6, e * 0.8, 0), 0.3) end)
end
for _, e in { 0.145, 0.142 } do
	ask(`new at beside up {e}`, function() return CFrame.new(o, Vector3.new(e, 1, 0)) end)
end
for _, e in { 5e-7, 4e-7 } do
	ask(`lookAlong beside up {e}`, function() return CFrame.lookAlong(o, Vector3.new(e, 1, 0)) end)
end
for _, e in { 0.005, 0.003 } do
	ask(`between nearly opposite {e}`, function() return CFrame.fromRotationBetweenVectors(x, Vector3.new(-1, e, 0)) end)
end
for _, v in { Vector3.new(2, 3, 1), Vector3.new(2, 1, 3), Vector3.new(3, 2, 1), Vector3.new(1, 1, 1), Vector3.new(5, 9, 9), Vector3.new(-3, 2, 1), Vector3.new(9, 1, 10) } do
	ask(`between {v} and back`, function() return CFrame.fromRotationBetweenVectors(v, -v) end)
end
for _, e in { 0.01, 0.0007 } do
	ask(`ToAxisAngle near half {e}`, function() return CFrame.Angles(0.2, math.pi - e, 0.1):ToAxisAngle() end)
end
for _, order in ORDERS do
	ask(`locked {order}`, function()
		local kind = Enum.RotationOrder[order]
		local c = CFrame.fromEulerAngles(math.pi / 2, math.pi / 2, math.pi / 2, kind)
		return c, c:ToEulerAngles(kind)
	end)
end
for i = 1, #out, 20 do
	print(table.concat(out, "\n", i, math.min(i + 19, #out)))
end
