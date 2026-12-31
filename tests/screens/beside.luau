-- Which letters stand nearer to certain others or farther from them ("Ty", "ke"), and by how much: `letters.py` runs this
-- on a real server in parts, after letters.luau.
--
-- It writes these before it: `PART`, which of `PARTS`; `UNDER`, the letter under each mark ("AÀÁ CÇ"); and
-- `FONTS`, for each font its letters as `[code] = { units, height, "own" or "behind" }`: how many units it is wide, how
-- many a line of its font is high, and whether it has the letter itself or as BuilderSans has it; and `HALVES`, the fonts that give half of a nearness to each letter.
local HttpService = game:GetService("HttpService")
local BEHIND = "BuilderSans"
local under: { [number]: number } = {}
for group in string.gmatch(UNDER, "%S+") do
	for _, code in utf8.codes(string.sub(group, 2)) do
		under[code] = string.byte(group)
	end
end

-- By how much `a` is nearer to `b` or farther from it, as screen.luau finds it: as this font has them, or the one behind
-- it, from which both come, or the letters under their marks.
local function nearer(f, a: number, b: number, behind: any?): number?
	local by = f.by[a * 65536 + b]
	if by == nil then
		if behind and f.letters[a][3] == "behind" and f.letters[b][3] == "behind" then
			return nearer(behind, a, b)
		end
		by = f.by[(under[a] or a) * 65536 + (under[b] or b)]
	end
	return if by == 0 then nil else by
end

-- One number for as many of those that were found as it fits, and letters that stand before the same ones once.
local function told(f, found, name: string?)
	table.sort(found, function(x, y)
		return if x.high ~= y.high then x.high < y.high elseif x.a ~= y.a then x.a < y.a else x.b < y.b
	end)
	while #found > 0 do
		local number = found[1].high
		local those, order, left = {}, {}, {}
		for _, x in found do
			if x.low <= number and (number ~= 0) == (x.high ~= 0) then
				f.by[x.a * 65536 + x.b] = number
				if those[x.a] == nil then
					those[x.a] = {}
					table.insert(order, x.a)
				end
				table.insert(those[x.a], utf8.char(x.b))
			else
				table.insert(left, x)
			end
		end
		local out = { tostring(number) }
		local place = {}
		for _, a in order do
			local before = table.concat(those[a])
			if place[before] == nil then
				table.insert(out, "")
				table.insert(out, before)
				place[before] = #out - 1
			end
			out[place[before]] ..= utf8.char(a)
		end
		if name then
			print("beside", name, HttpService:JSONEncode(out))
		end
		found = left
	end
end

-- Which script a letter belongs to: 1 Latin, 2 Greek, 3 Cyrillic, 0 what stands beside letters of any. Roblox lets letters
-- come nearer to each other only within one script. Signs take that of the letters before them, and those at the very
-- beginning of a text have none: "/z" is wider than the end of "a/z" (0.753, 2026-12-31).
local function script(code: number): number
	return if code >= 65 and code <= 90 or code >= 97 and code <= 122 or code == 170 or code == 186
			or code >= 192 and code <= 591 and code ~= 215 and code ~= 247
		then 1
		elseif code >= 880 and code <= 1023 and code ~= 903 then 2
		elseif code >= 1024 and code <= 1327 then 3
		elseif code >= 0xE100 and code < 0xE200 then 1
		else 0
end
local BEFORE = {
	"nmhxoeuabcdfgijklpqrstvwyzHNMIEOABCDFGJKLPQRSTUVWXYZ", "ονμηιαβγδεζθκλξπρστυφχψωΗΝΜΙΕΟ", "онмишцщпеабвгдхкНМИОПШ",
}
-- What letters became as one sign ("fi") gets a letter's number that nobody uses, so that what comes nearer to it is found too.
local ONE = 0xE100

local function read(name: string, behind: any?, tells: boolean?)
	local font = (Enum.Font :: any)[name]
	loaded(font)
	local f = { letters = FONTS[name], by = {} }
	local function halves(a: number, b: number): boolean
		return HALVES[name] and f.letters[a][3] == "own" and f.letters[b][3] == "own"
	end
	local codes, sign = {}, {}
	for code in f.letters do
		table.insert(codes, code)
		sign[code] = utf8.char(code)
	end
	table.sort(codes)
	local function whole(text: string, size: number): number
		return text_wide(text, size, font)
	end
	local wide = {}
	for size = 5, 100 do
		local at = {}
		for _, code in codes do
			at[code] = whole(sign[code], size)
		end
		at[32] = math.round((whole("|" .. string.rep(" ", 20) .. "|", size) - whole("||", size)) / 20)
		wide[size] = at
	end
	-- In 64ths of a pixel for each unit, as many 65,536ths.
	local function scale(size: number, high: number): number
		return math.floor(64 * (size + 1) * 65536 / high)
	end
	local function fine(code: number, size: number): number
		return (f.letters[code][1] * scale(size, f.letters[code][2]) + 32768) // 65536 + 32
	end
	-- The sizes at which both letters are as wide as their units say.
	local true_at = {}
	for _, code in codes do
		local at = {}
		for size = 5, 100 do
			at[size] = fine(code, size) // 64 == wide[size][code]
		end
		true_at[code] = at
	end
	-- How wide two are together. A font with only an old table of pairs gives each of the two letters half of it.
	local function pair(a: number, b: number, size: number, by: number): number
		local more = by * scale(size, f.letters[a][2]) // 65536
		if halves(a, b) then
			return (fine(a, size) + more // 2) // 64 + (fine(b, size) + more - more // 2) // 64
		end
		return (fine(a, size) + more) // 64 + wide[size][b]
	end
	-- The two sizes at which one unit less, and one more, would soonest make another pixel.
	local telling = {}
	local function sizes(code: number, by: number): { number }
		local key = code * 65536 + by
		if telling[key] == nil then
			local less, more, two = math.huge, math.huge, {}
			for size = 5, 100 do
				if true_at[code][size] then
					local s = scale(size, f.letters[code][2])
					local over = (fine(code, size) + by * s // 65536) % 64
					if (over + 1) / s < less then
						less, two[1] = (over + 1) / s, size
					end
					if (64 - over) / s < more then
						more, two[2] = (64 - over) / s, size
					end
				end
			end
			telling[key] = if two[1] then two else { 100, 59 }
		end
		return telling[key]
	end
	-- A letter that a sign may stand after, of the script of what follows, and that comes no nearer to it.
	local first = {}
	local function after(a: number, of: number): number?
		local key = a * 4 + of
		if first[key] == nil then
			first[key] = false
			for _, code in utf8.codes(BEFORE[of]) do
				local none = f.letters[code] ~= nil
				for _, size in { 59, 71, 83, 100 } do
					none = none and whole(sign[code] .. if a == 32 then " |" else sign[a], size) == wide[size][code] + wide[size][a] + if a == 32 then wide[size][124] else 0
				end
				if none then
					first[key] = code
					break
				end
			end
		end
		return first[key] or nil
	end

	-- How high a line is for most of its letters.
	local many, base = {}, 0
	for code = 33, 126 do
		local high = f.letters[code][2]
		many[high] = (many[high] or 0) + 1
		base = if many[high] > (many[base] or 0) then high else base
	end
	local joined = {}
	-- How many units one sign has that is as wide as `text` at each size, if there is one.
	local function as_one(text: string, high: number): number?
		local about = math.round(whole(text, 100) * high / 101)
		local best, units = 0, 0
		for by = about - 25, about + 25 do
			local n = 0
			for size = 5, 100, 5 do
				n += if ((by * scale(size, high) + 32768) // 65536 + 32) // 64 == whole(text, size) then 1 else 0
			end
			if n == 20 then
				n = 0
				for size = 5, 100 do
					n += if ((by * scale(size, high) + 32768) // 65536 + 32) // 64 == whole(text, size) then 1 else 0
				end
				if n > best then
					best, units = n, by
				end
			end
		end
		return if best >= 95 then units else nil
	end

	-- Finds by how much `b` lets `a` come nearer, if it isn't as `nearer` says.
	local function compare(a: number, b: number, found: { any })
		local of = script(b)
		local p = if script(a) == 0 then after(a, if of == 0 then 1 else of) else nil
		-- A space at a text's end doesn't count, so a bar follows it.
		local text = (if p then sign[p] else "") .. sign[a] .. if b == 32 then " |" else sign[b]
		local function both(size: number): number
			return whole(text, size) - (if p then wide[size][p] else 0) - if b == 32 then wide[size][124] else 0
		end
		local by, off = nearer(f, a, b, behind), false
		local half = halves(a, b)
		for _, code in if half then { a, b } else { a } do
			for _, size in sizes(code, if half then (by or 0) // 2 else by or 0) do
				off = off or both(size) ~= if by then pair(a, b, size, by) else wide[size][a] + wide[size][b]
			end
		end
		if off then
			local is, none, all = {}, 0, 0
			for size = 5, 100 do
				if true_at[a][size] and (not half or true_at[b][size]) then
					is[size] = both(size)
					none += if is[size] == wide[size][a] + wide[size][b] then 1 else 0
					all += 1
				end
			end
			local best, low, high = 0, 0, 0
			if half then
				local about = math.round((both(100) - wide[100][a] - wide[100][b]) * f.letters[a][2] / 101)
				for try = about - 45, about + 45 do
					local n = 0
					for size, w in is do
						n += if pair(a, b, size, try) == w then 1 else 0
					end
					if n > best then
						best, low, high = n, try, try
					elseif n == best and try == high + 1 then
						high = try
					end
				end
			else
				local ends, n = {}, 0
				for size, w in is do
					local s = scale(size, f.letters[a][2])
					local least = 64 * (w - wide[size][b]) - fine(a, size)
					table.insert(ends, { math.ceil(least * 65536 / s), 1 })
					table.insert(ends, { math.ceil((least + 64) * 65536 / s) - 0.5, -1 })
				end
				table.sort(ends, function(x, y)
					return x[1] < y[1]
				end)
				for j, x in ends do
					n += x[2]
					if n > best then
						best, low, high = n, math.ceil(x[1]), math.floor(ends[j + 1][1])
					end
				end
			end
			local one = if (best < all - 2 or low + f.letters[a][1] <= 1) and a < 127 and b < 127 and of ~= 0 and of == script(a) then as_one(text, base) else nil
			if one then
				joined[text] = one
			elseif best > none then
				table.insert(found, { a = a, b = b, low = math.min(low, high), high = high })
			elseif by then
				table.insert(found, { a = a, b = b, low = 0, high = 0 })
			end
		end
	end
	-- First those with no mark, then what became one sign, then those with marks, which mostly go as the letters under them.
	local function all_of(marked: boolean)
		local found = {}
		for i, a in codes do
			for _, b in codes do
				if marked == (under[a] ~= nil or under[b] ~= nil) and not (a == 32 and b == 32) then
					compare(a, b, found)
				end
			end
			if i % 20 == 0 then
				task.wait()
			end
		end
		told(f, found, if tells then name else nil)
	end
	all_of(false)
	-- Three that are one ("ffi").
	local three = {}
	for two in joined do
		for code = 97, 122 do
			local c = string.char(code)
			for _, text in { two .. c, c .. two } do
				local apart = math.abs(whole(text, 100) - whole(two, 100) - wide[100][code]) + math.abs(whole(text, 83) - whole(two, 83) - wide[83][code])
				three[text] = if apart > 0 and three[text] == nil then as_one(text, base) else three[text]
			end
		end
	end
	for text, units in three do
		joined[text] = units
	end
	local names, found = {}, {}
	for text in joined do
		table.insert(names, text)
	end
	table.sort(names)
	for i, text in names do
		local code = ONE + i
		f.letters[code] = { joined[text], base, "own" }
		sign[code], true_at[code] = text, {}
		for size = 5, 100 do
			wide[size][code] = whole(text, size)
			true_at[code][size] = fine(code, size) // 64 == wide[size][code]
		end
		for b = 32, 126 do
			compare(b, code, found)
			compare(code, b, found)
		end
		task.wait()
	end
	told(f, found, if tells then name else nil)
	if tells and #names > 0 then
		for i, text in names do
			names[i] = `{text} {joined[text]}`
		end
		print("joined", name, table.concat(names, "\t"))
	end
	all_of(true)
	return f
end

local behind = read(BEHIND)
for n, font in Enum.Font:GetEnumItems() do
	if FONTS[font.Name] == nil or n % PARTS ~= PART then
		continue
	end
	read(font.Name, if font.Name == BEHIND then nil else behind, true)
	task.wait()
end
