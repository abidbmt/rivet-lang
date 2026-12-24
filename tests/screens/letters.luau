-- How wide each letter of Roblox's fonts is, for `rivet story`'s own layout: `python3 tests/screens/letters.py` runs
-- this on a real server. Roblox gives each letter whole pixels, rounded up, so each size asked about narrows down how
-- wide the letter is for its height. Printed in 10,000ths of it.
local TextService = game:GetService("TextService")
local ANY = Vector2.new(1e6, 1e6)
local SIZES = { 100, 97, 89, 83, 79, 73, 71, 67, 61, 59, 53, 47, 43, 41, 37, 31, 29, 23, 19 }
local plain, more = {}, {}

for c = 32, 126 do
	table.insert(plain, utf8.char(c))
end

for c = 161, 383 do
	if c ~= 173 then
		table.insert(more, utf8.char(c))
	end
end

for _, c in {
	0x2013, 0x2014, 0x2018, 0x2019, 0x201C, 0x201D, 0x2022, 0x2026, 0x20AC, 0x2190, 0x2191, 0x2192, 0x2193, 0x25B2,
	0x25BA, 0x25BC, 0x25C4, 0x25CB, 0x25CF, 0x2605, 0x2713, 0x2715, 0x2717, 0x3042, 0x4E2D, 0xAC00, 0x1F600,
} do
	table.insert(more, utf8.char(c))
end

for c = 0x410, 0x44F do
	table.insert(more, utf8.char(c))
end

local function wide(letter: string, font: Enum.Font): number
	local low, high = 0, 10

	for _, size in SIZES do
		-- A space at a text's end doesn't count, so it is asked between two bars. A letter alone: Garamond joins two of `a`
		-- into one narrower sign.
		local w = if letter == " " then (TextService:GetTextSize("|" .. string.rep(letter, 20) .. "|", size, font, ANY).X
			- TextService:GetTextSize("||", size, font, ANY).X) / 20
			else TextService:GetTextSize(letter, size, font, ANY).X
		local whole = math.round(w)
		low = math.max(low, (whole - 1) / size)
		high = math.min(high, whole / size)
	end

	return math.round(if high < low then high * 10000 else (low + high) * 5000)
end

for _, font in Enum.Font:GetEnumItems() do
	if font == Enum.Font.Unknown then
		continue
	end

	local out = {}

	for _, letter in plain do
		table.insert(out, wide(letter, font))
	end

	print("font", font.Name, table.concat(out, " "))
	task.wait()
end

local out = {}

for _, letter in more do
	table.insert(out, `{utf8.codepoint(letter)}:{wide(letter, Enum.Font.BuilderSans)}`)
end

print("more", table.concat(out, " "))

-- The signs that none of its fonts has, as ranges: Roblox shows an empty box for them, which is as wide as for a letter
-- nobody has given a meaning yet. Fonts for whole languages, such as Chinese, come to a player when a text needs them, and
-- a server hasn't them, so only signs are asked about.
local FONTS = { Enum.Font.BuilderSans, Enum.Font.Legacy, Enum.Font.SourceSans }

local function lacks(c: number): boolean
	for _, font in FONTS do
		if TextService:GetTextSize(utf8.char(c), 100, font, ANY).X ~= TextService:GetTextSize("\u{378}", 100, font, ANY).X then
			return false
		end
	end

	return true
end

local gone = {}

for _, range in { { 0x2000, 0x2BFF }, { 0x1F000, 0x1FAFF } } do
	local from: number? = nil

	for c = range[1], range[2] + 1 do
		local is_gone = c <= range[2] and lacks(c)

		if is_gone and from == nil then
			from = c
		elseif not is_gone and from ~= nil then
			table.insert(gone, `{from}-{c - 1}`)
			from = nil
		end
	end
end

print("lacks", table.concat(gone, " "))
