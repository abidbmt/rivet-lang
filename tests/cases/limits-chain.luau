--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from limits-chain.rivet at -O1. Edit the Rivet file, not this one.
local function mark(k: number)
	print(k)
	return k
end

local _1 = mark(0) * 2 + mark(1) + mark(2) + mark(3) * 2 + mark(4) - mark(5) + mark(6) * 2 + mark(7) + mark(8) + mark(9) * 2 + mark(10) + mark(11) + mark(12) * 2 + mark(13) + mark(14) + mark(15) * 2 + mark(16) + mark(17) + mark(18) * 2 + mark(19) + mark(20) + mark(21) * 2 + mark(22) + mark(23) + mark(24) * 2 + mark(25) + mark(26) + mark(27) * 2 + mark(28) + mark(29) + mark(30) * 2 + mark(31)
local total: number = _1 + mark(32) + mark(33) * 2 + mark(34) + mark(35) + mark(36) * 2 + mark(37) + mark(38) + mark(39) * 2
print(total)

local function word(k: number)
	return `w{k}`
end

local _2 = word(0) .. "," .. word(1) .. "," .. word(2) .. "," .. word(3) .. "," .. word(4) .. "," .. word(5) .. "," .. word(6) .. "," .. word(7) .. "," .. word(8) .. "," .. word(9) .. "," .. word(10) .. "," .. word(11) .. "," .. word(12) .. "," .. word(13) .. "," .. word(14) .. "," .. word(15) .. ","
_2 = _2 .. word(16) .. "," .. word(17) .. "," .. word(18) .. "," .. word(19) .. "," .. word(20) .. "," .. word(21) .. "," .. word(22) .. "," .. word(23) .. "," .. word(24) .. "," .. word(25) .. "," .. word(26) .. "," .. word(27) .. "," .. word(28) .. "," .. word(29) .. "," .. word(30) .. "," .. word(31) .. ","
local joined: string = _2 .. word(32) .. "," .. word(33) .. "," .. word(34) .. "," .. word(35) .. "," .. word(36) .. "," .. word(37) .. "," .. word(38) .. "," .. word(39)
print(joined)
local _3 = `<{mark(0)}><{mark(1)}><{mark(2)}><{mark(3)}><{mark(4)}><{mark(5)}><{mark(6)}><{mark(7)}><{mark(8)}><{mark(9)}><{mark(10)}><{mark(11)}><{mark(12)}><{mark(13)}><{mark(14)}><{mark(15)}><{mark(16)}><{mark(17)}><{mark(18)}><{mark(19)}><{mark(20)}><{mark(21)}><{mark(22)}><{mark(23)}><{mark(24)}><{mark(25)}><{mark(26)}><{mark(27)}><{mark(28)}><{mark(29)}><{mark(30)}><{mark(31)}><`
local said: string = _3 .. `{mark(32)}><{mark(33)}><{mark(34)}><{mark(35)}><{mark(36)}><{mark(37)}><{mark(38)}><{mark(39)}>`
print(said)
return nil
