--!optimize 2
-- What Roblox's own types say of a wrong use: each by its own name, though here most of them are Luau's tables
-- (`tests/standin/types.luau`). And the two that say what a cast skips, `RaycastParams` and `OverlapParams`.
return function(I)
	I.own_sources[debug.info(1, "s")] = true
	local fail, gap = I.fail, I.gap
	local T = {}

	-- Roblox writes the name between quotes for these.
	local QUOTED = " Axes BrickColor ColorSequence ColorSequenceKeypoint Faces Font NumberRange NumberSequence NumberSequenceKeypoint PathWaypoint PhysicalProperties RaycastResult Rect TweenInfo UDim Vector3int16 "

	-- Asked for what it hasn't got: either Roblox has it, and this server not yet, or nobody has.
	-- What is asked for by a name is asked for by a text, or by a number that is taken for one.
	function T.named(k: any)
		if type(k) ~= "string" and type(k) ~= "number" then
			fail(`invalid argument #2 (string expected, got {I.typeof(k)})`)
		end
	end
	function T.no_member(name: string, k: any): never
		if type(k) == "number" and (name == "RBXScriptSignal" or name == "RBXScriptConnection" or string.find(QUOTED, ` {name} `, 1, true)) then
			k = tostring(k)
		elseif type(k) ~= "string" then
			fail(`invalid argument #2 (string expected, got {I.typeof(k)})`)
		end
		local all = I.types[name]
		if all == nil or string.find(all, ` {k} `, 1, true) ~= nil then
			gap(`has no \`{name}.{k}\``)
		end
		fail(if string.find(QUOTED, ` {name} `, 1, true) then `'{k}' is not a valid member of {name}` else `{k} is not a valid member of {name}`)
	end

	-- Where Roblox takes nothing but the item itself: a font's weight, the order of three angles, what a cast skips.
	function T.item(enum: string, v: any): any
		if I.typeof(v) ~= "EnumItem" then
			fail(`Invalid value for enum '{enum}'`)
		elseif tostring(v.EnumType) ~= enum then
			fail(`Invalid type '{v.EnumType}' for enum '{enum}'`)
		end
		return v
	end

	-- Roblox's own word for the kind of a value, as it says it when it refuses one (`tests/standin/kinds.luau`).
	local KINDS = {
		number = "double", boolean = "bool", ["function"] = "Function", CFrame = "CoordinateFrame", Rect = "Rect2D",
		RBXScriptSignal = "EventInstance", RBXScriptConnection = "Connection", Enum = "null", thread = "null", userdata = "null",
		["nil"] = "null",
	}
	function T.kind(v: any): string
		local kind = I.typeof(v)
		if kind == "EnumItem" then
			return tostring(v.EnumType)
		elseif kind == "table" then
			return if next(v) == nil or v[1] ~= nil then "Array" else "Dictionary"
		end
		return KINDS[kind] or kind
	end

	-- A value where a method takes a text: Roblox makes one of everything. A number gets up to 20 digits, so 0.1 isn't
	-- found again by the name "0.1"; an Instance is the text "Instance", and not its name.
	function T.text(v: any): string
		if type(v) == "number" then
			return if v ~= v then "NAN" elseif math.abs(v) == math.huge then (if v > 0 then "INF" else "-INF") else string.format("%.20g", v)
		end
		local kind = T.kind(v)
		if kind == "null" then
			return "nil"
		elseif kind == "Array" or kind == "Dictionary" then
			return "{}"
		elseif I.typeof(v) == "EnumItem" then
			return v.Name
		elseif kind == "Instance" or kind == "EventInstance" or kind == "Connection" or kind == "Random" then
			return kind
		end
		return if kind == "Function" then "function" elseif kind == "buffer" then `buffer \{ Size = {buffer.len(v)} \}` else tostring(v)
	end

	-- A text where a method takes a number, as C reads one: as far as it goes, "5a" is 5.
	local function number_of(text: string): number?
		local rest = string.gsub(text, "^%s+", "")
		local sign, body = string.match(rest, "^([+-]?)(.*)$")
		local low = string.lower(body)
		local n
		if string.find(low, "^inf") then
			n = math.huge
		elseif string.find(low, "^nan") then
			n = 0 / 0
		elseif string.find(low, "^0x%x") then
			n = tonumber(string.match(low, "^0x%x+"))
		else
			local whole = string.match(low, "^%d+%.?%d*") or string.match(low, "^%.%d+")
			n = whole and (tonumber(whole .. (string.match(low, "^e[+-]?%d+", #whole + 1) or "")) or tonumber(whole))
		end
		return if n ~= nil and sign == "-" then -n else n
	end

	local NUMBERS = { float = true, double = true, int = "whole", int64 = "whole", User = "whole" }
	-- What a method gets of the argument at `place`, or what Roblox stops with: `want` is the kind in the API's dump
	-- (`roblox/takes.txt`). A nil has been looked at before.
	function T.take(want: string, v: any, place: number): any
		if want == "Variant" or want == "Tuple" then
			return v
		elseif want == "string" then
			return if type(v) == "string" then v else T.text(v)
		elseif want == "Object" then
			local kind = I.typeof(v)
			if kind ~= "Instance" and T.kind(v) ~= "null" then
				fail("Unable to cast value to Object")
			end
			return if kind == "Instance" then v else nil
		elseif NUMBERS[want] then
			local n = v
			if type(v) == "boolean" then
				n = if v then 1 else 0
			elseif type(v) == "string" and want ~= "User" then
				n = number_of(v)
			end
			if type(n) ~= "number" then
				fail(`Unable to cast {T.kind(v)} to {want}`)
			end
			return if NUMBERS[want] == "whole" and math.abs(n) < 2 ^ 63 then (if n < 0 then math.ceil(n) else math.floor(n)) else n
		elseif string.sub(want, 1, 5) == "Enum." then
			local enum = string.sub(want, 6)
			return if I.typeof(v) == "EnumItem" and tostring(v.EnumType) == enum then v else T.cast(enum, v, place)
		end
		local kind = T.kind(v)
		if want == "buffer" and kind ~= "buffer" then
			fail(`Argument {place} missing or nil`)
		elseif want == "bool" and kind == "double" then
			return v ~= 0
		elseif want == "bool" and kind == "string" and (string.lower(v) == "true" or string.lower(v) == "false") then
			return string.lower(v) == "true"
		elseif want == "Function" and kind == "null" then
			gap("can't say what a method does that gets this for a function")
		elseif want == "Dictionary" and kind == "Array" and next(v) == nil then
			return v
		elseif want == "Instances" then
			if I.typeof(v) ~= "table" then
				fail(`Expected table argument, got {if type(v) == "table" then "userdata" else type(v)}`)
			end
			for _, i in ipairs(v) do
				T.take("Object", i, place)
			end
			return v
		elseif want == "Color3" and kind == "string" and string.find(v, "%d") then
			local r, g, b = string.match(v, "^([%d%.%-]+), ([%d%.%-]+), ([%d%.%-]+)$")
			if r == nil then
				gap("can't make a `Color3` of this text")
			end
			return I.S.Color3.new(tonumber(r), tonumber(g), tonumber(b))
		elseif want == "TweenInfo" and kind == "string" then
			gap("can't make a `TweenInfo` of a text")
		elseif (want == "Content" or want == "ContentId") and (kind == "string" or kind == "Content") then
			return v
		elseif kind ~= want then
			fail(`Unable to cast {kind} to {want}`)
		end
		return v
	end

	-- And where it also takes the item's name or number, as the argument at `place`.
	function T.cast(enum: string, v: any, place: number): any
		local kind, item = I.typeof(v), nil
		if v == nil then
			fail(`Argument {place} missing or nil`)
		elseif kind == "EnumItem" then
			item = if tostring(v.EnumType) == enum then v else nil
		elseif kind == "string" then
			item = I.S.Enum[enum]:FromName(v)
		elseif kind == "number" then
			item = I.S.Enum[enum]:FromValue(if v < 0 then math.ceil(v) else math.floor(v))
		end
		if item == nil then
			-- Roblox only says it in the log, and does nothing (`tests/standin/letters.luau`).
			if enum == "HumanoidStateType" and kind == "string" then
				gap(`can't say what a Humanoid does with a state named "{v}"`)
			end
			fail(`Unable to cast {T.kind(v)} to {enum}`)
		end
		return item
	end

	local SUMS = { __add = "add", __sub = "sub", __mul = "mul", __div = "div", __idiv = "idiv", __mod = "mod", __pow = "pow", __unm = "unm" }

	-- A value as a property or an attribute gives it: another one at each read, though equal, so none is found again as a
	-- key of a table (`tests/standin/odd.luau`). `T.fresh` holds the metatables of those.
	function T.read(v: any): any
		if type(v) == "userdata" then
			return I.S.copy(v)
		elseif type(v) ~= "table" or not T.fresh[getmetatable(v)] then
			return v
		end
		local own = table.clone(v)
		return if table.isfrozen(v) then table.freeze(own) else own
	end

	-- These look for a method by its name, and say that they have no such member where something else is called as one
	-- (`part:Touched()`, `v:X()`; `luau.patch`). Others have it called, as Luau does.
	local ASKED_BY_NAME = {}
	for _, name in { "RBXScriptSignal", "Vector2", "CFrame", "UDim2", "Ray", "Region3", "DateTime", "RaycastParams", "OverlapParams", "Color3", "Content", "Random" } do
		ASKED_BY_NAME[name] = function(_, member: string)
			fail(`{member} is not a valid member of {name}`)
		end
	end
	-- A type's metatable, for one that can be neither added nor called. What it can do is set on it afterwards.
	function T.misused(m: any, name: string)
		for event, called in SUMS do
			m[event] = function(a, b)
				local x, y = I.typeof(a), I.typeof(b)
				-- An Instance has no sums of its own, so Luau asks the other side.
				local other = if x == name and x ~= y and (type(b) == "table" or y == "CFrame") then getmetatable(b) else nil
				if other ~= nil and rawget(other, "rivet_own") then
					return other[event](a, b)
				end
				fail(`attempt to perform arithmetic ({called}) on {if event == "__unm" or x == y then x else `{x} and {y}`}`)
			end
		end
		for event, sign in { __lt = "<", __le = "<=" } do
			m[event] = function(a, b)
				fail(`attempt to compare {I.typeof(a)} {sign} {I.typeof(b)}`)
			end
		end
		m.__concat = function(a, b)
			fail(`attempt to concatenate {I.typeof(a)} with {I.typeof(b)}`)
		end
		m.rivet_miscalled = ASKED_BY_NAME[name]
		m.__call = function()
			fail(`attempt to call a {name} value`)
		end
		m.__iter = function()
			fail(`attempt to iterate over a {name} value`)
		end
		m.__len = function()
			fail(`attempt to get length of a {name} value`)
		end
		return m
	end

	T.fresh = {}
	function T.typed(name: string)
		local m = T.misused({ __type = name, rivet_own = true }, name)
		m.__index = m
		T.fresh[m] = name ~= "EnumItem" and name ~= "Enum" and name ~= "Random" or nil
		m.__newindex = function(v, k)
			if type(k) ~= "string" and type(k) ~= "number" then
				fail(`invalid argument #2 (string expected, got {I.typeof(k)})`)
			end
			-- `x` is `X`, and a method can't be written at all.
			local all, big = I.types[name] or "", string.gsub(tostring(k), "^%l", string.upper)
			local has = string.find(all, ` {k} `, 1, true) ~= nil or string.find(all, ` {big} `, 1, true) ~= nil
			if not has or type(select(2, pcall(function() return v[k] end))) == "function" then
				fail(`{k} is not a valid member of {name}`)
			end
			fail(`{k} member of {name} is read-only and cannot be assigned to`)
		end
		return m
	end

	-- What stands on one side of a sum: a value of the type it takes.
	function T.takes(place: number, v: any, name: string)
		if I.typeof(v) ~= name then
			fail(`invalid argument #{place} ({name} expected, got {I.typeof(v)})`)
		end
	end

	-- What a method of a Vector3, a Vector2 or a CFrame is given, itself first: each of the kind it takes, and none left out.
	-- The last kind stands for all that follow, unless `most` says how many are looked at.
	-- The method's name, which Roblox leaves out where it was called as `value:method()`.
	function T.to(method: string): string
		return if I.by_colon() then "" else ` to '{method}'`
	end
	function T.given(method: string, kinds: { string }, most: number?, ...)
		local count = select("#", ...)
		for n = 1, math.max(#kinds, if most ~= nil then 0 else count) do
			local kind = kinds[math.min(n, #kinds)]
			local v = select(n, ...)
			if n <= count and (I.typeof(v) == kind or kind == "number" and type(v) == "string" and tonumber(v) ~= nil) then
				continue
			end
			local to = if I.by_colon() then "" else ` to '{method}'`
			if n > count then
				fail(`missing argument #{n}{to} ({kind} expected)`)
			end
			fail(`invalid argument #{n}{to} ({kind} expected, got {I.typeof(v)})`)
		end
	end

	-- And one that Roblox asks for in its older way, `Lerp` of a CFrame or a Vector2 and `Inverse`.
	function T.given_cast(kinds: { string }, ...)
		for n, kind in kinds do
			local v = select(n, ...)
			if n > select("#", ...) or v == nil then
				fail(`Argument {n} missing or nil`)
			end
			T.take(kind, v, n)
		end
	end

	-- Three arguments, none of them left out.
	function T.all_given(...)
		for n = 1, 3 do
			if (select(n, ...)) == nil then
				fail(`Argument {n} missing or nil`)
			end
		end
	end

	-- What Roblox takes for a number: a text that is one too, and 0 for anything else.
	function T.number(v: any): number
		return if type(v) == "number" then v elseif type(v) == "string" then tonumber(v) or 0 else 0
	end

	-- A whole number of 32 bits, and what a machine makes of one that is too large for it, or none.
	function T.int(v: number): number
		return if v ~= v or math.abs(v) >= 2147483648 then -2147483648 elseif v >= 0 then math.floor(v) else math.ceil(v)
	end

	-- A number as Roblox writes one of 32 bits, and one in a list.
	function T.long(x: number): string
		return string.format("%.9g", x)
	end
	function T.short(x: number): string
		return string.format("%g", x)
	end

	-- What a cast skips, which a script can change: what it says is kept apart, so that Roblox's rules are asked first.
	-- A list is copied on its way in and out.
	function T.copy(p)
		local kept = table.clone(rawget(p, "kept"))
		for k, v in kept do
			if type(v) == "table" and I.typeof(v) == "table" then
				kept[k] = table.clone(v)
			end
		end
		return setmetatable({ kept = kept }, getmetatable(p))
	end
	function T.params(name: string, start: { [string]: any }, shown: { string }, limits: { [string]: { number } })
		local m = T.typed(name)
		local LISTS = { FilterDescendantsInstances = true, ExcludeInstances = true, IncludeInstances = true }
		-- What stands in a list goes into `out` one by one, so that what came before a wrong entry stays, as on Roblox. As far
		-- as the list goes, holes left out; what stands under a name is no part of it.
		local function listed(v: any, out: { any }, deep: number, above: { [any]: boolean })
			if type(v) ~= "table" or I.typeof(v) ~= "table" then
				fail("Invalid value type; expected a table")
			elseif above[v] then
				fail("Tables cannot be cyclic")
			elseif deep > 298 then
				fail("Tables are too deeply nested")
			end
			above[v] = true
			for n = 1, #v do
				local i = v[n]
				if i == nil then
					continue
				elseif I.typeof(i) == "table" then
					listed(i, out, deep + 1, above)
				elseif I.typeof(i) ~= "Instance" then
					fail("Invalid value type; table must only contain Instances and other tables")
				else
					table.insert(out, i)
				end
			end
			above[v] = nil
		end
		local function add(p, more)
			if I.typeof(p) ~= name then
				fail(`invalid argument #1 to 'AddToFilter' ({name} expected, got {I.typeof(p)})`)
			end
			local list = rawget(p, "kept").FilterDescendantsInstances
			if I.typeof(more) == "Instance" then
				table.insert(list, more)
			elseif I.typeof(more) ~= "table" then
				fail("Expected a table or Instance")
			else
				listed(more, list, 1, {})
			end
		end
		m.__index = function(p, k)
			local kept = rawget(p, "kept")
			local v = kept[k]
			if v ~= nil then
				return if LISTS[k] then table.clone(v) else v
			elseif LISTS[k] then
				return nil
			elseif k == "AddToFilter" then
				return add
			end
			T.no_member(name, k)
		end
		m.__newindex = function(p, k, v)
			local kept = rawget(p, "kept")
			if type(k) ~= "string" and type(k) ~= "number" then
				fail(`invalid argument #2 (string expected, got {I.typeof(k)})`)
			elseif LISTS[k] then
				if v ~= nil or k == "FilterDescendantsInstances" then
					kept[k] = {}
					-- The list that is set is one deeper than the table that `AddToFilter` is given.
					listed(v, kept[k], 2, {})
					return
				end
			elseif start[k] == nil then
				fail(`{k} is not a valid member of {name}`)
			elseif k == "FilterType" then
				T.item("RaycastFilterType", v)
			elseif type(start[k]) == "boolean" then
				v = v ~= nil and v ~= false
			elseif type(start[k]) == "number" then
				local range = limits[k]
				if range == nil then
					v = T.int(T.number(v))
				else
					local given = tonumber(v)
					if type(v) ~= "number" and type(v) ~= "string" or given == nil then
						fail(`invalid argument #3 (number expected, got {I.typeof(v)})`)
					end
					v = I.f32(given)
					local got = if v ~= v then "-nan" else string.format("%f", v)
					if range[2] == nil then
						if not (v >= range[1] and v < math.huge) then
							fail(`{k} must be finite and greater than or equal to {range[1]}, got {got}`)
						end
					elseif not (v >= range[1] and v < range[2] + 2e-4) then
						fail(string.format("%s outside bounds: Expected %g - %f, got %s", k, range[1], range[2], got))
					end
				end
			elseif type(v) ~= "string" and type(v) ~= "number" then
				fail(`invalid argument #3 (string expected, got {I.typeof(v)})`)
			else
				v = tostring(v)
			end
			kept[k] = v
		end
		m.__eq = function(a, b)
			a, b = rawget(a, "kept"), rawget(b, "kept")
			for _, k in { "ExcludeInstances", "IncludeInstances", "FilterDescendantsInstances" } do
				local x, y = a[k], b[k]
				if (x == nil) ~= (y == nil) then
					return false
				elseif x ~= nil then
					if #x ~= #y then
						return false
					end
					for n, i in x do
						if y[n] ~= i then
							return false
						end
					end
				end
			end
			for k in start do
				if k ~= "FilterDescendantsInstances" and a[k] ~= b[k] then
					return false
				end
			end
			return true
		end
		m.__tostring = function(p)
			local kept = rawget(p, "kept")
			local out = {}
			for _, k in shown do
				local v = kept[k]
				table.insert(out, `{k}={if type(v) == "number" then T.long(v) else tostring(v)}`)
			end
			local list = kept.FilterDescendantsInstances
			table.insert(out, `FilterDescendantsInstances=\{{if #list == 0 then "" elseif #list == 1 then list[1].Name else `{#list} instances...`}}`)
			return `{name}\{{table.concat(out, ", ")}}`
		end
		return setmetatable({
			new = function()
				local kept = table.clone(start)
				kept.FilterDescendantsInstances = {}
				return setmetatable({ kept = kept }, m)
			end,
		}, {
			__index = function(_, k)
				T.no_member(name, k)
			end,
		})
	end

	return T
end
