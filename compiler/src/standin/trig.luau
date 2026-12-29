--!optimize 2
--!nolint
-- The C library's functions of 32-bit floats, which Roblox's CFrames go
-- through (`tests/standin/math.luau`): now and then they round the last digit
-- the other way than Luau's in 64 bits do. Written after sinf and cosf of
-- ARM's optimized-routines (MIT) and atanf, atan2f, asinf and acosf of Sun's
-- fdlibm (free to use), as glibc has them; 20,000 values of each agree.
local function f32(n: number): number
	return vector.create(n, 0, 0).x
end

local function sinf_poly(x: number, x2: number, cosine: boolean): number
	if cosine then
		local x4 = x2 * x2
		local c2 = -0.001388676379437604 + x2 * 2.4390450703564542e-05
		local c1 = 1 + x2 * -0.49999999725108224
		return c1 + x4 * 0.041666623324344516 + x4 * x2 * c2
	end
	local x3 = x * x2
	local s1 = 0.008332178146138854 + x2 * -0.00019517298981385725
	return x + x3 * -0.16666654943701084 + x3 * x2 * s1
end
local function sincosf(x: number, cosine: boolean): number
	x = f32(x)
	if x ~= x or math.abs(x) >= 120 then
		return f32(if cosine then math.cos(x) else math.sin(x))
	elseif math.abs(x) < math.pi / 4 then
		if not cosine and math.abs(x) < 2 ^ -12 then
			return x
		end
		return f32(sinf_poly(x, x * x, cosine))
	end
	local n = math.floor(x * (2 / math.pi) + 0.5)
	x -= n * 1.5707963267948966
	if cosine then
		n += 1
	end
	local v = sinf_poly(x, x * x, n % 2 == 1)
	return f32(if n % 4 >= 2 then -v else v)
end
local function sinf(x: number): number
	return sincosf(x, false)
end
local function cosf(x: number): number
	return sincosf(x, true)
end
local function sum(a: number, b: number): number
	return f32(a + b)
end
local function times(a: number, b: number): number
	return f32(a * b)
end
-- `c[1] + x * (c[2] + x * ...)`, in 32 bits.
local function poly(x: number, c: { number }): number
	local v = f32(c[#c])
	for i = #c - 1, 1, -1 do
		v = sum(f32(c[i]), times(x, v))
	end
	return v
end
local ATAN = {
	{ 0, 0 },
	{ 0.46364760399, 5.0121582440e-09 },
	{ 0.78539812565, 3.7748947079e-08 },
	{ 0.98279368877, 3.4473217170e-08 },
	{ 1.5707962513, 7.5497894159e-08 },
}
local ATAN_EVEN = { 0.33333334327, 0.14285714924, 0.090908870101, 0.066610731184, 0.049768779427, 0.016285819933 }
local ATAN_ODD = { -0.20000000298, -0.11111110449, -0.076918758452, -0.058335702866, -0.036531571299 }
local function atanf(x: number): number
	x = f32(x)
	local far = math.abs(x)
	if x ~= x then
		return x
	elseif far >= 2 ^ 34 then
		return if x > 0 then f32(math.pi / 2) else -f32(math.pi / 2)
	elseif far < 2 ^ -29 then
		return x
	end
	local part = nil
	local v = x
	if far >= 0.4375 then
		if far < 0.6875 then
			part, v = ATAN[2], f32(sum(times(2, far), -1) / sum(2, far))
		elseif far < 1.1875 then
			part, v = ATAN[3], f32(sum(far, -1) / sum(far, 1))
		elseif far < 2.4375 then
			part, v = ATAN[4], f32(sum(far, -1.5) / sum(1, times(1.5, far)))
		else
			part, v = ATAN[5], f32(-1 / far)
		end
	end
	local z = times(v, v)
	local w = times(z, z)
	local s1 = times(z, poly(w, ATAN_EVEN))
	local s2 = times(w, poly(w, ATAN_ODD))
	if part == nil then
		return sum(v, -times(v, sum(s1, s2)))
	end
	local r = sum(f32(part[1]), -sum(sum(times(v, sum(s1, s2)), -f32(part[2])), -v))
	return if x < 0 then -r else r
end
local function atan2f(y: number, x: number): number
	y, x = f32(y), f32(x)
	if x ~= x or y ~= y then
		return 0 / 0
	elseif y == 0 then
		-- Without telling 0 from -0 but for the side it is on.
		return if x < 0 or 1 / x < 0 then (if 1 / y < 0 then -1 else 1) * f32(math.pi) else y
	elseif x == 0 or math.abs(y / x) > 2 ^ 60 then
		return if y > 0 then f32(math.pi / 2) else -f32(math.pi / 2)
	end
	local z = if x < 0 and math.abs(y / x) < 2 ^ -60 then 0 else atanf(math.abs(f32(y / x)))
	if x > 0 then
		return if y > 0 then z else -z
	end
	-- Pi's own tail, past 32 bits.
	z = sum(z, 8.7422776573e-08)
	return if y > 0 then sum(f32(math.pi), -z) else sum(z, -f32(math.pi))
end
-- A float without its last 12 bits.
local scratch = buffer.create(4)
local function cut(x: number): number
	buffer.writef32(scratch, 0, x)
	buffer.writeu32(scratch, 0, bit32.band(buffer.readu32(scratch, 0), 0xfffff000))
	return buffer.readf32(scratch, 0)
end
local ASIN = { 0.1666675248, 0.07495297643, 0.04547037598, 0.02417951451, 0.0421663088 }
local function asinf(x: number): number
	x = f32(x)
	local far = math.abs(x)
	if far >= 1 then
		return if far == 1 then x * f32(math.pi / 2) else 0 / 0
	elseif far < 0.5 then
		if far < 2 ^ -27 then
			return x
		end
		local t = times(x, x)
		return sum(x, times(x, times(t, poly(t, ASIN))))
	end
	local HIGH, LOW, QUARTER = 1.57079637050628662109375, -4.37113900018624283e-8, 0.785398185253143310546875
	local t = times(sum(1, -far), 0.5)
	local p = times(t, poly(t, ASIN))
	local s = f32(math.sqrt(t))
	if far >= 0.975 then
		t = sum(HIGH, -sum(times(2, sum(s, times(s, p))), -f32(LOW)))
	else
		local w = f32(cut(s))
		local c = f32(sum(t, -times(w, w)) / sum(s, w))
		local r = p
		p = sum(times(times(2, s), r), -sum(f32(LOW), -times(2, c)))
		local q = sum(QUARTER, -times(2, w))
		t = sum(QUARTER, -sum(p, -q))
	end
	return if x > 0 then t else -t
end
local ACOS_TOP = { 0.16666667163, -0.32556581497, 0.20121252537, -0.040055535734, 0.00079153501429, 0.000034793309169 }
local ACOS_LOW = { 1, -2.4033949375, 2.0209457874, -0.68828397989, 0.077038154006 }
local function acosf(x: number): number
	x = f32(x)
	local far = math.abs(x)
	local HIGH, LOW = 1.5707962513, 7.5497894159e-08
	if far >= 1 then
		return if x == 1 then 0 elseif x == -1 then f32(math.pi) else 0 / 0
	elseif far < 0.5 then
		if far <= 2 ^ -26 then
			return sum(HIGH, LOW)
		end
		local z = times(x, x)
		local r = f32(times(z, poly(z, ACOS_TOP)) / poly(z, ACOS_LOW))
		return sum(f32(HIGH), -sum(x, -sum(f32(LOW), -times(x, r))))
	end
	local z = times(sum(1, -far), 0.5)
	local r = f32(times(z, poly(z, ACOS_TOP)) / poly(z, ACOS_LOW))
	local s = f32(math.sqrt(z))
	if x < 0 then
		local w = sum(times(r, s), -f32(LOW))
		return sum(f32(3.1415925026), -times(2, sum(s, w)))
	end
	local d = f32(cut(s))
	local c = f32(sum(z, -times(d, d)) / sum(s, d))
	return times(2, sum(d, sum(times(r, s), c)))
end

-- Luau's own `vector.dot` and `vector.cross` round once or twice as the C
-- compiler that built it liked; Roblox's round each step.
local function dot(a: vector, b: vector): number
	local p = a * b
	return f32(f32(p.x + p.y) + p.z)
end
local function cross(a: vector, b: vector): vector
	return vector.create(a.y, a.z, a.x) * vector.create(b.z, b.x, b.y) - vector.create(a.z, a.x, a.y) * vector.create(b.y, b.z, b.x)
end

return {
	dot = dot, cross = cross, sinf = sinf, cosf = cosf, atan2f = atan2f, asinf = asinf, acosf = acosf, sum = sum, times = times,
}
