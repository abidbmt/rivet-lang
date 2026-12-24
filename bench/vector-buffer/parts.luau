--!optimize 2
local N = 100000
local out = buffer.create(N * 16)
for k = 0, N - 1 do
	buffer.writeu16(out, k * 16, k % 65536)
	buffer.writevectorf32x3(out, k * 16 + 2, vector.create((k * 37 % 1000 - 500) * 0.25, k % 50 * 0.5, (k * 91 % 1000 - 500) * 0.25))
end
local forms = {
	{ "three calls into locals", function()
		local spot = 0
		for at = 0, (N - 1) * 16, 16 do
			local id = buffer.readu16(out, at)
			local x = buffer.readf32(out, at + 2)
			local y = buffer.readf32(out, at + 6)
			local z = buffer.readf32(out, at + 10)
			spot += id + math.floor(x * 4) + math.floor(y * 4) + math.floor(z * 4)
		end
		return spot
	end },
	{ "one call, parts where read", function()
		local spot = 0
		for at = 0, (N - 1) * 16, 16 do
			local id = buffer.readu16(out, at)
			local p = buffer.readvectorf32x3(out, at + 2)
			spot += id + math.floor(p.X * 4) + math.floor(p.Y * 4) + math.floor(p.Z * 4)
		end
		return spot
	end },
	{ "one call, parts into locals", function()
		local spot = 0
		for at = 0, (N - 1) * 16, 16 do
			local id = buffer.readu16(out, at)
			local p = buffer.readvectorf32x3(out, at + 2)
			local x, y, z = p.X, p.Y, p.Z
			spot += id + math.floor(x * 4) + math.floor(y * 4) + math.floor(z * 4)
		end
		return spot
	end },
	{ "three calls, two parts read", function()
		local spot = 0
		for at = 0, (N - 1) * 16, 16 do
			local x = buffer.readf32(out, at + 2)
			local z = buffer.readf32(out, at + 10)
			spot += math.floor(x * 4) + math.floor(z * 4)
		end
		return spot
	end },
	{ "one call, two parts read", function()
		local spot = 0
		for at = 0, (N - 1) * 16, 16 do
			local p = buffer.readvectorf32x3(out, at + 2)
			spot += math.floor(p.X * 4) + math.floor(p.Z * 4)
		end
		return spot
	end },
}
local times = {}
for i in forms do times[i] = {} end
local check = {}
for _ = 1, 9 do
	for i, form in forms do
		check[i] = form[2]()
		local started = os.clock()
		for _ = 1, 5 do form[2]() end
		table.insert(times[i], (os.clock() - started) / 5 / N * 1e9)
	end
end
for i, form in forms do
	table.sort(times[i])
	print(string.format("%-36s %6.2f ns  (%d)", form[1], times[i][5], check[i]))
end
print(if version then `Roblox {version()}` else "off Roblox")
