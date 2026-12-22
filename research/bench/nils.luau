-- Pains 1 and 2: every library in the collection that handles a missing value, on two jobs.
--   "a count or 0": a player's count of an item from a map of 100 items, asked for 200 names, half
--     of them missing. A missing one is 0.
--   "must be there": the same map, asked for a name that is there, through a check that stops the
--     game when it is not. Then the same check meets a misspelled name, "swrod", and what it says is
--     printed: pain 2's typo.
-- "by hand" is plain Luau, `counts[name] or 0`, and is also what Anvil writes for `counts[name] ?? 0`
-- and `counts[name]!` (research/types-and-checks.md). Built and run by research/bench/run.sh nils.

-- Lines before this one belong to the libraries: a stop says whose line it names.
local FIRST_LINE = debug.info(1, "l")
local TS = require(Packages.rbxts_include.RuntimeLib)
local function rbxts(name)
	return TS.import(Packages, Packages.node_modules["@rbxts"][name].out)
end

local counts = {}
local entries = {}
for i = 1, 100 do
	counts[`item{i}`] = i
	table.insert(entries, { `item{i}`, i })
end
counts.sword = 3
table.insert(entries, { "sword", 3 })
local asked = {}
for i = 1, 200 do
	asked[i] = if i % 2 == 0 then `item{i // 2}` else `gone{i}`
end
local expected = 0
for _, name in asked do
	expected += counts[name] or 0
end

-- Each library: { name, orZero(name) -> number?, mustHave(name) -> number? }. A library with no
-- form for a job leaves it out.
local libraries = {}
local function add(name, build)
	table.insert(libraries, { name, build })
end

add("by hand", function()
	return function(name)
		return counts[name] or 0
	end, function(name)
		local count = counts[name]
		if count == nil then
			error(`no count for {name}`)
		end
		return count
	end
end)

add("Option (RbxUtil)", function()
	local Option = require(Packages.RbxOption)
	return function(name)
		return Option.Wrap(counts[name]):UnwrapOr(0)
	end, function(name)
		return Option.Wrap(counts[name]):Expect(`no count for {name}`)
	end
end)

add("Option (util.luau)", function()
	local Option = require(Packages.UtilOption)
	return function(name)
		return Option.from(counts[name]):unwrapOr(0)
	end, function(name)
		return Option.from(counts[name]):expect(`no count for {name}`)
	end
end)

add("Option (rust-classes)", function()
	local Option = rbxts("rust-classes").Option
	return function(name)
		return Option:wrap(counts[name]):unwrapOr(0)
	end, function(name)
		return Option:wrap(counts[name]):expect(`no count for {name}`)
	end
end)

add("Option (oxalate)", function()
	local oxalate = rbxts("oxalate")
	return function(name)
		return oxalate.wrap(counts[name]):unwrap_or(0)
	end, function(name)
		return oxalate.wrap(counts[name]):expect(`no count for {name}`)
	end
end)

add("Option (fp-source)", function()
	local Option = rbxts("fp-source").Option
	return function(name)
		return Option.unwrapOr(Option.fromNullable(counts[name]), 0)
	end, function(name)
		return Option.expect(Option.fromNullable(counts[name]), `no count for {name}`)
	end
end)

add("Maybe (LibOpen)", function()
	-- No form that turns a nil into a Maybe, and none that takes the value out or stops.
	local Maybe = require(Packages.node_modules["@rbxts"]["libopen-maybe"].src)
	return function(name)
		local count = counts[name]
		local maybe = if count == nil then Maybe.None("missing") else Maybe.Some(count)
		return if maybe.some then maybe.value else 0
	end, nil
end)

add("DefaultMap (default-map)", function()
	-- get() of a missing key makes it and keeps it, so the map is made again before each run.
	local DefaultMap = rbxts("default-map").DefaultMap
	local map = DefaultMap.new(function()
		return 0
	end, entries)
	return function(name)
		return map:get(name)
	end, nil, function()
		map = DefaultMap.new(function()
			return 0
		end, entries)
	end
end)

add("StrictMap", function()
	local StrictMap = rbxts("strict-map").StrictMap
	local map = StrictMap.new(entries)
	return function(name)
		return if map:has(name) then map:mustGet(name) else 0
	end, function(name)
		return map:mustGet(name)
	end
end)

add("must (roblox-Must)", function()
	local must = rbxts("must").must
	return nil, function(name)
		return must(counts[name], `no count for {name}`)
	end
end)

local built = {}
for _, lib in libraries do
	local ok, orZero, mustHave, reset = pcall(lib[2])
	if not ok then
		print(`builds | {lib[1]} | no | {string.sub(tostring(orZero), 1, 200)}`)
		continue
	end
	table.insert(built, { name = lib[1], orZero = orZero, mustHave = mustHave, reset = reset })
end

for _, lib in built do
	if lib.orZero then
		local sum = 0
		for _, name in asked do
			sum += lib.orZero(name)
		end
		print(`a count or 0 | {lib.name} | {if sum == expected then "right" else `wrong: {sum}, not {expected}`}`)
		if lib.reset then lib.reset() end
	end
	if lib.mustHave then
		local ok, count = pcall(lib.mustHave, "sword")
		print(`must be there | {lib.name} | {if ok and count == 3 then "right" else `wrong: {count}`}`)
		local stopped, said = pcall(lib.mustHave, "swrod")
		local line = tonumber(string.match(tostring(said), ":(%d+): "))
		local whose = if line == nil then "names no line" elseif line >= FIRST_LINE then "names the bench's line" else "names the library's line"
		local text = string.gsub(tostring(said), "^.-:%d+: ", "")
		print(`a typo | {lib.name} | {if stopped then `let through: {said}` else `stops, {whose}: {text}`}`)
	end
end

local n = 1000
local orZero, mustHave = {}, {}
for _, lib in built do
	if lib.orZero then
		local f, reset = lib.orZero, lib.reset
		table.insert(orZero, { lib.name, function(times)
			for _ = 1, times // #asked do
				if reset then reset() end
				for _, name in asked do
					f(name)
				end
			end
		end })
	end
	if lib.mustHave then
		local f = lib.mustHave
		table.insert(mustHave, { lib.name, function(times)
			for _ = 1, times do
				f("sword")
			end
		end })
	end
end
-- Per name asked; DefaultMap's runs include making its map again once per 200 names.
__bench("a count or 0, per name", n * #asked, 9, orZero)
__bench("must be there", n * 20, 9, mustHave)
