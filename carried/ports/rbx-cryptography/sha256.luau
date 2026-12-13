--!optimize 2
-- D7 A with D8 B: an int step past ±2^52 stops.
local function _rivet_int_stop(r: number, what: string, at: string, ...)
    do local _rivet_m = `past the int's range: {what} gives {r} ({at})`; if not table.isfrozen(_G) then _G._rivet_stopped = _rivet_m end; error(_rivet_m, 0) end
end
-- Errors, R: a list read stops past the end.
local function _rivet_past_end(list: any, i: any, what: string, at: string, ...)
    do local _rivet_m = `past the end: {what} reads place {i} of {#list} ({at})`; if not table.isfrozen(_G) then _G._rivet_stopped = _rivet_m end; error(_rivet_m, 0) end
end

local K = { 0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5, 0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174, 0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da, 0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967, 0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85, 0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070, 0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3, 0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2 }
local IV_256 = { 0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19 }
local IV_224 = { 0xc1059ed8, 0x367cd507, 0x3070dd17, 0xf70e5939, 0xffc00b31, 0x68581511, 0x64f98fa7, 0xbefa4fa4 }

local w = {}
for t = 1, 64 do
    w[t] = 0
end

local function compress(blocks, from: number, upTo: number, state)
    do local w, K = w, K; local _v1 = upTo - from; if _v1 > 4503599627370496 or _v1 < -4503599627370496 then _rivet_int_stop(_v1, "upTo - from", "sha256.rivet:26") end; for block = 0, (_v1) // 64 - 1 do
        local at = from + block * 64
        for t = 1, 16 do
            w[t] = bit32.byteswap(buffer.readu32(blocks, at + (t - 1) * 4))
        end
        for t = 17, 64 do
            local x; do local _v2 = t - 15; x = w[_v2]; if x == nil then _rivet_past_end(w, _v2, "w[t - 15]", "sha256.rivet:32") end end
            local y; do local _v4 = t - 2; y = w[_v4]; if y == nil then _rivet_past_end(w, _v4, "w[t - 2]", "sha256.rivet:33") end end
            local s0 = bit32.bxor(bit32.rrotate(x, 7), bit32.rrotate(x, 18), bit32.rshift(x, 3))
            local s1 = bit32.bxor(bit32.rrotate(y, 17), bit32.rrotate(y, 19), bit32.rshift(y, 10))
            do local _v6 = t - 16; local _v7 = w[_v6]; if _v7 == nil then _rivet_past_end(w, _v6, "w[t - 16]", "sha256.rivet:36") end; local _v10 = _v7 + s0; local _v8 = t - 7; local _v9 = w[_v8]; if _v9 == nil then _rivet_past_end(w, _v8, "w[t - 7]", "sha256.rivet:36") end; w[t] = (_v10 + _v9 + s1) % 0x100000000 end
        end
        local a, b, c, d; do local _v11 = state[1]; if _v11 == nil then _rivet_past_end(state, 1, "state[1]", "sha256.rivet:38") end; local _v12 = state[2]; if _v12 == nil then _rivet_past_end(state, 2, "state[2]", "sha256.rivet:38") end; local _v13 = state[3]; if _v13 == nil then _rivet_past_end(state, 3, "state[3]", "sha256.rivet:38") end; local _v14 = state[4]; if _v14 == nil then _rivet_past_end(state, 4, "state[4]", "sha256.rivet:38") end; a, b, c, d = _v11, _v12, _v13, _v14 end
        local e, f, g, h; do local _v15 = state[5]; if _v15 == nil then _rivet_past_end(state, 5, "state[5]", "sha256.rivet:39") end; local _v16 = state[6]; if _v16 == nil then _rivet_past_end(state, 6, "state[6]", "sha256.rivet:39") end; local _v17 = state[7]; if _v17 == nil then _rivet_past_end(state, 7, "state[7]", "sha256.rivet:39") end; local _v18 = state[8]; if _v18 == nil then _rivet_past_end(state, 8, "state[8]", "sha256.rivet:39") end; e, f, g, h = _v15, _v16, _v17, _v18 end
        for t = 1, 64 do
            local s1 = bit32.bxor(bit32.rrotate(e, 6), bit32.rrotate(e, 11), bit32.rrotate(e, 25))
            local choose = bit32.bxor(bit32.band(e, f), bit32.band(bit32.bnot(e), g))
            local t1; do local _v20 = h + s1 + choose + K[t]; local _v19 = w[t]; if _v19 == nil then _rivet_past_end(w, t, "w[t]", "sha256.rivet:43") end; t1 = _v20 + _v19 end
            local s0 = bit32.bxor(bit32.rrotate(a, 2), bit32.rrotate(a, 13), bit32.rrotate(a, 22))
            local majority = bit32.bxor(bit32.band(a, b), bit32.band(a, c), bit32.band(b, c))
            h, g, f, e = g, f, e, (d + t1) % 0x100000000
            d, c, b, a = c, b, a, (t1 + s0 + majority) % 0x100000000
        end
        do local _v21 = state[1]; if _v21 == nil then _rivet_past_end(state, 1, "state[1]", "sha256.rivet:49") end; local _v22 = _v21 + a; if _v22 > 4503599627370496 or _v22 < -4503599627370496 then _rivet_int_stop(_v22, "state[1] + a", "sha256.rivet:49") end; state[1] = (_v22) % 0x100000000 end
        do local _v23 = state[2]; if _v23 == nil then _rivet_past_end(state, 2, "state[2]", "sha256.rivet:50") end; local _v24 = _v23 + b; if _v24 > 4503599627370496 or _v24 < -4503599627370496 then _rivet_int_stop(_v24, "state[2] + b", "sha256.rivet:50") end; state[2] = (_v24) % 0x100000000 end
        do local _v25 = state[3]; if _v25 == nil then _rivet_past_end(state, 3, "state[3]", "sha256.rivet:51") end; local _v26 = _v25 + c; if _v26 > 4503599627370496 or _v26 < -4503599627370496 then _rivet_int_stop(_v26, "state[3] + c", "sha256.rivet:51") end; state[3] = (_v26) % 0x100000000 end
        do local _v27 = state[4]; if _v27 == nil then _rivet_past_end(state, 4, "state[4]", "sha256.rivet:52") end; local _v28 = _v27 + d; if _v28 > 4503599627370496 or _v28 < -4503599627370496 then _rivet_int_stop(_v28, "state[4] + d", "sha256.rivet:52") end; state[4] = (_v28) % 0x100000000 end
        do local _v29 = state[5]; if _v29 == nil then _rivet_past_end(state, 5, "state[5]", "sha256.rivet:53") end; local _v30 = _v29 + e; if _v30 > 4503599627370496 or _v30 < -4503599627370496 then _rivet_int_stop(_v30, "state[5] + e", "sha256.rivet:53") end; state[5] = (_v30) % 0x100000000 end
        do local _v31 = state[6]; if _v31 == nil then _rivet_past_end(state, 6, "state[6]", "sha256.rivet:54") end; local _v32 = _v31 + f; if _v32 > 4503599627370496 or _v32 < -4503599627370496 then _rivet_int_stop(_v32, "state[6] + f", "sha256.rivet:54") end; state[6] = (_v32) % 0x100000000 end
        do local _v33 = state[7]; if _v33 == nil then _rivet_past_end(state, 7, "state[7]", "sha256.rivet:55") end; local _v34 = _v33 + g; if _v34 > 4503599627370496 or _v34 < -4503599627370496 then _rivet_int_stop(_v34, "state[7] + g", "sha256.rivet:55") end; state[7] = (_v34) % 0x100000000 end
        do local _v35 = state[8]; if _v35 == nil then _rivet_past_end(state, 8, "state[8]", "sha256.rivet:56") end; local _v36 = _v35 + h; if _v36 > 4503599627370496 or _v36 < -4503599627370496 then _rivet_int_stop(_v36, "state[8] + h", "sha256.rivet:56") end; state[8] = (_v36) % 0x100000000 end
    end end
end

local tail = buffer.create(128)

local function digest(message, iv, outputBytes: number)
    local state; do local _v37 = iv[1]; if _v37 == nil then _rivet_past_end(iv, 1, "iv[1]", "sha256.rivet:65") end; local _v38 = iv[2]; if _v38 == nil then _rivet_past_end(iv, 2, "iv[2]", "sha256.rivet:65") end; local _v39 = iv[3]; if _v39 == nil then _rivet_past_end(iv, 3, "iv[3]", "sha256.rivet:65") end; local _v40 = iv[4]; if _v40 == nil then _rivet_past_end(iv, 4, "iv[4]", "sha256.rivet:65") end; local _v41 = iv[5]; if _v41 == nil then _rivet_past_end(iv, 5, "iv[5]", "sha256.rivet:65") end; local _v42 = iv[6]; if _v42 == nil then _rivet_past_end(iv, 6, "iv[6]", "sha256.rivet:65") end; local _v43 = iv[7]; if _v43 == nil then _rivet_past_end(iv, 7, "iv[7]", "sha256.rivet:65") end; local _v44 = iv[8]; if _v44 == nil then _rivet_past_end(iv, 8, "iv[8]", "sha256.rivet:65") end; state = { _v37, _v38, _v39, _v40, _v41, _v42, _v43, _v44 } end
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
    for i = 1, outputBytes // 4 do
        do local _v46 = (i - 1) * 4; local _v45 = state[i]; if _v45 == nil then _rivet_past_end(state, i, "state[i]", "sha256.rivet:82") end; buffer.writeu32(out, _v46, bit32.byteswap(_v45)) end
    end
    return out
end

local function sha256(message)
    return digest(message, IV_256, 32)
end

local function sha224(message)
    return digest(message, IV_224, 28)
end
