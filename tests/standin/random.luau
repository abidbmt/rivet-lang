-- What Random gives on Roblox for a seed, asked of Rivet's stand-in server and a real one:
-- `python3 tests/standin/check.py` runs it on both.
local out = {}
local function show(v)
	if type(v) == "number" then
		return string.format("%.17g", v)
	elseif typeof(v) == "Vector3" then
		return string.format("%.9g %.9g %.9g", v.X, v.Y, v.Z)
	elseif type(v) == "table" then
		return table.concat(v, " ")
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
local function many(n, f)
	local t = {}
	for i = 1, n do
		t[i] = show(f(i))
	end
	return t
end

for _, seed in { 0, 1, 2, 3, 7, -1, -5, 0.5, 1.5, 1.9, -0.5, -1.5, 123456789, 2147483647, 4294967295, 4294967296, 4294967297, -4294967296, -4294967297, 1e12, 1e15, 9007199254740991, -9007199254740991 } do
	ask(`seed {string.format("%.17g", seed)}`, function()
		local r = Random.new(seed)
		return many(6, function() return r:NextNumber() end)
	end)
end
for _, of in { { 0, 1 }, { 2, 5 }, { -1, 1 }, { 5, 2 }, { 0.1, 0.3 }, { -1000, 1e6 }, { 3, 3 }, { 1e-9, 1e9 }, { -math.pi, math.pi } } do
	ask(`number {show(of[1])} {show(of[2])}`, function()
		local r = Random.new(42)
		return many(8, function() return r:NextNumber(of[1], of[2]) end)
	end)
end
for _, of in { { 1, 1 }, { 1, 2 }, { 1, 6 }, { 0, 100 }, { -5, 5 }, { 1, 1000000 }, { 1, 100000007 }, { -2147483648, 2147483646 }, { 0, 4294967293 }, { 0, 4294967294 }, { 0, 4294967295 }, { 1, 1e10 }, { -1e15, 1e15 }, { 1.5, 6.5 }, { -1.5, 1.5 }, { 6, 1 } } do
	ask(`integer {show(of[1])} {show(of[2])}`, function()
		local r = Random.new(42)
		local t = many(12, function() return r:NextInteger(of[1], of[2]) end)
		return t, r:NextNumber()
	end)
end
ask("unit vectors", function()
	local r = Random.new(42)
	return many(12, function() return r:NextUnitVector() end), r:NextNumber()
end)
ask("shuffle", function()
	local r = Random.new(42)
	local t = many(20, function(i) return i end)
	r:Shuffle(t)
	return t, r:NextNumber()
end)
ask("clone", function()
	local r = Random.new(42)
	r:NextNumber()
	local c = r:Clone()
	return r:NextNumber(), c:NextNumber(), c:NextNumber(), r:NextNumber()
end)
ask("one for all", function()
	local r = Random.new(42)
	return r:NextInteger(1, 6), r:NextNumber(), r:NextNumber(1, 2), r:NextUnitVector(), r:NextInteger(1, 1e6)
end)
ask("tostring", function() return typeof(Random.new(1)), tostring(Random.new(1)) end)
print(table.concat(out, "\n"))
