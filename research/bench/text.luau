-- Pain 62: every library in the collection that puts text for players together, on game 26's
-- lines (Hatchery), beside the same by hand and in Anvil. Each version is a file in text/
-- (text/ts/src/ for the roblox-ts ones), written as its README or docs write it, and hands this
-- file whichever of these it has:
--   rich(name, odds)   `<b>Ana</b> hatched <font color="#FFD700">a Phoenix</font>, 1 in 12,345`
--   grouped(n)         12345 as "12,345"
--   short(n)           45600000 as "45.6M"
--   count(n)           "1 egg", "3 eggs"
--   polish(n)          the same in Polish: "1 jajko", "2 jajka", "5 jajek"
--   ordinal(n)         "1st", "22nd"
--   say(locale, n)     "3 eggs ready", "3 huevos listos" in es-mx; another language falls back to English
--   lost(locale)       a line the game names that no language has
--   bare(locale)       the line with its value left out
--   roman(n)           2026 as "MMXXVI"
--   extra              { { what, f } }: a call of its own the version names, such as its README's
-- The checks: what each writes for the same values, and what a player sees of the rich line: its
-- text with the tags taken out, by Roblox (a TextLabel's ContentText) on Roblox, and by `seen`
-- below off it. The costs: one call of each, 10,000 at a time, the middle of 5 rounds.
-- Built and run by research/bench/text.sh.
local ONLY = __only
local clock = os.clock
local CALLS, ROUNDS = 10000, 5

local names = {
	"by hand",
	"by hand unescaped",
	"Anvil",
	"formati",
	"rich-text-stream",
	"Markua",
	"Nevermore",
	"localize",
	"lexi",
	"cldr",
	"Roblox's translator",
	"formatting",
	"number-manipulator",
	"abbreviate",
	"FormatNumber",
	"Scribe",
	"Hydrogen",
	"AlyaNum",
	"SerikaNum",
	"roman-numerals",
	"Roblox's reading",
}
local files = {
	["by hand"] = "by-hand",
	["by hand unescaped"] = "by-hand-unescaped",
	["Anvil"] = "anvil",
	["formati"] = "formati",
	["rich-text-stream"] = "rich-text-stream",
	["Markua"] = "markua",
	["Nevermore"] = "nevermore",
	["localize"] = "localize",
	["lexi"] = "lexi",
	["cldr"] = "cldr",
	["Roblox's translator"] = "roblox-translator",
	["formatting"] = "formatting",
	["number-manipulator"] = "number-manipulator",
	["abbreviate"] = "abbreviate",
	["FormatNumber"] = "format-number",
	["Scribe"] = "scribe",
	["Hydrogen"] = "hydrogen",
	["AlyaNum"] = "alyanum",
	["SerikaNum"] = "serikanum",
	["roman-numerals"] = "roman-numerals",
}

-- Compiled roblox-ts asks ReplicatedStorage for rbxts_include, where roblox-ts puts it; the
-- versions' asks go to Packages, where it is (text.sh builds with --game=Game), and every other
-- service is Roblox's own.
__bench_game = {
	GetService = function(_, name)
		return if name == "ReplicatedStorage" then Packages else game:GetService(name)
	end,
}

-- Warnings are caught: a library's warning is one of its answers.
local said: { string }? = nil
local realwarn = warn
warn = function(...)
	if said then
		local parts = {}
		for i = 1, select("#", ...) do
			table.insert(parts, tostring((select(i, ...))))
		end
		table.insert(said, table.concat(parts, " "))
	else
		realwarn(...)
	end
end

local function cut(text: string, n: number)
	text = string.gsub(text, "\n", " / ")
	text = string.gsub(text, "^[%w%._%-%[%]\"@/ ]+:%d+: ", "")
	text = string.gsub(text, "table: 0x%x+", "table: 0x...")
	return if #text > n then string.sub(text, 1, n) .. "..." else text
end
local function probe(name: string, what: string, answer: any)
	print(`probe | {name} | {what} | {answer}`)
end
local function timed(name: string, what: string, us: number)
	print(string.format("time | %s | %s | %.3f us", name, what, us))
end
local function middle(list)
	table.sort(list)
	return list[(#list + 1) // 2]
end

-- What a player sees of rich text. On Roblox, a TextLabel's ContentText. Off Roblox, the bench's
-- reading of Roblox's rules (ui/rich-text.md): Roblox's tags taken out, the five escapes read.
local TAGS = {
	b = true,
	i = true,
	u = true,
	s = true,
	br = true,
	font = true,
	stroke = true,
	mark = true,
	uc = true,
	uppercase = true,
	sc = true,
	smallcaps = true,
}
local label: TextLabel? = nil
if not __standin then
	label = Instance.new("TextLabel")
	label.RichText = true
end
local function seen(text: string): string
	if label then
		label.Text = text
		return label.ContentText
	end
	local out = string.gsub(text, "<(/?)(%a+)([^<>]*)>", function(_, tag, _)
		return if TAGS[string.lower(tag)] then (if string.lower(tag) == "br" then "\n" else "") else nil
	end)
	out = string.gsub(out, "&(%a+);", { lt = "<", gt = ">", quot = '"', apos = "'", amp = "&" })
	return out
end

local function show(value: any): string
	if type(value) ~= "string" then
		return `({typeof(value)}) {tostring(value)}`
	end
	return `"{string.gsub(value, "\n", "\\n")}"`
end

-- One call, asked: what it gave, or how it stopped.
local function ask(f: () -> any): string
	said = {}
	local ok, got = pcall(f)
	local warned = said :: { string }
	said = nil
	if not ok then
		return `stops: {cut(tostring(got), 200)}`
	end
	local answer = show(got)
	if #warned > 0 then
		answer ..= `; warns "{cut(warned[1], 160)}"`
	end
	return answer
end

local NUMBERS = { 0, 7, 999, 1000, 12345, 1234567, -1234567, -123456, 1234.5, 1235.5, 0.25, 1e15 }
local SHORT = { 999, 1000, 1234, 12345, 999999, 45600000, 1e12, 1e15, -1500, 0.5 }
local COUNTS = { 0, 1, 2, 21 }
local POLISH = { 1, 2, 5, 12, 22, 25 }
local ORDINALS = { 1, 2, 3, 4, 11, 12, 13, 21, 22, 101, 111, 112 }
local ROMAN = { 4, 9, 14, 2026, 3999 }
local NAMES = { "Ana", "<b>Bo</b> & Co", "Cy's \"best\"" }
local WANT_SEEN = {
	["Ana"] = "Ana hatched a Phoenix, 1 in 12,345",
	["<b>Bo</b> & Co"] = "<b>Bo</b> & Co hatched a Phoenix, 1 in 12,345",
	['Cy\'s "best"'] = 'Cy\'s "best" hatched a Phoenix, 1 in 12,345',
}

local function cost(f: (number) -> any): number
	local samples = {}
	for round = 1, ROUNDS do
		local t0 = clock()
		for i = 1, CALLS do
			f(i)
		end
		samples[round] = (clock() - t0) / CALLS * 1e6
	end
	return middle(samples)
end

-- The cost of one call, or that it stops, when it stops for the value the cost asks of it.
local function measure(name: string, what: string, f: (number) -> any)
	said = {}
	local ok = pcall(f, 1)
	said = nil
	if ok then
		timed(name, what, cost(f))
	else
		print(`time | {name} | {what} | stops`)
	end
end

-- What Roblox shows of rich text with a slip in it, the ContentText of a TextLabel with RichText
-- on: the readings Anvil's errors name.
local SLIPS = {
	{ "a tag left open", "<b>Ana hatched a Phoenix" },
	{ "tags closed out of order", "<i><b>Ana</i></b> hatched a Phoenix" },
	{ "a tag Roblox doesn't have", "<b>Ana</b> hatched <fnt color=\"#FFD700\">a Phoenix</fnt>" },
	{ "an attribute without quotes", "<b>Ana</b> hatched <font color=#FFD700>a Phoenix</font>" },
	{ "a colour that isn't one", "<b>Ana</b> hatched <font color=\"#GGGGGG\">a Phoenix</font>" },
	{ "an & left as it is", "<b>Bo & Co</b> hatched a Phoenix" },
	{ "<sub>, which an editor offers", "H<sub>2</sub>O" },
}

local function run(name: string)
	if name == "Roblox's reading" then
		if not label then
			print(`text | {name} | runs on Roblox only`)
			return
		end
		for _, slip in SLIPS do
			probe(name, `{slip[1]}, {show(slip[2])}`, show(seen(slip[2])))
		end
		return
	end
	local v = require(Packages.Game[files[name]])(Packages)
	if v == nil then
		print(`text | {name} | runs on Roblox only`)
		return
	end

	if v.rich then
		for _, who in NAMES do
			local got = ask(function()
				return v.rich(who, 12345)
			end)
			probe(name, `rich, {who}, written`, got)
			local ok, text = pcall(v.rich, who, 12345)
			if ok and type(text) == "string" then
				local shown = seen(text)
				probe(
					name,
					`rich, {who}, seen`,
					if shown == WANT_SEEN[who] then "right" else `{show(shown)} (should be {show(WANT_SEEN[who])})`
				)
			end
		end
	end
	local function each(what: string, f, values: { number })
		if not f then
			return
		end
		local answers = {}
		for _, n in values do
			local got = ask(function()
				return f(n)
			end)
			table.insert(answers, `{n} {got}`)
		end
		probe(name, what, table.concat(answers, ", "))
	end
	each("grouped", v.grouped, NUMBERS)
	each("short", v.short, SHORT)
	each("count", v.count, COUNTS)
	each("polish", v.polish, POLISH)
	each("ordinal", v.ordinal, ORDINALS)
	each("roman", v.roman, ROMAN)
	if v.say then
		local function say(locale: string, n: number)
			return ask(function()
				return v.say(locale, n)
			end)
		end
		probe(name, "say, en-us, 1 and 3", `{say("en-us", 1)}, {say("en-us", 3)}`)
		probe(name, "say, es-mx, 1 and 3", `{say("es-mx", 1)}, {say("es-mx", 3)}`)
		probe(name, "say, fr-fr, which has no French, 3", say("fr-fr", 3))
	end
	for _, extra in v.extra or {} do
		probe(name, extra[1], ask(extra[2]))
	end
	if v.lost then
		probe(name, "a line no language has, es-mx", ask(function()
			return v.lost("es-mx")
		end))
	end
	if v.bare then
		probe(name, "the line with its value left out, es-mx", ask(function()
			return v.bare("es-mx")
		end))
	end

	-- The costs.
	if v.rich then
		measure(name, "rich, a line with a name and a number", function(i)
			return v.rich("Ana", 12345 + i)
		end)
	end
	if v.grouped then
		measure(name, "grouped, 1,234,567", function(i)
			return v.grouped(1234567 + i)
		end)
	end
	if v.short then
		measure(name, "short, 45.6M", function(i)
			return v.short(45600000 + i)
		end)
	end
	if v.count then
		measure(name, "count, 3 eggs", function(i)
			return v.count(3 + i % 2)
		end)
	end
	if v.ordinal then
		measure(name, "ordinal, 22nd", function(i)
			return v.ordinal(22 + i % 2)
		end)
	end
	if v.say then
		measure(name, "say, es-mx, 3 huevos listos", function(i)
			return v.say("es-mx", 3 + i % 2)
		end)
	end
	if v.roman then
		measure(name, "roman, 2026", function(i)
			return v.roman(2026 + i % 2)
		end)
	end
end

local finished = false
task.spawn(function()
	for _, name in names do
		if ONLY == nil or table.find(string.split(ONLY, ","), name) then
			local ok, err = xpcall(run, debug.traceback, name)
			if not ok then
				said = nil
				print(`text | {name} | failed: {cut(tostring(err), 400)}`)
			end
		end
	end
	finished = true
end)
local waited = 0
while not finished and waited < 100 do
	if __standin then
		__frame()
		waited += 1 / 60
	else
		waited += task.wait(1)
	end
end
if not finished then
	print("text | all | stopped at 100 s")
end
