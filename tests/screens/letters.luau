-- How wide each letter and sign is in each of Roblox's fonts, at each size from 5 to 100: `letters.py` runs this on a
-- real server, in parts, and finds each one's share from it.
--
-- It writes these before it: `PART`, which of `PARTS`; `UNDER`, the letter under each mark ("AÀÁ CÇ"); and
-- `CODES`, what is asked besides the letters from 32 to 126, as "161-172 174-383".
local BEHIND = Enum.Font.BuilderSans
local under = {}
for group in string.gmatch(UNDER, "%S+") do
	for _, code in utf8.codes(string.sub(group, 2)) do
		under[code] = string.byte(group)
	end
end
local codes = {}
for from, to in string.gmatch(CODES, "(%d+)-(%d+)") do
	for code = tonumber(from) :: number, tonumber(to) :: number do
		table.insert(codes, code)
	end
end

-- Two digits for each size. A space at a text's end doesn't count, so 20 are asked between two bars. A letter alone:
-- Garamond joins two of `a` into one narrower sign.
local function widths(code: number, font: Enum.Font): string
	local out = {}
	for size = 5, 100 do
		local function whole(sign: string): number
			return text_wide(sign, size, font)
		end
		table.insert(out, string.format("%02x", if code == 32 then math.round((whole("|" .. string.rep(" ", 20) .. "|") - whole("||")) / 20) else whole(utf8.char(code))))
	end
	return table.concat(out)
end

local behind = {}
loaded(BEHIND)
for _, code in codes do
	behind[code] = widths(code, BEHIND)
end
for n, font in Enum.Font:GetEnumItems() do
	if font == Enum.Font.Unknown or font == Enum.Font.Legacy or n % PARTS ~= PART then
		continue
	end
	loaded(font)
	-- The empty box that a letter gets which a server hasn't: a player's Roblox may fetch it.
	local box = widths(0x378, font)
	local plain, out = {}, { box }
	for code = 32, 126 do
		plain[code] = widths(code, font)
		table.insert(out, plain[code])
	end
	for _, code in codes do
		local wide = widths(code, font)
		table.insert(out, if wide == box then "?" elseif wide == plain[under[code]] then "=" elseif font ~= BEHIND and wide == behind[code] then "b" else wide)
	end
	-- Roblox cuts a line off that is too long.
	for i = 1, #out, 150 do
		print("wide", font.Name, table.concat(out, " ", i, math.min(i + 149, #out)))
	end
	task.wait()
end
