--!optimize 2
-- A Vector3 in a buffer with one call (`buffer.writevectorf32x3`, `readvectorf32x3`) against three
-- f32s, as Rivet's remotes wrote it: the same bytes for every value tried (zero, -0, NaN, the
-- infinities, huge, tiny and subnormal values among them), then the middle of nine timings of each
-- form, the forms taken in turns. Off Roblox: `luau -O2` and `luau --codegen -O2`; on Roblox:
-- `python3 tools/roblox-run.py bench/vector-buffer/check.luau`, and with `--!native` as its first line.
local values = { 0, -0, 1, -1, 0.5, -2.25, 1e-30, 1e-45, 1e30, 3.4e38, 1e39, 1 / 0, -1 / 0, 0 / 0, 123.456, -7.125 }
local vs = {}
for _, x in values do
	for _, y in values do
		for _, z in { 0, -1, 2.75, 1 / 0, 0 / 0, 1e-40 } do
			table.insert(vs, vector.create(x, y, z))
		end
	end
end

local one, three = buffer.create(12), buffer.create(12)
local differ, wrong = 0, 0
for _, v in vs do
	buffer.writevectorf32x3(one, 0, v)
	buffer.writef32(three, 0, v.X)
	buffer.writef32(three, 4, v.Y)
	buffer.writef32(three, 8, v.Z)
	if buffer.tostring(one) ~= buffer.tostring(three) then
		differ += 1
	end
	local a = buffer.readvectorf32x3(three, 0)
	local b = vector.create(buffer.readf32(three, 0), buffer.readf32(three, 4), buffer.readf32(three, 8))
	for _, axis in { "X", "Y", "Z" } do
		local p, q = a[axis], b[axis]
		if not (p == q or (p ~= p and q ~= q)) or (p == 0 and 1 / p ~= 1 / q) then
			wrong += 1
		end
	end
end
print(`{#vs} vectors: {differ} write differently, {wrong} parts read differently`)

local N = 100000
local SIZE = N * 12
local out = buffer.create(SIZE)
local list = table.create(N)
local xs, ys, zs = table.create(N), table.create(N), table.create(N)
for k = 1, N do
	local v = vs[k % #vs + 1]
	local x, y, z = (k * 37 % 1000 - 500) * 0.25, k % 50 * 0.5, (k * 91 % 1000 - 500) * 0.25
	list[k] = vector.create(x, y, z)
	xs[k], ys[k], zs[k] = x, y, z
	local _ = v
end
for k = 0, N - 1 do
	buffer.writevectorf32x3(out, k * 12, list[k + 1])
end

local forms = {
	{
		"write a Vector3, three calls",
		function()
			for k = 1, N do
				local p = list[k]
				local at = k * 12 - 12
				buffer.writef32(out, at, p.X)
				buffer.writef32(out, at + 4, p.Y)
				buffer.writef32(out, at + 8, p.Z)
			end
		end,
	},
	{
		"write a Vector3, one call",
		function()
			for k = 1, N do
				buffer.writevectorf32x3(out, k * 12 - 12, list[k])
			end
		end,
	},
	{
		"write three numbers, three calls",
		function()
			for k = 1, N do
				local at = k * 12 - 12
				buffer.writef32(out, at, xs[k])
				buffer.writef32(out, at + 4, ys[k])
				buffer.writef32(out, at + 8, zs[k])
			end
		end,
	},
	{
		"write three numbers, made and one call",
		function()
			for k = 1, N do
				buffer.writevectorf32x3(out, k * 12 - 12, vector.create(xs[k], ys[k], zs[k]))
			end
		end,
	},
	{
		"read a Vector3, three calls, checked",
		function()
			local bad = 0
			for k = 1, N do
				local at = k * 12 - 12
				local v = vector.create(buffer.readf32(out, at), buffer.readf32(out, at + 4), buffer.readf32(out, at + 8))
				if (v.X + v.Y + v.Z) * 0 ~= 0 then
					bad += 1
				end
				list[k] = v
			end
			return bad
		end,
	},
	{
		"read a Vector3, one call, checked",
		function()
			local bad = 0
			for k = 1, N do
				local v = buffer.readvectorf32x3(out, k * 12 - 12)
				if (v.X + v.Y + v.Z) * 0 ~= 0 then
					bad += 1
				end
				list[k] = v
			end
			return bad
		end,
	},
	{
		"read a Vector3, three calls",
		function()
			for k = 1, N do
				local at = k * 12 - 12
				list[k] = vector.create(buffer.readf32(out, at), buffer.readf32(out, at + 4), buffer.readf32(out, at + 8))
			end
		end,
	},
	{
		"read a Vector3, one call",
		function()
			for k = 1, N do
				list[k] = buffer.readvectorf32x3(out, k * 12 - 12)
			end
		end,
	},
	{
		"read three numbers, three calls, checked",
		function()
			local bad = 0
			for k = 1, N do
				local at = k * 12 - 12
				local x, y, z = buffer.readf32(out, at), buffer.readf32(out, at + 4), buffer.readf32(out, at + 8)
				if (x + y + z) * 0 ~= 0 then
					bad += 1
				end
				xs[k], ys[k], zs[k] = x, y, z
			end
			return bad
		end,
	},
	{
		"read three numbers, one call and parts, checked",
		function()
			local bad = 0
			for k = 1, N do
				local v = buffer.readvectorf32x3(out, k * 12 - 12)
				local x, y, z = v.X, v.Y, v.Z
				if (x + y + z) * 0 ~= 0 then
					bad += 1
				end
				xs[k], ys[k], zs[k] = x, y, z
			end
			return bad
		end,
	},
}

local times = {}
for i in forms do
	times[i] = {}
end
for _ = 1, 9 do
	for i, form in forms do
		form[2]()
		local started = os.clock()
		for _ = 1, 5 do
			form[2]()
		end
		table.insert(times[i], (os.clock() - started) / 5 / N * 1e9)
	end
end
for i, form in forms do
	table.sort(times[i])
	print(string.format("%-48s %6.2f ns", form[1], times[i][5]))
end
print(if version then `Roblox {version()}` else "off Roblox")
