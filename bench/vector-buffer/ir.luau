--!optimize 2
local function a(out: buffer, at: number)
	local x = buffer.readf32(out, at + 2)
	local y = buffer.readf32(out, at + 6)
	local z = buffer.readf32(out, at + 10)
	return x + y + z
end
local function b(out: buffer, at: number)
	local p = buffer.readvectorf32x3(out, at + 2)
	local x, y, z = p.X, p.Y, p.Z
	return x + y + z
end
local function c(out: buffer, at: number, x: number, y: number, z: number)
	buffer.writef32(out, at, x)
	buffer.writef32(out, at + 4, y)
	buffer.writef32(out, at + 8, z)
end
local function d(out: buffer, at: number, x: number, y: number, z: number)
	buffer.writevectorf32x3(out, at, vector.create(x, y, z))
end
return a, b, c, d
