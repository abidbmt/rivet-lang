-- Pain 58: every helper library in the collection, on the helpers every game writes. A copy: a
-- player's save, copied so a change to the copy leaves the save. A compare: two saves, equal or
-- not. Numbers: a lerp and a rounding to places. Strings: a split, a trim, a starts-with and an
-- ends-with, a pad. A sort: a scoreboard by score, ties in join order. A show: a save as text. A
-- shuffle and a weighted pick. Each library is used as its README uses it, beside the same by hand
-- and in Rivet, on checks with a known answer and on the same work for its cost.
-- Built and run by research/bench/helpers.sh.

local roblox = not __standin
local TS = require(Packages.rbxts_include.RuntimeLib)
local function rbxts(name, path)
	local package = Packages.node_modules["@rbxts"][name]
	path = path or if package:FindFirstChild("out") then "out" elseif package:FindFirstChild("src") then "src" else nil
	return TS.import(Packages, if path then package[path] else package)
end
local rivet = require(Packages.RivetHelpers)

local RUNS = 9

local function median(xs)
	table.sort(xs)
	return xs[(#xs + 1) // 2]
end

-- The middle of RUNS runs, in µs a call; a wait between runs on Roblox, untimed.
local function timed(reps, fn)
	local times = {}
	for r = 1, RUNS do
		local t = os.clock()
		for _ = 1, reps do
			fn()
		end
		times[r] = (os.clock() - t) / reps * 1e6
		if roblox then
			task.wait()
		end
	end
	return median(times)
end

local function us(x)
	return if x >= 100 then string.format("%.0f µs", x) elseif x >= 10 then string.format("%.1f µs", x) else string.format("%.2f µs", x)
end

local function first(message)
	return (string.gsub(string.gsub(tostring(message), "\n.*", ""), "^[^:]*:%d+: ", ""))
end

-- what a call gives, or "stops: <message>"
local function try(f, ...)
	local ok, a = pcall(f, ...)
	if not ok then
		return false, "stops: " .. first(a)
	end
	return true, a
end

-- __only, when set, names the jobs to run ("copy,compare"): Roblox's script limit takes the bench in
-- two tasks.
local function versions(job, list)
	local out = {}
	if __only and not table.find(string.split(__only, ","), job) then
		return out
	end
	for _, v in list do
		local ok, made = pcall(v.make)
		if not ok then
			print(`{job} | {v.name} | does not start: {first(made)}`)
		elseif made == nil then
			print(`{job} | {v.name} | does not start: the function is nil`)
		else
			table.insert(out, { name = v.name, fn = made, note = v.note })
		end
	end
	return out
end

local function add(list, name, make, note)
	table.insert(list, { name = name, make = make, note = note })
end

local function row(job, name, cells)
	print(`{job} | {name} | {table.concat(cells, " | ")}`)
end

---------------------------------------------------------------- the save

local function newSave(items, quests)
	local save = {
		coins = 1250,
		level = 12,
		name = "Ana",
		settings = { music = true, volume = 0.8 },
		items = table.create(items),
		quests = {},
	}
	for i = 1, items do
		save.items[i] = { id = i, name = `item{i}`, count = i % 7, tags = { "rare", `set{i % 5}` } }
	end
	for i = 1, quests do
		save.quests[`q{i}`] = { step = i % 5, done = i % 2 == 0 }
	end
	return save
end

-- the by-hand compare, both ways, used to check a copy
local function sameByHand(a, b)
	if type(a) ~= "table" or type(b) ~= "table" then
		return a == b
	end
	for k, v in a do
		if not sameByHand(v, b[k]) then
			return false
		end
	end
	for k in b do
		if a[k] == nil then
			return false
		end
	end
	return true
end

local shows = {}

local function showByHand(t, indent)
	indent = indent or ""
	local lines = { "{" }
	for k, v in t do
		local shown = if type(v) == "table" then showByHand(v, indent .. "  ") else tostring(v)
		table.insert(lines, `{indent}  {k} = {shown},`)
	end
	table.insert(lines, indent .. "}")
	return table.concat(lines, "\n")
end

add(shows, "by hand: each key, tables inside it the same way", function()
	return showByHand
end)
add(shows, "tostring", function()
	return tostring
end)
add(shows, "HttpService:JSONEncode", function()
	assert(roblox, "on Roblox only")
	local HttpService = game:GetService("HttpService")
	return function(t)
		return HttpService:JSONEncode(t)
	end
end)
add(shows, "Rivet: \"{save}\"", function()
	return rivet.show
end, "a Save only")
add(shows, "repr 1.0.3", function()
	return rbxts("repr").default
end)
add(shows, "luau-polyfill 1.1.3: inspect", function()
	return rbxts("luau-polyfill").util.inspect
end)
add(shows, "jsnatives 1.1.5: inspect", function()
	return rbxts("jsnatives").inspect
end)
add(shows, "Nevermore Table: stringify", function()
	return require(Packages.Nevermore.Table).stringify
end)
add(shows, "TableKit: ToString", function()
	return require(Packages.TableKit).ToString
end)
add(shows, "Alloy 0.3.0-rc.2: show", function()
	return require(Packages.Alloy).show
end)

-- A save that holds itself, shown by one version, in a Luau process of its own: a show that never
-- ends fills the memory. helpers.sh sets __cycle to each name; "?" lists them.
if __cycle then
	for _, v in shows do
		local ok, show = pcall(v.make)
		if not ok or v.note == "a Save only" then
			continue
		elseif __cycle == "?" then
			print(v.name)
		elseif v.name == __cycle then
			local me = newSave(1, 1)
			me.me = me
			local fine, text = try(show, me)
			print(`show | {v.name} | a cycle: {if fine then `{#tostring(text)} characters` else text}`)
		end
	end
	return
end

---------------------------------------------------------------- copy

local copies = {}

local function copyByHand(t)
	local copy = table.clone(t)
	for k, v in copy do
		if type(v) == "table" then
			copy[k] = copyByHand(v)
		end
	end
	return copy
end

add(copies, "by hand: table.clone, then each table in it", function()
	return copyByHand
end)
add(copies, "Rivet: the save's copy written out with copy() and map", function()
	return rivet.copy_save
end, "a Save only")
add(copies, "sift 0.0.11: Dictionary.copyDeep", function()
	return rbxts("sift").Dictionary.copyDeep
end)
add(copies, "llama 1.1.1: Dictionary.copyDeep", function()
	return rbxts("llama").Dictionary.copyDeep
end)
add(copies, "TableUtil (RbxUtil): Copy(t, true)", function()
	local T = require(Packages.TableUtil)
	return function(t)
		return T.Copy(t, true)
	end
end)
add(copies, "tableutil (OverHash) 2.0.0: Copy", function()
	return rbxts("tableutil").Copy
end)
add(copies, "TableKit: DeepCopy", function()
	return require(Packages.TableKit).DeepCopy
end)
add(copies, "Nevermore Table: deepCopy", function()
	return require(Packages.Nevermore.Table).deepCopy
end)
add(copies, "object-utils 1.0.4: deepCopy", function()
	return rbxts("object-utils").deepCopy
end)
add(copies, "object-utils (mubinets's copy): deepCopy", function()
	return require(Packages.ObjectUtilsFork).deepCopy
end)
add(copies, "deepcopy 0.1.3: deepCopy", function()
	return rbxts("deepcopy").deepCopy
end)
add(copies, "phantom 0.7.0: Shared.deepClone", function()
	return rbxts("phantom", "src").Shared.deepClone
end)
add(copies, "jsnatives 1.1.5: Object.dup(t, true)", function()
	local Object = rbxts("jsnatives").Object
	return function(t)
		return Object.dup(t, true)
	end
end)
add(copies, "tool_pack 2.1.10: DeepCopyData", function()
	return TS.import(Packages, Packages.node_modules["@rbxts"].tool_pack.out.table_tools).TableTools.DeepCopyData
end)

do
	local Class = {}
	Class.__index = Class
	for _, v in versions("copy", copies) do
		local copy = v.fn
		local cells = {}
		local isRivet = v.note == "a Save only"
		-- deep: a change to the copy leaves the save
		local save = newSave(3, 2)
		local ok, c = try(copy, save)
		if not ok then
			table.insert(cells, c)
		elseif c == save or not sameByHand(c, save) then
			table.insert(cells, "not a copy")
		else
			c.items[1].count = 99
			c.items[1].tags[1] = "x"
			c.settings.music = false
			c.quests.q1.step = 9
			local kept = save.items[1].count == 1 and save.items[1].tags[1] == "rare" and save.settings.music and save.quests.q1.step == 1
			table.insert(cells, if kept then "deep" else "shares a table with the save")
		end
		-- a table held twice
		if isRivet then
			table.insert(cells, "—")
		else
			save = newSave(3, 2)
			save.best = save.items[2]
			ok, c = try(copy, save)
			table.insert(cells, if not ok then c elseif c.best == c.items[2] then "one" else "two")
		end
		-- a cycle
		if isRivet then
			table.insert(cells, "—")
		else
			save = newSave(3, 2)
			save.me = save
			ok, c = try(copy, save)
			table.insert(cells, if not ok then c elseif c.me == c then "copied" else "copied, me is another")
		end
		-- a frozen item
		save = newSave(3, 2)
		table.freeze(save.items[1])
		ok, c = try(copy, save)
		table.insert(cells, if not ok then c elseif table.isfrozen(c.items[1]) then "frozen" else "can change")
		-- an item with a metatable
		if isRivet then
			table.insert(cells, "—")
		else
			save = newSave(3, 2)
			setmetatable(save.items[1], Class)
			ok, c = try(copy, save)
			table.insert(cells, if not ok then c elseif getmetatable(c.items[1]) == Class then "kept" else "lost")
		end
		-- the cost: a save of 1,000 items and 100 quests
		local big = newSave(1000, 100)
		ok, c = try(copy, big)
		table.insert(cells, if ok and sameByHand(c, big) then us(timed(20, function()
			copy(big)
		end)) else "wrong")
		row("copy", v.name, cells)
	end
end

---------------------------------------------------------------- compare

local compares = {}

add(compares, "by hand: each key both ways", function()
	return sameByHand
end)
add(compares, "Rivet: each field of the save written out", function()
	return rivet.same_save
end, "a Save only")
add(compares, "sift 0.0.11: Dictionary.equalsDeep", function()
	return rbxts("sift").Dictionary.equalsDeep
end)
add(compares, "llama 1.1.1: Dictionary.equalsDeep", function()
	return rbxts("llama").Dictionary.equalsDeep
end)
add(compares, "deep-equal 0.8.1: deepEqual(a, b) == nil", function()
	local deepEqual = rbxts("deep-equal").deepEqual
	return function(a, b)
		return deepEqual(a, b) == nil
	end
end)
add(compares, "object-utils 1.0.4: deepEquals", function()
	return rbxts("object-utils").deepEquals
end)
add(compares, "Nevermore Table: deepEquivalent", function()
	return require(Packages.Nevermore.Table).deepEquivalent
end)
add(compares, "phantom 0.7.0: Shared.deepEquals", function()
	return rbxts("phantom", "src").Shared.deepEquals
end)
add(compares, "jsnatives 1.1.5: Object.equals(a, b, true)", function()
	local Object = rbxts("jsnatives").Object
	return function(a, b)
		return Object.equals(a, b, true)
	end
end)
add(compares, "Alloy 0.3.0-rc.2: deep_eq", function()
	return require(Packages.Alloy).deep_eq
end)

do
	local checks = {
		{ "equal", true, function(a, b) end },
		{ "a count differs", false, function(a, b)
			b.items[3].count += 1
		end },
		{ "the second has a key more", false, function(a, b)
			b.settings.extra = 1
		end, true },
		{ "the first has a key more", false, function(a, b)
			a.settings.extra = 1
		end, true },
		{ "the second has an item more", false, function(a, b)
			b.items[4] = { id = 4, name = "item4", count = 4, tags = { "rare", "set4" } }
		end },
		{ "a tag more on one", false, function(a, b)
			b.items[2].tags[3] = "new"
		end },
		{ "each holds itself", true, function(a, b)
			a.me = a
			b.me = b
		end, true },
	}
	for _, v in versions("compare", compares) do
		local cells = {}
		local wrong = 0
		for _, check in checks do
			local name, expected, change, outsideTypes = check[1], check[2], check[3], check[4]
			if outsideTypes and v.note == "a Save only" then
				table.insert(cells, `{name}: —`)
				continue
			end
			local a, b = newSave(3, 2), newSave(3, 2)
			change(a, b)
			local ok, said = try(v.fn, a, b)
			if not ok then
				table.insert(cells, `{name}: {said}`)
				wrong += 1
			else
				if said ~= expected then
					wrong += 1
				end
				table.insert(cells, `{name}: {if said == expected then "right" else `**{said}**`}`)
			end
		end
		local a, b = newSave(1000, 100), newSave(1000, 100)
		local ok, said = try(v.fn, a, b)
		table.insert(cells, if ok and said == true then us(timed(20, function()
			v.fn(a, b)
		end)) else `wrong: {said}`)
		-- the cost when the last item differs
		b.items[1000].count += 1
		ok, said = try(v.fn, a, b)
		table.insert(cells, if ok and said == false then us(timed(20, function()
			v.fn(a, b)
		end)) else `wrong: {said}`)
		table.insert(cells, `{wrong} wrong`)
		row("compare", v.name, cells)
	end
end

---------------------------------------------------------------- numbers

local lerps = {}
add(lerps, "by hand: a + (b - a) * t", function()
	return function(a, b, t)
		return a + (b - a) * t
	end
end)
add(lerps, "by hand: a * (1 - t) + b * t", function()
	return function(a, b, t)
		return a * (1 - t) + b * t
	end
end)
add(lerps, "Luau's math.lerp", function()
	return math.lerp
end)
add(lerps, "Rivet: math.lerp", function()
	return rivet.lerp
end)
add(lerps, "Nevermore Math: lerp", function()
	return require(Packages.Nevermore.Math).lerp
end)
add(lerps, "tool_pack 2.1.10: Lerp", function()
	return TS.import(Packages, Packages.node_modules["@rbxts"].tool_pack.out.math_tools).MathTools.Lerp
end)
add(lerps, "math 1.1.0 (RobloxianDemo): Lerp", function()
	return TS.import(Packages, Packages.node_modules["@rbxts"].math.src.Math).Lerp
end)
add(lerps, "math 1.1.0 (RobloxianDemo): Lerp, from the Wally package it holds", function()
	return TS.import(Packages, Packages.node_modules["@rbxts"].math.Packages.Math).Lerp
end)
add(lerps, "mathcat 0.0.12-rc: lerp", function()
	return rbxts("mathcat").lerp
end)

do
	local checks = {
		{ "lerp(0, 10, 0.5)", 0, 10, 0.5, 5 },
		{ "lerp(0.2, 0.9, 1)", 0.2, 0.9, 1, 0.9 },
		{ "lerp(0.1, 0.1, 0.2)", 0.1, 0.1, 0.2, 0.1 },
		{ "lerp(-0.1, 0.3, 1)", -0.1, 0.3, 1, 0.3 },
	}
	local ts = table.create(1000)
	for i = 1, 1000 do
		ts[i] = (i - 1) / 999
	end
	for _, v in versions("lerp", lerps) do
		local cells = {}
		for _, c in checks do
			local ok, got = try(v.fn, c[2], c[3], c[4])
			table.insert(cells, if not ok then got elseif got == c[5] then `{c[1]}: {got}` else `{c[1]}: **{string.format("%.17g", got)}**`)
		end
		local f = v.fn
		table.insert(cells, us(timed(20, function()
			local s = 0
			for i = 1, 1000 do
				s += f(3, 11, ts[i])
			end
			return s
		end)) .. " a 1,000")
		row("lerp", v.name, cells)
	end
end

local rounds = {}
add(rounds, "by hand: math.floor(x * 10 ^ n + 0.5) / 10 ^ n", function()
	return function(x, n)
		local scale = 10 ^ n
		return math.floor(x * scale + 0.5) / scale
	end
end)
add(rounds, "by hand: math.round(x * 10 ^ n) / 10 ^ n", function()
	return function(x, n)
		local scale = 10 ^ n
		return math.round(x * scale) / scale
	end
end)
add(rounds, "Rivet: math.round(x * 10 ^ n) / 10 ^ n", function()
	return rivet.round_to
end)
add(rounds, "Nevermore Math: round(x, 10 ^ -n)", function()
	local round = require(Packages.Nevermore.Math).round
	return function(x, n)
		return round(x, 10 ^ -n)
	end
end)
add(rounds, "math 1.1.0 (RobloxianDemo): Round(x, 10 ^ -n)", function()
	local Round = TS.import(Packages, Packages.node_modules["@rbxts"].math.Packages.Math).Round
	return function(x, n)
		return Round(x, 10 ^ -n)
	end
end)
add(rounds, "luau-polyfill 1.1.3: Math.round(x * 10 ^ n) / 10 ^ n", function()
	local round = rbxts("luau-polyfill").Math.round
	return function(x, n)
		local scale = 10 ^ n
		return round(x * scale) / scale
	end
end)
add(rounds, "mathcat 0.0.12-rc: round(x * 10 ^ n) / 10 ^ n", function()
	local round = rbxts("mathcat").round
	return function(x, n)
		local scale = 10 ^ n
		return round(x * scale) / scale
	end
end)
add(rounds, "jsnatives 1.1.5: Number.toFixed(x, n)", function()
	local toFixed = rbxts("jsnatives").Number.toFixed
	return function(x, n)
		return toFixed(x, n)
	end
end, "gives text")
add(rounds, "zycore 2.8.1: Numbers.truncate(x, n)", function()
	return rbxts("zycore").Numbers.truncate
end, "cuts")
add(rounds, "round-towards-zero 1.0.0: roundTowardsZero(x * 10 ^ n) / 10 ^ n", function()
	local roundTowardsZero = rbxts("round-towards-zero").roundTowardsZero
	return function(x, n)
		local scale = 10 ^ n
		return roundTowardsZero(x * scale) / scale
	end
end, "cuts")

do
	-- what a player is shown: the number as `tostring` writes it
	local checks = {
		{ -2.5, 0, "-3" },
		{ 2.5, 0, "3" },
		{ -1.25, 1, "-1.3" },
		{ 2.675, 2, "2.68" },
		{ 1.005, 2, "1.01" },
		{ 0.1 * 3, 1, "0.3", "0.1 * 3" },
		{ 7.15, 1, "7.2" },
	}
	local xs = table.create(1000)
	for i = 1, 1000 do
		xs[i] = (i * 7919 % 10007) / 37 - 100
	end
	for _, v in versions("round", rounds) do
		local cells = {}
		local wrong = 0
		for _, c in checks do
			local ok, got = try(v.fn, c[1], c[2])
			local shown = if ok then tostring(got) else got
			if shown ~= c[3] then
				wrong += 1
			end
			table.insert(cells, `{c[4] or c[1]} to {c[2]}: {if shown == c[3] then shown else `**{shown}**`}`)
		end
		local f = v.fn
		table.insert(cells, us(timed(20, function()
			for i = 1, 1000 do
				f(xs[i], 2)
			end
		end)) .. " a 1,000")
		table.insert(cells, `{wrong} of {#checks} not as written`)
		row("round", v.name, cells)
	end
end

---------------------------------------------------------------- strings

local strings = {}
add(strings, "Luau's own: string.split, match, sub", function()
	return {
		split = string.split,
		trim = function(s)
			return (string.match(s, "^%s*(.-)%s*$"))
		end,
		starts = function(s, p)
			return string.sub(s, 1, #p) == p
		end,
		ends = function(s, p)
			return string.sub(s, -#p) == p
		end,
		pad = function(s, n, c)
			return string.rep(c, n - #s) .. s
		end,
	}
end)
add(strings, "by hand: gmatch(\"[^,]+\"), find(s, p) == 1", function()
	return {
		split = function(s, by)
			local out = {}
			for part in string.gmatch(s, `[^{by}]+`) do
				table.insert(out, part)
			end
			return out
		end,
		trim = function(s)
			return (string.gsub(string.gsub(s, "^%s+", ""), "%s+$", ""))
		end,
		starts = function(s, p)
			return string.find(s, p) == 1
		end,
		ends = function(s, p)
			return string.find(s, p .. "$") ~= nil
		end,
	}
end)
add(strings, "Rivet: string.split, match, sub", function()
	return { split = rivet.split, trim = rivet.trim, starts = rivet.starts_with, ends = rivet.ends_with, pad = rivet.pad_start }
end)
add(strings, "luau-polyfill 1.1.3: String", function()
	local S = rbxts("luau-polyfill").String
	return { split = S.split, trim = S.trim, starts = S.startsWith, ends = S.endsWith }
end)
add(strings, "jsnatives 1.1.5: String", function()
	local S = rbxts("jsnatives").String
	return { split = S.split, trim = S.trim, starts = S.startsWith, ends = S.endsWith, pad = S.padStart }
end)
add(strings, "string-utils 1.0.3", function()
	local S = TS.import(Packages, Packages.node_modules["@rbxts"]["string-utils"])
	return { trim = S.trim, starts = S.startsWith, ends = S.endsWith, pad = S.padStart }
end)
add(strings, "zycore 2.8.1: Strings", function()
	local S = rbxts("zycore").Strings
	return { trim = S.trim, starts = S.startsWith, ends = S.endsWith, pad = S.padStart }
end)
add(strings, "phantom 0.7.0: String", function()
	local S = rbxts("phantom", "src").String
	return { trim = S.trim, starts = S.startsWith, ends = S.endsWith }
end)
add(strings, "Nevermore String", function()
	local S = require(Packages.Nevermore.String)
	return { trim = S.trim, starts = S.startsWith, ends = S.endsWith }
end)
add(strings, "Alloy 0.3.0-rc.2: a string's methods", function()
	local call = require(Packages.Alloy).table_call
	return {
		split = function(s, by)
			return call(s, "split", by)
		end,
		trim = function(s)
			return call(s, "trim")
		end,
		starts = function(s, p)
			return call(s, "starts_with", p)
		end,
		ends = function(s, p)
			return call(s, "ends_with", p)
		end,
		pad = function(s, n, c)
			return call(s, "pad_start", n, c)
		end,
	}
end)

do
	local function list(t)
		if type(t) ~= "table" then
			return tostring(t)
		end
		local parts = {}
		for _, s in t do
			table.insert(parts, string.format("%q", s))
		end
		return "[" .. table.concat(parts, ", ") .. "]"
	end
	local checks = {
		{ "split", { "a,,b", "," }, '["a", "", "b"]', list },
		{ "split", { "a.b.c", "." }, '["a", "b", "c"]', list },
		{ "split", { "", "," }, '[""]', list },
		{ "split", { "Ana, 12", ", " }, '["Ana", "12"]', list },
		{ "trim", { " \t x y \n" }, '"x y"', function(s)
			return string.format("%q", s)
		end },
		{ "starts", { "[x]", "[" }, "true", tostring },
		{ "starts", { "abc", "" }, "true", tostring },
		{ "starts", { "ab", "abc" }, "false", tostring },
		{ "ends", { "abc", "" }, "true", tostring },
		{ "ends", { "a.lua", ".lua" }, "true", tostring },
		{ "ends", { "50%", "%" }, "true", tostring },
		{ "pad", { "7", 3, "0" }, '"007"', function(s)
			return string.format("%q", s)
		end },
		{ "pad", { "1234", 3, "0" }, '"1234"', function(s)
			return string.format("%q", s)
		end },
	}
	local lines = table.create(1000)
	for i = 1, 1000 do
		lines[i] = ` p{i} , {i * 37 % 1000} ,{i % 50} `
	end
	for _, v in versions("strings", strings) do
		local cells = {}
		local wrong, has = 0, 0
		for _, c in checks do
			local f = v.fn[c[1]]
			if not f then
				table.insert(cells, `{c[1]}: none`)
				continue
			end
			has += 1
			local ok, got = try(f, table.unpack(c[2]))
			local shown = if ok then c[4](got) else got
			if shown ~= c[3] then
				wrong += 1
			end
			local args = {}
			for _, a in c[2] do
				table.insert(args, if type(a) == "string" then string.format("%q", a) else tostring(a))
			end
			table.insert(cells, `{c[1]}({table.concat(args, ", ")}): {if shown == c[3] then shown else `**{shown}**`}`)
		end
		table.insert(cells, `{wrong} of {has} wrong`)
		-- the cost: 1,000 lines split at commas, each part trimmed
		local split, trim = v.fn.split or string.split, v.fn.trim
		if trim then
			table.insert(cells, us(timed(20, function()
				for i = 1, 1000 do
					for _, part in split(lines[i], ",") do
						trim(part)
					end
				end
			end)) .. " split and trim 1,000 lines")
		end
		local starts = v.fn.starts
		if starts then
			table.insert(cells, us(timed(20, function()
				for i = 1, 1000 do
					starts(lines[i], " p1")
				end
			end)) .. " 1,000 starts-with")
		end
		row("strings", v.name, cells)
	end
end

---------------------------------------------------------------- sort

-- each takes the list and a `before` function and gives the sorted list
local sorts = {}
add(sorts, "by hand: table.sort on a copy", function()
	return function(list, before)
		local copy = table.clone(list)
		table.sort(copy, before)
		return copy
	end
end)
add(sorts, "Rivet: list.sort on a copy", function()
	return function(list, before, ge)
		return if ge then rivet.sort_at_least(list) else rivet.sort_scores(list)
	end
end, "by score")
add(sorts, "sift 0.0.11: Array.sort", function()
	return rbxts("sift").Array.sort
end)
add(sorts, "llama 1.1.1: List.sort", function()
	return rbxts("llama").List.sort
end)
add(sorts, "Freeze: List.sort", function()
	return require(Packages.Freeze).List.sort
end)
add(sorts, "luau-polyfill 1.1.3: Array.sort, a compare giving a number", function()
	local sort = rbxts("luau-polyfill").Array.sort
	return function(list, before)
		return sort(table.clone(list), function(a, b)
			return if before(a, b) then -1 elseif before(b, a) then 1 else 0
		end)
	end
end)
add(sorts, "lazy-iterator 1.0.5: sort", function()
	local LazyIterator = rbxts("lazy-iterator").default
	return function(list, before)
		return LazyIterator:fromArray(list):sort(before):collect()
	end
end)
add(sorts, "distinct-array 1.1.0: sort", function()
	local DistinctArray = rbxts("distinct-array").DistinctArray
	return function(list, before)
		local d = DistinctArray.create()
		for _, x in list do
			d:push(x)
		end
		d:sort(before)
		local out = table.create(d:size())
		for i = 0, d:size() - 1 do
			table.insert(out, d[i])
		end
		return out
	end
end)
add(sorts, "array (R-unic) 0.3.9: Sort", function()
	local Array = require(Packages.runic.array)
	return function(list, before)
		return Array.new("table", list):Sort(before):ToTable()
	end
end)
add(sorts, "zycore 2.8.1: Sorting.sortByProperty(list, \"score\", SF_DESCENDING)", function()
	local Sorting = rbxts("zycore").Sorting
	return function(list)
		return Sorting.sortByProperty(list, "score", rbxts("zycore").SF_DESCENDING)
	end
end, "by score")
add(sorts, "Alloy 0.3.0-rc.2: Array.sort_by", function()
	return require(Packages.Alloy).Array.sort_by
end)

do
	local function board(n, spread)
		local out = table.create(n)
		for i = 1, n do
			out[i] = { name = `p{i}`, score = (i * 7919) % spread }
		end
		return out
	end
	local function higher(a, b)
		return a.score > b.score
	end
	local function atLeast(a, b)
		return a.score >= b.score
	end
	-- a sorted board: scores high to low, and each tie in join order
	local function check(sorted, n)
		if type(sorted) ~= "table" or #sorted ~= n then
			return "lost players"
		end
		local outOfOrder, swapped = 0, 0
		for i = 2, n do
			local a, b = sorted[i - 1], sorted[i]
			if a.score < b.score then
				outOfOrder += 1
			elseif a.score == b.score and tonumber(string.sub(a.name, 2)) > tonumber(string.sub(b.name, 2)) then
				swapped += 1
			end
		end
		return if outOfOrder > 0 then `{outOfOrder} out of order` elseif swapped > 0 then `ties: {swapped} of {n - 1} pairs swapped` else "ties in join order"
	end
	for _, v in versions("sort", sorts) do
		local cells = {}
		local list = board(1000, 100)
		local before = table.clone(list)
		local ok, sorted = try(v.fn, list, higher)
		table.insert(cells, if ok then check(sorted, 1000) else sorted)
		local left = true
		for i = 1, 1000 do
			if list[i] ~= before[i] then
				left = false
				break
			end
		end
		table.insert(cells, if left then "the list given is left" else "the list given is sorted too")
		ok, sorted = try(v.fn, board(1000, 100), atLeast, true)
		table.insert(cells, `with >=: {if ok then check(sorted, 1000) else sorted}`)
		ok, sorted = try(v.fn, board(1000, 2), atLeast, true)
		table.insert(cells, `with >=, two scores: {if ok then check(sorted, 1000) else sorted}`)
		-- each call sorts a new copy of the board, so one that sorts the list given meets it unsorted
		local fresh = board(1000, 100)
		table.insert(cells, us(timed(20, function()
			v.fn(table.clone(fresh), higher)
		end)))
		row("sort", v.name, cells)
	end
end

---------------------------------------------------------------- show

do
	for _, v in versions("show", shows) do
		local cells = {}
		local isRivet = v.note == "a Save only"
		local small = newSave(1, 1)
		local ok, text = try(v.fn, small)
		text = if ok then tostring(text) else text
		local flat = string.gsub(string.gsub(text, "\n%s*", " "), "\t", " ")
		table.insert(cells, `{#text} characters`)
		table.insert(cells, if string.find(text, '"Ana"', 1, true) or string.find(text, "'Ana'", 1, true) then "quoted" elseif string.find(text, "Ana", 1, true) then "not quoted" else "no name")
		table.insert(cells, if string.find(text, "set1", 1, true) then "all of it" elseif string.find(text, "table: ", 1, true) then "a table's address" else "cut")
		-- the same save built in another order gives the same text?
		local other = { items = { { tags = { "rare", "set1" }, count = 1, name = "item1", id = 1 } }, quests = { q1 = { done = false, step = 1 } }, settings = { volume = 0.8, music = true }, name = "Ana", level = 12, coins = 1250 }
		local ok2, text2 = try(v.fn, other)
		table.insert(cells, if ok2 and text2 == text then "same in any order" else "order shows")
		local big = newSave(1000, 100)
		table.insert(cells, us(timed(5, function()
			v.fn(big)
		end)))
		row("show", v.name, cells)
		print(`shown | {v.name} | {flat}`)
	end
end

---------------------------------------------------------------- shuffle and weighted pick

local dice = Random.new(58)
local shuffles = {}
add(shuffles, "by hand: Fisher-Yates with Random", function()
	return function(list)
		local out = table.clone(list)
		for i = #out, 2, -1 do
			local j = dice:NextInteger(1, i)
			out[i], out[j] = out[j], out[i]
		end
		return out
	end
end)
add(shuffles, "Roblox's Random:Shuffle", function()
	assert(roblox, "on Roblox only")
	local rng = Random.new()
	return function(list)
		rng:Shuffle(list)
		return list
	end
end)
add(shuffles, "Rivet: Fisher-Yates with Random", function()
	return function(list)
		return rivet.shuffle(list, dice)
	end
end)
add(shuffles, "sift 0.0.11: Array.shuffle", function()
	return rbxts("sift").Array.shuffle
end)
add(shuffles, "TableUtil (RbxUtil): Shuffle", function()
	return require(Packages.TableUtil).Shuffle
end)
add(shuffles, "tableutil (OverHash) 2.0.0: Shuffle", function()
	return rbxts("tableutil").Shuffle
end)
add(shuffles, "array-utils 1.0.2: shuffle", function()
	return rbxts("array-utils").shuffle
end)
add(shuffles, "array-utils 1.0.2: shuffle(list, false)", function()
	local shuffle = rbxts("array-utils").shuffle
	return function(list)
		return shuffle(list, false)
	end
end)
add(shuffles, "zycore 2.8.1: Arrays.shuffle", function()
	return rbxts("zycore").Arrays.shuffle
end)
add(shuffles, "tool_pack 2.1.10: Shuffle", function()
	return TS.import(Packages, Packages.node_modules["@rbxts"].tool_pack.out.array_tools).ArrayTools.Shuffle
end)
add(shuffles, "Nevermore RandomUtils: shuffledCopy", function()
	return require(Packages.Nevermore.RandomUtils).shuffledCopy
end)
add(shuffles, "citrate: Rng:shuffle", function()
	local rng = require(Packages.citrate.random).new(58)
	return function(list)
		return rng:shuffle(list)
	end
end)
add(shuffles, "Alloy 0.3.0-rc.2: table.shuffle", function()
	local shuffle = require(Packages.Alloy).shuffle
	return function(list)
		shuffle(list)
		return list
	end
end)

do
	local N = 60000
	for _, v in versions("shuffle", shuffles) do
		local cells = {}
		local counts = {}
		local given = { 1, 2, 3 }
		local ok, out = try(v.fn, given)
		table.insert(cells, if not ok then out elseif out == given then "shuffles the list given" else if given[1] == 1 and given[2] == 2 and given[3] == 3 then "a new list" else "a new list, and the one given changed")
		local stopped
		for _ = 1, N do
			local okN, o = try(v.fn, { 1, 2, 3 })
			if not okN then
				stopped = o
				break
			end
			local key = `{o[1]}{o[2]}{o[3]}`
			if #o ~= 3 or o[1] == o[2] or o[2] == o[3] or o[1] == o[3] then
				key = "not a shuffle"
			end
			counts[key] = (counts[key] or 0) + 1
		end
		if stopped then
			table.insert(cells, stopped)
		else
			local shares = {}
			for _, key in { "123", "132", "213", "231", "312", "321" } do
				table.insert(shares, string.format("%s %.1f%%", key, (counts[key] or 0) / N * 100))
			end
			if counts["not a shuffle"] then
				table.insert(shares, string.format("**an item twice %.1f%%**", counts["not a shuffle"] / N * 100))
			end
			table.insert(cells, table.concat(shares, ", "))
		end
		local list = table.create(1000)
		for i = 1, 1000 do
			list[i] = i
		end
		table.insert(cells, us(timed(20, function()
			v.fn(list)
		end)))
		row("shuffle", v.name, cells)
	end
end

-- each takes the items and their weights and gives one item
local picks = {}
add(picks, "by hand: a roll times the sum, less each weight", function()
	return function(items, weights)
		local all = 0
		for _, w in weights do
			all += w
		end
		local left = dice:NextNumber() * all
		for i, item in items do
			left -= weights[i]
			if left < 0 then
				return item
			end
		end
		return items[#items]
	end
end)
add(picks, "Rivet: the same, as harbor writes it", function()
	return function(items, weights)
		return rivet.pick(items, weights, dice:NextNumber())
	end
end)
add(picks, "zycore 2.8.1: Arrays.pickWeightedRandom", function()
	local pick = rbxts("zycore").Arrays.pickWeightedRandom
	return function(items, weights)
		local list = table.create(#items)
		for i, item in items do
			list[i] = { item = item, weight = weights[i] }
		end
		return pick(list).item
	end
end)
add(picks, "tool_pack 2.1.10: WeightedPick", function()
	local pick = TS.import(Packages, Packages.node_modules["@rbxts"].tool_pack.out.array_tools).ArrayTools.WeightedPick
	return function(items, weights)
		local list = table.create(#items)
		for i, item in items do
			list[i] = { weights[i], item }
		end
		return pick(list)
	end
end)
add(picks, "Nevermore RandomUtils: weightedChoice", function()
	return require(Packages.Nevermore.RandomUtils).weightedChoice
end)
add(picks, "luau-rng: weighted(items, weights)()", function()
	local rng = require(Packages["luau-rng"])
	return function(items, weights)
		return rng.weighted(items, weights)()
	end
end)
add(picks, "citrate: weighted(weights):sample(rng)", function()
	local random = require(Packages.citrate.random)
	local rng = random.new(58)
	return function(items, weights)
		return items[random.weighted(weights):sample(rng)]
	end
end)

do
	local N = 100000
	local items = { "common", "rare", "epic", "none" }
	local weights = { 7, 2, 1, 0 }
	for _, v in versions("pick", picks) do
		local cells = {}
		local counts = {}
		local stopped
		for _ = 1, N do
			local ok, got = try(v.fn, items, weights)
			if not ok then
				stopped = got
				break
			end
			counts[got] = (counts[got] or 0) + 1
		end
		if stopped then
			table.insert(cells, stopped)
		else
			local shares = {}
			for _, item in items do
				table.insert(shares, string.format("%s %.1f%%", item, (counts[item] or 0) / N * 100))
			end
			table.insert(cells, table.concat(shares, ", "))
		end
		local ten, tenWeights = {}, {}
		for i = 1, 10 do
			ten[i] = `item{i}`
			tenWeights[i] = i
		end
		table.insert(cells, us(timed(20, function()
			for _ = 1, 100 do
				v.fn(ten, tenWeights)
			end
		end) / 100) .. " a pick of 10")
		row("pick", v.name, cells)
	end
end
