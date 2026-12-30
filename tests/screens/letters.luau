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

-- A space at a text's end doesn't count, so it is asked between two bars. A letter alone: Garamond joins two of `a`
-- into one narrower sign.
local function whole_wide(letter: string, font: Enum.Font, size: number): number
	return math.round(
		if letter == " " then (TextService:GetTextSize("|" .. string.rep(letter, 20) .. "|", size, font, ANY).X
			- TextService:GetTextSize("||", size, font, ANY).X) / 20
			else TextService:GetTextSize(letter, size, font, ANY).X
	)
end

local function wide(letter: string, font: Enum.Font): number
	local low, high = 0, 10

	for _, size in SIZES do
		local whole = whole_wide(letter, font, size)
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
	-- A font is drawn to look well at each size, so some letters are a pixel narrower or wider there than their share.
	local sizes = {}

	for size = 5, 60 do
		local less, wider = "", ""

		for n, letter in plain do
			local off = whole_wide(letter, font, size) - math.ceil(out[n] * size / 10000 - 0.1)

			if off < 0 then
				less ..= letter
			elseif off > 0 then
				wider ..= letter
			end

			if math.abs(off) > 1 then
				print("far", font.Name, size, letter, off)
			end
		end

		table.insert(sizes, { less, wider })
	end

	print("sizes", font.Name, game:GetService("HttpService"):JSONEncode(sizes))
	task.wait()
end

local out = {}

-- A server hasn't the fonts of Chinese, Japanese and Korean, which a player's Roblox fetches: there a letter of theirs is
-- an empty box, as wide as a letter that nobody has given a meaning yet.
local box = wide("\u{378}", Enum.Font.BuilderSans)

for _, letter in more do
	if wide(letter, Enum.Font.BuilderSans) == box then
		continue
	end

	table.insert(out, `{utf8.codepoint(letter)}:{wide(letter, Enum.Font.BuilderSans)}`)
end

print("more", table.concat(out, " "))
