-- Pain 4: every library in the collection for cases with data, on one job: a circle, a rectangle
-- and an empty shape are made and each one's area is found by matching on its case, for i = 1 to n
-- with sizes from i % 7. Then two mistakes, at run time:
--   "a missing case": a fourth case, Tri, is added after the match was written, and a Tri reaches it.
--   "a typo": the match names "Circel" where it means "Circle", and a circle reaches it.
-- What each does is printed. What a checker says before the run (Rivet's compiler, luau-analyze,
-- TypeScript) is printed by cases.sh. "by hand" is careful Luau: a tag in a field, an if chain,
-- and an error when no case matches; "by hand, Rivet's layout" puts the case first in an array, as
-- Rivet does. Rivet's is what cases.rivet compiles to at -O1, mounted as RivetShapes. Built and
-- run by research/bench/cases.sh.

-- Lines before this one belong to the libraries: a stop says whose line it names.
local FIRST_LINE = debug.info(1, "l")
local TS = require(Packages.rbxts_include.RuntimeLib)
local function rbxts(name)
	return TS.import(Packages, Packages.node_modules["@rbxts"][name].out)
end

-- Each library: { total(n) -> number, missing() -> any, typo() -> any }. missing and typo call the
-- library's match with the mistake in it; what they return or how they stop is printed.
local libraries = {}
local function add(name, build)
	table.insert(libraries, { name, build })
end

add("by hand", function()
	local EMPTY = table.freeze({ kind = "Empty" })
	local function area(s)
		local kind = s.kind
		if kind == "Circle" then
			return 3.14159 * s.r * s.r
		elseif kind == "Rect" then
			return s.w * s.h
		elseif kind == "Empty" then
			return 0
		end
		error(`no case for {kind}`)
	end
	local function typoArea(s)
		local kind = s.kind
		if kind == "Circel" then
			return 3.14159 * s.r * s.r
		elseif kind == "Rect" then
			return s.w * s.h
		elseif kind == "Empty" then
			return 0
		end
		error(`no case for {kind}`)
	end
	return function(n)
		local total = 0
		for i = 1, n do
			local x = i % 7
			total += area({ kind = "Circle", r = x })
			total += area({ kind = "Rect", w = x, h = 2 })
			total += area(EMPTY)
		end
		return total
	end, function()
		return area({ kind = "Tri", b = 3, h = 2 })
	end, function()
		return typoArea({ kind = "Circle", r = 2 })
	end
end)

-- The layout Rivet writes (cases.rivet compiled), written by hand: the case first in an array.
add("by hand, Rivet's layout", function()
	local EMPTY = table.freeze({ "Empty" })
	local function area(s)
		local case = s[1]
		if case == "Circle" then
			local r = s[2]
			return 3.14159 * r * r
		elseif case == "Rect" then
			return s[2] * s[3]
		elseif case == "Empty" then
			return 0
		end
		error(`no case for {case}`)
	end
	return function(n)
		local total = 0
		for i = 1, n do
			local x = i % 7
			total += area({ "Circle", x })
			total += area({ "Rect", x, 2 })
			total += area(EMPTY)
		end
		return total
	end, nil, nil
end)

add("Rivet", function()
	return require(Packages.RivetShapes), nil, nil
end)

-- roblox-ts writes `match(s, { Circle: ({ r }) => ... })` as below: the handlers are made at the call.
add("variant (@rbxts/variant)", function()
	local V = rbxts("variant")
	local match = V.match
	local Shape = V.variantModule({
		Circle = V.fields(),
		Rect = V.fields(),
		Empty = {},
		Tri = V.fields(),
	})
	local function area(s)
		return match(s, {
			Circle = function(_param)
				local r = _param.r
				return 3.14159 * r * r
			end,
			Rect = function(_param)
				local w, h = _param.w, _param.h
				return w * h
			end,
			Empty = function()
				return 0
			end,
		})
	end
	return function(n)
		local total = 0
		for i = 1, n do
			local x = i % 7
			total += area(Shape.Circle({ r = x }))
			total += area(Shape.Rect({ w = x, h = 2 }))
			total += area(Shape.Empty())
		end
		return total
	end, function()
		return area(Shape.Tri({ b = 3, h = 2 }))
	end, function()
		return match(Shape.Circle({ r = 2 }), {
			Circel = function(_param)
				local r = _param.r
				return 3.14159 * r * r
			end,
			Rect = function(_param)
				return _param.w * _param.h
			end,
			Empty = function()
				return 0
			end,
		})
	end
end)

add("better-variant", function()
	local V = rbxts("better-variant")
	local match = V.match
	local Shape = V.variant({
		Circle = V.fields(),
		Rect = V.fields(),
		Empty = {},
		Tri = V.fields(),
	})
	local function area(s)
		return match(s, {
			Circle = function(_param)
				local r = _param.r
				return 3.14159 * r * r
			end,
			Rect = function(_param)
				local w, h = _param.w, _param.h
				return w * h
			end,
			Empty = function()
				return 0
			end,
		})
	end
	return function(n)
		local total = 0
		for i = 1, n do
			local x = i % 7
			total += area(Shape.Circle({ r = x }))
			total += area(Shape.Rect({ w = x, h = 2 }))
			total += area(Shape.Empty())
		end
		return total
	end, function()
		return area(Shape.Tri({ b = 3, h = 2 }))
	end, function()
		return match(Shape.Circle({ r = 2 }), {
			Circel = function(_param)
				local r = _param.r
				return 3.14159 * r * r
			end,
			Rect = function(_param)
				return _param.w * _param.h
			end,
			Empty = function()
				return 0
			end,
		})
	end
end)

-- `match(s).with({ type: "Circle" }, ({ r }) => ...).exhaustive()`, on plain tagged tables.
local function patterns(match)
	local EMPTY = table.freeze({ type = "Empty" })
	local function area(s)
		return match(s)
			:with({ type = "Circle" }, function(_param)
				local r = _param.r
				return 3.14159 * r * r
			end)
			:with({ type = "Rect" }, function(_param)
				local w, h = _param.w, _param.h
				return w * h
			end)
			:with({ type = "Empty" }, function()
				return 0
			end)
			:exhaustive()
	end
	return function(n)
		local total = 0
		for i = 1, n do
			local x = i % 7
			total += area({ type = "Circle", r = x })
			total += area({ type = "Rect", w = x, h = 2 })
			total += area(EMPTY)
		end
		return total
	end, function()
		return area({ type = "Tri", b = 3, h = 2 })
	end, function()
		return match({ type = "Circle", r = 2 })
			:with({ type = "Circel" }, function(_param)
				local r = _param.r
				return 3.14159 * r * r
			end)
			:with({ type = "Rect" }, function(_param)
				return _param.w * _param.h
			end)
			:with({ type = "Empty" }, function()
				return 0
			end)
			:exhaustive()
	end
end

add("ts-pattern (@rbxts/ts-pattern)", function()
	return patterns(rbxts("ts-pattern").match)
end)

add("rbxts-pattern", function()
	return patterns(rbxts("rbxts-pattern").match)
end)

-- Enums with no data: the tag is the library's item, the data sits beside it in fields.
add("enumerator", function()
	local enumerator = require(Packages.Enumerator)
	local Shape = enumerator("Shape", { "Circle", "Rect", "Empty", "Tri" })
	local EMPTY = table.freeze({ kind = Shape.Empty })
	local function area(s)
		local kind = s.kind
		if kind == Shape.Circle then
			return 3.14159 * s.r * s.r
		elseif kind == Shape.Rect then
			return s.w * s.h
		elseif kind == Shape.Empty then
			return 0
		end
		error(`no case for {kind.name}`)
	end
	return function(n)
		local total = 0
		for i = 1, n do
			local x = i % 7
			total += area({ kind = Shape.Circle, r = x })
			total += area({ kind = Shape.Rect, w = x, h = 2 })
			total += area(EMPTY)
		end
		return total
	end, function()
		return area({ kind = Shape.Tri, b = 3, h = 2 })
	end, function()
		local s = { kind = Shape.Circle, r = 2 }
		if s.kind == Shape.Circel then
			return 3.14159 * s.r * s.r
		end
		error(`no case for {s.kind.name}`)
	end
end)

add("EnumList (RbxUtil)", function()
	local EnumList = require(Packages.EnumList)
	local Shape = EnumList.new("Shape", { "Circle", "Rect", "Empty", "Tri" })
	local EMPTY = table.freeze({ kind = Shape.Empty })
	local function area(s)
		local kind = s.kind
		if kind == Shape.Circle then
			return 3.14159 * s.r * s.r
		elseif kind == Shape.Rect then
			return s.w * s.h
		elseif kind == Shape.Empty then
			return 0
		end
		error(`no case for {kind.Name}`)
	end
	return function(n)
		local total = 0
		for i = 1, n do
			local x = i % 7
			total += area({ kind = Shape.Circle, r = x })
			total += area({ kind = Shape.Rect, w = x, h = 2 })
			total += area(EMPTY)
		end
		return total
	end, function()
		return area({ kind = Shape.Tri, b = 3, h = 2 })
	end, function()
		local s = { kind = Shape.Circle, r = 2 }
		if s.kind == Shape.Circel then
			return 3.14159 * s.r * s.r
		end
		error(`no case for {s.kind.Name}`)
	end
end)

local built = {}
for _, lib in libraries do
	local ok, total, missing, typo = pcall(lib[2])
	if not ok then
		print(`builds | {lib[1]} | no | {string.sub(tostring(total), 1, 200)}`)
		continue
	end
	table.insert(built, { name = lib[1], total = total, missing = missing, typo = typo })
end

local function said(f)
	local ok, result = pcall(f)
	if ok then
		return `goes on, returns {tostring(result)}`
	end
	local line = tonumber(string.match(tostring(result), ":(%d+): "))
	local whose = if line == nil then "names no line" elseif line >= FIRST_LINE then "names the bench's line" else "names the library's line"
	local text = string.gsub(tostring(result), "^.-:%d+: ", "")
	text = string.gsub(text, "0x%x+", "0x...")
	return `stops, {whose}: {string.sub(text, 1, 160)}`
end

local expected = built[1].total(1000)
for _, lib in built do
	local total = lib.total(1000)
	print(`right | {lib.name} | {if math.abs(total - expected) < 1e-6 then "right" else `wrong: {total}, not {expected}`}`)
	if lib.missing then
		print(`a missing case | {lib.name} | {said(lib.missing)}`)
		print(`a typo | {lib.name} | {said(lib.typo)}`)
	end
end

local n = 30000
local candidates = {}
for _, lib in built do
	local total = lib.total
	table.insert(candidates, { lib.name, function(times)
		total(times // 3)
	end })
end
__bench("make and match, per shape", n * 3, 9, candidates)
