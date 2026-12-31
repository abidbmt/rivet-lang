-- How wide each letter of Roblox's fonts is, for `rivet story`'s own layout: `python3 tests/screens/letters.py` runs
-- this on a real server. Roblox gives each letter whole pixels, rounded up, so each size asked about narrows down how
-- wide the letter is for its height. Printed in 10,000ths of it.
local TextService = game:GetService("TextService")
local ANY = Vector2.new(1e6, 1e6)
local ALL = { 73, 100 }
for size = 5, 60 do
	table.insert(ALL, size)
end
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

-- Where most of the ranges lie over each other, each given as its two ends, and how many do.
local function most(ends: { { number } }): (number, number, number)
	table.sort(ends, function(x, y)
		return x[1] < y[1]
	end)
	local n, best, low, high = 0, 0, 0, 0
	for i, x in ends do
		n += x[2]
		if n > best then
			best, low, high = n, x[1], ends[i + 1][1]
		end
	end
	return best, low, high
end

local function wide(letter: string, font: Enum.Font): number
	local ends = {}
	for _, size in ALL do
		local whole = whole_wide(letter, font, size)
		table.insert(ends, { (whole - 0.9) / size, 1 })
		table.insert(ends, { (whole + 0.1) / size, -1 })
	end
	local _, low, high = most(ends)
	return math.round((low + high) * 5000)
end

-- Beside certain others a letter is wider or narrower ("Ty", "ke"): Roblox adds that to its share and rounds it up then.
-- So each pair is asked at each size, and what most of them allow is its number, the same one for as many as it fits.
-- Gives lines: that number, and after each tab a letter and those that it stands before.
local function beside(font: Enum.Font, shares: { number }): { string }
	local alone = {}
	for _, size in ALL do
		alone[size] = {}
		for n, letter in plain do
			alone[size][n] = whole_wide(letter, font, size)
		end
	end
	-- How wide `a` is before `b`. A space at the end doesn't count, so a bar follows it.
	local bar = string.byte("|") - 31
	local function before(a: number, b: number, size: number): number
		if b == 1 then
			return whole_wide(plain[a] .. " |", font, size) - alone[size][1] - alone[size][bar]
		end
		return whole_wide(plain[a] .. plain[b], font, size) - alone[size][b]
	end
	local found = {}
	for a = 1, #plain do
		for b = 1, #plain do
			if a == 1 and b == 1 or before(a, b, 100) == alone[100][a] and before(a, b, 73) == alone[73][a] then
				continue
			end
			local ends = {}
			local none = 0
			for _, size in ALL do
				local whole = before(a, b, size)
				local low, high = (whole - 0.9) * 10000 / size - shares[a], (whole + 0.1) * 10000 / size - shares[a]
				table.insert(ends, { low, 1 })
				table.insert(ends, { high, -1 })
				none += if low < 0 and high >= 0 then 1 else 0
			end
			local best, low, high = most(ends)
			if best > none then
				low, high = math.ceil(low), math.floor(high)
				if low > high then
					low = high
				end
				table.insert(found, { a = a, b = b, low = low, high = high })
			end
		end
	end
	table.sort(found, function(x, y)
		return if x.high ~= y.high then x.high < y.high elseif x.a ~= y.a then x.a < y.a else x.b < y.b
	end)
	local lines = {}
	while #found > 0 do
		local number = found[1].high
		local groups, left = {}, {}
		for _, x in found do
			if x.low <= number then
				groups[x.a] = (groups[x.a] or "") .. plain[x.b]
			else
				table.insert(left, x)
			end
		end
		local line = { tostring(number) }
		for a = 1, #plain do
			if groups[a] then
				table.insert(line, plain[a] .. groups[a])
			end
		end
		table.insert(lines, table.concat(line, "\t"))
		found = left
	end
	return lines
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
	print("beside", font.Name, game:GetService("HttpService"):JSONEncode(beside(font, out)))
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
