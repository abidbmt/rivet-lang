--!optimize 2
-- Vector3's methods against their twins in Luau's vector library, on Roblox: the same result for
-- every pair of values tried (zero, NaN, infinities and huge and tiny values among them), and the
-- middle of nine timings of each. Run with `python3 tools/roblox-run.py bench/vector-twins/check.luau`.
local values = { 0, -0, 1, -1, 0.5, -2.25, 1e-30, 1e30, 3.4e38, 1 / 0, -1 / 0, 0 / 0, 123.456, -7.125 }
local vs = {}
for _, x in values do
	for _, y in { 0, 1, -3.5, 0 / 0, 1e20 } do
		for _, z in { 0, -1, 2.75, 1 / 0 } do
			table.insert(vs, Vector3.new(x, y, z))
		end
	end
end
local function same(a, b)
	if typeof(a) == "number" then
		return a == b or (a ~= a and b ~= b)
	end
	for _, axis in { "X", "Y", "Z" } do
		local p, q = a[axis], b[axis]
		if not (p == q or (p ~= p and q ~= q)) then
			return false
		end
	end
	return true
end
local twins = {
	{ "Abs", function(a, _) return a:Abs() end, function(a, _) return vector.abs(a) end },
	{ "Ceil", function(a, _) return a:Ceil() end, function(a, _) return vector.ceil(a) end },
	{ "Floor", function(a, _) return a:Floor() end, function(a, _) return vector.floor(a) end },
	{ "Sign", function(a, _) return a:Sign() end, function(a, _) return vector.sign(a) end },
	{ "Cross", function(a, b) return a:Cross(b) end, function(a, b) return vector.cross(a, b) end },
	{ "Dot", function(a, b) return a:Dot(b) end, function(a, b) return vector.dot(a, b) end },
	{ "Angle", function(a, b) return a:Angle(b) end, function(a, b) return vector.angle(a, b) end },
	{ "Angle axis", function(a, b) return a:Angle(b, Vector3.yAxis) end, function(a, b) return vector.angle(a, b, Vector3.yAxis) end },
	{ "Lerp", function(a, b) return a:Lerp(b, 0.3) end, function(a, b) return vector.lerp(a, b, 0.3) end },
	{ "Lerp 1", function(a, b) return a:Lerp(b, 1) end, function(a, b) return vector.lerp(a, b, 1) end },
	{ "Max", function(a, b) return a:Max(b) end, function(a, b) return vector.max(a, b) end },
	{ "Min", function(a, b) return a:Min(b) end, function(a, b) return vector.min(a, b) end },
}
for _, twin in twins do
	local name, method, lib = twin[1], twin[2], twin[3]
	local differ, first = 0, nil
	for _, a in vs do
		for _, b in vs do
			local ok1, r1 = pcall(method, a, b)
			local ok2, r2 = pcall(lib, a, b)
			if ok1 ~= ok2 or (ok1 and not same(r1, r2)) then
				differ += 1
				first = first or `{a} {b}: {r1} vs {r2}`
			end
		end
	end
	local times = { {}, {} }
	local a, b = Vector3.new(1.5, -2, 3), Vector3.new(-0.25, 4, 2)
	for _ = 1, 9 do
		for k, f in { method, lib } do
			local t = os.clock()
			for _ = 1, 200000 do
				f(a, b)
			end
			table.insert(times[k], (os.clock() - t) / 200000 * 1e9)
		end
	end
	table.sort(times[1])
	table.sort(times[2])
	print(`{name}: {differ} of {#vs * #vs} pairs differ{if first then " (" .. first .. ")" else ""}; method {math.floor(times[1][5])} ns, vector {math.floor(times[2][5])} ns`)
end
print(`Roblox {version()}`)
