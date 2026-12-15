-- By hand, with care: each player's name escaped, `&` first; commas, suffixes rounded down, the
-- plural, Polish's three forms, ordinals and Roman numerals each a function; each language's
-- lines a table, written with string.format, English for a language the game has none of.
return function(Packages)
	local commas = require(Packages.Game.commas)

	local function escape(text: string): string
		return (string.gsub(text, "[&<>\"']", {
			["&"] = "&amp;",
			["<"] = "&lt;",
			[">"] = "&gt;",
			['"'] = "&quot;",
			["'"] = "&apos;",
		}))
	end

	local SUFFIXES = { "K", "M", "B", "T", "Qd", "Qn", "Sx", "Sp", "Oc", "No", "Dc" }
	local function short(n: number): string
		local size = math.abs(n)
		if size < 1000 then
			return tostring(math.floor(n * 100) / 100)
		end
		local step = math.min(math.floor(math.log10(size) / 3), #SUFFIXES)
		local cut = size / 10 ^ (step * 3)
		local places = if cut < 10 then 2 elseif cut < 100 then 1 else 0
		local shown = math.floor(cut * 10 ^ places) / 10 ^ places
		return `{if n < 0 then "-" else ""}{shown}{SUFFIXES[step]}`
	end

	local function polish(n: number): string
		local tens, hundreds = n % 10, n % 100
		if n == 1 then
			return `{n} jajko`
		elseif tens >= 2 and tens <= 4 and (hundreds < 12 or hundreds > 14) then
			return `{n} jajka`
		end
		return `{n} jajek`
	end

	local function ordinal(n: number): string
		local hundreds = n % 100
		if hundreds >= 11 and hundreds <= 13 then
			return `{n}th`
		end
		local tens = n % 10
		return `{n}{if tens == 1 then "st" elseif tens == 2 then "nd" elseif tens == 3 then "rd" else "th"}`
	end

	local NUMERALS = {
		{ 1000, "M" },
		{ 900, "CM" },
		{ 500, "D" },
		{ 400, "CD" },
		{ 100, "C" },
		{ 90, "XC" },
		{ 50, "L" },
		{ 40, "XL" },
		{ 10, "X" },
		{ 9, "IX" },
		{ 5, "V" },
		{ 4, "IV" },
		{ 1, "I" },
	}
	local function roman(n: number): string
		local out = {}
		for _, pair in NUMERALS do
			while n >= pair[1] do
				table.insert(out, pair[2])
				n -= pair[1]
			end
		end
		return table.concat(out)
	end

	local LINES = {
		en = { ready_one = "%d egg ready", ready = "%d eggs ready" },
		es = { ready_one = "%d huevo listo", ready = "%d huevos listos" },
	}
	local function lines(locale: string)
		return LINES[string.sub(locale, 1, 2)] or LINES.en
	end

	return {
		rich = function(who: string, odds: number): string
			return `<b>{escape(who)}</b> hatched <font color="#FFD700">a Phoenix</font>, 1 in {commas(odds)}`
		end,
		grouped = commas,
		short = short,
		count = function(n: number): string
			return `{n} {if n == 1 then "egg" else "eggs"}`
		end,
		polish = polish,
		ordinal = ordinal,
		say = function(locale: string, n: number): string
			local said = lines(locale)
			return string.format(if n == 1 then said.ready_one else said.ready, n)
		end,
		lost = function(locale: string): string
			return string.format(lines(locale).hatch_ready, 3)
		end,
		bare = function(locale: string): string
			return string.format(lines(locale).ready)
		end,
		roman = roman,
	}
end
