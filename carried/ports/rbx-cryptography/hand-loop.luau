-- Careful hand-written Luau of sha256.rivet's loop form, for the bench only: the same 64 rounds as a loop, the schedule,
-- the constants and the state in buffers, typed parameters, no checks (none can fire: every index is fixed).
-- It says how much of the Rivet's gap is the loop form itself and how much is the Rivet's lists and checks.
--!optimize 2
local K = buffer.create(256)
for i, k in { 0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5, 0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174, 0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da, 0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967, 0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85, 0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070, 0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3, 0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2 } do
	buffer.writeu32(K, (i - 1) * 4, k)
end
local W = buffer.create(256)
local STATE = buffer.create(32)
local IV_256 = { 0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19 }
local IV_224 = { 0xc1059ed8, 0x367cd507, 0x3070dd17, 0xf70e5939, 0xffc00b31, 0x68581511, 0x64f98fa7, 0xbefa4fa4 }

local function compress(blocks: buffer, from: number, upTo: number, state: buffer)
	local w, k = W, K
	for at = from, upTo - 1, 64 do
		for t = 0, 60, 4 do
			buffer.writeu32(w, t, bit32.byteswap(buffer.readu32(blocks, at + t)))
		end
		for t = 64, 252, 4 do
			local x = buffer.readu32(w, t - 60)
			local y = buffer.readu32(w, t - 8)
			local s0 = bit32.bxor(bit32.rrotate(x, 7), bit32.rrotate(x, 18), bit32.rshift(x, 3))
			local s1 = bit32.bxor(bit32.rrotate(y, 17), bit32.rrotate(y, 19), bit32.rshift(y, 10))
			buffer.writeu32(w, t, buffer.readu32(w, t - 64) + s0 + buffer.readu32(w, t - 28) + s1)
		end
		local a, b, c, d = buffer.readu32(state, 0), buffer.readu32(state, 4), buffer.readu32(state, 8), buffer.readu32(state, 12)
		local e, f, g, h = buffer.readu32(state, 16), buffer.readu32(state, 20), buffer.readu32(state, 24), buffer.readu32(state, 28)
		for t = 0, 252, 4 do
			local s1 = bit32.bxor(bit32.rrotate(e, 6), bit32.rrotate(e, 11), bit32.rrotate(e, 25))
			local choose = bit32.bxor(bit32.band(e, f), bit32.band(bit32.bnot(e), g))
			local t1 = h + s1 + choose + buffer.readu32(k, t) + buffer.readu32(w, t)
			local s0 = bit32.bxor(bit32.rrotate(a, 2), bit32.rrotate(a, 13), bit32.rrotate(a, 22))
			local majority = bit32.bxor(bit32.band(a, b), bit32.band(a, c), bit32.band(b, c))
			h, g, f, e = g, f, e, bit32.bor(d + t1, 0)
			d, c, b, a = c, b, a, bit32.bor(t1 + s0 + majority, 0)
		end
		buffer.writeu32(state, 0, buffer.readu32(state, 0) + a)
		buffer.writeu32(state, 4, buffer.readu32(state, 4) + b)
		buffer.writeu32(state, 8, buffer.readu32(state, 8) + c)
		buffer.writeu32(state, 12, buffer.readu32(state, 12) + d)
		buffer.writeu32(state, 16, buffer.readu32(state, 16) + e)
		buffer.writeu32(state, 20, buffer.readu32(state, 20) + f)
		buffer.writeu32(state, 24, buffer.readu32(state, 24) + g)
		buffer.writeu32(state, 28, buffer.readu32(state, 28) + h)
	end
end

local tail = buffer.create(128)

local function digest(message: buffer, iv: { number }, outputBytes: number): buffer
	local state = STATE
	for i = 1, 8 do
		buffer.writeu32(state, (i - 1) * 4, iv[i])
	end
	local length = buffer.len(message)
	local rest = length % 64
	local full = length - rest
	compress(message, 0, full, state)
	buffer.fill(tail, 0, 0)
	buffer.copy(tail, 0, message, full, rest)
	buffer.writeu8(tail, rest, 0x80)
	local padded = if rest < 56 then 64 else 128
	local bits = length * 8
	buffer.writeu32(tail, padded - 8, bit32.byteswap(bits // 0x100000000))
	buffer.writeu32(tail, padded - 4, bit32.byteswap(bits % 0x100000000))
	compress(tail, 0, padded, state)
	local out = buffer.create(outputBytes)
	for i = 0, outputBytes - 4, 4 do
		buffer.writeu32(out, i, bit32.byteswap(buffer.readu32(state, i)))
	end
	return out
end

local function sha256(message: buffer): buffer
	return digest(message, IV_256, 32)
end

local function sha224(message: buffer): buffer
	return digest(message, IV_224, 28)
end
