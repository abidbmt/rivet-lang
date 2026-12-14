-- Pains 3 and 11: every runtime type checker in the collection that runs as Luau, on the same job:
-- the payload a client sends with a remote, checked before the server uses it.
--   { id: number, name: string, items: { { kind: string, count: number } }, pos: Vector3 }
-- First each checker meets the valid payload and nine wrong ones, and what it says is printed.
-- Then the valid payload and one wrong one (a string count in the third item) are timed.
-- "by hand" is the same check written out in plain Luau: the bar.
-- The roblox-ts packages run with roblox-ts's own RuntimeLib, as they do in a game.
-- Built and run by research/bench/run.sh validators.

local TS = require(Packages.rbxts_include.RuntimeLib)
local function rbxts(name)
	return TS.import(Packages, Packages.node_modules["@rbxts"][name].out)
end

-- The payloads. Each wrong one changes one thing in a fresh copy of the valid one.
local function valid()
	return {
		id = 7,
		name = "sword",
		items = { { kind = "ore", count = 3 }, { kind = "gem", count = 1 }, { kind = "wood", count = 12 } },
		pos = Vector3.new(1, 2, 3),
	}
end
local cases = {
	{ "not a table", function() return "text" end },
	{ "name is a number", function() local p = valid(); p.name = 5 :: any; return p end },
	{ "name left out", function() local p = valid(); p.name = nil :: any; return p end },
	{ "id is NaN", function() local p = valid(); p.id = 0 / 0; return p end },
	{ "id is infinite", function() local p = valid(); p.id = math.huge; return p end },
	{ "items[3].count is a string", function() local p = valid(); p.items[3].count = "2" :: any; return p end },
	{ "items has a hole", function() local p = valid(); p.items[2] = nil :: any; return p end },
	{ "items is a map", function() local p = valid(); p.items = { first = p.items[1] } :: any; return p end },
	{ "pos is a table", function() local p = valid(); p.pos = { X = 1, Y = 2, Z = 3 } :: any; return p end },
	{ "an extra field", function() local p = valid(); (p :: any).admin = true; return p end },
}

-- Each checker: { name, build } where build() returns check(value) -> (ok, message?).
-- A check that throws counts as refusing, with the error as its message.
local checkers = {}
local function add(name, build)
	table.insert(checkers, { name, build })
end

add("by hand", function()
	local function isItem(item)
		return type(item) == "table" and type(item.kind) == "string" and type(item.count) == "number" and item.count == item.count
	end
	return function(p)
		if type(p) ~= "table" then return false, "not a table" end
		if type(p.id) ~= "number" or p.id ~= p.id then return false, "id" end
		if type(p.name) ~= "string" then return false, "name" end
		if typeof(p.pos) ~= "Vector3" then return false, "pos" end
		local items = p.items
		if type(items) ~= "table" then return false, "items" end
		local n = 0
		for _ in items do n += 1 end
		if n ~= #items then return false, "items is not a list" end
		for i, item in items do
			if not isItem(item) then return false, `items[{i}]` end
		end
		return true
	end
end)

add("t (osyrisrblx)", function()
	local t = require(Packages.t)
	local check = t.interface({
		id = t.number,
		name = t.string,
		items = t.array(t.interface({ kind = t.string, count = t.number })),
		pos = t.Vector3,
	})
	return check
end)

add("t, strictInterface", function()
	local t = require(Packages.t)
	return t.strictInterface({
		id = t.number,
		name = t.string,
		items = t.array(t.strictInterface({ kind = t.string, count = t.number })),
		pos = t.Vector3,
	})
end)

add("t (KashTheKing fork)", function()
	local t = require(Packages.tKash)
	return t.interface({
		id = t.number,
		name = t.string,
		items = t.array(t.interface({ kind = t.string, count = t.number })),
		pos = t.Vector3,
	})
end)

add("Issa", function()
	local Is = require(Packages.Issa)
	local IsPayload = Is.Interface({
		id = Is.Number(),
		name = Is.String(),
		items = Is.Array(Is.Interface({ kind = Is.String(), count = Is.Number() })),
		pos = Is.Vector3(),
	})
	return function(p)
		return IsPayload:Try(p)
	end
end)

add("boba", function()
	local Boba = require(Packages.boba)
	local BobaRoblox = require(Packages["boba-roblox"])
	local Payload = Boba.Struct({
		id = Boba.Number,
		name = Boba.String,
		items = Boba.Array(Boba.Struct({ kind = Boba.String, count = Boba.Number })),
		pos = BobaRoblox.Vector3,
	})
	return function(p)
		local result = Payload:match(p)
		if result.ok then return true end
		return false, result:format()
	end
end)

add("typed", function()
	local typed = require(Packages.typed)
	local Payload = typed.table({
		id = typed.number(),
		name = typed.string(),
		items = typed.array(typed.table({ kind = typed.string(), count = typed.number() })),
		pos = typed.is("Vector3"),
	})
	return function(p)
		local result = Payload.parse(p)
		if result.ok then return true end
		return false, typed.formatIssues(result.issues)
	end
end)

add("tf, Cast", function()
	local tf = require(Packages.tf)
	local Payload = tf.Struct({ exhaustive = false }, {
		id = tf.Number,
		name = tf.String,
		items = tf.Array(tf.Struct({ exhaustive = false }, { kind = tf.String, count = tf.Number })),
		pos = tf.Vector3,
	})
	return function(p)
		local cast = Payload:Cast(p)
		return cast.some, cast.reason
	end
end)

add("tf, Matches", function()
	local tf = require(Packages.tf)
	local Payload = tf.Struct({ exhaustive = false }, {
		id = tf.Number,
		name = tf.String,
		items = tf.Array(tf.Struct({ exhaustive = false }, { kind = tf.String, count = tf.Number })),
		pos = tf.Vector3,
	})
	return function(p)
		return Payload:Matches(p)
	end
end)

add("ty (LibOpen)", function()
	local ty = require(Packages.LibOpen.ty)
	-- this edition has no Roblox types by name; Typeof makes one
	local Payload = ty.Struct({ exhaustive = false }, {
		id = ty.Number,
		name = ty.String,
		items = ty.Array(ty.Struct({ exhaustive = false }, { kind = ty.String, count = ty.Number })),
		pos = ty.Typeof("Vector3"),
	})
	return function(p)
		local cast = Payload:Cast(p)
		return cast.some, cast.reason
	end
end)

add("Guard (red-blox)", function()
	local Guard = require(Packages.Guard)
	local function Item(item)
		assert(type(item) == "table")
		Guard.String(item.kind)
		Guard.Number(item.count)
		return item
	end
	local Items = Guard.List(Item)
	local check = Guard.Check(function(p)
		assert(type(p) == "table")
		Guard.Number(p.id)
		Guard.String(p.name)
		Items(p.items)
		Guard.Vector3(p.pos)
		return p
	end)
	return function(p)
		local ok, why = check(p)
		return ok, if ok then nil else why
	end
end)

add("Typer (Praxis carries it too)", function()
	local Typer = require(Packages.Typer)
	local assertTable = Typer.TupleAssertion("table")
	return function(p)
		return pcall(assertTable, p)
	end
end)

add("z", function()
	local z = require(Packages.node_modules["@rbxts"].z.src).z
	return z.interface({
		id = z.number,
		name = z.string,
		items = z.array(z.interface({ kind = z.string, count = z.number })),
		pos = z.Vector3,
	})
end)

add("valibot", function()
	local v = rbxts("valibot")
	-- `string` is a Luau global, so valibot exports its string schema as `string_`
	local Payload = v.object({
		id = v.number(),
		name = v.string_(),
		items = v.array(v.object({ kind = v.string_(), count = v.number() })),
		pos = v.custom(function(x) return typeof(x) == "Vector3" end),
	})
	return function(p)
		local result = v.safeParse(Payload, p)
		if result.success then return true end
		return false, result.issues[1].message
	end
end)

add("rotype", function()
	local R = rbxts("rotype")
	local Payload = R.Object({
		id = R.Number(),
		name = R.String(),
		items = R.Array(R.Object({ kind = R.String(), count = R.Number() })),
		pos = R.Vector3(),
	})
	return function(p)
		local result = R.parse(Payload, p)
		if result:isOk() then return true end
		return false, tostring(result:unwrapErr()[1].message)
	end
end)

add("ty (@rbxts/ty)", function()
	local ty = rbxts("ty").default
	-- ty has no list guard; a guard is a function (value, path) -> result, so this one is by hand,
	-- as careful as "by hand" above.
	local Item = ty.object({ kind = ty.string, count = ty.number })
	local function Items(value, path)
		if type(value) ~= "table" then
			return { success = false, errors = { { message = "items is not a table" } } }
		end
		local n = 0
		for _ in value do n += 1 end
		if n ~= #value then
			return { success = false, errors = { { message = "items is not a list" } } }
		end
		for i, item in value do
			local r = Item(item, `{path or "items"}[{i}]`)
			if not r.success then return r end
		end
		return { success = true, value = value }
	end
	local Payload = ty.object({ id = ty.number, name = ty.string, items = Items, pos = ty.Vector3 })
	return function(p)
		local result = Payload(p)
		if result.success then return true end
		return false, result.errors[1].message
	end
end)

add("class-validator", function()
	-- Its decorators are functions of (class, property); roblox-ts calls them where a class is made.
	local CV = rbxts("class-validator")
	local function class()
		local c = {}
		c.__index = c
		return c
	end
	local Item = class()
	CV.IsString()(Item, "kind")
	CV.IsNumber()(Item, "count")
	local Payload = class()
	CV.IsNumber()(Payload, "id")
	CV.IsString()(Payload, "name")
	CV.Nested(function() return setmetatable({}, Item) end)(Payload, "items")
	CV.IsArray()(Payload, "items")
	CV.ValidateBy("Vector3", function(v)
		return if typeof(v) == "Vector3" then nil else "expected a Vector3"
	end)(Payload, "pos")
	return function(p)
		local result = CV.parseInto(setmetatable({}, Payload), p)
		if result.ok then return true end
		local e = result.errors[1]
		return false, `{e.property}: {table.concat(e.constraints, ", ")}`
	end
end)

add("roblox-schema", function()
	-- roblox-ts makes a class's static methods take the class as self: Schema:object(...)
	local Schema = rbxts("roblox-schema").Schema
	local Payload = Schema:object({
		id = Schema:number(),
		name = Schema:string(),
		items = Schema:array(Schema:object({ kind = Schema:string(), count = Schema:number() })),
		pos = Schema:dataType("Vector3"),
	})
	return function(p)
		local result = Payload:safeParse(p)
		if result.success then return true end
		local e = result.errors[1]
		return false, `{e.code} at {table.concat(e.path, ".")}: expected {e.expected}, received {e.received}`
	end
end)

-- Build every checker; one that will not build is reported and left out.
local built = {}
for _, c in checkers do
	local ok, check = pcall(c[2])
	if ok then
		table.insert(built, { c[1], check })
	else
		print(`builds | {c[1]} | no | {string.sub(tostring(check), 1, 200)}`)
	end
end

local function oneLine(s)
	return (string.gsub(string.sub(tostring(s or ""), 1, 160), "%s+", " "))
end

for _, c in built do
	local name, check = c[1], c[2]
	local ok, accepted, message = pcall(check, valid())
	if not ok or not accepted then
		print(`accepts the valid payload | {name} | no | {oneLine(if ok then message else accepted)}`)
	end
	local refused = 0
	for i, case in cases do
		local ran, okv, msg = pcall(check, case[2]())
		local refuses = not ran or not okv
		if refuses and i < #cases then refused += 1 end
		local said = if not ran then `throws: {oneLine(okv)}` else oneLine(msg)
		print(`case | {name} | {case[1]} | {if refuses then "refused" else "let through"} | {said}`)
	end
	print(`refused | {name} | {refused} of {#cases - 1}`)
end

-- Speed: each checker on the valid payload, and on the wrong count in the third item.
local good = valid()
local bad = cases[6][2]()
local n = 2000
local function timed(payload)
	local list = {}
	for _, c in built do
		local check = c[2]
		table.insert(list, { c[1], function(times)
			for _ = 1, times do
				pcall(check, payload)
			end
		end })
	end
	return list
end
__bench("valid payload", n, 9, timed(good))
__bench("count is a string", n, 9, timed(bad))
