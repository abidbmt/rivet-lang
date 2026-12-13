--!optimize 2
-- D7 A with D8 B: an int step past ±2^52 stops.
local function _rivet_int_stop(r: number, what: string, at: string, ...)
    do local _rivet_m = `past the int's range: {what} gives {r} ({at})`; if not table.isfrozen(_G) then _G._rivet_stopped = _rivet_m end; error(_rivet_m, 0) end
end
-- Errors, R: a list read stops past the end.
local function _rivet_past_end(list: any, i: any, what: string, at: string, ...)
    do local _rivet_m = `past the end: {what} reads place {i} of {#list} ({at})`; if not table.isfrozen(_G) then _G._rivet_stopped = _rivet_m end; error(_rivet_m, 0) end
end

local function compress(blocks, from: number, upTo: number, state)
    do local _v1 = upTo - from; if _v1 > 4503599627370496 or _v1 < -4503599627370496 then _rivet_int_stop(_v1, "upTo - from", "sha256-unrolled.rivet:5") end; for block = 0, (_v1) // 64 - 1 do
        local at = from + block * 64
        local s0 = buffer.readu32(state, 0)
        local s1 = buffer.readu32(state, 4)
        local s2 = buffer.readu32(state, 8)
        local s3 = buffer.readu32(state, 12)
        local s4 = buffer.readu32(state, 16)
        local s5 = buffer.readu32(state, 20)
        local s6 = buffer.readu32(state, 24)
        local s7 = buffer.readu32(state, 28)
        local bc = bit32.bxor(s1, s2)
        local w0 = bit32.byteswap(buffer.readu32(blocks, at + 0))
        do
            local ab = bit32.bxor(s0, s1)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s7 + 0x428a2f98, 0) + w0, 0) + bit32.bxor(bit32.band(bit32.bxor(s5, s6), s4), s6), 0) + bit32.bxor(bit32.rrotate(s4, 6), bit32.rrotate(s4, 11), bit32.rrotate(s4, 25)), 0)
            s3 = bit32.bor(s3 + t1, 0)
            s7 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s1), 0) + bit32.bxor(bit32.rrotate(s0, 2), bit32.rrotate(s0, 13), bit32.rrotate(s0, 22)), 0)
            bc = ab
        end
        local w1 = bit32.byteswap(buffer.readu32(blocks, at + 4))
        do
            local ab = bit32.bxor(s7, s0)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s6 + 0x71374491, 0) + w1, 0) + bit32.bxor(bit32.band(bit32.bxor(s4, s5), s3), s5), 0) + bit32.bxor(bit32.rrotate(s3, 6), bit32.rrotate(s3, 11), bit32.rrotate(s3, 25)), 0)
            s2 = bit32.bor(s2 + t1, 0)
            s6 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s0), 0) + bit32.bxor(bit32.rrotate(s7, 2), bit32.rrotate(s7, 13), bit32.rrotate(s7, 22)), 0)
            bc = ab
        end
        local w2 = bit32.byteswap(buffer.readu32(blocks, at + 8))
        do
            local ab = bit32.bxor(s6, s7)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s5 + 0xb5c0fbcf, 0) + w2, 0) + bit32.bxor(bit32.band(bit32.bxor(s3, s4), s2), s4), 0) + bit32.bxor(bit32.rrotate(s2, 6), bit32.rrotate(s2, 11), bit32.rrotate(s2, 25)), 0)
            s1 = bit32.bor(s1 + t1, 0)
            s5 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s7), 0) + bit32.bxor(bit32.rrotate(s6, 2), bit32.rrotate(s6, 13), bit32.rrotate(s6, 22)), 0)
            bc = ab
        end
        local w3 = bit32.byteswap(buffer.readu32(blocks, at + 12))
        do
            local ab = bit32.bxor(s5, s6)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s4 + 0xe9b5dba5, 0) + w3, 0) + bit32.bxor(bit32.band(bit32.bxor(s2, s3), s1), s3), 0) + bit32.bxor(bit32.rrotate(s1, 6), bit32.rrotate(s1, 11), bit32.rrotate(s1, 25)), 0)
            s0 = bit32.bor(s0 + t1, 0)
            s4 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s6), 0) + bit32.bxor(bit32.rrotate(s5, 2), bit32.rrotate(s5, 13), bit32.rrotate(s5, 22)), 0)
            bc = ab
        end
        local w4 = bit32.byteswap(buffer.readu32(blocks, at + 16))
        do
            local ab = bit32.bxor(s4, s5)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s3 + 0x3956c25b, 0) + w4, 0) + bit32.bxor(bit32.band(bit32.bxor(s1, s2), s0), s2), 0) + bit32.bxor(bit32.rrotate(s0, 6), bit32.rrotate(s0, 11), bit32.rrotate(s0, 25)), 0)
            s7 = bit32.bor(s7 + t1, 0)
            s3 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s5), 0) + bit32.bxor(bit32.rrotate(s4, 2), bit32.rrotate(s4, 13), bit32.rrotate(s4, 22)), 0)
            bc = ab
        end
        local w5 = bit32.byteswap(buffer.readu32(blocks, at + 20))
        do
            local ab = bit32.bxor(s3, s4)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s2 + 0x59f111f1, 0) + w5, 0) + bit32.bxor(bit32.band(bit32.bxor(s0, s1), s7), s1), 0) + bit32.bxor(bit32.rrotate(s7, 6), bit32.rrotate(s7, 11), bit32.rrotate(s7, 25)), 0)
            s6 = bit32.bor(s6 + t1, 0)
            s2 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s4), 0) + bit32.bxor(bit32.rrotate(s3, 2), bit32.rrotate(s3, 13), bit32.rrotate(s3, 22)), 0)
            bc = ab
        end
        local w6 = bit32.byteswap(buffer.readu32(blocks, at + 24))
        do
            local ab = bit32.bxor(s2, s3)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s1 + 0x923f82a4, 0) + w6, 0) + bit32.bxor(bit32.band(bit32.bxor(s7, s0), s6), s0), 0) + bit32.bxor(bit32.rrotate(s6, 6), bit32.rrotate(s6, 11), bit32.rrotate(s6, 25)), 0)
            s5 = bit32.bor(s5 + t1, 0)
            s1 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s3), 0) + bit32.bxor(bit32.rrotate(s2, 2), bit32.rrotate(s2, 13), bit32.rrotate(s2, 22)), 0)
            bc = ab
        end
        local w7 = bit32.byteswap(buffer.readu32(blocks, at + 28))
        do
            local ab = bit32.bxor(s1, s2)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s0 + 0xab1c5ed5, 0) + w7, 0) + bit32.bxor(bit32.band(bit32.bxor(s6, s7), s5), s7), 0) + bit32.bxor(bit32.rrotate(s5, 6), bit32.rrotate(s5, 11), bit32.rrotate(s5, 25)), 0)
            s4 = bit32.bor(s4 + t1, 0)
            s0 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s2), 0) + bit32.bxor(bit32.rrotate(s1, 2), bit32.rrotate(s1, 13), bit32.rrotate(s1, 22)), 0)
            bc = ab
        end
        local w8 = bit32.byteswap(buffer.readu32(blocks, at + 32))
        do
            local ab = bit32.bxor(s0, s1)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s7 + 0xd807aa98, 0) + w8, 0) + bit32.bxor(bit32.band(bit32.bxor(s5, s6), s4), s6), 0) + bit32.bxor(bit32.rrotate(s4, 6), bit32.rrotate(s4, 11), bit32.rrotate(s4, 25)), 0)
            s3 = bit32.bor(s3 + t1, 0)
            s7 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s1), 0) + bit32.bxor(bit32.rrotate(s0, 2), bit32.rrotate(s0, 13), bit32.rrotate(s0, 22)), 0)
            bc = ab
        end
        local w9 = bit32.byteswap(buffer.readu32(blocks, at + 36))
        do
            local ab = bit32.bxor(s7, s0)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s6 + 0x12835b01, 0) + w9, 0) + bit32.bxor(bit32.band(bit32.bxor(s4, s5), s3), s5), 0) + bit32.bxor(bit32.rrotate(s3, 6), bit32.rrotate(s3, 11), bit32.rrotate(s3, 25)), 0)
            s2 = bit32.bor(s2 + t1, 0)
            s6 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s0), 0) + bit32.bxor(bit32.rrotate(s7, 2), bit32.rrotate(s7, 13), bit32.rrotate(s7, 22)), 0)
            bc = ab
        end
        local w10 = bit32.byteswap(buffer.readu32(blocks, at + 40))
        do
            local ab = bit32.bxor(s6, s7)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s5 + 0x243185be, 0) + w10, 0) + bit32.bxor(bit32.band(bit32.bxor(s3, s4), s2), s4), 0) + bit32.bxor(bit32.rrotate(s2, 6), bit32.rrotate(s2, 11), bit32.rrotate(s2, 25)), 0)
            s1 = bit32.bor(s1 + t1, 0)
            s5 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s7), 0) + bit32.bxor(bit32.rrotate(s6, 2), bit32.rrotate(s6, 13), bit32.rrotate(s6, 22)), 0)
            bc = ab
        end
        local w11 = bit32.byteswap(buffer.readu32(blocks, at + 44))
        do
            local ab = bit32.bxor(s5, s6)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s4 + 0x550c7dc3, 0) + w11, 0) + bit32.bxor(bit32.band(bit32.bxor(s2, s3), s1), s3), 0) + bit32.bxor(bit32.rrotate(s1, 6), bit32.rrotate(s1, 11), bit32.rrotate(s1, 25)), 0)
            s0 = bit32.bor(s0 + t1, 0)
            s4 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s6), 0) + bit32.bxor(bit32.rrotate(s5, 2), bit32.rrotate(s5, 13), bit32.rrotate(s5, 22)), 0)
            bc = ab
        end
        local w12 = bit32.byteswap(buffer.readu32(blocks, at + 48))
        do
            local ab = bit32.bxor(s4, s5)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s3 + 0x72be5d74, 0) + w12, 0) + bit32.bxor(bit32.band(bit32.bxor(s1, s2), s0), s2), 0) + bit32.bxor(bit32.rrotate(s0, 6), bit32.rrotate(s0, 11), bit32.rrotate(s0, 25)), 0)
            s7 = bit32.bor(s7 + t1, 0)
            s3 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s5), 0) + bit32.bxor(bit32.rrotate(s4, 2), bit32.rrotate(s4, 13), bit32.rrotate(s4, 22)), 0)
            bc = ab
        end
        local w13 = bit32.byteswap(buffer.readu32(blocks, at + 52))
        do
            local ab = bit32.bxor(s3, s4)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s2 + 0x80deb1fe, 0) + w13, 0) + bit32.bxor(bit32.band(bit32.bxor(s0, s1), s7), s1), 0) + bit32.bxor(bit32.rrotate(s7, 6), bit32.rrotate(s7, 11), bit32.rrotate(s7, 25)), 0)
            s6 = bit32.bor(s6 + t1, 0)
            s2 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s4), 0) + bit32.bxor(bit32.rrotate(s3, 2), bit32.rrotate(s3, 13), bit32.rrotate(s3, 22)), 0)
            bc = ab
        end
        local w14 = bit32.byteswap(buffer.readu32(blocks, at + 56))
        do
            local ab = bit32.bxor(s2, s3)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s1 + 0x9bdc06a7, 0) + w14, 0) + bit32.bxor(bit32.band(bit32.bxor(s7, s0), s6), s0), 0) + bit32.bxor(bit32.rrotate(s6, 6), bit32.rrotate(s6, 11), bit32.rrotate(s6, 25)), 0)
            s5 = bit32.bor(s5 + t1, 0)
            s1 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s3), 0) + bit32.bxor(bit32.rrotate(s2, 2), bit32.rrotate(s2, 13), bit32.rrotate(s2, 22)), 0)
            bc = ab
        end
        local w15 = bit32.byteswap(buffer.readu32(blocks, at + 60))
        do
            local ab = bit32.bxor(s1, s2)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s0 + 0xc19bf174, 0) + w15, 0) + bit32.bxor(bit32.band(bit32.bxor(s6, s7), s5), s7), 0) + bit32.bxor(bit32.rrotate(s5, 6), bit32.rrotate(s5, 11), bit32.rrotate(s5, 25)), 0)
            s4 = bit32.bor(s4 + t1, 0)
            s0 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s2), 0) + bit32.bxor(bit32.rrotate(s1, 2), bit32.rrotate(s1, 13), bit32.rrotate(s1, 22)), 0)
            bc = ab
        end
        do
            w0 = bit32.bor(bit32.bor(bit32.bor(w0 + w9, 0) + bit32.bxor(bit32.rrotate(w1, 7), bit32.rrotate(w1, 18), bit32.rshift(w1, 3)), 0) + bit32.bxor(bit32.rrotate(w14, 17), bit32.rrotate(w14, 19), bit32.rshift(w14, 10)), 0)
            local ab = bit32.bxor(s0, s1)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s7 + 0xe49b69c1, 0) + w0, 0) + bit32.bxor(bit32.band(bit32.bxor(s5, s6), s4), s6), 0) + bit32.bxor(bit32.rrotate(s4, 6), bit32.rrotate(s4, 11), bit32.rrotate(s4, 25)), 0)
            s3 = bit32.bor(s3 + t1, 0)
            s7 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s1), 0) + bit32.bxor(bit32.rrotate(s0, 2), bit32.rrotate(s0, 13), bit32.rrotate(s0, 22)), 0)
            bc = ab
        end
        do
            w1 = bit32.bor(bit32.bor(bit32.bor(w1 + w10, 0) + bit32.bxor(bit32.rrotate(w2, 7), bit32.rrotate(w2, 18), bit32.rshift(w2, 3)), 0) + bit32.bxor(bit32.rrotate(w15, 17), bit32.rrotate(w15, 19), bit32.rshift(w15, 10)), 0)
            local ab = bit32.bxor(s7, s0)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s6 + 0xefbe4786, 0) + w1, 0) + bit32.bxor(bit32.band(bit32.bxor(s4, s5), s3), s5), 0) + bit32.bxor(bit32.rrotate(s3, 6), bit32.rrotate(s3, 11), bit32.rrotate(s3, 25)), 0)
            s2 = bit32.bor(s2 + t1, 0)
            s6 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s0), 0) + bit32.bxor(bit32.rrotate(s7, 2), bit32.rrotate(s7, 13), bit32.rrotate(s7, 22)), 0)
            bc = ab
        end
        do
            w2 = bit32.bor(bit32.bor(bit32.bor(w2 + w11, 0) + bit32.bxor(bit32.rrotate(w3, 7), bit32.rrotate(w3, 18), bit32.rshift(w3, 3)), 0) + bit32.bxor(bit32.rrotate(w0, 17), bit32.rrotate(w0, 19), bit32.rshift(w0, 10)), 0)
            local ab = bit32.bxor(s6, s7)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s5 + 0x0fc19dc6, 0) + w2, 0) + bit32.bxor(bit32.band(bit32.bxor(s3, s4), s2), s4), 0) + bit32.bxor(bit32.rrotate(s2, 6), bit32.rrotate(s2, 11), bit32.rrotate(s2, 25)), 0)
            s1 = bit32.bor(s1 + t1, 0)
            s5 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s7), 0) + bit32.bxor(bit32.rrotate(s6, 2), bit32.rrotate(s6, 13), bit32.rrotate(s6, 22)), 0)
            bc = ab
        end
        do
            w3 = bit32.bor(bit32.bor(bit32.bor(w3 + w12, 0) + bit32.bxor(bit32.rrotate(w4, 7), bit32.rrotate(w4, 18), bit32.rshift(w4, 3)), 0) + bit32.bxor(bit32.rrotate(w1, 17), bit32.rrotate(w1, 19), bit32.rshift(w1, 10)), 0)
            local ab = bit32.bxor(s5, s6)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s4 + 0x240ca1cc, 0) + w3, 0) + bit32.bxor(bit32.band(bit32.bxor(s2, s3), s1), s3), 0) + bit32.bxor(bit32.rrotate(s1, 6), bit32.rrotate(s1, 11), bit32.rrotate(s1, 25)), 0)
            s0 = bit32.bor(s0 + t1, 0)
            s4 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s6), 0) + bit32.bxor(bit32.rrotate(s5, 2), bit32.rrotate(s5, 13), bit32.rrotate(s5, 22)), 0)
            bc = ab
        end
        do
            w4 = bit32.bor(bit32.bor(bit32.bor(w4 + w13, 0) + bit32.bxor(bit32.rrotate(w5, 7), bit32.rrotate(w5, 18), bit32.rshift(w5, 3)), 0) + bit32.bxor(bit32.rrotate(w2, 17), bit32.rrotate(w2, 19), bit32.rshift(w2, 10)), 0)
            local ab = bit32.bxor(s4, s5)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s3 + 0x2de92c6f, 0) + w4, 0) + bit32.bxor(bit32.band(bit32.bxor(s1, s2), s0), s2), 0) + bit32.bxor(bit32.rrotate(s0, 6), bit32.rrotate(s0, 11), bit32.rrotate(s0, 25)), 0)
            s7 = bit32.bor(s7 + t1, 0)
            s3 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s5), 0) + bit32.bxor(bit32.rrotate(s4, 2), bit32.rrotate(s4, 13), bit32.rrotate(s4, 22)), 0)
            bc = ab
        end
        do
            w5 = bit32.bor(bit32.bor(bit32.bor(w5 + w14, 0) + bit32.bxor(bit32.rrotate(w6, 7), bit32.rrotate(w6, 18), bit32.rshift(w6, 3)), 0) + bit32.bxor(bit32.rrotate(w3, 17), bit32.rrotate(w3, 19), bit32.rshift(w3, 10)), 0)
            local ab = bit32.bxor(s3, s4)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s2 + 0x4a7484aa, 0) + w5, 0) + bit32.bxor(bit32.band(bit32.bxor(s0, s1), s7), s1), 0) + bit32.bxor(bit32.rrotate(s7, 6), bit32.rrotate(s7, 11), bit32.rrotate(s7, 25)), 0)
            s6 = bit32.bor(s6 + t1, 0)
            s2 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s4), 0) + bit32.bxor(bit32.rrotate(s3, 2), bit32.rrotate(s3, 13), bit32.rrotate(s3, 22)), 0)
            bc = ab
        end
        do
            w6 = bit32.bor(bit32.bor(bit32.bor(w6 + w15, 0) + bit32.bxor(bit32.rrotate(w7, 7), bit32.rrotate(w7, 18), bit32.rshift(w7, 3)), 0) + bit32.bxor(bit32.rrotate(w4, 17), bit32.rrotate(w4, 19), bit32.rshift(w4, 10)), 0)
            local ab = bit32.bxor(s2, s3)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s1 + 0x5cb0a9dc, 0) + w6, 0) + bit32.bxor(bit32.band(bit32.bxor(s7, s0), s6), s0), 0) + bit32.bxor(bit32.rrotate(s6, 6), bit32.rrotate(s6, 11), bit32.rrotate(s6, 25)), 0)
            s5 = bit32.bor(s5 + t1, 0)
            s1 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s3), 0) + bit32.bxor(bit32.rrotate(s2, 2), bit32.rrotate(s2, 13), bit32.rrotate(s2, 22)), 0)
            bc = ab
        end
        do
            w7 = bit32.bor(bit32.bor(bit32.bor(w7 + w0, 0) + bit32.bxor(bit32.rrotate(w8, 7), bit32.rrotate(w8, 18), bit32.rshift(w8, 3)), 0) + bit32.bxor(bit32.rrotate(w5, 17), bit32.rrotate(w5, 19), bit32.rshift(w5, 10)), 0)
            local ab = bit32.bxor(s1, s2)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s0 + 0x76f988da, 0) + w7, 0) + bit32.bxor(bit32.band(bit32.bxor(s6, s7), s5), s7), 0) + bit32.bxor(bit32.rrotate(s5, 6), bit32.rrotate(s5, 11), bit32.rrotate(s5, 25)), 0)
            s4 = bit32.bor(s4 + t1, 0)
            s0 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s2), 0) + bit32.bxor(bit32.rrotate(s1, 2), bit32.rrotate(s1, 13), bit32.rrotate(s1, 22)), 0)
            bc = ab
        end
        do
            w8 = bit32.bor(bit32.bor(bit32.bor(w8 + w1, 0) + bit32.bxor(bit32.rrotate(w9, 7), bit32.rrotate(w9, 18), bit32.rshift(w9, 3)), 0) + bit32.bxor(bit32.rrotate(w6, 17), bit32.rrotate(w6, 19), bit32.rshift(w6, 10)), 0)
            local ab = bit32.bxor(s0, s1)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s7 + 0x983e5152, 0) + w8, 0) + bit32.bxor(bit32.band(bit32.bxor(s5, s6), s4), s6), 0) + bit32.bxor(bit32.rrotate(s4, 6), bit32.rrotate(s4, 11), bit32.rrotate(s4, 25)), 0)
            s3 = bit32.bor(s3 + t1, 0)
            s7 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s1), 0) + bit32.bxor(bit32.rrotate(s0, 2), bit32.rrotate(s0, 13), bit32.rrotate(s0, 22)), 0)
            bc = ab
        end
        do
            w9 = bit32.bor(bit32.bor(bit32.bor(w9 + w2, 0) + bit32.bxor(bit32.rrotate(w10, 7), bit32.rrotate(w10, 18), bit32.rshift(w10, 3)), 0) + bit32.bxor(bit32.rrotate(w7, 17), bit32.rrotate(w7, 19), bit32.rshift(w7, 10)), 0)
            local ab = bit32.bxor(s7, s0)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s6 + 0xa831c66d, 0) + w9, 0) + bit32.bxor(bit32.band(bit32.bxor(s4, s5), s3), s5), 0) + bit32.bxor(bit32.rrotate(s3, 6), bit32.rrotate(s3, 11), bit32.rrotate(s3, 25)), 0)
            s2 = bit32.bor(s2 + t1, 0)
            s6 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s0), 0) + bit32.bxor(bit32.rrotate(s7, 2), bit32.rrotate(s7, 13), bit32.rrotate(s7, 22)), 0)
            bc = ab
        end
        do
            w10 = bit32.bor(bit32.bor(bit32.bor(w10 + w3, 0) + bit32.bxor(bit32.rrotate(w11, 7), bit32.rrotate(w11, 18), bit32.rshift(w11, 3)), 0) + bit32.bxor(bit32.rrotate(w8, 17), bit32.rrotate(w8, 19), bit32.rshift(w8, 10)), 0)
            local ab = bit32.bxor(s6, s7)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s5 + 0xb00327c8, 0) + w10, 0) + bit32.bxor(bit32.band(bit32.bxor(s3, s4), s2), s4), 0) + bit32.bxor(bit32.rrotate(s2, 6), bit32.rrotate(s2, 11), bit32.rrotate(s2, 25)), 0)
            s1 = bit32.bor(s1 + t1, 0)
            s5 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s7), 0) + bit32.bxor(bit32.rrotate(s6, 2), bit32.rrotate(s6, 13), bit32.rrotate(s6, 22)), 0)
            bc = ab
        end
        do
            w11 = bit32.bor(bit32.bor(bit32.bor(w11 + w4, 0) + bit32.bxor(bit32.rrotate(w12, 7), bit32.rrotate(w12, 18), bit32.rshift(w12, 3)), 0) + bit32.bxor(bit32.rrotate(w9, 17), bit32.rrotate(w9, 19), bit32.rshift(w9, 10)), 0)
            local ab = bit32.bxor(s5, s6)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s4 + 0xbf597fc7, 0) + w11, 0) + bit32.bxor(bit32.band(bit32.bxor(s2, s3), s1), s3), 0) + bit32.bxor(bit32.rrotate(s1, 6), bit32.rrotate(s1, 11), bit32.rrotate(s1, 25)), 0)
            s0 = bit32.bor(s0 + t1, 0)
            s4 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s6), 0) + bit32.bxor(bit32.rrotate(s5, 2), bit32.rrotate(s5, 13), bit32.rrotate(s5, 22)), 0)
            bc = ab
        end
        do
            w12 = bit32.bor(bit32.bor(bit32.bor(w12 + w5, 0) + bit32.bxor(bit32.rrotate(w13, 7), bit32.rrotate(w13, 18), bit32.rshift(w13, 3)), 0) + bit32.bxor(bit32.rrotate(w10, 17), bit32.rrotate(w10, 19), bit32.rshift(w10, 10)), 0)
            local ab = bit32.bxor(s4, s5)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s3 + 0xc6e00bf3, 0) + w12, 0) + bit32.bxor(bit32.band(bit32.bxor(s1, s2), s0), s2), 0) + bit32.bxor(bit32.rrotate(s0, 6), bit32.rrotate(s0, 11), bit32.rrotate(s0, 25)), 0)
            s7 = bit32.bor(s7 + t1, 0)
            s3 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s5), 0) + bit32.bxor(bit32.rrotate(s4, 2), bit32.rrotate(s4, 13), bit32.rrotate(s4, 22)), 0)
            bc = ab
        end
        do
            w13 = bit32.bor(bit32.bor(bit32.bor(w13 + w6, 0) + bit32.bxor(bit32.rrotate(w14, 7), bit32.rrotate(w14, 18), bit32.rshift(w14, 3)), 0) + bit32.bxor(bit32.rrotate(w11, 17), bit32.rrotate(w11, 19), bit32.rshift(w11, 10)), 0)
            local ab = bit32.bxor(s3, s4)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s2 + 0xd5a79147, 0) + w13, 0) + bit32.bxor(bit32.band(bit32.bxor(s0, s1), s7), s1), 0) + bit32.bxor(bit32.rrotate(s7, 6), bit32.rrotate(s7, 11), bit32.rrotate(s7, 25)), 0)
            s6 = bit32.bor(s6 + t1, 0)
            s2 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s4), 0) + bit32.bxor(bit32.rrotate(s3, 2), bit32.rrotate(s3, 13), bit32.rrotate(s3, 22)), 0)
            bc = ab
        end
        do
            w14 = bit32.bor(bit32.bor(bit32.bor(w14 + w7, 0) + bit32.bxor(bit32.rrotate(w15, 7), bit32.rrotate(w15, 18), bit32.rshift(w15, 3)), 0) + bit32.bxor(bit32.rrotate(w12, 17), bit32.rrotate(w12, 19), bit32.rshift(w12, 10)), 0)
            local ab = bit32.bxor(s2, s3)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s1 + 0x06ca6351, 0) + w14, 0) + bit32.bxor(bit32.band(bit32.bxor(s7, s0), s6), s0), 0) + bit32.bxor(bit32.rrotate(s6, 6), bit32.rrotate(s6, 11), bit32.rrotate(s6, 25)), 0)
            s5 = bit32.bor(s5 + t1, 0)
            s1 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s3), 0) + bit32.bxor(bit32.rrotate(s2, 2), bit32.rrotate(s2, 13), bit32.rrotate(s2, 22)), 0)
            bc = ab
        end
        do
            w15 = bit32.bor(bit32.bor(bit32.bor(w15 + w8, 0) + bit32.bxor(bit32.rrotate(w0, 7), bit32.rrotate(w0, 18), bit32.rshift(w0, 3)), 0) + bit32.bxor(bit32.rrotate(w13, 17), bit32.rrotate(w13, 19), bit32.rshift(w13, 10)), 0)
            local ab = bit32.bxor(s1, s2)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s0 + 0x14292967, 0) + w15, 0) + bit32.bxor(bit32.band(bit32.bxor(s6, s7), s5), s7), 0) + bit32.bxor(bit32.rrotate(s5, 6), bit32.rrotate(s5, 11), bit32.rrotate(s5, 25)), 0)
            s4 = bit32.bor(s4 + t1, 0)
            s0 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s2), 0) + bit32.bxor(bit32.rrotate(s1, 2), bit32.rrotate(s1, 13), bit32.rrotate(s1, 22)), 0)
            bc = ab
        end
        do
            w0 = bit32.bor(bit32.bor(bit32.bor(w0 + w9, 0) + bit32.bxor(bit32.rrotate(w1, 7), bit32.rrotate(w1, 18), bit32.rshift(w1, 3)), 0) + bit32.bxor(bit32.rrotate(w14, 17), bit32.rrotate(w14, 19), bit32.rshift(w14, 10)), 0)
            local ab = bit32.bxor(s0, s1)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s7 + 0x27b70a85, 0) + w0, 0) + bit32.bxor(bit32.band(bit32.bxor(s5, s6), s4), s6), 0) + bit32.bxor(bit32.rrotate(s4, 6), bit32.rrotate(s4, 11), bit32.rrotate(s4, 25)), 0)
            s3 = bit32.bor(s3 + t1, 0)
            s7 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s1), 0) + bit32.bxor(bit32.rrotate(s0, 2), bit32.rrotate(s0, 13), bit32.rrotate(s0, 22)), 0)
            bc = ab
        end
        do
            w1 = bit32.bor(bit32.bor(bit32.bor(w1 + w10, 0) + bit32.bxor(bit32.rrotate(w2, 7), bit32.rrotate(w2, 18), bit32.rshift(w2, 3)), 0) + bit32.bxor(bit32.rrotate(w15, 17), bit32.rrotate(w15, 19), bit32.rshift(w15, 10)), 0)
            local ab = bit32.bxor(s7, s0)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s6 + 0x2e1b2138, 0) + w1, 0) + bit32.bxor(bit32.band(bit32.bxor(s4, s5), s3), s5), 0) + bit32.bxor(bit32.rrotate(s3, 6), bit32.rrotate(s3, 11), bit32.rrotate(s3, 25)), 0)
            s2 = bit32.bor(s2 + t1, 0)
            s6 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s0), 0) + bit32.bxor(bit32.rrotate(s7, 2), bit32.rrotate(s7, 13), bit32.rrotate(s7, 22)), 0)
            bc = ab
        end
        do
            w2 = bit32.bor(bit32.bor(bit32.bor(w2 + w11, 0) + bit32.bxor(bit32.rrotate(w3, 7), bit32.rrotate(w3, 18), bit32.rshift(w3, 3)), 0) + bit32.bxor(bit32.rrotate(w0, 17), bit32.rrotate(w0, 19), bit32.rshift(w0, 10)), 0)
            local ab = bit32.bxor(s6, s7)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s5 + 0x4d2c6dfc, 0) + w2, 0) + bit32.bxor(bit32.band(bit32.bxor(s3, s4), s2), s4), 0) + bit32.bxor(bit32.rrotate(s2, 6), bit32.rrotate(s2, 11), bit32.rrotate(s2, 25)), 0)
            s1 = bit32.bor(s1 + t1, 0)
            s5 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s7), 0) + bit32.bxor(bit32.rrotate(s6, 2), bit32.rrotate(s6, 13), bit32.rrotate(s6, 22)), 0)
            bc = ab
        end
        do
            w3 = bit32.bor(bit32.bor(bit32.bor(w3 + w12, 0) + bit32.bxor(bit32.rrotate(w4, 7), bit32.rrotate(w4, 18), bit32.rshift(w4, 3)), 0) + bit32.bxor(bit32.rrotate(w1, 17), bit32.rrotate(w1, 19), bit32.rshift(w1, 10)), 0)
            local ab = bit32.bxor(s5, s6)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s4 + 0x53380d13, 0) + w3, 0) + bit32.bxor(bit32.band(bit32.bxor(s2, s3), s1), s3), 0) + bit32.bxor(bit32.rrotate(s1, 6), bit32.rrotate(s1, 11), bit32.rrotate(s1, 25)), 0)
            s0 = bit32.bor(s0 + t1, 0)
            s4 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s6), 0) + bit32.bxor(bit32.rrotate(s5, 2), bit32.rrotate(s5, 13), bit32.rrotate(s5, 22)), 0)
            bc = ab
        end
        do
            w4 = bit32.bor(bit32.bor(bit32.bor(w4 + w13, 0) + bit32.bxor(bit32.rrotate(w5, 7), bit32.rrotate(w5, 18), bit32.rshift(w5, 3)), 0) + bit32.bxor(bit32.rrotate(w2, 17), bit32.rrotate(w2, 19), bit32.rshift(w2, 10)), 0)
            local ab = bit32.bxor(s4, s5)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s3 + 0x650a7354, 0) + w4, 0) + bit32.bxor(bit32.band(bit32.bxor(s1, s2), s0), s2), 0) + bit32.bxor(bit32.rrotate(s0, 6), bit32.rrotate(s0, 11), bit32.rrotate(s0, 25)), 0)
            s7 = bit32.bor(s7 + t1, 0)
            s3 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s5), 0) + bit32.bxor(bit32.rrotate(s4, 2), bit32.rrotate(s4, 13), bit32.rrotate(s4, 22)), 0)
            bc = ab
        end
        do
            w5 = bit32.bor(bit32.bor(bit32.bor(w5 + w14, 0) + bit32.bxor(bit32.rrotate(w6, 7), bit32.rrotate(w6, 18), bit32.rshift(w6, 3)), 0) + bit32.bxor(bit32.rrotate(w3, 17), bit32.rrotate(w3, 19), bit32.rshift(w3, 10)), 0)
            local ab = bit32.bxor(s3, s4)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s2 + 0x766a0abb, 0) + w5, 0) + bit32.bxor(bit32.band(bit32.bxor(s0, s1), s7), s1), 0) + bit32.bxor(bit32.rrotate(s7, 6), bit32.rrotate(s7, 11), bit32.rrotate(s7, 25)), 0)
            s6 = bit32.bor(s6 + t1, 0)
            s2 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s4), 0) + bit32.bxor(bit32.rrotate(s3, 2), bit32.rrotate(s3, 13), bit32.rrotate(s3, 22)), 0)
            bc = ab
        end
        do
            w6 = bit32.bor(bit32.bor(bit32.bor(w6 + w15, 0) + bit32.bxor(bit32.rrotate(w7, 7), bit32.rrotate(w7, 18), bit32.rshift(w7, 3)), 0) + bit32.bxor(bit32.rrotate(w4, 17), bit32.rrotate(w4, 19), bit32.rshift(w4, 10)), 0)
            local ab = bit32.bxor(s2, s3)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s1 + 0x81c2c92e, 0) + w6, 0) + bit32.bxor(bit32.band(bit32.bxor(s7, s0), s6), s0), 0) + bit32.bxor(bit32.rrotate(s6, 6), bit32.rrotate(s6, 11), bit32.rrotate(s6, 25)), 0)
            s5 = bit32.bor(s5 + t1, 0)
            s1 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s3), 0) + bit32.bxor(bit32.rrotate(s2, 2), bit32.rrotate(s2, 13), bit32.rrotate(s2, 22)), 0)
            bc = ab
        end
        do
            w7 = bit32.bor(bit32.bor(bit32.bor(w7 + w0, 0) + bit32.bxor(bit32.rrotate(w8, 7), bit32.rrotate(w8, 18), bit32.rshift(w8, 3)), 0) + bit32.bxor(bit32.rrotate(w5, 17), bit32.rrotate(w5, 19), bit32.rshift(w5, 10)), 0)
            local ab = bit32.bxor(s1, s2)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s0 + 0x92722c85, 0) + w7, 0) + bit32.bxor(bit32.band(bit32.bxor(s6, s7), s5), s7), 0) + bit32.bxor(bit32.rrotate(s5, 6), bit32.rrotate(s5, 11), bit32.rrotate(s5, 25)), 0)
            s4 = bit32.bor(s4 + t1, 0)
            s0 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s2), 0) + bit32.bxor(bit32.rrotate(s1, 2), bit32.rrotate(s1, 13), bit32.rrotate(s1, 22)), 0)
            bc = ab
        end
        do
            w8 = bit32.bor(bit32.bor(bit32.bor(w8 + w1, 0) + bit32.bxor(bit32.rrotate(w9, 7), bit32.rrotate(w9, 18), bit32.rshift(w9, 3)), 0) + bit32.bxor(bit32.rrotate(w6, 17), bit32.rrotate(w6, 19), bit32.rshift(w6, 10)), 0)
            local ab = bit32.bxor(s0, s1)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s7 + 0xa2bfe8a1, 0) + w8, 0) + bit32.bxor(bit32.band(bit32.bxor(s5, s6), s4), s6), 0) + bit32.bxor(bit32.rrotate(s4, 6), bit32.rrotate(s4, 11), bit32.rrotate(s4, 25)), 0)
            s3 = bit32.bor(s3 + t1, 0)
            s7 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s1), 0) + bit32.bxor(bit32.rrotate(s0, 2), bit32.rrotate(s0, 13), bit32.rrotate(s0, 22)), 0)
            bc = ab
        end
        do
            w9 = bit32.bor(bit32.bor(bit32.bor(w9 + w2, 0) + bit32.bxor(bit32.rrotate(w10, 7), bit32.rrotate(w10, 18), bit32.rshift(w10, 3)), 0) + bit32.bxor(bit32.rrotate(w7, 17), bit32.rrotate(w7, 19), bit32.rshift(w7, 10)), 0)
            local ab = bit32.bxor(s7, s0)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s6 + 0xa81a664b, 0) + w9, 0) + bit32.bxor(bit32.band(bit32.bxor(s4, s5), s3), s5), 0) + bit32.bxor(bit32.rrotate(s3, 6), bit32.rrotate(s3, 11), bit32.rrotate(s3, 25)), 0)
            s2 = bit32.bor(s2 + t1, 0)
            s6 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s0), 0) + bit32.bxor(bit32.rrotate(s7, 2), bit32.rrotate(s7, 13), bit32.rrotate(s7, 22)), 0)
            bc = ab
        end
        do
            w10 = bit32.bor(bit32.bor(bit32.bor(w10 + w3, 0) + bit32.bxor(bit32.rrotate(w11, 7), bit32.rrotate(w11, 18), bit32.rshift(w11, 3)), 0) + bit32.bxor(bit32.rrotate(w8, 17), bit32.rrotate(w8, 19), bit32.rshift(w8, 10)), 0)
            local ab = bit32.bxor(s6, s7)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s5 + 0xc24b8b70, 0) + w10, 0) + bit32.bxor(bit32.band(bit32.bxor(s3, s4), s2), s4), 0) + bit32.bxor(bit32.rrotate(s2, 6), bit32.rrotate(s2, 11), bit32.rrotate(s2, 25)), 0)
            s1 = bit32.bor(s1 + t1, 0)
            s5 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s7), 0) + bit32.bxor(bit32.rrotate(s6, 2), bit32.rrotate(s6, 13), bit32.rrotate(s6, 22)), 0)
            bc = ab
        end
        do
            w11 = bit32.bor(bit32.bor(bit32.bor(w11 + w4, 0) + bit32.bxor(bit32.rrotate(w12, 7), bit32.rrotate(w12, 18), bit32.rshift(w12, 3)), 0) + bit32.bxor(bit32.rrotate(w9, 17), bit32.rrotate(w9, 19), bit32.rshift(w9, 10)), 0)
            local ab = bit32.bxor(s5, s6)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s4 + 0xc76c51a3, 0) + w11, 0) + bit32.bxor(bit32.band(bit32.bxor(s2, s3), s1), s3), 0) + bit32.bxor(bit32.rrotate(s1, 6), bit32.rrotate(s1, 11), bit32.rrotate(s1, 25)), 0)
            s0 = bit32.bor(s0 + t1, 0)
            s4 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s6), 0) + bit32.bxor(bit32.rrotate(s5, 2), bit32.rrotate(s5, 13), bit32.rrotate(s5, 22)), 0)
            bc = ab
        end
        do
            w12 = bit32.bor(bit32.bor(bit32.bor(w12 + w5, 0) + bit32.bxor(bit32.rrotate(w13, 7), bit32.rrotate(w13, 18), bit32.rshift(w13, 3)), 0) + bit32.bxor(bit32.rrotate(w10, 17), bit32.rrotate(w10, 19), bit32.rshift(w10, 10)), 0)
            local ab = bit32.bxor(s4, s5)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s3 + 0xd192e819, 0) + w12, 0) + bit32.bxor(bit32.band(bit32.bxor(s1, s2), s0), s2), 0) + bit32.bxor(bit32.rrotate(s0, 6), bit32.rrotate(s0, 11), bit32.rrotate(s0, 25)), 0)
            s7 = bit32.bor(s7 + t1, 0)
            s3 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s5), 0) + bit32.bxor(bit32.rrotate(s4, 2), bit32.rrotate(s4, 13), bit32.rrotate(s4, 22)), 0)
            bc = ab
        end
        do
            w13 = bit32.bor(bit32.bor(bit32.bor(w13 + w6, 0) + bit32.bxor(bit32.rrotate(w14, 7), bit32.rrotate(w14, 18), bit32.rshift(w14, 3)), 0) + bit32.bxor(bit32.rrotate(w11, 17), bit32.rrotate(w11, 19), bit32.rshift(w11, 10)), 0)
            local ab = bit32.bxor(s3, s4)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s2 + 0xd6990624, 0) + w13, 0) + bit32.bxor(bit32.band(bit32.bxor(s0, s1), s7), s1), 0) + bit32.bxor(bit32.rrotate(s7, 6), bit32.rrotate(s7, 11), bit32.rrotate(s7, 25)), 0)
            s6 = bit32.bor(s6 + t1, 0)
            s2 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s4), 0) + bit32.bxor(bit32.rrotate(s3, 2), bit32.rrotate(s3, 13), bit32.rrotate(s3, 22)), 0)
            bc = ab
        end
        do
            w14 = bit32.bor(bit32.bor(bit32.bor(w14 + w7, 0) + bit32.bxor(bit32.rrotate(w15, 7), bit32.rrotate(w15, 18), bit32.rshift(w15, 3)), 0) + bit32.bxor(bit32.rrotate(w12, 17), bit32.rrotate(w12, 19), bit32.rshift(w12, 10)), 0)
            local ab = bit32.bxor(s2, s3)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s1 + 0xf40e3585, 0) + w14, 0) + bit32.bxor(bit32.band(bit32.bxor(s7, s0), s6), s0), 0) + bit32.bxor(bit32.rrotate(s6, 6), bit32.rrotate(s6, 11), bit32.rrotate(s6, 25)), 0)
            s5 = bit32.bor(s5 + t1, 0)
            s1 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s3), 0) + bit32.bxor(bit32.rrotate(s2, 2), bit32.rrotate(s2, 13), bit32.rrotate(s2, 22)), 0)
            bc = ab
        end
        do
            w15 = bit32.bor(bit32.bor(bit32.bor(w15 + w8, 0) + bit32.bxor(bit32.rrotate(w0, 7), bit32.rrotate(w0, 18), bit32.rshift(w0, 3)), 0) + bit32.bxor(bit32.rrotate(w13, 17), bit32.rrotate(w13, 19), bit32.rshift(w13, 10)), 0)
            local ab = bit32.bxor(s1, s2)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s0 + 0x106aa070, 0) + w15, 0) + bit32.bxor(bit32.band(bit32.bxor(s6, s7), s5), s7), 0) + bit32.bxor(bit32.rrotate(s5, 6), bit32.rrotate(s5, 11), bit32.rrotate(s5, 25)), 0)
            s4 = bit32.bor(s4 + t1, 0)
            s0 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s2), 0) + bit32.bxor(bit32.rrotate(s1, 2), bit32.rrotate(s1, 13), bit32.rrotate(s1, 22)), 0)
            bc = ab
        end
        do
            w0 = bit32.bor(bit32.bor(bit32.bor(w0 + w9, 0) + bit32.bxor(bit32.rrotate(w1, 7), bit32.rrotate(w1, 18), bit32.rshift(w1, 3)), 0) + bit32.bxor(bit32.rrotate(w14, 17), bit32.rrotate(w14, 19), bit32.rshift(w14, 10)), 0)
            local ab = bit32.bxor(s0, s1)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s7 + 0x19a4c116, 0) + w0, 0) + bit32.bxor(bit32.band(bit32.bxor(s5, s6), s4), s6), 0) + bit32.bxor(bit32.rrotate(s4, 6), bit32.rrotate(s4, 11), bit32.rrotate(s4, 25)), 0)
            s3 = bit32.bor(s3 + t1, 0)
            s7 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s1), 0) + bit32.bxor(bit32.rrotate(s0, 2), bit32.rrotate(s0, 13), bit32.rrotate(s0, 22)), 0)
            bc = ab
        end
        do
            w1 = bit32.bor(bit32.bor(bit32.bor(w1 + w10, 0) + bit32.bxor(bit32.rrotate(w2, 7), bit32.rrotate(w2, 18), bit32.rshift(w2, 3)), 0) + bit32.bxor(bit32.rrotate(w15, 17), bit32.rrotate(w15, 19), bit32.rshift(w15, 10)), 0)
            local ab = bit32.bxor(s7, s0)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s6 + 0x1e376c08, 0) + w1, 0) + bit32.bxor(bit32.band(bit32.bxor(s4, s5), s3), s5), 0) + bit32.bxor(bit32.rrotate(s3, 6), bit32.rrotate(s3, 11), bit32.rrotate(s3, 25)), 0)
            s2 = bit32.bor(s2 + t1, 0)
            s6 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s0), 0) + bit32.bxor(bit32.rrotate(s7, 2), bit32.rrotate(s7, 13), bit32.rrotate(s7, 22)), 0)
            bc = ab
        end
        do
            w2 = bit32.bor(bit32.bor(bit32.bor(w2 + w11, 0) + bit32.bxor(bit32.rrotate(w3, 7), bit32.rrotate(w3, 18), bit32.rshift(w3, 3)), 0) + bit32.bxor(bit32.rrotate(w0, 17), bit32.rrotate(w0, 19), bit32.rshift(w0, 10)), 0)
            local ab = bit32.bxor(s6, s7)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s5 + 0x2748774c, 0) + w2, 0) + bit32.bxor(bit32.band(bit32.bxor(s3, s4), s2), s4), 0) + bit32.bxor(bit32.rrotate(s2, 6), bit32.rrotate(s2, 11), bit32.rrotate(s2, 25)), 0)
            s1 = bit32.bor(s1 + t1, 0)
            s5 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s7), 0) + bit32.bxor(bit32.rrotate(s6, 2), bit32.rrotate(s6, 13), bit32.rrotate(s6, 22)), 0)
            bc = ab
        end
        do
            w3 = bit32.bor(bit32.bor(bit32.bor(w3 + w12, 0) + bit32.bxor(bit32.rrotate(w4, 7), bit32.rrotate(w4, 18), bit32.rshift(w4, 3)), 0) + bit32.bxor(bit32.rrotate(w1, 17), bit32.rrotate(w1, 19), bit32.rshift(w1, 10)), 0)
            local ab = bit32.bxor(s5, s6)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s4 + 0x34b0bcb5, 0) + w3, 0) + bit32.bxor(bit32.band(bit32.bxor(s2, s3), s1), s3), 0) + bit32.bxor(bit32.rrotate(s1, 6), bit32.rrotate(s1, 11), bit32.rrotate(s1, 25)), 0)
            s0 = bit32.bor(s0 + t1, 0)
            s4 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s6), 0) + bit32.bxor(bit32.rrotate(s5, 2), bit32.rrotate(s5, 13), bit32.rrotate(s5, 22)), 0)
            bc = ab
        end
        do
            w4 = bit32.bor(bit32.bor(bit32.bor(w4 + w13, 0) + bit32.bxor(bit32.rrotate(w5, 7), bit32.rrotate(w5, 18), bit32.rshift(w5, 3)), 0) + bit32.bxor(bit32.rrotate(w2, 17), bit32.rrotate(w2, 19), bit32.rshift(w2, 10)), 0)
            local ab = bit32.bxor(s4, s5)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s3 + 0x391c0cb3, 0) + w4, 0) + bit32.bxor(bit32.band(bit32.bxor(s1, s2), s0), s2), 0) + bit32.bxor(bit32.rrotate(s0, 6), bit32.rrotate(s0, 11), bit32.rrotate(s0, 25)), 0)
            s7 = bit32.bor(s7 + t1, 0)
            s3 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s5), 0) + bit32.bxor(bit32.rrotate(s4, 2), bit32.rrotate(s4, 13), bit32.rrotate(s4, 22)), 0)
            bc = ab
        end
        do
            w5 = bit32.bor(bit32.bor(bit32.bor(w5 + w14, 0) + bit32.bxor(bit32.rrotate(w6, 7), bit32.rrotate(w6, 18), bit32.rshift(w6, 3)), 0) + bit32.bxor(bit32.rrotate(w3, 17), bit32.rrotate(w3, 19), bit32.rshift(w3, 10)), 0)
            local ab = bit32.bxor(s3, s4)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s2 + 0x4ed8aa4a, 0) + w5, 0) + bit32.bxor(bit32.band(bit32.bxor(s0, s1), s7), s1), 0) + bit32.bxor(bit32.rrotate(s7, 6), bit32.rrotate(s7, 11), bit32.rrotate(s7, 25)), 0)
            s6 = bit32.bor(s6 + t1, 0)
            s2 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s4), 0) + bit32.bxor(bit32.rrotate(s3, 2), bit32.rrotate(s3, 13), bit32.rrotate(s3, 22)), 0)
            bc = ab
        end
        do
            w6 = bit32.bor(bit32.bor(bit32.bor(w6 + w15, 0) + bit32.bxor(bit32.rrotate(w7, 7), bit32.rrotate(w7, 18), bit32.rshift(w7, 3)), 0) + bit32.bxor(bit32.rrotate(w4, 17), bit32.rrotate(w4, 19), bit32.rshift(w4, 10)), 0)
            local ab = bit32.bxor(s2, s3)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s1 + 0x5b9cca4f, 0) + w6, 0) + bit32.bxor(bit32.band(bit32.bxor(s7, s0), s6), s0), 0) + bit32.bxor(bit32.rrotate(s6, 6), bit32.rrotate(s6, 11), bit32.rrotate(s6, 25)), 0)
            s5 = bit32.bor(s5 + t1, 0)
            s1 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s3), 0) + bit32.bxor(bit32.rrotate(s2, 2), bit32.rrotate(s2, 13), bit32.rrotate(s2, 22)), 0)
            bc = ab
        end
        do
            w7 = bit32.bor(bit32.bor(bit32.bor(w7 + w0, 0) + bit32.bxor(bit32.rrotate(w8, 7), bit32.rrotate(w8, 18), bit32.rshift(w8, 3)), 0) + bit32.bxor(bit32.rrotate(w5, 17), bit32.rrotate(w5, 19), bit32.rshift(w5, 10)), 0)
            local ab = bit32.bxor(s1, s2)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s0 + 0x682e6ff3, 0) + w7, 0) + bit32.bxor(bit32.band(bit32.bxor(s6, s7), s5), s7), 0) + bit32.bxor(bit32.rrotate(s5, 6), bit32.rrotate(s5, 11), bit32.rrotate(s5, 25)), 0)
            s4 = bit32.bor(s4 + t1, 0)
            s0 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s2), 0) + bit32.bxor(bit32.rrotate(s1, 2), bit32.rrotate(s1, 13), bit32.rrotate(s1, 22)), 0)
            bc = ab
        end
        do
            w8 = bit32.bor(bit32.bor(bit32.bor(w8 + w1, 0) + bit32.bxor(bit32.rrotate(w9, 7), bit32.rrotate(w9, 18), bit32.rshift(w9, 3)), 0) + bit32.bxor(bit32.rrotate(w6, 17), bit32.rrotate(w6, 19), bit32.rshift(w6, 10)), 0)
            local ab = bit32.bxor(s0, s1)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s7 + 0x748f82ee, 0) + w8, 0) + bit32.bxor(bit32.band(bit32.bxor(s5, s6), s4), s6), 0) + bit32.bxor(bit32.rrotate(s4, 6), bit32.rrotate(s4, 11), bit32.rrotate(s4, 25)), 0)
            s3 = bit32.bor(s3 + t1, 0)
            s7 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s1), 0) + bit32.bxor(bit32.rrotate(s0, 2), bit32.rrotate(s0, 13), bit32.rrotate(s0, 22)), 0)
            bc = ab
        end
        do
            w9 = bit32.bor(bit32.bor(bit32.bor(w9 + w2, 0) + bit32.bxor(bit32.rrotate(w10, 7), bit32.rrotate(w10, 18), bit32.rshift(w10, 3)), 0) + bit32.bxor(bit32.rrotate(w7, 17), bit32.rrotate(w7, 19), bit32.rshift(w7, 10)), 0)
            local ab = bit32.bxor(s7, s0)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s6 + 0x78a5636f, 0) + w9, 0) + bit32.bxor(bit32.band(bit32.bxor(s4, s5), s3), s5), 0) + bit32.bxor(bit32.rrotate(s3, 6), bit32.rrotate(s3, 11), bit32.rrotate(s3, 25)), 0)
            s2 = bit32.bor(s2 + t1, 0)
            s6 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s0), 0) + bit32.bxor(bit32.rrotate(s7, 2), bit32.rrotate(s7, 13), bit32.rrotate(s7, 22)), 0)
            bc = ab
        end
        do
            w10 = bit32.bor(bit32.bor(bit32.bor(w10 + w3, 0) + bit32.bxor(bit32.rrotate(w11, 7), bit32.rrotate(w11, 18), bit32.rshift(w11, 3)), 0) + bit32.bxor(bit32.rrotate(w8, 17), bit32.rrotate(w8, 19), bit32.rshift(w8, 10)), 0)
            local ab = bit32.bxor(s6, s7)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s5 + 0x84c87814, 0) + w10, 0) + bit32.bxor(bit32.band(bit32.bxor(s3, s4), s2), s4), 0) + bit32.bxor(bit32.rrotate(s2, 6), bit32.rrotate(s2, 11), bit32.rrotate(s2, 25)), 0)
            s1 = bit32.bor(s1 + t1, 0)
            s5 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s7), 0) + bit32.bxor(bit32.rrotate(s6, 2), bit32.rrotate(s6, 13), bit32.rrotate(s6, 22)), 0)
            bc = ab
        end
        do
            w11 = bit32.bor(bit32.bor(bit32.bor(w11 + w4, 0) + bit32.bxor(bit32.rrotate(w12, 7), bit32.rrotate(w12, 18), bit32.rshift(w12, 3)), 0) + bit32.bxor(bit32.rrotate(w9, 17), bit32.rrotate(w9, 19), bit32.rshift(w9, 10)), 0)
            local ab = bit32.bxor(s5, s6)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s4 + 0x8cc70208, 0) + w11, 0) + bit32.bxor(bit32.band(bit32.bxor(s2, s3), s1), s3), 0) + bit32.bxor(bit32.rrotate(s1, 6), bit32.rrotate(s1, 11), bit32.rrotate(s1, 25)), 0)
            s0 = bit32.bor(s0 + t1, 0)
            s4 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s6), 0) + bit32.bxor(bit32.rrotate(s5, 2), bit32.rrotate(s5, 13), bit32.rrotate(s5, 22)), 0)
            bc = ab
        end
        do
            w12 = bit32.bor(bit32.bor(bit32.bor(w12 + w5, 0) + bit32.bxor(bit32.rrotate(w13, 7), bit32.rrotate(w13, 18), bit32.rshift(w13, 3)), 0) + bit32.bxor(bit32.rrotate(w10, 17), bit32.rrotate(w10, 19), bit32.rshift(w10, 10)), 0)
            local ab = bit32.bxor(s4, s5)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s3 + 0x90befffa, 0) + w12, 0) + bit32.bxor(bit32.band(bit32.bxor(s1, s2), s0), s2), 0) + bit32.bxor(bit32.rrotate(s0, 6), bit32.rrotate(s0, 11), bit32.rrotate(s0, 25)), 0)
            s7 = bit32.bor(s7 + t1, 0)
            s3 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s5), 0) + bit32.bxor(bit32.rrotate(s4, 2), bit32.rrotate(s4, 13), bit32.rrotate(s4, 22)), 0)
            bc = ab
        end
        do
            w13 = bit32.bor(bit32.bor(bit32.bor(w13 + w6, 0) + bit32.bxor(bit32.rrotate(w14, 7), bit32.rrotate(w14, 18), bit32.rshift(w14, 3)), 0) + bit32.bxor(bit32.rrotate(w11, 17), bit32.rrotate(w11, 19), bit32.rshift(w11, 10)), 0)
            local ab = bit32.bxor(s3, s4)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s2 + 0xa4506ceb, 0) + w13, 0) + bit32.bxor(bit32.band(bit32.bxor(s0, s1), s7), s1), 0) + bit32.bxor(bit32.rrotate(s7, 6), bit32.rrotate(s7, 11), bit32.rrotate(s7, 25)), 0)
            s6 = bit32.bor(s6 + t1, 0)
            s2 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s4), 0) + bit32.bxor(bit32.rrotate(s3, 2), bit32.rrotate(s3, 13), bit32.rrotate(s3, 22)), 0)
            bc = ab
        end
        do
            w14 = bit32.bor(bit32.bor(bit32.bor(w14 + w7, 0) + bit32.bxor(bit32.rrotate(w15, 7), bit32.rrotate(w15, 18), bit32.rshift(w15, 3)), 0) + bit32.bxor(bit32.rrotate(w12, 17), bit32.rrotate(w12, 19), bit32.rshift(w12, 10)), 0)
            local ab = bit32.bxor(s2, s3)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s1 + 0xbef9a3f7, 0) + w14, 0) + bit32.bxor(bit32.band(bit32.bxor(s7, s0), s6), s0), 0) + bit32.bxor(bit32.rrotate(s6, 6), bit32.rrotate(s6, 11), bit32.rrotate(s6, 25)), 0)
            s5 = bit32.bor(s5 + t1, 0)
            s1 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s3), 0) + bit32.bxor(bit32.rrotate(s2, 2), bit32.rrotate(s2, 13), bit32.rrotate(s2, 22)), 0)
            bc = ab
        end
        do
            w15 = bit32.bor(bit32.bor(bit32.bor(w15 + w8, 0) + bit32.bxor(bit32.rrotate(w0, 7), bit32.rrotate(w0, 18), bit32.rshift(w0, 3)), 0) + bit32.bxor(bit32.rrotate(w13, 17), bit32.rrotate(w13, 19), bit32.rshift(w13, 10)), 0)
            local ab = bit32.bxor(s1, s2)
            local t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s0 + 0xc67178f2, 0) + w15, 0) + bit32.bxor(bit32.band(bit32.bxor(s6, s7), s5), s7), 0) + bit32.bxor(bit32.rrotate(s5, 6), bit32.rrotate(s5, 11), bit32.rrotate(s5, 25)), 0)
            s4 = bit32.bor(s4 + t1, 0)
            s0 = bit32.bor(bit32.bor(t1 + bit32.bxor(bit32.band(bc, ab), s2), 0) + bit32.bxor(bit32.rrotate(s1, 2), bit32.rrotate(s1, 13), bit32.rrotate(s1, 22)), 0)
            bc = ab
        end
        buffer.writeu32(state, 0, bit32.bor(buffer.readu32(state, 0) + s0, 0))
        buffer.writeu32(state, 4, bit32.bor(buffer.readu32(state, 4) + s1, 0))
        buffer.writeu32(state, 8, bit32.bor(buffer.readu32(state, 8) + s2, 0))
        buffer.writeu32(state, 12, bit32.bor(buffer.readu32(state, 12) + s3, 0))
        buffer.writeu32(state, 16, bit32.bor(buffer.readu32(state, 16) + s4, 0))
        buffer.writeu32(state, 20, bit32.bor(buffer.readu32(state, 20) + s5, 0))
        buffer.writeu32(state, 24, bit32.bor(buffer.readu32(state, 24) + s6, 0))
        buffer.writeu32(state, 28, bit32.bor(buffer.readu32(state, 28) + s7, 0))
    end end
end

local IV_256 = { 0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19 }
local IV_224 = { 0xc1059ed8, 0x367cd507, 0x3070dd17, 0xf70e5939, 0xffc00b31, 0x68581511, 0x64f98fa7, 0xbefa4fa4 }

local tail = buffer.create(128)

local function digest(message, iv, outputBytes: number)
    local state = buffer.create(32)
    for i = 1, 8 do
        do local _v3 = (i - 1) * 4; local _v2 = iv[i]; if _v2 == nil then _rivet_past_end(iv, i, "iv[i]", "sha256-unrolled.rivet:549") end; buffer.writeu32(state, _v3, _v2) end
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
    for i = 1, outputBytes // 4 do
        buffer.writeu32(out, (i - 1) * 4, bit32.byteswap(buffer.readu32(state, (i - 1) * 4)))
    end
    return out
end

local function sha256(message)
    return digest(message, IV_256, 32)
end

local function sha224(message)
    return digest(message, IV_224, 28)
end
