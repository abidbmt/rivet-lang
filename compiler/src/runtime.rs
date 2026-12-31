//! Luau that Rivet's written programs carry: small helpers, and the runtime
//! behind `saved struct`. Written once here, by hand, and copied into each
//! program that uses it.

/// A list read or written outside it stops here, naming the caller's line.
/// The `...` keeps Luau from inlining it at level 2, which would lose that line.
/// `+ 0` shows `-0` as the `0` it is.
pub const PAST_END: &str = r#"local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i + 0} in a list of {#list}`, 2)
end"#;

/// `list.remove(i)`: the value at `i`, taken out with the rest moved down.
/// Past either end it stops as a read there does, naming the caller's line.
pub const LIST_REMOVE: &str = r#"local function rivet_list_remove(list: { any }, i: number, ...): any
	if i < 1 or i > #list then
		error(`no place {i + 0} in a list of {#list}`, 2)
	end
	return table.remove(list, i)
end"#;

/// `retain`'s or `sort`'s function took items out of the list itself, so the
/// next would be `nil`, or one passed over.
pub const TAKEN: &str = r#"local function rivet_taken(word: string, ...): never
	error(`\`{word}\`'s function took items out of the list that \`{word}\` goes over`, 2)
end"#;

/// `list[a..b]`: the items at `a` to `b`, as `for i in a..b` counts them,
/// in a new list. A range that counts nothing gives an empty list; past
/// either end it stops as a read there does, naming the caller's line.
pub const SUB_LIST: &str = r#"local function rivet_sub_list(list: { any }, a: number, b: number): { any }
	if b < a then
		return {}
	end
	if a < 1 or b > #list then
		error(`no place {if a < 1 then a + 0 else b} in a list of {#list}`, 2)
	end
	return table.move(list, a, b, 1, table.create(b - a + 1))
end"#;

/// What every value struct's pool shares (`luau.rs`, `value_pool`). A pool
/// is a table of rows, one level a field: the first field's value finds a
/// row, the next field's value a row in it, and the last the value struct
/// itself. Each row holds what it finds weakly, so a value struct nothing
/// else holds goes; `rivet_value_up` keeps a row while anything found
/// through it is held. `rivet_value_find` is the way when a row or the
/// value struct isn't there yet: it makes the rows, and keeps `made` for
/// these values, or gives the one kept already. A key is the value itself,
/// so a number, a string, a Vector3, an Instance or another value struct
/// finds by what it is, `-0` as `0`; `nil` and NaN, which can't be keys,
/// have keys of their own.
pub const VALUE_POOL: &str = r##"local rivet_value_none = {}
local rivet_value_weak = {__mode = "v"}
local rivet_value_up = setmetatable({}, {__mode = "k"})

local function rivet_value_key(v: any): any
	if v == nil then
		return rivet_value_none
	end

	local kind = type(v)

	if kind == "number" and v ~= v then
		return string.pack("<d", v)
	elseif kind == "vector" and v ~= v then
		return string.pack("<ddd", v.X, v.Y, v.Z)
	end

	return v
end

local function rivet_value_find(pool: any, made: any, ...: any): any
	local n = select("#", ...)
	local row = pool

	for i = 1, n do
		local key = rivet_value_key((select(i, ...)))
		local found = row[key]

		if found == nil then
			found = if i == n then table.freeze(made) else setmetatable({}, rivet_value_weak)
			row[key] = found

			if row ~= pool then
				rivet_value_up[found] = row
			end
		end

		row = found
	end

	return row
end"##;

/// `list.sort(before)`: runs of 16 put in order one by one, then merged
/// two by two. A value moves ahead of another only when `before` says so,
/// so values neither is before keep their order, as Luau's `table.sort`
/// does not promise.
pub const SORT: &str = r#"local function rivet_sort(list: { any }, before: (any, any) -> boolean)
	local n = #list
	for lo = 1, n, 16 do
		local hi = math.min(lo + 15, n)
		for i = lo + 1, hi do
			local x = list[i]
			local j = i - 1
			while j >= lo and before(x, list[j]) do
				list[j + 1] = list[j]
				j -= 1
			end
			list[j + 1] = x
		end
	end
	if n <= 16 then
		return
	end
	local from, to = list, table.create(n)
	local width = 16
	while width < n do
		for lo = 1, n, 2 * width do
			local mid = math.min(lo + width, n + 1)
			local hi = math.min(lo + 2 * width, n + 1)
			local i, j = lo, mid
			for k = lo, hi - 1 do
				if j < hi and (i >= mid or before(from[j], from[i])) then
					to[k] = from[j]
					j += 1
				else
					to[k] = from[i]
					i += 1
				end
			end
		end
		from, to = to, from
		width *= 2
	end
	if from ~= list then
		table.move(from, 1, n, 1, list)
	end
end"#;

/// `map.len()`: a map's keys, counted one by one, since Luau keeps no count.
pub const MAP_LEN: &str = r#"local function rivet_map_len(map: { [any]: any }): number
	local n = 0
	for _ in map do
		n += 1
	end
	return n
end"#;

/// A Luau module of the place, `use "@game/..." as shop { fn init() }`: it
/// must hold each function the game says it has, which is checked once, as
/// the game starts.
pub const LUAU_MODULE: &str = r##"local function rivet_luau_module(module: any, path: string, ...: string): any
	for i = 1, select("#", ...) do
		local name = select(i, ...)
		if type(module) ~= "table" or type(module[name]) ~= "function" then
			error(`{path} has no function {name}`, 0)
		end
	end
	return module
end"##;

/// `int.parse(text)`: a whole number an int holds exactly, within ±(2^53 - 1).
pub const INT_PARSE: &str = r#"local function rivet_int_parse(text: string): number?
	local n = tonumber(text)
	if n ~= nil and n % 1 == 0 and math.abs(n) <= 9007199254740991 then
		return n
	end
	return nil
end"#;

/// A string as Rivet writes it: in quotes, with `\n`, `\t`, `\"`, `\\` and
/// `\{` written as escapes, and any other control character by its number.
/// Its table lives in a block, so it takes none of the 200 locals the
/// module's top level keeps.
pub const QUOTE: &str = r#"local rivet_quote
do
	local escapes = {["\n"] = "\\n", ["\r"] = "\\r", ["\t"] = "\\t", ['"'] = '\\"', ["\\"] = "\\\\", ["{"] = "\\{"}
	function rivet_quote(text: string): string
		local escaped = string.gsub(text, '[%c"\\{]', function(c: string): string
			return escapes[c] or string.format("\\%03d", string.byte(c))
		end)
		return `"{escaped}"`
	end
end"#;

/// A value put into a `Rich`, shown as itself: rich text's five escapes, so
/// a player's name can't open a tag (Roblox's "Rich text markup", "Escape
/// forms"). Its table lives in a block, as `rivet_quote`'s does.
pub const RICH: &str = r#"local rivet_rich
do
	local escapes = {["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;"}
	function rivet_rich(text: string): string
		return (string.gsub(text, "[&<>\"']", escapes))
	end
end"#;

/// A `Color3` as a rich text attribute takes it: `#` and two hex digits a
/// channel, as Roblox's `Color3:ToHex()` writes them.
pub const HEX: &str = r##"local function rivet_hex(colour: Color3): string
	return string.format("#%02x%02x%02x", math.floor(colour.R * 255 + 0.5), math.floor(colour.G * 255 + 0.5), math.floor(colour.B * 255 + 0.5))
end"##;

/// `number.parse(text)`: a number, neither an infinity nor NaN.
pub const NUMBER_PARSE: &str = r#"local function rivet_number_parse(text: string): number?
	local n = tonumber(text)
	if n ~= nil and n - n == 0 then
		return n
	end
	return nil
end"#;

/// `Set(list)` of a list not written out: each of its values once.
pub const SET_OF: &str = r#"local function rivet_set_of(list: { any }): { [any]: true }
	local set = {}
	for _, v in list do
		set[v] = true
	end
	return set
end"#;

/// A call of a function that gives an optional tuple, `(A, B)?`, held as
/// one value: the function gives its values, or one `nil`, so fewer values
/// than the tuple has is `nil`, and a tuple is a table of its values.
pub const TUPLE: &str = r##"local function rivet_tuple(n: number, ...): { any }?
	if select("#", ...) < n then
		return nil
	end
	return { ... }
end"##;

/// An int's `//` or `%` by a value that may be 0: Luau would give an
/// infinity or NaN, which no int can be.
pub const NONZERO: &str = r#"local function rivet_nonzero(n: number, op: string, ...): number
	if n == 0 then
		error(`an int {op} by 0`, 2)
	end
	return n
end"#;

/// `math.lerp` and `vector.lerp`, as Luau's bytecode works them out. Its
/// native code multiplies and adds in one rounding
/// (`CodeGen/src/IrTranslateBuiltins.cpp`, Luau 0.751), where bytecode rounds
/// twice, so a server and a player's screen would differ in the last digit.
pub const LERPS: &[(&str, &str, &str)] = &[
    (
        "math.lerp",
        "rivet_lerp",
        r#"local function rivet_lerp(a: number, b: number, t: number): number
	return if t == 1 then b else a + (b - a) * t
end"#,
    ),
    (
        "vector.lerp",
        "rivet_lerp_vector",
        r#"local function rivet_lerp_vector(a: vector, b: vector, t: number): vector
	return if t == 1 then b else a + (b - a) * t
end"#,
    ),
];

/// `math.floor`, `ceil` and `round` give an int, so an infinity or NaN
/// stops where it would become one. The writer tests the value in place and
/// calls this only to stop.
pub const WHOLE: &str = r#"local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end"#;

/// A `type` with children, `type Chest = Model { Glow: BasePart? }`, is a
/// table: its class, then each child not marked `?` by name with what it must
/// be, a class's name or another such table. `x as? Chest` is `x` when it is
/// of the class and holds each of those, the first child of that name as
/// `FindFirstChild` finds it, and nil otherwise. `class` is false when `x` is
/// known to be of the class.
const AS_KIDS: &str = r#"local function rivet_as_kids(x: Instance?, kids: { any }, class: boolean?): Instance?
	if x == nil or class ~= false and not x:IsA(kids[1]) then
		return nil
	end
	for i = 2, #kids, 2 do
		local c = x:FindFirstChild(kids[i])
		local kind = kids[i + 1]
		if type(kind) == "string" then
			if c == nil or not c:IsA(kind) then
@hear 				rivet_see(x, "+")
				return nil
			end
		elseif rivet_as_kids(c, kind) == nil then
@hear 			rivet_see(x, "+")
			return nil
		end
	end
	return x
end"#;

/// [`AS_KIDS`]; where a screen listens to Roblox's own Instances, a
/// character that lacks a part yet is looked at again as its parts come.
pub fn as_kids(hears: bool) -> String {
    pick(
        AS_KIDS,
        Screens {
            hears,
            ..Screens::default()
        },
    )
}

/// `(found as? Chest)!`: `found` when `rivet_as_kids` gives it, or a stop at
/// the line that wrote it. The stop names the first child that is missing
/// or of another class, by its place in the type, and its class there:
/// "`Chest.Lock` is a Part, not a Model (Workspace.Chest.Lock)". It is
/// looked for again only to stop, so a check that passes costs what `as?`
/// does. The `...` keeps Luau from inlining it, as `rivet_child_sure`'s does.
pub const AS_KIDS_SURE: &str = r#"local function rivet_kids_why(x: Instance, kind: any, path: string): string?
	local function a(class: string): string
		local an = string.find(class, "^[AEIO]") ~= nil or string.find(class, "^Un[^i]") ~= nil
		return if an then `an {class}` else `a {class}`
	end
	local class = if type(kind) == "string" then kind else kind[1]
	if not x:IsA(class) then
		return `\`{path}\` is {a(x.ClassName)}, not {a(class)} ({x:GetFullName()})`
	end
	if type(kind) == "string" then
		return nil
	end
	for i = 2, #kind, 2 do
		local c = x:FindFirstChild(kind[i])
		if c == nil then
			return `\`{path}.{kind[i]}\` is missing from {x:GetFullName()}`
		end
		local why = rivet_kids_why(c, kind[i + 1], `{path}.{kind[i]}`)
		if why ~= nil then
			return why
		end
	end
	return nil
end
local function rivet_as_kids_sure(x: Instance?, kids: { any }, what: string, name: string, class: boolean?, ...): Instance
	local found = rivet_as_kids(x, kids, class)
	if found ~= nil then
		return found
	end
	local why = if x == nil then nil else rivet_kids_why(x, kids, name)
	if why == nil then
		error(`\`{what}\` is nil`, 2)
	end
	error(`\`{what}\` is nil: {why}`, 2)
end"#;

/// `await body as? Character` (`name` nil) and `await player.Backpack` (the
/// child's name): waits until `x`, or its child of that name, is what `kind`
/// says, a class's name or a type with children's table, and gives it; `nil`
/// once `x` is destroyed. Nothing is looked at again until something is added
/// under `x`. Past 5 seconds it warns once, as Roblox's `WaitForChild` does,
/// naming the Rivet line and what is missing.
pub const WAIT_KIDS: &str = r#"local function rivet_lacks(x: Instance, kind: any): string?
	if type(kind) == "string" then
		return if x:IsA(kind) then nil else `{x:GetFullName()} is not a {kind}`
	end
	if not x:IsA(kind[1]) then
		return `{x:GetFullName()} is not a {kind[1]}`
	end
	for i = 2, #kind, 2 do
		local c = x:FindFirstChild(kind[i])
		if c == nil then
			return `{x:GetFullName()} has no {kind[i]}`
		end
		local m = rivet_lacks(c, kind[i + 1])
		if m ~= nil then
			return m
		end
	end
	return nil
end
local function rivet_wait_kids(x: Instance?, name: string?, kind: any, at: string): Instance?
	if x == nil then
		return nil
	end
	local function look(): Instance?
		local c = if name == nil then x else x:FindFirstChild(name)
		if c == nil then
			return nil
		elseif type(kind) == "string" then
			return if c:IsA(kind) then c else nil
		end
		return rivet_as_kids(c, kind)
	end
	local found = look()
	if found ~= nil then
		return found
	end
	local me, done = coroutine.running(), false
	local function finish(v: Instance?)
		if not done then
			done = true
			if coroutine.status(me) == "suspended" then
				task.spawn(me, v)
			end
		end
	end
	local added = x.DescendantAdded:Connect(function()
		local c = look()
		if c ~= nil then
			finish(c)
		end
	end)
	local gone = x.Destroying:Connect(function()
		finish(nil)
	end)
	task.delay(5, function()
		if not done then
			local c = if name == nil then x else x:FindFirstChild(name)
			local why = if c == nil then `{x:GetFullName()} has no {name}` else rivet_lacks(c, kind)
			warn(`{at}: still waiting after 5 s: {why}`)
		end
	end)
	local v = coroutine.yield()
	added:Disconnect()
	gone:Disconnect()
	return v
end"#;

/// `chest.Glow`, a child marked `?`: the child of that name when it is of
/// the class, and nil otherwise. A read looks at the child's class alone:
/// its own children are looked at when they are read.
pub const CHILD: &str = r#"local function rivet_child(x: Instance, name: string, class: string): Instance?
	local c = x:FindFirstChild(name)
	if c ~= nil and c:IsA(class) then
		return c
	end
	return nil
end"#;

/// `chest.Controller`, a child not marked `?`: `as?` looked at its class, so
/// a read finds it by name, and stops at the line that read it, naming the
/// Instance and the child, if it is gone by then. The `...` keeps Luau from
/// inlining it, as `rivet_past_end`'s does.
pub const CHILD_SURE: &str = r#"local function rivet_child_sure(x: Instance, name: string, ...): Instance
	local c = x:FindFirstChild(name)
	if c == nil then
		error(`{x:GetFullName()} has no {name}`, 2)
	end
	return c
end"#;

/// `print` and `warn` of a string with values, on Roblox: `rivet_logs` is
/// LogService, so a line is structured, its template and values apart.
/// Roblox writes the same text, the Error Report counts a warning once by
/// its template, and the server logs `rivet logs` reads keep the values.
/// Where there is no LogService that takes templates, Luau's command line,
/// it fills the template in itself as Roblox does: `{{` and `}}` are a
/// brace, `{key}` its value, and a key without one stays as written.
pub const LOGS: &str = r#"local rivet_logs = nil
pcall(function()
	local service = game:GetService("LogService")
	if service.Output ~= nil and service.Warn ~= nil then
		rivet_logs = service
	end
end)
if rivet_logs == nil then
	local function fill(template: string, values: { [string]: any }): string
		local out, at = {}, 1
		while true do
			local brace = string.find(template, "[{}]", at)
			if brace == nil then
				table.insert(out, string.sub(template, at))
				return table.concat(out)
			end
			table.insert(out, string.sub(template, at, brace - 1))
			local c = string.sub(template, brace, brace)
			local close = string.find(template, "}", brace + 1, true)
			if string.sub(template, brace + 1, brace + 1) == c then
				table.insert(out, c)
				at = brace + 2
			elseif c == "{" and close ~= nil then
				local v = values[string.sub(template, brace + 1, close - 1)]
				table.insert(out, if v == nil then string.sub(template, brace, close) else tostring(v))
				at = close + 1
			else
				table.insert(out, c)
				at = brace + 1
			end
		end
	end
	rivet_logs = {
		Output = function(_, template: string, values: { [string]: any })
			print(fill(template, values))
		end,
		Warn = function(_, template: string, values: { [string]: any })
			warn(fill(template, values))
		end,
	}
end"#;

/// Every thread Rivet starts, a handler, a timer, a `spawn` block or a
/// remote, runs through `rivet_thread`: a stop in it is reported with the
/// Rivet lines it passed through and where the thread was started, then
/// raised again, so Roblox shows it as the thread's error. The module carries
/// its own line map for this: `RIVET_MAP` becomes pairs of a Luau line and
/// the Rivet line from there on (0: Rivet's own Luau), and `RIVET_FILES` each
/// file with the lines before it. `RIVET_LINE` is the map's own line, so a
/// module that is run inside another script still finds its lines. On
/// Roblox each run's memory goes under the thread's name, which the
/// Developer Console's Luau heap shows, as the MicroProfiler shows its time.
pub const THREADS: &str = r#"local rivet_thread
do
	local map, files, shift = "RIVET_MAP", RIVET_FILES, debug.info(1, "l") - RIVET_LINE
	local source = debug.info(1, "s")
	local starts, lines
	-- The Rivet place, as `file:line`, of one of this module's Luau lines.
	local function place(luau: number): string?
		if starts == nil then
			starts, lines = {}, {}
			for at, line in string.gmatch(map, "(%d+) (%d+)") do
				table.insert(starts, tonumber(at))
				table.insert(lines, tonumber(line))
			end
		end
		local low, high, found = 1, #starts, 0
		while low <= high do
			local mid = (low + high) // 2
			if starts[mid] <= luau - shift then
				found, low = mid, mid + 1
			else
				high = mid - 1
			end
		end
		local line = lines[found]
		if line == nil or line == 0 then
			return nil
		end
		for i = #files - 1, 1, -2 do
			if files[i + 1] < line then
				return `{files[i]}:{line - files[i + 1]}`
			end
		end
		return nil
	end
	-- The framework's lines are its own: a stop names the game's.
	local function framework(at: string): boolean
		return string.find(at, "^rivet[/.]") ~= nil
	end
	local function trace(message: any): string
		local out = {}
		local first = nil
		local level = 2
		while true do
			local s, l, name, f = debug.info(level, "slnf")
			if s == nil then
				break
			end
			local at = s == source and place(l)
			if at and not framework(at) then
				first = first or at
				-- Luau wrote a small function into the one that calls it when
				-- the line comes before the function named.
				local how = if l < debug.info(f, "l") then "called in" else "in"
				table.insert(out, if name ~= "" then `  at {at}, {how} {name}` else `  at {at}`)
			end
			level += 1
		end
		local text = string.gsub(tostring(message), "^(.-):(%d+): ", function(chunk, luau)
			local at = chunk == source and place(tonumber(luau) :: number)
			if at and first and framework(at) then
				at = first
			end
			return if at then `{at}: ` else nil
		end)
		-- What Roblox itself refuses comes without a place.
		if first and not string.find(text, "^%S+:%d+: ") then
			text = `{first}: {text}`
		end
		table.insert(out, 1, text)
		return table.concat(out, "\n")
	end
RIVET_TRACERIVET_HEARD	-- On Roblox, a stop's first line (its Rivet place and message) is the
	-- error, which the Error Report counts by its text; the rest goes just
	-- before it as a structured warning, which the Report counts by its
	-- template. Off Roblox there is no LogService:Warn, and a stop is whole.
	local logs = nil
	pcall(function()
		local service = game:GetService("LogService")
		if service.Warn ~= nil then
			logs = service
		end
	end)
	-- When each was last told of, and how long it had run. Told of again half a minute later, or at once
	-- when it runs twice as long: one of 5 ms would hide one of 80.
	local slow, longest = {}, {}
	local begin, finish = debug.profilebegin, debug.profileend
	-- The Developer Console's Luau heap names memory by this category.
	local setcategory, resetcategory = debug.setmemorycategory, debug.resetmemorycategory
	function rivet_thread(
		started: string,
		f: (...any) -> ...any,
		timed: boolean?,
		stopped: ((...any) -> ())?,
		heard: number?
	): (...any) -> ()
		return function(...)
			local t = 0
			if timed then
				if begin then
					begin(started)
				end
				t = os.clock()
			end
			if setcategory then
				setcategory(started)
			end
			local ok, message = xpcall(f, trace, ...)
			if setcategory then
				resetcategory()
			end
			if timed then
				local took = os.clock() - t
				if finish then
					finish()
				end
				if took > 0.004 and (t - (slow[started] or -1000) >= 30 or took > 2 * longest[started]) then
					slow[started], longest[started] = t, took
					local ms = string.format("%.1f", took * 1000)
					if logs == nil or not pcall(logs.Warn, logs, "slow: the " .. started .. " ran {ms} ms in one go (a frame has 16.7 ms)", { ms = ms }) then
						warn(`slow: the {started} ran {ms} ms in one go (a frame has 16.7 ms)`)
					end
				end
			end
			if not ok then
				if stopped then
					-- A remote's client hears that it will get no value.
					pcall(stopped, ...)
				end
				local text = `{message}\n  in the {started}`
RIVET_SENT				-- RIVET_UNWIND
RIVET_LAST				local first, rest = string.match(text, "^([^\n]*)\n(.*)$")
				if first ~= nil and logs ~= nil and pcall(logs.Warn, logs, "{stop}\n{more}", { stop = first, more = rest }) then
					error(first, 0)
				end
				error(text, 0)
			end
		end
	end
end"#;

/// A block given after a call, run to its end by the function it is given
/// to, `await turn()`: a stop in it ends that run alone. It came through
/// `rivet_thread`, which names its stop; this shows the stop from a thread
/// of its own and goes on.
pub const RUN: &str = r#"local function rivet_run(f: (...any) -> (), ...)
	local ok, message = pcall(f, ...)
	if not ok then
		task.spawn(error, message, 0)
	end
end"#;

/// `defer { ... }`: `rivet_defer` puts the block on the running thread's
/// list as it is reached, and `rivet_done` runs it where its block ends, with
/// any left above it (by a call that stopped inside a `try`'s `pcall`), last
/// first. What a thread leaves on its list when it stops, or when `until`
/// ends it, `rivet_unwind` runs (THREADS, with `defer`).
pub const DEFER: &str = r#"local rivet_pending = setmetatable({}, { __mode = "k" })
local function rivet_defer(f: () -> ()): () -> ()
	local co = coroutine.running()
	local list = rivet_pending[co]
	if list == nil then
		rivet_pending[co] = { f }
	else
		table.insert(list, f)
	end
	return f
end
local function rivet_done(f: () -> ())
	local list = rivet_pending[coroutine.running()]
	while true do
		local g = table.remove(list)
		g()
		if g == f then
			return
		end
	end
end"#;

/// A server remote that gives back a value, on the server: every call comes
/// with the number its client gave it, and is answered on `rivet_reply` with
/// that number: `true` and the value, `false` when the remote stopped, or
/// nothing when the call was dropped. A call without a number is dropped
/// unanswered. An Instance goes as its `InstanceHandle`, and whether its
/// client waits for it, `true`, or it may be `nil`, `false`.
pub const ANSWER: &str = r#"local function rivet_answer(player: Player, n: number, ok: boolean?, value: any?, waits: boolean?)
	if player.Parent ~= nil then
		rivet_reply:FireClient(player, n, ok, value, waits)
	end
end
local function rivet_unanswered(player: Player, n: any)
	if type(n) == "number" then
		rivet_answer(player, n, false)
	end
end"#;

/// The same remote's call on a client: the thread waits for the server's
/// answer with its number, and stops, naming the line, if there is no value.
/// RemoteEvents arrive in the order they are fired, across remotes, so what
/// the server sent before its answer is heard first.
pub const ASK: &str = r#"local rivet_ask
do
	local waiting, count = {}, 0
	rivet_reply.OnClientEvent:Connect(function(n: number, ok: boolean?, value: any?, waits: boolean?)
		local thread = waiting[n]
		waiting[n] = nil
		if waits ~= nil then
			value = value:Get() or (if waits then value:Wait(10) else nil)
			if value == nil and waits then
				ok, value = nil, "late"
			end
		end
		if thread ~= nil and coroutine.status(thread) == "suspended" then
			task.spawn(thread, ok, value)
		end
	end)
	function rivet_ask(remote: RemoteEvent, name: string, ...: any): any
		count += 1
		local n = count
		waiting[n] = coroutine.running()
		remote:FireServer(n, ...)
		local ok, value = coroutine.yield()
		if ok == true then
			return value
		elseif ok == false then
			error(`the server stopped in the remote \`{name}\``, 2)
		elseif value == "late" then
			error(`the server answered \`{name}\` with an Instance that didn't reach this player in 10 seconds`, 2)
		end
		error(`the server dropped this call to \`{name}\`: a value it would not take, or a call past its limit`, 2)
	end
end"#;

/// A client remote that gives back a value, on a client, which only a test
/// asks for (`rivet_play.tell`): each call of one runs in the order it came,
/// so both sides count them alike, and its value goes to the test with that
/// number, or that it stopped.
pub const TELL: &str = r#"local rivet_tells: { [string]: number } = {}
local rivet_telling: { [thread]: { any } } = setmetatable({}, { __mode = "k" }) :: any
local function rivet_tell(name: string, f: (...any) -> any): (...any) -> ()
	return function(...)
		local n = (rivet_tells[name] or 0) + 1
		rivet_tells[name] = n
		rivet_telling[coroutine.running()] = { name, n }
		rivet_told:FireServer(name, n, true, f(...))
		rivet_telling[coroutine.running()] = nil
	end
end
local function rivet_untold()
	local at = rivet_telling[coroutine.running()]
	if at ~= nil then
		rivet_told:FireServer(at[1], at[2], false)
	end
end"#;

/// The part of THREADS a module with `defer` adds: each `defer` a thread
/// has begun runs when it stops, last first, every one even if one stops
/// too, before the stop is raised.
const UNWIND: &str = r#"	-- What a thread left to clean up when it stopped or `until` ended it:
	-- each `defer` it reached, last first. Their stops, as text, or nil.
	function rivet_unwind(thread: thread): string?
		local list = rivet_pending[thread]
		if list == nil then
			return nil
		end
		rivet_pending[thread] = nil
		local failed
		for i = #list, 1, -1 do
			local ok, message = xpcall(list[i], trace)
			if not ok then
				failed = if failed then `{failed}\n{message}` else message
			end
		end
		return failed
	end
"#;

const UNWIND_STOP: &str = r#"				local failed = rivet_unwind(coroutine.running())
				if failed then
					text ..= `\nthen, cleaning up: {failed}`
				end
"#;

/// The part of THREADS a server with server remotes adds: the last calls it
/// heard, which a stop names. A call takes the oldest of twelve rows, linked
/// in a ring, and fills it in place: the next row, who sent it, when and
/// through which remote, then its values as they came. Nothing is made for a
/// call, and only a stop reads the rows. `RIVET_ROW` is a row's length.
const HEARD: &str = r#"	-- The last calls the server heard, for a stop to name. `rivet_stamp` is
	-- the frame's clock in ms times 4096, and a row holds it plus the
	-- remote's number. `rivet_said[n]` is that remote's name, its reader when
	-- its values come packed (or false), then how to write each value: an
	-- enum by its cases' names, an Instance by its place (`i`), a string in
	-- quotes (`s`), a case with values by its name (`c`), an `Aim` by its
	-- point and part (`a`). An input struct's press, release or change
	-- comes after the remotes, named by its event, `Fishing.cast.Pressed`.
	rivet_said, rivet_stamp = {}, os.clock() * 1000 // 1 * 4096
	do
		local first = table.create(RIVET_ROW, false)
		local row = first
		for _ = 2, 12 do
			row[1] = table.create(RIVET_ROW, false)
			row = row[1]
		end
		row[1] = first
		rivet_ring = first
	end
	game:GetService("RunService").Heartbeat:Connect(function()
		rivet_stamp = os.clock() * 1000 // 1 * 4096
	end)
	local function said(v: any, how: any): string
		if v == nil then
			return "nil"
		elseif type(how) == "table" then
			return `.{how[v + 1]}`
		elseif how == "i" and typeof(v) == "Instance" then
			return v:GetFullName()
		elseif how == "s" then
			return string.format("%q", v)
		elseif how == "a" and type(v) == "table" then
			return `at: {said(v.at)}, part: {said(v.part, "i")}`
		elseif typeof(v) == "Vector3" then
			return `Vector3({v.X}, {v.Y}, {v.Z})`
		elseif typeof(v) == "Vector2" then
			return `Vector2({v.X}, {v.Y})`
		end
		return if how == "c" then `.{v[1]}(…)` elseif type(v) == "table" then "{…}" else tostring(v)
	end
	-- A call of remote `n` as a stop writes it, from what came with it: the
	-- player, the call's number when `numbered`, then the values.
	local function call_text(n: number, numbered: boolean, player: Player, ...: any): string
		local remote = rivet_said[n]
		local values = if numbered then table.pack(select(2, ...)) else table.pack(...)
		local first = 1
		if remote[2] then
			local read = table.pack(pcall(remote[2], table.unpack(values, 1, values.n)))
			if read[1] and read[2] then
				values, first = read, 3
			end
		end
		local out = {}
		for k = 3, #remote do
			out[k - 2] = said(values[first + k - 3], remote[k])
		end
		return `{player.Name} ({player.UserId}): {remote[1]}({table.concat(out, ", ")})`
	end
"#;

/// A stop in a server remote names the call it was in.
const SENT: &str = r#"				if heard then
					text ..= `, sent by {call_text(heard, stopped ~= nil, ...)}`
				end
"#;

/// And the last calls the server heard, oldest first.
const LAST: &str = r#"				local rows, row, now = {}, rivet_ring, os.clock()
				for _ = 1, 12 do
					if row[2] then
						local call = call_text(row[3] % 4096, false, row[2], table.unpack(row, 4, RIVET_ROW))
						local ago = now - row[3] // 4096 / 1000
						table.insert(rows, `\n    {call}, {string.format("%.1f", math.max(ago, 0))} s before`)
					end
					row = row[1]
				end
				if #rows > 0 then
					text ..= "\n  the last calls the server heard, oldest first:" .. table.concat(rows)
				end
"#;

/// With `RIVET_STOPS` set, as `tools/still.py` sets it, the game stops where
/// it is while the workspace has the attribute `Stopped`: no handler and no
/// timer begins, and whoever waits goes on waiting.
const STOPS: &str = r#"local task = table.clone(task)
do
	local wait = task.wait
	function task.wait(seconds: number?): number
		local took = wait(seconds)
		while workspace:GetAttribute("Stopped") do
			took += wait()
		end
		return took
	end
end
"#;

/// THREADS, with the last calls heard when `row` is a row's length (a
/// server with server remotes), and `defer`'s part when the module writes
/// one.
pub fn threads(defer: bool, row: usize, events: bool) -> String {
    let mut names = String::new();
    // `rivet_fire` reports a stop in an `on` block with the same lines.
    let mut trace = "";
    if events {
        names.push_str(", rivet_trace");
        trace = "\trivet_trace = trace\n";
    }
    let (mut heard, mut sent, mut last) = ("", "", "");
    if row > 0 {
        names.push_str(", rivet_ring, rivet_stamp, rivet_said");
        (heard, sent, last) = (HEARD, SENT, LAST);
    }
    let mut unwind = ("", "");
    if defer {
        names.push_str(", rivet_unwind");
        unwind = (UNWIND, UNWIND_STOP);
    }
    let stops = std::env::var_os("RIVET_STOPS").is_some();
    THREADS
        .replacen(
            "local rivet_thread\n",
            &format!(
                "{}local rivet_thread{names}\n",
                if stops { STOPS } else { "" }
            ),
            1,
        )
        .replacen(
            "\t\treturn function(...)\n",
            if stops {
                "\t\treturn function(...)\n\t\t\tif workspace:GetAttribute(\"Stopped\") then\n\t\t\t\treturn\n\t\t\tend\n"
            } else {
                "\t\treturn function(...)\n"
            },
            1,
        )
        .replacen("RIVET_TRACE", trace, 1)
        .replacen("RIVET_HEARD", &format!("{heard}{}", unwind.0), 1)
        .replacen("RIVET_SENT", sent, 1)
        .replacen("\t\t\t\t-- RIVET_UNWIND\n", unwind.1, 1)
        .replacen("RIVET_LAST", last, 1)
        .replace("RIVET_ROW", &row.to_string())
}

/// `until owner` on a handler, timer or `spawn` block: when the owner is
/// destroyed, the handler is disconnected and the thread cancelled. Each owner
/// has one bag and one `Destroying` handler, which Roblox removes with it.
/// Threads are held weakly, so one that has ended is let go before then.
/// A thread can't cancel itself: one that destroys its own owner is cancelled
/// as soon as it next waits.
pub const UNTIL: &str = r#"local rivet_owned = setmetatable({}, { __mode = "k" })
local function rivet_until<T>(item: T, owner: Instance): T
	local bag = rivet_owned[owner]
	if bag == nil then
		bag = { connections = {}, threads = setmetatable({}, { __mode = "k" }) }
		rivet_owned[owner] = bag
		owner.Destroying:Connect(function()
			rivet_owned[owner] = nil
			for _, connection in bag.connections do
				connection:Disconnect()
			end
			for thread in bag.threads do
				if not pcall(task.cancel, thread) then
					task.defer(task.cancel, thread)
				end
			end
		end)
	end
	if type(item) == "thread" then
		bag.threads[item] = true
	else
		table.insert(bag.connections, item)
	end
	return item
end"#;

/// What `until` does to its threads when their owner goes, in a module
/// with `defer`: they end last started, first ended. A thread that waits runs
/// what it deferred, then ends; one that is running destroyed its own owner,
/// and ends when it next waits. A `defer` that stops is reported on a thread
/// of its own, so the others still run.
const END: &str = r#"local rivet_started = 0
local function rivet_end(thread: thread)
	local status = coroutine.status(thread)
	if status == "suspended" then
		task.cancel(thread)
		local failed = rivet_unwind(thread)
		if failed then
			task.spawn(error, `{failed}\n  in a \`defer\`, run as \`until\` ended its thread`, 0)
		end
	elseif status ~= "dead" then
		task.defer(rivet_end, thread)
	end
end
"#;

/// UNTIL; in a module with `defer` and threads, threads end through
/// `rivet_end`, in an order every run keeps.
pub fn until(defer: bool) -> String {
    if !defer {
        return UNTIL.to_string();
    }
    let cancel = "\t\t\tfor thread in bag.threads do
\t\t\t\tif not pcall(task.cancel, thread) then
\t\t\t\t\ttask.defer(task.cancel, thread)
\t\t\t\tend
\t\t\tend";
    let end = "\t\t\tlocal ending = {}
\t\t\tfor thread, n in bag.threads do
\t\t\t\ttable.insert(ending, { n, thread })
\t\t\tend
\t\t\ttable.sort(ending, function(a, b)
\t\t\t\treturn a[1] > b[1]
\t\t\tend)
\t\t\tfor _, t in ending do
\t\t\t\trivet_end(t[2])
\t\t\tend";
    let out = format!("{END}{UNTIL}").replacen(cancel, end, 1).replacen(
        "\t\tbag.threads[item] = true",
        "\t\trivet_started += 1\n\t\tbag.threads[item] = rivet_started",
        1,
    );
    debug_assert!(out.contains("rivet_end(t[2])") && out.contains("= rivet_started"));
    out
}

/// `Lifetime()`: a table of what is tied to it, which `life.end()`, or the
/// end of what it is within, ends last tied first: a handler disconnected, a
/// thread cancelled, a lifetime within it ended, an `on life.ended` block
/// run. The first two things tied, other than threads, sit in its own
/// fields, `a` before `b`, so most lifetimes are one table and end with no
/// list and no sort. A third, or a thread, moves them into a map, `items`,
/// where each is numbered as it is tied, so every run ends them in one
/// order; threads are held weakly, in a table of their own beside it, so
/// one that has ended is let go before then. `items` is `true` once the
/// lifetime has ended. Its fields are made with it, `false` where empty, so
/// tying never grows it. `up` is what it is within: the lifetime that holds
/// it, which it lets go of when it ends, or its handler on an Instance's
/// `Destroying`. Anything tied to a lifetime that has ended ends at once: a
/// `spawn` block never starts. The lifetime is a connection to what holds
/// it, and an event to `on`.
const LIFE: &str = r#"local rivet_tied = 0
local rivet_lives = {}
rivet_lives.__index = rivet_lives
local rivet_weak = { __mode = "k" }
local function rivet_untie(item: any)
	if type(item) == "thread" then
		if not pcall(task.cancel, item) then
			task.defer(task.cancel, item)
		end
	elseif type(item) == "function" then
		task.spawn(item)
	else
		item:Disconnect()
	end
end
local function rivet_tie<T>(item: T, life: any): T
	local items = life.items
	if items == true then
		rivet_untie(item)
		if type(item) == "thread" then
			return coroutine.create(function() end) :: any
		end
		return item
	end
	if not items then
		if type(item) ~= "thread" then
			local a = life.a
			if not a then
				life.a = item
				return item
			end
			local b = life.b
			if not b then
				if a ~= item then
					life.b = item
				end
				return item
			elseif b == item then
				return item
			elseif a == item then
				life.a, life.b = b, item
				return item
			end
		end
		items = {}
		life.items = items
		local a, b = life.a, life.b
		if a then
			rivet_tied += 1
			items[a] = rivet_tied
			life.a = false
		end
		if b then
			rivet_tied += 1
			items[b] = rivet_tied
			life.b = false
		end
	end
	rivet_tied += 1
	if type(item) == "thread" then
		local threads = life.threads
		if not threads then
			threads = setmetatable({}, rivet_weak)
			life.threads = threads
		end
		threads[item] = rivet_tied
	else
		items[item] = rivet_tied
	end
	return item
end
local function rivet_loose(life: any, item: any)
	local items = life.items
	if items then
		if items ~= true then
			items[item] = nil
		end
	elseif life.a == item then
		life.a, life.b = life.b, false
	elseif life.b == item then
		life.b = false
	end
end
local function rivet_last_first(x: any, y: any): boolean
	return x[1] > y[1]
end
local function rivet_life_end(life: any)
	local items = life.items
	if items == true then
		return
	end
	life.items = true
	local up = life.up
	if up then
		if getmetatable(up) == rivet_lives then
			rivet_loose(up, life)
		else
			up:Disconnect()
		end
	end
	if not items then
		local a, b = life.a, life.b
		if b then
			if type(b) == "table" then
				b:Disconnect()
			else
				rivet_untie(b)
			end
		end
		if a then
			if type(a) == "table" then
				a:Disconnect()
			else
				rivet_untie(a)
			end
		end
		return
	end
	local ending = {}
	for item, n in items do
		table.insert(ending, { n, item })
	end
	local threads = life.threads
	if threads then
		for thread, n in threads do
			table.insert(ending, { n, thread })
		end
	end
	table.sort(ending, rivet_last_first)
	for _, e in ending do
		rivet_untie(e[2])
	end
end
rivet_lives.Disconnect = rivet_life_end
function rivet_lives.Connect(life: any, f: () -> ()): any
	rivet_tie(f, life)
	return {
		Disconnect = function()
			rivet_loose(life, f)
		end,
	}
end
local function rivet_life(within: any?): any
	local life = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
	if within == nil then
		return life
	end
	if getmetatable(within) == rivet_lives then
		life.up = within
		rivet_tie(life, within)
	else
		life.up = within.Destroying:Connect(function()
			rivet_life_end(life)
		end)
	end
	return life
end"#;

/// A state machine's change that `crate::goes` couldn't prove: `m` is the
/// enum's table, `rivet_goes_<Enum>`, each case's row the cases it goes to,
/// counted from 1, with `names` and `ways`, what each case goes to as an
/// error says it. Stops, naming the caller's line, where it doesn't go.
pub const GO: &str = r#"local function rivet_go(m: any, from: number, to: number, place: string, ...)
	if not m[from][to] then
		error(`{place} can't go from {m.names[from]} to {m.names[to]}: {m.ways[from]}`, 2)
	end
end"#;

/// `until guard.watch`: the `Lifetime` of the case a state machine's place
/// holds, made when an `until` first asks for it and ended when the place is
/// set again, by `rivet_went`. A struct's are kept beside it, by the field's
/// name, in a table that lets the struct go; a top-level `var`'s by its
/// number.
pub const STATE_LIFE: &str = r#"local rivet_states = setmetatable({}, { __mode = "k" })
local rivet_var_states = {}
local function rivet_state_life(holder: any, key: any): any
	local lives = if holder == nil then rivet_var_states else rivet_states[holder]
	if lives == nil then
		lives = {}
		rivet_states[holder] = lives
	end
	local life = lives[key]
	if life == nil then
		life = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
		lives[key] = life
	end
	return life
end
local function rivet_went(holder: any, key: any)
	local lives = if holder == nil then rivet_var_states else rivet_states[holder]
	if lives ~= nil then
		local life = lives[key]
		if life ~= nil then
			lives[key] = nil
			rivet_life_end(life)
		end
	end
end"#;

/// A new `Lifetime` within nothing, as `rivet_life` makes one: `Lifetime()`
/// is written as this, a call less.
pub const NEW_LIFE: &str =
    "setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)";

/// LIFE; in a module with `defer` and threads, a thread ends through
/// `rivet_end`, which runs what it deferred, and which `END` gives unless
/// `until`'s runtime gave it already.
pub fn life(defer: bool, end_written: bool) -> String {
    debug_assert!(LIFE.contains(&format!("local life = {NEW_LIFE}")));
    if !defer {
        return LIFE.to_string();
    }
    let cancel = "\t\tif not pcall(task.cancel, item) then
\t\t\ttask.defer(task.cancel, item)
\t\tend";
    let out = LIFE.replacen(cancel, "\t\trivet_end(item)", 1);
    debug_assert!(out.contains("rivet_end(item)"));
    if end_written {
        out
    } else {
        format!("{END}{out}")
    }
}

/// Sets an attribute of a tag struct whose texts may be so long that they
/// don't fit in what Roblox holds for an Instance (`crate::attributes`), and
/// says so where the game's code sets it: Roblox's own words name neither the
/// Instance nor the field.
const SET_ATTRIBUTE: &str = r##"local function rivet_set_attribute(i: Instance, name: string, value: any, level: number?)
	local set, why = pcall(i.SetAttribute, i, name, value)
	if set then
		return
	end
	if string.find(why, "total payload", 1, true) ~= nil then
		why = `no room for \`{name}\` in {i:GetFullName()}: an Instance's attributes hold 1,024 bytes, and a text takes its letters and 4 more. Keep long texts elsewhere, such as in a \`synced var\``
	end
	error(why, level or 2)
end
"##;

/// `TAGS`, for a side that sets such a struct when `asked`.
pub fn tags(asked: bool) -> String {
    if !asked {
        return TAGS.to_string();
    }
    let set = "i:SetAttribute(name, value)";
    debug_assert!(TAGS.contains(set));
    let tags = TAGS.replacen(set, "rivet_set_attribute(i, name, value, 3)", 1);
    format!("{SET_ATTRIBUTE}{tags}")
}

/// Tag structs (`tag struct Rock: BasePart`): an Instance with the tag
/// `Rock`, of the class, is a Rock, and its fields are its attributes.
/// `rivet_tag` sets the attributes given, then the tag, so whoever hears the
/// tag sees them. `rivet_tag_signal` is `Rock.added` and `Rock.removed`: an
/// `on Rock.added` runs for each Instance that has the tag already, each on
/// its own thread, then for each that gets it, once until it loses it.
/// `rivet_watch_tag` runs a followed set when a field changes on any Rock,
/// or when the Rocks change.
const TAGS: &str = r##"local rivet_tags = game:GetService("CollectionService")
local function rivet_tag(i: Instance, tag: string, ...: any): any
	for k = 1, select("#", ...), 2 do
		local name, value = select(k, ...)
		i:SetAttribute(name, value)
	end
	i:AddTag(tag)
	return i
end
local function rivet_as_tag(i: Instance?, tag: string, class: string): any
	if i ~= nil and i:HasTag(tag) and i:IsA(class) then
		return i
	end
	return nil
end
local function rivet_tagged(tag: string, class: string): { any }
	local out = {}
	for _, i in rivet_tags:GetTagged(tag) do
		if i:IsA(class) then
			table.insert(out, i)
		end
	end
	return out
end
local function rivet_tag_signal(tag: string, class: string, added: boolean)
	return {
		Connect = function(_, f)
			if not added then
				return rivet_tags:GetInstanceRemovedSignal(tag):Connect(function(i)
					if i:IsA(class) then
						f(i)
					end
				end)
			end
			local seen = setmetatable({}, { __mode = "k" })
			local function run(i)
				if i:IsA(class) and not seen[i] then
					seen[i] = true
					f(i)
				end
			end
			local gone = rivet_tags:GetInstanceRemovedSignal(tag):Connect(function(i)
				seen[i] = nil
			end)
			local came = rivet_tags:GetInstanceAddedSignal(tag):Connect(run)
			for _, i in rivet_tags:GetTagged(tag) do
				task.spawn(run, i)
			end
			return {
				Disconnect = function()
					came:Disconnect()
					gone:Disconnect()
				end,
			}
		end,
	}
end"##;

/// What follows a tag struct's field, or which Instances have the tag, runs
/// again when the attribute changes on any of them, or when the tag comes or
/// goes.
pub const TAG_WATCH: &str = r#"local function rivet_watch_tag(tag: string, class: string, attribute: string?, set: any)
	local seen = setmetatable({}, { __mode = "k" })
	local function watch(i: Instance)
		if not i:IsA(class) then
			return
		end
		if attribute == nil then
			rivet_show(set)
		elseif not seen[i] then
			seen[i] = true
			i:GetAttributeChangedSignal(attribute):Connect(function()
				rivet_show(set)
			end)
		end
	end
	rivet_tags:GetInstanceAddedSignal(tag):Connect(watch)
	if attribute == nil then
		rivet_tags:GetInstanceRemovedSignal(tag):Connect(watch)
	else
		for _, i in rivet_tags:GetTagged(tag) do
			watch(i)
		end
	end
end"#;

/// `@latest` client remotes, on the server. Each call goes through the
/// UnreliableRemoteEvent with the next number in its first two bytes. The
/// newest call to a player, or to every player, goes again through the
/// RemoteEvent 2 seconds after the first call that has not, so a lost one is
/// made good. Through the RemoteEvent at once go a call too big for an
/// unreliable message, and a player's first: a player who joins gets the last
/// call to every player, and nothing before it is lost.
pub const LATEST: &str = r#"local function rivet_latest(fast: any, sure: any)
	local count, everyone, waiting, known = 0, nil, {}, {}
	local function fire(remote: any, player: any, b: buffer, x: any)
		if player and x then
			remote:FireClient(player, b, x)
		elseif player then
			remote:FireClient(player, b)
		elseif x then
			remote:FireAllClients(b, x)
		else
			remote:FireAllClients(b)
		end
	end
	local Players = game:GetService("Players")
	Players.PlayerAdded:Connect(function(player)
		if everyone ~= nil then
			known[player] = true
			fire(sure, player, everyone[1], everyone[2])
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		waiting[player] = nil
		known[player] = nil
	end)
	return function(player: any, b: buffer, x: any)
		count = (count + 1) % 65536
		buffer.writeu16(b, 0, count)
		local key = player or true
		local call = { b, x }
		if not player then
			everyone = call
		end
		-- An unreliable message holds at most 997 bytes; each value beside
		-- the buffer is counted as 16.
		if buffer.len(b) + (if x then 16 * #x else 0) > 997 or (player and not known[player]) then
			if player then
				known[player] = true
			end
			waiting[key] = nil
			fire(sure, player, b, x)
			return
		end
		fire(fast, player, b, x)
		if waiting[key] == nil then
			task.delay(2, function()
				local c = waiting[key]
				waiting[key] = nil
				if c ~= nil then
					fire(sure, player, c[1], c[2])
				end
			end)
		end
		waiting[key] = call
	end
end"#;

/// A client remote that takes an Instance, on the client. The server sends
/// it as an `InstanceHandle`: a plain one made in the same moment arrives as
/// `nil` (a real client, 2026-12-24: 100 of 100 did, and none of 300
/// handles). The call runs at once when every Instance is there, and else
/// once the last of them is, for 10 seconds; then it is left out, and the
/// first left out of each remote is told. One in a table may be `nil`, so
/// nothing waits for it, and one marked too is the game's own handle. The
/// values are the remote's own, or a buffer and the table beside it.
pub const THERE: &str = r##"local function rivet_there(name: string, needed: string, f: (...any) -> ()): (...any) -> ()
	local told = false
	local function fill(values: { any }, ends: number): boolean
		for k, v in values do
			if typeof(v) == "InstanceHandle" then
				local i, left = v:Get(), ends - os.clock()
				if i == nil and left > 0 then
					i = v:Wait(left)
				end
				if i == nil then
					return false
				end
				values[k] = i
			end
		end
		for k, v in values do
			if typeof(v) == "table" then
				values[k] = if v[2] then v[1] else v[1]:Get()
			end
		end
		return true
	end
	return function(...)
		local values, ends = { ... }, os.clock() + 10
		if fill(if type(values[1]) == "buffer" then values[2] else values, ends) then
			f(table.unpack(values, 1, select("#", ...)))
		elseif not told then
			told = true
			warn(`a call of the remote \`{name}\` was left out: its {needed} didn't reach this player in 10 seconds. It is too far away to be streamed in, kept where only the server sees it, or gone. To run without it, make its type optional, as \`Model?\``)
		end
	end
end"##;

/// `@latest` client remotes, on the client: a call runs only when its number
/// is newer than the last that ran. Numbers go round at 65,536; one up to
/// half way round ahead is newer.
pub const NEWEST: &str = r#"local function rivet_newest(f: (buffer, any) -> ())
	local last = nil
	return function(b: buffer, x: any)
		local n = buffer.readu16(b, 0)
		if last ~= nil then
			local ahead = (n - last) % 65536
			if ahead == 0 or ahead >= 32768 then
				return
			end
		end
		last = n
		f(b, x)
	end
end"#;

/// `@limit(per_second: n)` on a server remote: each player has a bucket of n
/// calls, at least one, that fills at n a second; a call when it is empty is
/// dropped. A player's bucket goes when they leave.
pub const LIMIT: &str = r#"local function rivet_limit(per_second: number): (Player) -> boolean
	local most = math.max(per_second, 1)
	local buckets = {}
	game:GetService("Players").PlayerRemoving:Connect(function(player)
		buckets[player] = nil
	end)
	return function(player)
		local now = os.clock()
		local bucket = buckets[player]
		if bucket == nil then
			bucket = { most, now }
			buckets[player] = bucket
		end
		local calls = math.min(most, bucket[1] + (now - bucket[2]) * per_second)
		bucket[2] = now
		if calls < 1 then
			bucket[1] = calls
			return false
		end
		bucket[1] = calls - 1
		return true
	end
end"#;

/// In Studio and in a test, a server remote's call that is dropped says so,
/// the first time for each remote: what came is checked a second time. A
/// live server says nothing, since anybody could fill its log.
/// `RIVET_WATCHED` is whether this is one of those.
pub const WATCH: &str = r#"local function rivet_watch(remote: RemoteEvent, name: string, why: string, fits: (...any) -> (boolean, ...any))
	if RIVET_WATCHED then
		local said = false
		remote.OnServerEvent:Connect(function(player, ...)
			if not said and not fits(...) then
				said = true
				warn(`the server dropped {player.Name}'s call of the remote "{name}": it holds {why}`)
			end
		end)
	end
end"#;

/// What every remote's packing and reading shares (`luau/wire.rs`), inside
/// the block that holds them: one buffer each call packs into, grown when a
/// call needs more and copied out at the length it reached; counts and ints
/// written 7 bits a byte; and their readers, which give nil past the end.
const WIRE: &str = r#"local out, room = buffer.create(256), 256
@native local function grow(need: number)
	while room < need do
		room *= 2
	end
	local bigger = buffer.create(room)
	buffer.copy(bigger, 0, out)
	out = bigger
end
local function taken(at: number): buffer
	local b = buffer.create(at)
	buffer.copy(b, 0, out, 0, at)
	return b
end
-- A count: 7 bits a byte, low first, the high bit on all but the last.
@native local function uint(b: buffer, at: number, n: number): number
	while n >= 128 do
		buffer.writeu8(b, at, n % 128 + 128)
		n //= 128
		at += 1
	end
	buffer.writeu8(b, at, n)
	return at + 1
end
-- The bytes a count takes.
@native local function uintsize(n: number): number
	local size = 1
	while n >= 128 do
		n //= 128
		size += 1
	end
	return size
end
-- An int: zigzag, so a small negative int is small too, then as a count.
-- Past 2^52 either way, eight bytes no count starts with, then the f64.
@native local function int(at: number, n: number): number
	if n >= 0 then
		if n < 64 then
			buffer.writeu8(out, at, n + n)
			return at + 1
		elseif n < 8192 then
			n += n
			buffer.writeu16(out, at, n + n - n % 128 + 128)
			return at + 2
		elseif n < 4503599627370496 then
			return uint(out, at, n + n)
		end
	elseif n >= -64 then
		buffer.writeu8(out, at, -n - n - 1)
		return at + 1
	elseif n >= -8192 then
		n = -n - n - 1
		buffer.writeu16(out, at, n + n - n % 128 + 128)
		return at + 2
	elseif n > -4503599627370496 then
		return uint(out, at, -n - n - 1)
	end
	buffer.writeu32(out, at, 0x80808080)
	buffer.writeu32(out, at + 4, 0x80808080)
	buffer.writef64(out, at + 8, n)
	return at + 16
end
@native local function str(at: number, s: string): number
	local n = #s
	if at + n + 8 > room then
		grow(at + n + 8)
	end
	at = uint(out, at, n)
	buffer.writestring(out, at, s, n)
	return at + n
end
-- A count at `at`, and where the next value starts; nil past the end, or
-- when all eight bytes go on.
@native local function readuint(b: buffer, at: number, len: number): (number?, number)
	local n, scale = 0, 1
	for i = at, math.min(at + 7, len - 1) do
		local c = buffer.readu8(b, i)
		if c < 128 then
			return n + c * scale, i + 1
		end
		n += (c - 128) * scale
		scale *= 128
	end
	return nil, at
end
@native local function readint(b: buffer, at: number, len: number): (number?, number)
	if at < len then
		local c = buffer.readu8(b, at)
		if c < 128 then
			return if c % 2 == 0 then c // 2 else -(c + 1) // 2, at + 1
		end
	end
	local z, after = readuint(b, at, len)
	if z ~= nil then
		return if z % 2 == 0 then z // 2 else -(z + 1) // 2, after
	end
	if at + 16 <= len and buffer.readu32(b, at) == 0x80808080 and buffer.readu32(b, at + 4) == 0x80808080 then
		local n = buffer.readf64(b, at + 8)
		if n // 1 == n and n * 0 == 0 then
			return n, at + 16
		end
	end
	return nil, at
end
--rivet:steps
-- A number sent in steps: how many, as an int, or an f64 that has none.
@native local function readsteps(b: buffer, at: number, len: number): (number?, number)
	local n, after = readint(b, at, len)
	if n == nil and at + 16 <= len and buffer.readu32(b, at) == 0x80808080 and buffer.readu32(b, at + 4) == 0x80808080 then
		return buffer.readf64(b, at + 8), at + 16
	end
	return n, after
end
--rivet:end steps
--rivet:turns
-- How a CFrame is turned: which of its quaternion's four numbers is the
-- largest, made positive, then the other three, `n` steps to 1. The largest
-- is what is left of 1.
@native local function turnsteps(frame: CFrame, n: number): (number, number, number, number)
	local _, _, _, a, b, c, d, e, f, g, h, i = frame:GetComponents()
	local w, x, y, z = 1 + a + e + i, 1 + a - e - i, 1 - a + e - i, 1 - a - e + i
	local most, p, q, r = 0, h - f, c - g, d - b
	local top = w
	if x > top then
		most, p, q, r, top = 1, h - f, b + d, c + g, x
	end
	if y > top then
		most, p, q, r, top = 2, c - g, b + d, f + h, y
	end
	if z > top then
		most, p, q, r, top = 3, d - b, c + g, f + h, z
	end
	-- One that has no turn goes as if not turned.
	if (p + q + r + top) * 0 ~= 0 then
		return 0, 0, 0, 0
	end
	local s = n / (2 * math.sqrt(top))
	return most, math.round(p * s), math.round(q * s), math.round(r * s)
end
@native local function turned(at: number, frame: CFrame, n: number): number
	local most, p, q, r = turnsteps(frame, n)
	buffer.writeu8(out, at, most)
	at = int(at + 1, p)
	at = int(at, q)
	return int(at, r)
end
@native local function readturned(b: buffer, at: number, len: number, n: number): (number?, number, number, number, number)
	if at >= len then
		return nil, 0, 0, 0, at
	end
	local most = buffer.readu8(b, at)
	local p, q, r
	p, at = readint(b, at + 1, len)
	q, at = readint(b, at, len)
	r, at = readint(b, at, len)
	if most > 3 or p == nil or q == nil or r == nil then
		return nil, 0, 0, 0, at
	end
	p, q, r = p / n, q / n, r / n
	local top = 1 - p * p - q * q - r * r
	if top < 0 then
		return nil, 0, 0, 0, at
	end
	top = math.sqrt(top)
	if most == 0 then
		return p, q, r, top, at
	elseif most == 1 then
		return top, q, r, p, at
	elseif most == 2 then
		return q, top, r, p, at
	end
	return q, r, top, p, at
end
--rivet:end turns"#;

/// `text` with the lines of a part only some games need: those between
/// `--rivet:<part>` and `--rivet:else <part>` or `--rivet:end <part>` when
/// `keep`, and those between `--rivet:else <part>` and its end when not.
fn part(text: &str, name: &str, keep: bool) -> String {
    let (start, other, end) = (
        format!("--rivet:{name}"),
        format!("--rivet:else {name}"),
        format!("--rivet:end {name}"),
    );
    let mut out = String::new();
    let mut skip = false;
    for line in text.lines() {
        match line.trim() {
            l if l == start => skip = !keep,
            l if l == other => skip = keep,
            l if l == end => skip = false,
            _ if !skip => {
                out.push_str(line);
                out.push('\n');
            }
            _ => {}
        }
    }
    out.pop();
    out
}

/// How a remote's values are packed and read (`luau/wire.rs`), with what
/// reads numbers sent in steps, and a CFrame's turn, only for a game that
/// sends some.
pub fn wire(steps: bool, turns: bool) -> String {
    part(&part(WIRE, "steps", steps), "turns", turns)
}

/// What a library's `Sending[T]` writes and reads with (`luau/sending.rs`),
/// after `wire`: numbers in steps told from what they were, and what agrees
/// with what was told.
pub const SENDING: &str = r#"-- A number in `n` steps to 1, from what it was: how many more. Where it was
-- 2^22 steps or more, which a Vector3 can't hold to the step, it is told
-- from 0.
@native local function steps(at: number, now: number, was: number): number
	return int(at, now - if math.abs(was) < 4194304 then was else 0)
end
@native local function place(at: number, a: number, was: number, n: number): number
	return steps(at, math.round(a * n), math.round(was * n))
end
@native local function readplace(b: buffer, at: number, len: number, was: number, n: number): (number, number)
	local d, after = readsteps(b, at, len)
	local k = math.round(was * n)
	return (d :: number + if math.abs(k) < 4194304 then k else 0) / n, after
end
@native local function places(at: number, a: Vector3, was: Vector3, n: number): number
	at = place(at, a.X, was.X, n)
	at = place(at, a.Y, was.Y, n)
	return place(at, a.Z, was.Z, n)
end
@native local function readplaces(b: buffer, at: number, len: number, was: Vector3, n: number): (Vector3, number)
	local x, y, z
	x, at = readplace(b, at, len, was.X, n)
	y, at = readplace(b, at, len, was.Y, n)
	z, at = readplace(b, at, len, was.Z, n)
	return vector.create(x, y, z) :: any, at
end
@native local function apart(a: Vector3, b: Vector3, n: number): boolean
	return a ~= b
		and (
			math.round(a.X * n) ~= math.round(b.X * n)
			or math.round(a.Y * n) ~= math.round(b.Y * n)
			or math.round(a.Z * n) ~= math.round(b.Z * n)
		)
end
-- `places` where they are `apart`, else nothing: `at` as it was.
@native local function moved(at: number, a: Vector3, was: Vector3, n: number): number
	if a == was then
		return at
	end
	local x, y, z = math.round(a.X * n), math.round(a.Y * n), math.round(a.Z * n)
	local x2, y2, z2 = math.round(was.X * n), math.round(was.Y * n), math.round(was.Z * n)
	if x == x2 and y == y2 and z == z2 then
		return at
	end
	return steps(steps(steps(at, x, x2), y, y2), z, z2)
end
@native local function near(a: Vector3, b: Vector3, by: number): boolean
	return not (math.abs(a.X - b.X) > by or math.abs(a.Y - b.Y) > by or math.abs(a.Z - b.Z) > by)
end
local function put(at: number, to: buffer, from: number)
	buffer.copy(to, from, out, 0, at)
end
local function places2(at: number, a: Vector2, was: Vector2, n: number): number
	at = place(at, a.X, was.X, n)
	return place(at, a.Y, was.Y, n)
end
local function readplaces2(b: buffer, at: number, len: number, was: Vector2, n: number): (Vector2, number)
	local x, y
	x, at = readplace(b, at, len, was.X, n)
	y, at = readplace(b, at, len, was.Y, n)
	return Vector2.new(x, y), at
end
local function apart2(a: Vector2, b: Vector2, n: number): boolean
	return math.round(a.X * n) ~= math.round(b.X * n) or math.round(a.Y * n) ~= math.round(b.Y * n)
end
local function near2(a: Vector2, b: Vector2, by: number): boolean
	return not (math.abs(a.X - b.X) > by or math.abs(a.Y - b.Y) > by)
end
-- Whether two CFrames are turned differently, `n` steps to 1 of what
-- `turnsteps` gives, or at all where `n` is 0.
@native local function spun(a: CFrame, b: CFrame, n: number): boolean
	if n == 0 then
		return a.Rotation ~= b.Rotation
	end
	local k, x, y, z = turnsteps(a, n)
	local k2, x2, y2, z2 = turnsteps(b, n)
	return k ~= k2 or x ~= x2 or y ~= y2 or z ~= z2
end
-- A CFrame: whether its turn is sent too, its place as `places` sends it, or
-- whole where `n` is -1, then the turn, or its nine numbers where `turns` is
-- 0.
@native local function frames(at: number, a: CFrame, was: CFrame, n: number, turns: number): number
	local spins = spun(a, was, turns)
	buffer.writeu8(out, at, if spins then 1 else 0)
	at += 1
	if n < 0 then
		buffer.writef32(out, at, a.X)
		buffer.writef32(out, at + 4, a.Y)
		buffer.writef32(out, at + 8, a.Z)
		at += 12
	else
		at = places(at, a.Position, was.Position, n)
	end
	if not spins then
		return at
	elseif turns > 0 then
		return turned(at, a, turns)
	end
	for i, v in { select(4, a:GetComponents()) } do
		buffer.writef32(out, at + i * 4 - 4, v)
	end
	return at + 36
end
@native local function readframes(b: buffer, at: number, len: number, was: CFrame, n: number, turns: number): (CFrame, number)
	local spins = buffer.readu8(b, at) == 1
	at += 1
	local place: Vector3
	if n < 0 then
		place = Vector3.new(buffer.readf32(b, at), buffer.readf32(b, at + 4), buffer.readf32(b, at + 8))
		at += 12
	else
		place, at = readplaces(b, at, len, was.Position, n)
	end
	if not spins then
		return was.Rotation + place, at
	elseif turns > 0 then
		local x, y, z, w
		x, y, z, w, at = readturned(b, at, len, turns)
		return CFrame.new(place.X, place.Y, place.Z, x :: number, y, z, w), at
	end
	local r = table.create(9)
	for i = 0, 8 do
		r[i + 1] = buffer.readf32(b, at + i * 4)
	end
	return CFrame.new(place.X, place.Y, place.Z, r[1], r[2], r[3], r[4], r[5], r[6], r[7], r[8], r[9]), at + 36
end
@native local function framed(a: CFrame, b: CFrame, n: number, turns: number): boolean
	if a == b then
		return false
	end
	local p, q = a.Position, b.Position
	return (if n < 0 then p ~= q else apart(p, q, n)) or spun(a, b, turns)
end
-- The nine numbers of two turns are apart by 2 of the angle between them
-- squared, together.
@native local function nearframe(a: CFrame, b: CFrame, by: number, turn: number): boolean
	if a == b then
		return true
	elseif not near(a.Position, b.Position, by) then
		return false
	end
	local x, y, z = a.XVector - b.XVector, a.YVector - b.YVector, a.ZVector - b.ZVector
	return not (vector.dot(x, x) + vector.dot(y, y) + vector.dot(z, z) > 2 * turn * turn)
end
-- A number sent whole, worked out on two machines.
local function same(a: number, b: number): boolean
	return a == b or math.abs(a - b) <= 1e-12 * math.max(math.abs(a), math.abs(b))
end"#;

/// The codec, with a set's lines only for a game that saves one, and those
/// of an enum whose cases hold values only for one that saves such an enum.
/// `saves` is for a server's saves, which hold on to what they can't read, and
/// `players` for a game whose clients' copies hold one.
pub fn codec(sets: bool, cases: bool, saves: bool, players: bool) -> String {
    let parts = [
        ("set", sets),
        ("case", cases),
        ("keep", saves),
        ("player", players),
    ];
    parts.iter().fold(CODEC.to_string(), |text, (name, keep)| {
        part(&text, name, *keep)
    })
}

/// `.mine` on a client, with a set's lines only for a game that saves one.
pub fn mine(sets: bool) -> String {
    part(MINE, "set", sets)
}

/// How a saved struct's values are kept: turned to JSON and back by the shape
/// the compiler writes for each struct. The server saves with it, and sends a
/// client its `.mine` with it.
const CODEC: &str = r#"-- How a data store keeps each kind of value: JSON, so a Vector3 is three
-- numbers and an enum's case is its name. A value that does not fit its
-- shape gives false.
--rivet:player
-- A player is only in a client's copy, by their user id. One who has left by
-- the time it is read does not fit: they drop out of a list, a map or a set,
-- as does an item that holds them, and an optional is nil.
local rivet_codec_players = game:GetService("Players")
--rivet:end player
--rivet:keep
-- What it couldn't read of a value it gives third, and a save writes that
-- back as it was: another version of the game knows it. A struct's is kept
-- here by its table, and the rest by what holds it. With `all`, a value it
-- can't read whole does not fit.
local rivet_unread = setmetatable({}, { __mode = "k" })
local rivet_read, rivet_encode
local function rivet_decode(shape: any, raw: any, all: boolean?): (boolean, any, any)
--rivet:else keep
local function rivet_decode(shape: any, raw: any): (boolean, any)
--rivet:end keep
	if type(shape) == "string" then
		if shape == "int" then
			return type(raw) == "number" and raw // 1 == raw and raw * 0 == 0, raw
		elseif shape == "number" then
			return type(raw) == "number" and raw * 0 == 0, raw
		elseif shape == "string" then
			return type(raw) == "string" and utf8.len(raw) ~= nil, raw
		elseif shape == "bool" then
			return type(raw) == "boolean", raw
--rivet:player
		elseif shape == "Player" then
			local player = if type(raw) == "number" then rivet_codec_players:GetPlayerByUserId(raw) else nil
			return player ~= nil, player
--rivet:end player
		end
		local count = if shape == "CFrame" then 12 else 3
		if type(raw) ~= "table" or #raw ~= count then
			return false, nil
		end
		for i = 1, count do
			local n = raw[i]
			if type(n) ~= "number" or n * 0 ~= 0 then
				return false, nil
			end
		end
		if shape == "Vector3" then
			return true, Vector3.new(raw[1], raw[2], raw[3])
		elseif shape == "Color3" then
			return true, Color3.new(raw[1], raw[2], raw[3])
		end
		return true, CFrame.new(table.unpack(raw))
	end
	if shape.cases then
		-- A case is kept by its name, and is its place from 0 in Luau. One
		-- that held values in another version is the key of a table of them.
--rivet:keep
		local name, values = raw, nil
		if type(raw) == "table" then
			name, values = next(raw)
		end
		local at = if type(name) == "string" then table.find(shape.cases, name) else nil
		if at == nil then
			return false, nil
		end
		return true, at - 1, if values ~= nil then { case = name, values = values, whole = true } else nil
--rivet:else keep
		local name = if type(raw) == "table" then next(raw) else raw
		local at = if type(name) == "string" then table.find(shape.cases, name) else nil
		return at ~= nil, if at then at - 1 else nil
--rivet:end keep
--rivet:case
	elseif shape.tags then
		-- A case with values is kept as a table of them by name, under the
		-- case's own name; one without is its name.
		local name, values = raw, nil
		if type(raw) == "table" then
			name, values = next(raw)
		end
		local case = shape.tags[name]
		if case == nil then
			return false, nil
		elseif case.whole then
--rivet:keep
			return true, case.whole, if values ~= nil then { case = name, values = values, whole = true } else nil
--rivet:else keep
			return true, case.whole
--rivet:end keep
		end
		values = if type(values) == "table" then values else {}
		local out: { any } = { name }
--rivet:keep
		local more, parts = table.clone(values), {}
		for i, field in case do
			local fits, value, rest = rivet_decode(field[2], values[field[1]], all)
			if not fits then
				return false, nil
			end
			out[i + 1] = value
			more[field[1]] = nil
			parts[field[1]] = rest
		end
		if next(more) == nil and next(parts) == nil then
			return true, out
		end
		return true, out, { case = name, values = more, parts = parts }
--rivet:else keep
		for i, field in case do
			local fits, value = rivet_decode(field[2], values[field[1]])
			if not fits then
				return false, nil
			end
			out[i + 1] = value
		end
		return true, out
--rivet:end keep
--rivet:end case
	elseif shape.maybe then
		if raw == nil then
			return true, nil
		end
--rivet:keep
		return rivet_decode(shape.maybe, raw, all)
--rivet:else keep
--rivet:player
		local fits, value = rivet_decode(shape.maybe, raw)
		return true, if fits then value else nil
--rivet:else player
		return rivet_decode(shape.maybe, raw)
--rivet:end player
--rivet:end keep
	elseif type(raw) ~= "table" then
		return false, nil
	elseif shape.list then
		-- An item that does not fit is left out.
		local out = {}
--rivet:keep
		local left = nil
		for _, item in ipairs(raw) do
			local fits, value, rest = rivet_decode(shape.list, item, all)
			if fits and (rest == nil or not rest.whole) then
				table.insert(out, value)
				if rest ~= nil then
					rivet_unread[value] = rest
				end
			elseif all then
				return false, nil
			else
				left = left or {}
				table.insert(left, item)
			end
		end
		return true, out, left
--rivet:else keep
		for _, item in ipairs(raw) do
			local fits, value = rivet_decode(shape.list, item)
			if fits and value ~= nil then
				table.insert(out, value)
			end
		end
		return true, out
--rivet:end keep
	elseif shape.map then
		local out = {}
--rivet:keep
		local left = nil
		for k, item in raw do
			local key_fits, key = rivet_decode(shape.key, if shape.key == "int" then tonumber(k) else k)
			local fits, value, rest = rivet_decode(shape.map, item, all)
			if key_fits and fits then
				out[key] = value
				if rest ~= nil then
					left = left or {}
					left[tostring(k)] = { rest = rest }
				end
			elseif all then
				return false, nil
			else
				left = left or {}
				left[tostring(k)] = { raw = item }
			end
		end
		return true, out, left
--rivet:else keep
		for k, item in raw do
--rivet:player
			local by_id = shape.key == "int" or shape.key == "Player"
			local key_fits, key = rivet_decode(shape.key, if by_id then tonumber(k) else k)
--rivet:else player
			local key_fits, key = rivet_decode(shape.key, if shape.key == "int" then tonumber(k) else k)
--rivet:end player
			local fits, value = rivet_decode(shape.map, item)
			if key_fits and fits and value ~= nil then
				out[key] = value
			end
		end
		return true, out
--rivet:end keep
--rivet:set
	elseif shape.set then
		-- Kept as a map to true. A map to bools an older save kept holds the
		-- keys set to true, and a list holds its items.
		local out = {}
--rivet:keep
		local left = nil
--rivet:end keep
		for k, item in raw do
			local at = if item == true then k else item
			local fits, value = false, nil
			if item ~= false then
--rivet:player
				local by_id = shape.key == "int" or shape.key == "Player"
				fits, value = rivet_decode(shape.key, if item == true and by_id then tonumber(k) else at)
--rivet:else player
				fits, value = rivet_decode(shape.key, if item == true and shape.key == "int" then tonumber(k) else at)
--rivet:end player
			end
			if fits then
				out[value] = true
--rivet:keep
			elseif item ~= false and all then
				return false, nil
			elseif type(at) == "string" or type(at) == "number" then
				left = left or {}
				left[tostring(at)] = true
--rivet:end keep
			end
		end
--rivet:keep
		return true, out, left
--rivet:else keep
		return true, out
--rivet:end keep
--rivet:end set
	end
	-- A struct: a field that does not fit takes its default, and a struct
	-- missing a field with none does not fit.
	local out = {}
--rivet:keep
	return rivet_read(out, shape.fields, raw, all, false) == nil, out
end
-- Reads a struct's fields into `out`, and gives the name of one that keeps
-- the struct from being read. With `top` it is the whole save, where a field
-- that isn't there leaves what `out` has.
local rivet_names = {}
function rivet_read(out: any, fields: { any }, raw: any, all: boolean?, top: boolean): string?
	local left = rivet_unread[out] or { parts = {}, more = {} }
	for _, field in fields do
		local name = field[1]
		local v = raw[name]
		if v == nil and field[4] ~= nil then
			v = raw[field[4]]
		end
		left.parts[name] = nil
		if v == nil and top then
			continue
		end
		local fits, value, rest = rivet_decode(field[2], v, all)
		if fits then
			out[name] = value
			left.parts[name] = if rest ~= nil then { rest = rest } else nil
		elseif all and v ~= nil then
			return name
		else
			if field[3] ~= nil then
				out[name] = field[3]()
			elseif not top then
				return name
			end
			if v ~= nil then
				local part = { raw = v, seen = nil }
				if out[name] ~= nil then
					_, part.seen = rivet_encode(field[2], out[name])
				end
				left.parts[name] = part
			end
		end
	end
	if not top then
		local names = rivet_names[fields]
		if names == nil then
			names = {}
			for _, field in fields do
				names[field[1]] = true
				if field[4] ~= nil then
					names[field[4]] = true
				end
			end
			rivet_names[fields] = names
		end
		for k, v in raw do
			if not names[k] then
				left.more[k] = v
			end
		end
	end
	if next(left.parts) ~= nil or next(left.more) ~= nil then
		rivet_unread[out] = left
	end
	return nil
end
--rivet:else keep
	for _, field in shape.fields do
		local v = raw[field[1]]
		if v == nil and field[4] ~= nil then
			v = raw[field[4]]
		end
		local fits, value = rivet_decode(field[2], v)
		if fits then
			out[field[1]] = value
		elseif field[3] ~= nil then
			out[field[1]] = field[3]()
		else
			return false, nil
		end
	end
	return true, out
end
--rivet:end keep
-- The JSON a data store keeps for a value. A number that is NaN or infinite,
-- or a string that is not UTF-8, gives false: the save leaves it out.
--rivet:keep
-- With `keep`, what a load couldn't read goes back in: `left`, or what was
-- kept for the value itself.
local rivet_field
function rivet_encode(shape: any, v: any, keep: boolean?, left: any): (boolean, any)
--rivet:else keep
local function rivet_encode(shape: any, v: any): (boolean, any)
--rivet:end keep
	if type(shape) == "string" then
		if shape == "int" or shape == "number" then
			return v * 0 == 0, v
		elseif shape == "string" then
			return utf8.len(v) ~= nil, v
		elseif shape == "bool" then
			return true, v
--rivet:player
		elseif shape == "Player" then
			return true, v.UserId
--rivet:end player
		end
		local out = if shape == "Vector3" then { v.X, v.Y, v.Z }
			elseif shape == "Color3" then { v.R, v.G, v.B }
			else { v:GetComponents() }
		for _, n in out do
			if n * 0 ~= 0 then
				return false, nil
			end
		end
		return true, out
	end
--rivet:keep
	if keep and left == nil and type(v) == "table" then
		left = rivet_unread[v]
	end
--rivet:end keep
	if shape.cases then
--rivet:keep
		if left ~= nil and left.case == shape.cases[v + 1] then
			return true, { [left.case] = left.values }
		end
--rivet:end keep
		return true, shape.cases[v + 1]
--rivet:case
	elseif shape.tags then
		local case = shape.tags[v[1]]
--rivet:keep
		-- What was kept for a case goes with it.
		if left ~= nil and left.case ~= v[1] then
			left = nil
		end
		if case.whole then
			return true, if left ~= nil then { [v[1]] = left.values } else v[1]
		end
		local out = if left ~= nil then table.clone(left.values) else {}
		for i, field in case do
			local fits, value = rivet_encode(field[2], v[i + 1], keep, if left ~= nil then left.parts[field[1]] else nil)
--rivet:else keep
		if case.whole then
			return true, v[1]
		end
		local out = {}
		for i, field in case do
			local fits, value = rivet_encode(field[2], v[i + 1])
--rivet:end keep
			if not fits then
				return false, nil
			end
			out[field[1]] = value
		end
		return true, { [v[1]] = out }
--rivet:end case
	elseif shape.maybe then
		if v == nil then
			return true, nil
		end
--rivet:keep
		return rivet_encode(shape.maybe, v, keep, left)
--rivet:else keep
		return rivet_encode(shape.maybe, v)
--rivet:end keep
	elseif shape.list then
		local out = {}
		for _, item in v do
--rivet:keep
			local fits, value = rivet_encode(shape.list, item, keep)
--rivet:else keep
			local fits, value = rivet_encode(shape.list, item)
--rivet:end keep
			if not fits then
				return false, nil
			end
			table.insert(out, value)
		end
--rivet:keep
		if left ~= nil then
			table.move(left, 1, #left, #out + 1, out)
		end
--rivet:end keep
		return true, out
	elseif shape.map then
		local out = {}
		for k, item in v do
--rivet:player
			local key = if type(shape.key) == "table" then shape.key.cases[k + 1]
				elseif shape.key == "Player" then tostring(k.UserId)
				else tostring(k)
--rivet:else player
			local key = if type(shape.key) == "table" then shape.key.cases[k + 1] else tostring(k)
--rivet:end player
--rivet:keep
			local part = if left ~= nil then left[key] else nil
			local fits, value = rivet_encode(shape.map, item, keep, if part ~= nil then part.rest else nil)
--rivet:else keep
			local fits, value = rivet_encode(shape.map, item)
--rivet:end keep
			if not fits or (shape.key == "string" and utf8.len(k) == nil) then
				return false, nil
			end
			out[key] = value
		end
--rivet:keep
		if left ~= nil then
			for key, part in left do
				if part.raw ~= nil and out[key] == nil then
					out[key] = part.raw
				end
			end
		end
--rivet:end keep
		return true, out
--rivet:set
	elseif shape.set then
		local out = {}
		for k in v do
			if shape.key == "string" and utf8.len(k) == nil then
				return false, nil
			end
--rivet:player
			out[if type(shape.key) == "table" then shape.key.cases[k + 1]
				elseif shape.key == "Player" then tostring(k.UserId)
				else tostring(k)] = true
--rivet:else player
			out[if type(shape.key) == "table" then shape.key.cases[k + 1] else tostring(k)] = true
--rivet:end player
		end
--rivet:keep
		if left ~= nil then
			for key in left do
				out[key] = true
			end
		end
--rivet:end keep
		return true, out
--rivet:end set
	end
--rivet:keep
	local out = if left ~= nil then table.clone(left.more) else {}
	for _, field in shape.fields do
		local fits, value = rivet_field(field, v, keep)
		if not fits then
			return false, nil
		end
		out[field[1]] = value
	end
	return true, out
end
-- The JSON of one field of a struct or a save. One a load couldn't read is
-- what was saved, until the game sets it.
function rivet_field(field: any, holder: any, keep: boolean?): (boolean, any)
	local name = field[1]
	local v = holder[name]
	local left = if keep then rivet_unread[holder] else nil
	local part = if left ~= nil then left.parts[name] else nil
	local fits, value = true, nil
	if v ~= nil then
		fits, value = rivet_encode(field[2], v, keep, if part ~= nil then part.rest else nil)
	end
	if part ~= nil and part.raw ~= nil then
		if fits and rivet_same(value, part.seen) then
			return true, part.raw
		end
		left.parts[name] = nil
	end
	return fits, value
end
--rivet:else keep
	local out = {}
	for _, field in shape.fields do
		local fits, value = rivet_encode(field[2], v[field[1]])
		if not fits then
			return false, nil
		end
		out[field[1]] = value
	end
	return true, out
end
--rivet:end keep"#;

/// A saved struct or player struct a client reads as `.mine`: each change on
/// the server marks its record, or every record of its kind, and the marked
/// ones go to their players once the code running now is done, so many
/// changes send once.
/// Whether two values are the same, table by table. Used by `MIRROR` and by
/// keyed rows in `FOLLOW`.
/// A game's own events, `event fn`: each a list of the handlers listening,
/// oldest first. A call runs each in turn, over the list as it was when the
/// call began, skipping one that stopped listening since, so a handler that
/// begins listening meanwhile waits for the next. A handler that begins
/// listening goes on the end of the list in place: a call going over it
/// stops at the length it had when it began. One that stops is marked, and
/// skipped; once more than half the list is marked, a new list holds the
/// rest, so a call going over the old one still sees it whole. A handler
/// that can't wait runs inside the call, and one that can on a thread of
/// its own, so the call never waits; a stop in either ends that handler
/// alone. `await e` waits for the next call and gives its values.
pub const EVENTS: &str = r#"local rivet_events = {}
rivet_events.__index = rivet_events
local function rivet_event(): any
	return setmetatable({ list = {}, dead = 0 }, rivet_events)
end
local function rivet_fire(event: any, ...: any)
	local list = event.list
	for i = 1, #list do
		local node = list[i]
		local f = node.f
		if f then
			local ok, message = xpcall(f, rivet_trace, ...)
			if not ok then
				task.spawn(rivet_thread(node.started, error), message, 0)
			end
		end
	end
end
local function rivet_hearing_off(node: any)
	if not node.f then
		return
	end
	node.f = false
	local event = node.event
	local list = event.list
	local dead = event.dead + 1
	local n = #list
	if dead * 2 > n then
		local live = table.create(n)
		local k = 0
		for i = 1, n do
			local x = list[i]
			if x.f then
				k += 1
				live[k] = x
			end
		end
		event.list = live
		event.dead = 0
	else
		event.dead = dead
	end
end
local function rivet_event_on(event: any, started: string, f: any, life: any?): any
	local list = event.list
	local node = { f = f, started = started, event = event, Disconnect = rivet_hearing_off }
	list[#list + 1] = node
	-- `until life`: the runtime of `Lifetime`s comes first in the module.
	if life ~= nil then
		if not life.items and not life.a then
			life.a = node
		else
			rivet_tie(node, life)
		end
	end
	return node
end
rivet_events.Connect = rivet_event_on
function rivet_events.ConnectThread(event: any, f: any): any
	return rivet_event_on(event, "", function(...)
		task.spawn(f, ...)
	end)
end
local function rivet_wait_event(event: any): ...any
	local thread = coroutine.running()
	local node
	node = rivet_event_on(event, "`await`", function(...)
		node:Disconnect()
		if coroutine.status(thread) == "suspended" then
			task.spawn(thread, ...)
		end
	end)
	return coroutine.yield()
end"#;

/// `typeof` and not `type`: off Roblox an Instance is a table, whose parent and
/// children would be gone through too.
pub const SAME: &str = r#"local function rivet_same(a: any, b: any): boolean
	if a == b then
		return true
	elseif typeof(a) ~= "table" or typeof(b) ~= "table" then
		return false
	end
	for k, v in a do
		if not rivet_same(v, b[k]) then
			return false
		end
	end
	for k in b do
		if a[k] == nil then
			return false
		end
	end
	return true
end"#;

pub const MIRROR: &str = r#"local rivet_sending = false
local rivet_changed = {}
-- Each marked record goes to its player: only the fields that differ from
-- what that player was sent last, and the names of optional fields now nil
-- under "-nil", a key no field can have. Nothing goes when nothing differs.
local function rivet_send()
	rivet_sending = false
	for _, saved in rivet_changed do
		local all = saved.changed_all
		saved.changed_all = false
		for player, record in saved.saves do
			-- One is by its player's user id too, and may be held after they left.
			if (all or saved.changed[record]) and type(player) ~= "number" and player.Parent ~= nil then
				local last = saved.sent[record]
				local first = last == nil
				if first then
					last = {}
					saved.sent[record] = last
				end
				local out, any = {}, first
				for _, field in saved.fields do
					local name = field[1]
					local v = record[name]
					if v == nil then
						if last[name] ~= nil then
							last[name] = nil
							out["-nil"] = out["-nil"] or {}
							table.insert(out["-nil"], name)
							any = true
						end
					else
						local fits, value = rivet_encode(field[2], v)
						if fits and (first or not rivet_same(last[name], value)) then
							out[name] = value
							last[name] = value
							any = true
						end
					end
				end
				if any then
					saved.remote:FireClient(player, out)
				end
			end
		end
		table.clear(saved.changed)
	end
	for _, saved in rivet_changed do
		saved.due = false
	end
	table.clear(rivet_changed)
end
local function rivet_dirty(saved: any, record: any?)
	if saved.remote == nil then
		return
	end
	if record == nil then
		saved.changed_all = true
	else
		saved.changed[record] = true
	end
	if not saved.due then
		saved.due = true
		table.insert(rivet_changed, saved)
	end
	if not rivet_sending then
		rivet_sending = true
		task.defer(rivet_send)
	end
end
-- Each struct a client reads as `.mine` has a RemoteEvent, by its name, in
-- one Folder.
local rivet_mirrors = nil
local function rivet_mirror_remote(name: string): RemoteEvent
	if rivet_mirrors == nil then
		rivet_mirrors = Instance.new("Folder")
		rivet_mirrors.Name = "RivetSaved"
		rivet_mirrors.Parent = game:GetService("ReplicatedStorage")
	end
	local remote = Instance.new("RemoteEvent")
	remote.Name = name
	remote.Parent = rivet_mirrors
	return remote
end"#;

/// A player struct a client reads as `.mine`, after `MIRROR`: the fields it
/// reads, sent as a saved struct's are, and all of them as the player joins.
pub const MIRROR_KIND: &str = r#"local function rivet_mirror_kind(kind: any, name: string, fields: { any })
	kind.fields = fields
	kind.saves = kind.of
	kind.changed = {}
	kind.sent = setmetatable({}, { __mode = "k" })
	kind.changed_all = false
	kind.remote = rivet_mirror_remote(name)
	kind.added:Connect(function(_, record)
		rivet_dirty(kind, record)
	end)
end"#;

/// `synced var`: each change on the server marks its name, and once the code
/// running now is done, each marked one goes to every client if it differs
/// from what was sent last, in the order in which they first changed. A player
/// who joins gets what was sent last; a change still to go reaches them with
/// everyone else.
pub const SYNC: &str = r#"local rivet_syncs = {}
local rivet_sync_due = {}
local rivet_sync_going = false
local function rivet_sync_copy(v: any): any
	if typeof(v) ~= "table" then
		return v
	end
	local out = {}
	for k, x in v do
		out[k] = rivet_sync_copy(x)
	end
	return out
end
local function rivet_sync_send()
	rivet_sync_going = false
	for _, s in rivet_sync_due do
		local v = s.get()
		if not rivet_same(v, s.sent) then
			s.sent = rivet_sync_copy(v)
			s.all(v)
		end
	end
	for _, s in rivet_sync_due do
		s.due = false
	end
	table.clear(rivet_sync_due)
end
local function rivet_synced(i: number)
	local s = rivet_syncs[i]
	if s == nil then
		return
	end
	if not s.due then
		s.due = true
		table.insert(rivet_sync_due, s)
	end
	if not rivet_sync_going then
		rivet_sync_going = true
		task.defer(rivet_sync_send)
	end
end
local function rivet_sync(get: () -> any, all: (any) -> (), one: (Player, any) -> ())
	local s = { get = get, all = all, sent = rivet_sync_copy(get()), due = false }
	local first = rivet_sync_copy(s.sent)
	game:GetService("Players").PlayerAdded:Connect(function(player)
		if not rivet_same(s.sent, first) then
			one(player, s.sent)
		end
	end)
	return s
end"#;

/// The saving runtime, with `trade` only for a game that trades, and `hold`
/// for one that holds saves.
/// A test's build has `crash`; a game's has none.
pub fn saved(needs: &Saving, said: &[crate::text::away::Said]) -> String {
    let Saving {
        trades,
        holds,
        asks,
        play,
    } = *needs;
    let mut out = String::new();
    let mut skip = false;
    for line in SAVED.lines() {
        match line.trim() {
            "--rivet:trade" => skip = !trades,
            // An ask's change goes back as a trade's does, and it holds a
            // save that no server has.
            "--rivet:change" => skip = !trades && !asks,
            "--rivet:hold" => skip = !holds && !asks,
            "--rivet:ask" => skip = !asks,
            "--rivet:end trade" | "--rivet:end change" | "--rivet:end hold" | "--rivet:end ask"
            | "--rivet:end play" => skip = false,
            "--rivet:play" => skip = !play,
            "--rivet:else play" => skip = play,
            "--rivet:away" => out.push_str(&crate::text::away::luau(said)),
            _ if !skip => {
                out.push_str(line);
                out.push('\n');
            }
            _ => {}
        }
    }
    out.pop();
    out
}

/// What a game does with its saves besides loading and writing them, which
/// adds its part of `SAVED`.
pub struct Saving {
    /// `Purse.trade(a, b, ...)`.
    pub trades: bool,
    /// `Purse.hold(user, until: body)`.
    pub holds: bool,
    /// A `saved remote fn`.
    pub asks: bool,
    /// In a test's build, `crash` and `outage`.
    pub play: bool,
}

/// `saved struct`: each one loads for a player when they join, and saves when
/// they leave, every minute, when the server closes, and at once when the
/// game asks (`save`). A save that does not load is asked for again and
/// again, and until it has loaded there is none: a stand-in for it would look
/// like a new player's. One a client reads as `.mine` is given `rivet_dirty`
/// (`MIRROR`) as `mirror`, and is sent to its player when it loads.
///
/// All writes of one save go through one thread, one after the other
/// (`write_all`): each request to write takes the next number, a write holds
/// every request made before its lines ran, and a request is answered once a
/// write that holds it is in the store.
///
/// A server has a save by its user id, in one session, while its player is
/// here or a `hold` of it lasts. One held is marked in the store
/// (`rivet_held`) and written more often, so that a server its player joins
/// can tell it from one whose server just hasn't let go yet, and waits. It is
/// marked while the player is here too: a server may hear of a lost line long
/// after the player joined the next.
///
/// A `saved remote fn` runs on the server that has the save. The save's own
/// key says all there is to know of an ask, in `rivet_asks`: it is `open`
/// from when a server writes it there until the server that has the save
/// writes what it did, with the answer, in `done`, in the one write; or
/// until the server that asked, having waited long enough, takes it out. So
/// each ask is done whole and its answer heard, or it isn't done, and the
/// server that asked never says one when the other is so. The messages
/// between them only say when to look, each on the topic of the one server
/// it is for, since Roblox counts a message once for every server that hears
/// it. `by` is the lock of the server that has the save, when its game hears
/// asks, `on` that server, and `since` when it last wrote the save, as
/// another's ask changes the key's own time.
pub const SAVED: &str = r#"local function rivet_saved(name: string, fresh: () -> any, fields: { any }, mirror: any, touched: (() -> ())?)
	local function signal(handlers)
		return {
			Connect = function(_, f)
				table.insert(handlers, f)
				return {
					Disconnect = function()
						local i = table.find(handlers, f)
						if i ~= nil then
							table.remove(handlers, i)
						end
					end,
				}
			end,
		}
	end
	local handlers, waiting = {}, {}
	return {
		name = name,
		-- Its data store: its name, or the old name `@was` gives.
		store = name,
		fresh = fresh,
		fields = fields,
		mirror = mirror,
		touched = touched,
		changed = {},
		sent = setmetatable({}, { __mode = "k" }),
		changed_all = false,
		-- Each save this server has, by its player and by their user id.
		saves = {},
		-- By user id: what is known of each such save, of one that is still
		-- loading, and of one whose last write is still to come.
		sessions = {},
		loading = {},
		leaving = {},
		--rivet:ask
		-- Each `saved remote fn` of it, by its name.
		asks = {},
		--rivet:end ask
		handlers = handlers,
		loaded = signal(handlers),
		waiting = waiting,
		not_loaded = signal(waiting),
	}
end
local function rivet_saved_start(kinds: { any }, products: { [number]: { any } }?, play: any?)
	local Players = game:GetService("Players")
	local DataStoreService = game:GetService("DataStoreService")
	local HttpService = game:GetService("HttpService")
	-- A join waits this long for another server to let go of a player's
	-- save, then takes it; a lock no save has touched for STALE is taken at
	-- once. Each save is written every EVERY seconds, which keeps its lock.
	-- A player whose save has not loaded in GIVE_UP is asked to join again,
	-- unless the game hears `not_loaded` and tells them itself. It is longer
	-- than the minute after which a game that asked too much may ask again.
	local WAIT, STALE, EVERY, GIVE_UP = 30, 180, 60, 90
	-- A save with a `hold` is written every BEAT seconds. Another server that
	-- wants it waits as long as that goes on, and takes it once nothing was
	-- written for SILENT, watched for WAIT by its own clock too: after an
	-- outage every lock is old, and the server that has it writes soon.
	local BEAT, SILENT = 20, 90
	-- One save is written AT_ONCE times in a row, then once every PACE
	-- seconds: Roblox gives a game 20 writes a minute for each player.
	local AT_ONCE, PACE = 5, 6
	local closing = false
	-- Codes that no retry can mend: a bad request, Studio without API access,
	-- a server shutting down, bad metadata.
	local final = {
		[101] = true, [102] = true, [103] = true, [104] = true, [105] = true, [106] = true,
		[107] = true, [401] = true, [402] = true, [403] = true, [509] = true, [511] = true,
		[512] = true, [513] = true,
	}
	-- Four tries, about 1, 2 and 4 seconds apart, each with up to a second
	-- more at random so servers don't retry together.
	-- In a test, `crash(after_writes: n)` stops this server just after its
	-- next n writes: each thread that asked for a request before then never
	-- hears back, nothing more is written, and the locks stay. Players who
	-- join again come to what is in effect a new server.
	-- `outage(seconds: n)` fails every request until then.
	local crash = { epoch = 0, writes = nil, out = 0, sessions = setmetatable({}, { __mode = "k" }) }
	local function hang()
		while true do
			task.wait(3600)
		end
	end
	local no_access
	local function attempt(f, at: number)
		if at ~= crash.epoch then
			hang()
		end
		local err
		for try = 1, 4 do
			--rivet:play
			local ask = f
			if os.clock() < crash.out then
				f = function()
					error("the test's outage", 0)
				end
			end
			--rivet:end play
			local ok, result = pcall(f)
			--rivet:play
			f = ask
			--rivet:end play
			if not ok and no_access(tostring(result)) then
				ok, result = pcall(f)
			end
			if at ~= crash.epoch then
				hang()
			end
			if ok then
				return true, result
			end
			err = result
			local text = tostring(err)
			local code = tonumber(string.match(text, "^(%d%d%d):"))
			if (code ~= nil and final[code]) or string.find(text, "403", 1, true) or string.find(text, "publish", 1, true) then
				break
			end
			if try < 4 then
				task.wait(2 ^ (try - 1) + math.random())
			end
		end
		return false, err
	end
	-- In Studio every store is opened under the scope "studio", so a
	-- playtest never loads, locks or writes a live player's save.
	local studio = game:GetService("RunService"):IsStudio()
	-- A server gets fewer requests as its players leave. When a full one
	-- closes, all its last saves are written just then. Studio's limits stay
	-- as they are.
	for _, kind in { Enum.DataStoreRequestType.StandardRead, Enum.DataStoreRequestType.StandardWrite } do
		pcall(DataStoreService.SetRateLimitForRequestType, DataStoreService, kind, 1000, 40)
	end
	-- Studio without access to data stores keeps a playtest's saves in
	-- memory: everything works as with a store, and goes with the playtest.
	local memory = false
	local function memory_store(): any
		local keys = {}
		local s = {}
		function s.UpdateAsync(_, key, f)
			task.wait()
			local value, _, meta = f(if keys[key] then keys[key].value else nil, keys[key])
			if value ~= nil then
				keys[key] = {
					value = value,
					UpdatedTime = DateTime.now().UnixTimestampMillis,
					GetMetadata = function()
						return table.clone(meta or {})
					end,
					--rivet:ask
					GetUserIds = function()
						return {}
					end,
					--rivet:end ask
				}
			end
		end
		function s.GetAsync(_, key)
			task.wait()
			if keys[key] == nil then
				return nil, nil
			end
			return keys[key].value, keys[key]
		end
		function s.RemoveAsync(_, key)
			keys[key] = nil
		end
		return s
	end
	local function open(name: string): DataStore
		if memory then
			return memory_store()
		elseif studio then
			return DataStoreService:GetDataStore(name, "studio")
		end
		return DataStoreService:GetDataStore(name)
	end
	local stores = {}
	local function store(saved)
		local s = stores[saved]
		if s == nil then
			if game.PlaceId == 0 and not memory then
				error("this place is not published, so it has no data stores", 0)
			end
			s = open(saved.store)
			stores[saved] = s
		end
		return s
	end
	-- An UpdateAsync that writes nothing was shown the copy of the key this
	-- server read last, up to 4 s old: only a write is checked against the
	-- store. This reads past that copy, and renews it.
	local function renew(saved, key: string): (any, DataStoreKeyInfo?)
		local options = Instance.new("DataStoreGetOptions")
		options.UseCache = false
		return store(saved):GetAsync(key, options)
	end
	local trades = nil
	local function trade_store()
		if trades == nil then
			trades = open("RivetTrades")
		end
		return trades
	end
	-- Whether this is Studio without access to data stores, which goes on in
	-- memory from here, and says so once.
	function no_access(text: string): boolean
		if not studio or not (string.find(text, "403", 1, true) or string.find(text, "publish", 1, true)) then
			return false
		end
		if not memory then
			memory = true
			stores, trades = {}, nil
			if string.find(text, "publish", 1, true) then
				warn("This place is not published, so it has no data stores, and this playtest's saves go when it ends")
			else
				warn("Studio has no access to data stores (File, Experience Settings, Security), so this playtest's saves go when it ends")
			end
		end
		return true
	end
	local function here(session): boolean
		return session.player ~= nil and session.player.Parent ~= nil
	end
	-- Nothing here gives this save from now on.
	local function forget(saved, session)
		if saved.sessions[session.user] == session then
			saved.sessions[session.user] = nil
			saved.saves[session.user] = nil
		end
		for _, player in session.players do
			if saved.saves[player] == session.record then
				saved.saves[player] = nil
			end
		end
	end
	-- What a player reads when they are sent away over a save, by the
	-- language of their Roblox account.
	--rivet:away
	-- This server has no save for a player who is here, so they can't stay:
	-- what they did would be lost, or they would start from nothing.
	local function let_go(session, why: string)
		if not here(session) then
			return
		end
		local id = string.lower(session.player.LocaleId)
		local code = string.match(id, "^%a+") or "en"
		local where = string.match(id, "^zh%-(%a+)")
		if where == "tw" or where == "hant" or where == "hk" or where == "mo" then
			code = "zh-Hant"
		elseif code == "no" then
			code = "nb"
		elseif code == "tl" then
			code = "fil"
		end
		session.player:Kick(AWAY[why][code] or AWAY[why].en)
	end
	--rivet:play
	local function stop()
		crash.writes = nil
		crash.epoch += 1
		for session in crash.sessions do
			session.live = false
		end
		for _, saved in kinds do
			table.clear(saved.sessions)
			table.clear(saved.saves)
			table.clear(saved.loading)
			table.clear(saved.leaving)
		end
	end
	-- After each request that changed a store: a crash a test asked for.
	local function wrote(at: number)
		if crash.writes == nil then
			return
		end
		crash.writes -= 1
		if crash.writes > 0 then
			return
		end
		stop()
		hang()
	end
	if play ~= nil then
		play.crash = function(after: number?)
			if after == nil or after <= 0 then
				stop()
			else
				crash.writes = after
			end
		end
		play.outage = function(seconds: number)
			crash.out = os.clock() + seconds
		end
	end
	--rivet:else play
	local function wrote(_: number) end
	--rivet:end play
	-- One write, with the lock checked inside the same UpdateAsync: if
	-- another server has taken the save, nothing is written and this server
	-- stops saving it. Keys the struct doesn't know are kept, and so is what a
	-- load couldn't read, so no server erases what another version saved.
	-- `rivet_versions` holds the newest version of each place that wrote it.
	-- A playtest in Studio is no version, so it reads what it can.
	-- UNFIT stands for a field no save can hold, in a trade's.
	local UNFIT = {}
	local PLACE, VERSION = tostring(game.PlaceId), if studio then 0 else game.PlaceVersion
	local function versions(data): any
		return if type(data.rivet_versions) == "table" then data.rivet_versions else {}
	end
	--rivet:ask
	-- What a save's key says of the asks on it. One nobody took out in KEEP
	-- was its server's that stopped, which hears no answer any more.
	local KEEP = 3600
	local SERVER = HttpService:GenerateGUID(false)
	local function asks_in(data: any): any
		local asks = if type(data) == "table" and type(data.rivet_asks) == "table" then data.rivet_asks else {}
		asks.open = if type(asks.open) == "table" then asks.open else {}
		asks.done = if type(asks.done) == "table" then asks.done else {}
		return asks
	end
	-- When the server that has a save last wrote it.
	local function wrote_at(data: any, info: DataStoreKeyInfo, lock: string): number
		local asks = asks_in(data)
		return if asks.by == lock and type(asks.since) == "number" then asks.since else info.UpdatedTime
	end
	-- What is still asked, but for what is so old that nobody waits.
	local function open_in(asks: any): any
		local out, now = {}, DateTime.now().UnixTimestamp
		for id, open in asks.open do
			if type(open) == "table" and now - (open.at or 0) <= STALE then
				out[id] = open
			end
		end
		return out
	end
	-- In each write of a save this server has: what is asked of it, for
	-- `answer`, and whether the asks under way are done, which they are once
	-- this lands: all of them, and none when one was taken out. Those in
	-- `done` already landed in a try that was thought to have failed.
	local function asks_of(out: any, session: any)
		local asks, now = asks_in(out), DateTime.now().UnixTimestamp
		local trade = session.trade
		if trade ~= nil and trade.asks ~= nil then
			local landed, all = false, true
			for _, ask in trade.asks do
				landed = landed or asks.done[ask.id] ~= nil
				ask.gone = ask.far and asks.open[ask.id] == nil
				all = all and not ask.gone
			end
			trade.marked = landed or all
			if trade.marked then
				for _, ask in trade.asks do
					asks.open[ask.id], asks.done[ask.id] = nil, ask.answer
				end
			end
		end
		for id, done in asks.done do
			if session.heard[id] or type(done) ~= "table" or now - (done.at or 0) > KEEP then
				asks.done[id] = nil
			end
		end
		asks.open = open_in(asks)
		session.open = table.clone(asks.open)
		asks.by, asks.on, asks.since = session.lock, SERVER, nil
		out.rivet_asks = asks
	end
	local answer
	--rivet:end ask
	local function write(saved, session): boolean
		local record = session.record
		local last, lost, left_out, holds = false, false, 0, 0
		--rivet:ask
		-- The asks this write holds, or holds that they aren't done.
		local ruled = nil
		--rivet:end ask
		local ok, err = attempt(function()
			store(saved):UpdateAsync("player_" .. session.user, function(data, info)
				local meta = if info then info:GetMetadata() else {}
				if meta.rivet_lock ~= session.lock then
					lost = true
					return nil
				end
				last, lost, left_out, holds = session.final, false, 0, session.asked
				local out = if type(data) == "table" then data else {}
				-- While a trade is under way the store gets the save as it was
				-- when the trade began, and nothing done since: before it is
				-- marked in RivetTrades without the trade, and then with it,
				-- and with what it changed as it was before, which a load
				-- reads unless the trade is done.
				local trade = session.trade
				local all = nil
				--rivet:ask
				asks_of(out, session)
				--rivet:end ask
				if trade ~= nil then
					all = if trade.marked then trade.after else trade.whole
					if not trade.marked then
						holds = trade.asked
					end
				end
				for _, field in saved.fields do
					local fits, value
					if all ~= nil then
						value = all[field[1]]
						fits = value ~= UNFIT
					else
						fits, value = rivet_field(field, record, true)
					end
					if fits then
						out[field[1]] = value
					else
						left_out += 1
					end
					if field[4] ~= nil then
						out[field[4]] = nil
					end
				end
				-- The purchases given, newest last, so none is given twice.
				local bought = if trade ~= nil then trade.bought else session.bought
				out.rivet_receipts = if #bought > 0 then table.clone(bought) else nil
				out.rivet_trade = if trade ~= nil and trade.marked
					then { id = trade.id, before = trade.before, cleared = trade.cleared }
					else nil
				--rivet:ask
				ruled = if trade ~= nil and trade.asks ~= nil then trade else nil
				if ruled ~= nil then
					out.rivet_trade, holds = nil, session.asked
				end
				if last and next(out.rivet_asks.open) == nil and next(out.rivet_asks.done) == nil then
					out.rivet_asks = nil
				end
				--rivet:end ask
				if VERSION > 0 then
					out.rivet_versions = versions(out)
					out.rivet_versions[PLACE] = math.max(out.rivet_versions[PLACE] or 0, VERSION)
				end
				if last then
					meta.rivet_lock = nil
				end
				meta.rivet_held = if last or session.holds == 0 then nil else true
				return out, { session.user }, meta
			end)
		end, session.epoch)
		if ok and not lost then
			wrote(session.epoch)
			session.kept = holds
			--rivet:ask
			if ruled ~= nil then
				ruled.did = ruled.marked
			end
			if next(session.open) ~= nil and not last then
				task.spawn(answer, saved, session)
			end
			--rivet:end ask
			if last then
				session.live = false
			end
			if left_out > 0 then
				warn(`{saved.name} for {session.name}: a value was NaN, infinite or not UTF-8, so its field keeps what was saved before`)
			end
			return true
		end
		if lost then
			session.live = false
			warn(`{saved.name} for {session.name} was taken by another server, so this one stops saving it`)
			if saved.sessions[session.user] == session then
				forget(saved, session)
				let_go(session, "Elsewhere")
			end
		else
			warn(`{saved.name} for {session.name} was not saved, and is tried again: {err}`)
		end
		return false
	end
	-- What is asked for while a trade is under way is written once it ends.
	local function traded(session)
		while session.trade ~= nil and session.live do
			task.wait()
		end
	end
	-- Waits until a save may be written once more.
	local function pace(session)
		repeat
			local now = os.clock()
			session.room = math.min(AT_ONCE, session.room + (now - session.paced) / PACE)
			session.paced = now
			if session.room >= 1 or session.final then
				break
			end
			task.wait()
		until not session.live
		session.room -= 1
	end
	-- Writes one player's record until the store holds each request made so
	-- far, one write at a time, so an older one never lands on a newer. After
	-- a write that failed, it goes on only for a request that must be kept:
	-- the rest wait for the next minute's.
	local busy = 0
	local function write_all(saved, session)
		if session.busy then
			return
		end
		session.busy = true
		busy += 1
		while session.live and session.kept < session.asked do
			pace(session)
			local asked = session.asked
			if session.live and not write(saved, session) then
				session.tried = asked
				session.refused = session.final
				if session.must <= session.kept and session.asked == asked then
					break
				end
				if session.live then
					task.wait(if closing then 1 else 8)
				end
			end
		end
		session.busy = false
		busy -= 1
	end
	local function save(saved, session, last)
		if not session.live then
			return
		end
		if last then
			saved.leaving[session.user] = session
		end
		traded(session)
		if last then
			session.final = true
		end
		session.asked += 1
		if last then
			session.must = session.asked
		end
		write_all(saved, session)
		while last and session.live do
			task.wait()
		end
		if saved.leaving[session.user] == session then
			saved.leaving[session.user] = nil
		end
	end
	-- Lets go of a save once nobody here has it: its player has left, and no
	-- `hold` of it lasts. The last write does it.
	local function release(saved, session)
		if saved.sessions[session.user] == session and session.holds == 0 and not here(session) then
			forget(saved, session)
			task.spawn(save, saved, session, true)
		end
	end
	-- Whether the store holds what the record holds now. It waits as long as
	-- that takes, and gives `false` once this server no longer has the save.
	-- With `once`, a write that failed gives `false` too.
	local function save_now(saved, session, once: boolean?): boolean
		if not once then
			traded(session)
		end
		if not session.live then
			return false
		end
		session.asked += 1
		local mine = session.asked
		if not once then
			session.must = mine
		end
		-- In a thread of its own: what ends the thread that asked must not
		-- end the writing.
		task.spawn(write_all, saved, session)
		while session.kept < mine and session.live and not (once and session.tried >= mine) do
			task.wait()
		end
		if session.epoch ~= crash.epoch then
			hang()
		end
		return session.kept >= mine
	end
	-- Its player is here: they have it from now on, and the game hears.
	local function came(saved, session, player)
		session.player, session.name = player, player.Name
		table.insert(session.players, player)
		saved.saves[player] = session.record
		if saved.mirror then
			-- A client that comes back has been sent nothing.
			saved.sent[session.record] = nil
			saved.mirror(saved, session.record)
		end
		for _, f in saved.handlers do
			task.spawn(f, player, session.record)
		end
	end
	local function load(saved, session)
		local user, lock, at = session.user, session.lock, session.epoch
		local key = "player_" .. user
		local ok, raw, taken = false, nil, false
		-- The player who was told that it hasn't loaded.
		local told: Player? = nil
		-- Since when `session.holder` is seen to have the save, and when it
		-- last wrote one that has a `hold`. A lock that comes while this
		-- server waits is of one they joined after it.
		local since, seen: number?, later = 0, nil, false
		-- What this server can't read of a save that a newer version of the
		-- game wrote: it leaves the save alone, for a newer server to load.
		local newer: string? = nil
		local again = false
		while true do
			local err, blocked, away, refused, odd = nil, false, false, false, nil
			-- Back while it was held here, they have it once the store says
			-- it still is: another server may have taken it unheard.
			local ours = nil
			if saved.leaving[user] ~= nil then
				-- This server's own last save of their visit before goes
				-- first: nobody else has what it holds.
				ok, err = os.clock() - session.since < 10, "their last visit is still being saved"
				blocked = ok
			else
				ok, err = attempt(function()
					if again then
						renew(saved, key)
					end
					again = true
					store(saved):UpdateAsync(key, function(data, info)
						local meta = if info then info:GetMetadata() else {}
						local held = meta.rivet_lock
						blocked, away, refused, taken, odd, newer = false, false, false, false, nil, nil
						ours = saved.sessions[user] or saved.leaving[user]
						if ours ~= nil and ours.lock == held then
							return nil
						end
						ours = nil
						if data ~= nil and type(data) ~= "table" then
							odd = `{key} holds a {type(data)}, which no saved struct wrote`
							return nil
						end
						if data ~= nil and VERSION > 0 and (versions(data)[PLACE] or 0) > VERSION then
							local trade = if type(data.rivet_trade) == "table" then data.rivet_trade.before else nil
							newer = rivet_read(saved.fresh(), saved.fields, data, true, true)
								or rivet_read(saved.fresh(), saved.fields, trade or {}, true, true)
							if newer ~= nil then
								return nil
							end
						end
						if held ~= nil and held ~= lock then
							if held ~= session.holder then
								later = session.holder ~= nil
								session.holder, since, seen = held, os.clock(), nil
							end
							local written = info.UpdatedTime
							--rivet:ask
							written = wrote_at(data, info, held)
							--rivet:end ask
							local age = (DateTime.now().UnixTimestampMillis - written) / 1000
							away = meta.rivet_held == true or later
							if away or not here(session) then
								-- Its server may be well, with nobody joining
								-- here to say that they left it.
								if written ~= seen then
									seen, since = written, os.clock()
								end
								refused = age < (if away then SILENT else STALE)
								blocked = refused or os.clock() - since < WAIT
							else
								-- After an outage every lock is old, and the server
								-- that has this one may still have more to save.
								blocked = os.clock() - since < WAIT and (told ~= nil or age < STALE)
							end
							if blocked then
								return nil
							end
							taken = true
						end
						raw = data
						meta.rivet_lock = lock
						meta.rivet_held = if session.holds > 0 then true else nil
						local out = if data == nil then {} else data
						--rivet:ask
						asks_of(out, session)
						--rivet:end ask
						return out, { user }, meta
					end)
				end, at)
				if ok and newer ~= nil then
					ok, err = false, `a newer version of the game saved it, and this server can't read its \`{newer}\``
				elseif ok and odd ~= nil then
					ok, err = false, odd
				elseif ok and blocked then
					err = "another server still holds it"
				elseif ok and ours == nil then
					wrote(at)
				end
				-- A save that holds a trade: done, or still pending and undone
				-- now, so the server that started it can't finish it after
				-- this one read.
				local held = if ok and not blocked and ours == nil and type(raw) == "table" then raw.rivet_trade else nil
				if type(held) == "table" and type(held.id) == "string" then
					local status, changed = nil, false
					ok, err = attempt(function()
						trade_store():UpdateAsync(held.id, function(old)
							status, changed = old, false
							if old == "pending" then
								status, changed = "undone", true
								return "undone"
							end
							return nil
						end)
					end, at)
					if ok and changed then
						wrote(at)
					end
					if ok and status == "undone" then
						if type(held.before) == "table" then
							for name, v in held.before do
								raw[name] = v
							end
						end
						if type(held.cleared) == "table" then
							for _, name in held.cleared do
								raw[name] = nil
							end
						end
					end
				end
			end
			if ok and ours ~= nil then
				if saved.sessions[user] == ours then
					saved.loading[user] = nil
					if here(session) then
						came(saved, ours, session.player)
					end
					return
				end
				-- Let go of while the store was asked.
				blocked = true
			end
			if ok and not blocked then
				break
			end
			ok = false
			local over = newer ~= nil
			if here(session) then
				-- Another server lets go of it soon, unless it holds it.
				if away or not blocked then
					-- Long enough for one whose server stopped.
					local patience = if away then SILENT + WAIT else GIVE_UP
					if told ~= session.player then
						told = session.player
						--rivet:play
						saved.told[told] = true
						--rivet:end play
						warn(`{saved.name} for {session.name} has not loaded{if newer then "" else ", and is asked for again"}: {err}`)
						for _, f in saved.waiting do
							task.spawn(f, told, tostring(err))
						end
					end
					if #saved.waiting == 0 and newer ~= nil then
						let_go(session, "OldServer")
					elseif #saved.waiting == 0 and os.clock() - session.since >= patience then
						warn(`{saved.name} for {session.name} did not load in {patience} s, so they are asked to join again`)
						let_go(session, if away then "Elsewhere" else "Unreachable")
						over = true
					end
				end
			elseif session.holds == 0 or refused or not blocked then
				-- A `hold` hears at once that it can't be had now.
				over = true
			end
			if over then
				break
			end
			task.wait(if saved.leaving[user] ~= nil then 0.1 elseif blocked then 3 else 5)
		end
		if saved.loading[user] == session then
			saved.loading[user] = nil
		end
		if not ok then
			return
		end
		if taken then
			warn(`{saved.name} for {session.name} was still open on another server, and is taken over`)
		end
		local record = saved.fresh()
		if type(raw) == "table" then
			if type(raw.rivet_receipts) == "table" then
				for _, id in raw.rivet_receipts do
					if type(id) == "string" and not session.receipts[id] then
						session.receipts[id] = true
						table.insert(session.bought, id)
					end
				end
			end
			rivet_read(record, saved.fields, raw, false, true)
			local unread = rivet_unread[record]
			local names = {}
			for _, field in saved.fields do
				local part = if unread ~= nil then unread.parts[field[1]] else nil
				if part ~= nil and part.raw ~= nil then
					table.insert(names, `\`{field[1]}\``)
				end
			end
			if #names > 0 then
				warn(`{saved.name} for {session.name} holds what this game can't read in {table.concat(names, ", ")}: it stays saved as it is, and the game has the default until it sets another`)
			end
		end
		session.record, session.live = record, true
		local lost = saved.sessions[user]
		if lost ~= nil then
			warn(`{saved.name} for {session.name} was taken by another server while it was held here`)
			lost.live = false
			forget(saved, lost)
		end
		saved.sessions[user] = session
		saved.saves[user] = record
		if here(session) then
			came(saved, session, session.player)
		else
			-- Whoever it loaded for may have left, or let go of it.
			release(saved, session)
		end
		--rivet:ask
		task.spawn(answer, saved, session)
		--rivet:end ask
		-- Each player's first save comes at a random time in the period, so
		-- servers that start together don't all write together.
		session.due = os.clock() + math.random() * EVERY
		while session.live and not session.final do
			if os.clock() >= session.due then
				session.due = os.clock() + if session.holds == 0 then EVERY else BEAT
				save(saved, session, false)
			end
			task.wait(1)
		end
	end
	-- Loads a user's save, for their `player` or for a `hold`.
	local function start(saved, user: number, player: Player?, holds: number): any
		local session = {
			user = user, player = player, players = {}, holds = holds,
			name = if player ~= nil then player.Name else `user {user}`,
			lock = HttpService:GenerateGUID(false), record = nil, live = false, busy = false, final = false,
			epoch = crash.epoch,
			-- Since when it is asked for, when it is next written, and the
			-- lock of the other server that has it.
			since = os.clock(), due = 0, holder = nil,
			-- Each request to write has a number: the last one made, the last
			-- the store holds, the last a write failed for, and the last that
			-- is tried until it is kept.
			asked = 0, kept = 0, tried = 0, must = 0, refused = false,
			room = AT_ONCE, paced = os.clock(),
			receipts = {}, bought = {}, trade = nil,
			--rivet:ask
			-- What other servers ask of it, and this one; those done here,
			-- and those whose answer was heard here.
			open = {}, here = {}, did = {}, heard = {},
			--rivet:end ask
		}
		crash.sessions[session] = true
		saved.loading[user] = session
		task.spawn(load, saved, session)
		return session
	end
	--rivet:change
	-- Each field as a save holds it, UNFIT for one no save can hold.
	local function encoded(saved, record)
		local out = {}
		for _, field in saved.fields do
			local fits, value = rivet_field(field, record, true)
			out[field[1]] = if fits then value else UNFIT
		end
		return out
	end
	-- What a trade did to one save: all of it before and after, and the
	-- fields it changed as they were.
	local function changes(saved, session, before)
		local after = encoded(saved, session.record)
		local any, kept, cleared = false, {}, {}
		for _, field in saved.fields do
			local name = field[1]
			local was, now = before[name], after[name]
			if was ~= UNFIT and now ~= UNFIT and not rivet_same(was, now) then
				any = true
				if was == nil then
					table.insert(cleared, name)
				else
					kept[name] = was
				end
			end
		end
		return {
			any = any, whole = before, after = after, before = kept, cleared = cleared,
			bought = table.clone(session.bought), asked = session.asked, marked = false, id = "",
		}
	end
	-- A trade's own change to a save, apart from what the game does to it
	-- until the trade has ended. What a trade takes is gone at once, and what
	-- it gives comes when it is done, so nothing is used that may have to go
	-- back. `noted` is a value before the trade: each table with what it held.
	local function noted(shape: any, v: any): any
		if type(shape) == "string" or shape.cases or v == nil then
			return v
		elseif shape.maybe then
			return noted(shape.maybe, v)
		elseif shape.tags then
			local _, json = rivet_encode(shape, v, true)
			return { of = v, json = json }
		end
		local parts, unread = {}, nil
		if shape.fields then
			for _, field in shape.fields do
				parts[field[1]] = noted(field[2], v[field[1]])
			end
			local left = rivet_unread[v]
			unread = if left ~= nil then table.clone(left.parts) else nil
		else
			for k, item in v do
				parts[k] = if shape.set then true else noted(shape.list or shape.map, item)
			end
		end
		return { of = v, parts = parts, unread = unread }
	end
	-- A value as it was noted, in the tables it was in.
	local function restored(shape: any, was: any): any
		if type(shape) == "string" or shape.cases or was == nil then
			return was
		elseif shape.maybe then
			return restored(shape.maybe, was)
		elseif shape.tags then
			local _, value = rivet_decode(shape, was.json)
			return value
		end
		if shape.fields then
			for _, field in shape.fields do
				was.of[field[1]] = restored(field[2], was.parts[field[1]])
			end
			if was.unread ~= nil then
				rivet_unread[was.of].parts = table.clone(was.unread)
			end
		else
			table.clear(was.of)
			for k, item in was.parts do
				was.of[k] = if shape.set then true else restored(shape.list or shape.map, item)
			end
		end
		return was.of
	end
	-- Finds what the trade changed in a value: gives the value until the
	-- trade has ended, and the change, or nil when there is none. In a
	-- list, what one save's own change puts in the place of another item is
	-- there at once, as what is set in a field or at a key is. In a trade
	-- (not `alone`) it is given and taken, as any other item.
	local split
	local function split_items(shape: any, was: any, now: any, alone: boolean): (any, any)
		local change = { gained = {}, lost = {}, parts = {}, of = now, swapped = {} }
		if shape.list then
			local number = shape.list == "int" or shape.list == "number"
			if number and #now == #was.parts then
				for i, item in was.parts do
					now[i], change.parts[i] = split(shape.list, item, now[i], alone)
				end
				return now, if next(change.parts) ~= nil then change else nil
			end
			-- Each item of the one that is in the other, a table by itself.
			local plain = number or type(shape.list) == "string" or shape.list.cases
			local left, notes = {}, {}
			for _, item in was.parts do
				local key = if plain then item else item.of
				left[key] = (left[key] or 0) + 1
				notes[key] = item
			end
			local stayed = {}
			for i, item in now do
				if (left[item] or 0) > 0 then
					left[item] -= 1
					stayed[item] = (stayed[item] or 0) + 1
					if not plain then
						_, change.parts[item] = split(shape.list, notes[item], item, alone)
					end
				else
					table.insert(change.gained, { i, item })
				end
			end
			for i, item in was.parts do
				local key = if plain then item else item.of
				if (stayed[key] or 0) > 0 then
					stayed[key] -= 1
				else
					local at = nil
					if alone and not plain then
						for n, gained in change.gained do
							at = if gained[1] == i then n else at
						end
					end
					if at ~= nil then
						table.insert(change.swapped, { was = item, now = table.remove(change.gained, at)[2] })
					else
						table.insert(change.lost, { i, item })
					end
				end
			end
			for i = #change.gained, 1, -1 do
				table.remove(now, change.gained[i][1])
			end
		else
			for k, item in was.parts do
				if now[k] == nil then
					change.lost[k] = item
				end
			end
			local number = shape.map == "int" or shape.map == "number"
			for k, item in table.clone(now) do
				if was.parts[k] == nil then
					change.gained[k] = item
					now[k] = nil
				elseif not shape.set then
					now[k], change.parts[k] = split(shape.map, was.parts[k], item, alone)
				end
			end
			change.counts = number
		end
		if
			next(change.gained) == nil and next(change.lost) == nil and next(change.parts) == nil
			and #change.swapped == 0
		then
			return now, nil
		end
		return now, change
	end
	function split(shape: any, was: any, now: any, alone: boolean): (any, any)
		if type(shape) ~= "string" and shape.maybe then
			if was == nil or now == nil then
				return nil, if was == now then nil else { was = was, now = now, gift = was == nil }
			end
			return split(shape.maybe, was, now, alone)
		elseif shape == "int" or shape == "number" then
			local held = math.min(was, now)
			return held, if was == now then nil else { was = was, now = now, held = held }
		elseif type(shape) == "string" or shape.cases then
			return now, if was == now then nil else { was = was, now = now }
		elseif shape.tags then
			local _, json = rivet_encode(shape, now, true)
			return now, if rivet_same(was.json, json) then nil else { was = was, now = now }
		elseif shape.fields then
			if now ~= was.of then
				return now, { was = was, now = now }
			end
			local parts = {}
			for _, field in shape.fields do
				local name = field[1]
				now[name], parts[name] = split(field[2], was.parts[name], now[name], alone)
			end
			return now, if next(parts) ~= nil then { of = now, parts = parts, unread = was.unread } else nil
		end
		return split_items(shape, was, now, alone)
	end
	-- Ends a trade's change to a value, which may have changed since: gives
	-- what the trade gave when it is `done`, or else what it took.
	local function ended(shape: any, v: any, change: any, done: boolean): any
		if change == nil then
			return v
		elseif type(shape) ~= "string" and shape.maybe then
			shape = shape.maybe
		end
		if change.gift then
			return if done then change.now else v
		elseif change.held ~= nil then
			local whole = if done then change.now else change.was
			return if v == change.held then whole else (v or 0) + whole - change.held
		elseif change.parts == nil then
			-- What was set in its place since stays.
			return if done or v ~= change.now then v else restored(shape, change.was)
		elseif shape.fields then
			for _, field in shape.fields do
				local name = field[1]
				local part = change.parts[name]
				if part ~= nil then
					change.of[name] = ended(field[2], change.of[name], part, done)
					if not done and change.unread ~= nil then
						rivet_unread[change.of].parts[name] = change.unread[name]
					end
				end
			end
			return v
		end
		v = v or {}
		local item_shape = shape.list or shape.map
		for k, part in change.parts do
			if type(k) == "table" then
				ended(item_shape, k, part, done)
			elseif v[k] ~= nil or part.held ~= nil then
				v[k] = ended(item_shape, v[k], part, done)
			end
		end
		for _, item in if done then {} else change.swapped do
			local at = table.find(v, item.now)
			if at ~= nil then
				v[at] = restored(item_shape, item.was)
			end
		end
		for k, item in if done then change.gained else change.lost do
			if shape.list then
				local at = math.min(item[1], #v + 1)
				table.insert(v, at, if done then item[2] else restored(item_shape, item[2]))
			elseif change.counts then
				v[k] = (v[k] or 0) + item
			elseif shape.set then
				v[k] = true
			elseif done or v[k] == nil then
				v[k] = if done then item else restored(item_shape, item)
			end
		end
		return v
	end
	local function shown(saved, record)
		if saved.touched then
			saved.touched()
		end
		if saved.mirror then
			saved.mirror(saved, record)
		end
	end
	--rivet:end change
	--rivet:trade
	-- Trades. Each is a key in the RivetTrades store: "pending" until both
	-- saves are written holding the trade, then "done", or "undone" by this
	-- server when a save could not be written, or by another that loads one
	-- of the saves first. A save holding a trade reads as it was before it
	-- unless the trade is done; a "done" key is removed once set, and a key
	-- that isn't there counts as done. So wherever a server stops, both
	-- saves hold the trade or neither does.
	-- Ends a trade in RivetTrades: done when `keep`, else undone, unless
	-- another server undid it first. Asks again until it hears.
	local function settle(id: string, keep: boolean, at: number): string
		while true do
			local status, changed = nil, false
			local ok = attempt(function()
				trade_store():UpdateAsync(id, function(old)
					status, changed = old, false
					if old == "pending" then
						status, changed = if keep then "done" else "undone", true
						return status
					end
					return nil
				end)
			end, at)
			if ok then
				if changed then
					wrote(at)
				end
				if status ~= "undone" then
					if changed then
						task.spawn(function()
							if attempt(function()
								trade_store():RemoveAsync(id)
							end, at) then
								wrote(at)
							end
						end)
					end
					return "done"
				end
				return "undone"
			end
			task.wait(5)
		end
	end
	local function trade(saved, a: Player, b: Player, change: (any, any) -> ()): boolean
		if a.UserId == b.UserId then
			return false
		end
		-- One trade at a time for each save.
		while true do
			local sa, sb = saved.sessions[a.UserId], saved.sessions[b.UserId]
			if sa == nil or sb == nil or not sa.live or not sb.live or sa.final or sb.final then
				return false
			end
			if sa.trade == nil and sb.trade == nil then
				break
			end
			task.wait()
		end
		local sa, sb = saved.sessions[a.UserId], saved.sessions[b.UserId]
		local ra, rb = sa.record, sb.record
		local shape = { fields = saved.fields }
		local na, nb = noted(shape, ra), noted(shape, rb)
		local ea, eb = encoded(saved, ra), encoded(saved, rb)
		local ran, err = pcall(change, ra, rb)
		local ta, tb = changes(saved, sa, ea), changes(saved, sb, eb)
		local _, ca = split(shape, na, ra, false)
		local _, cb = split(shape, nb, rb, false)
		local kept: boolean? = nil
		local function finish(did: boolean)
			ended(shape, ra, ca, did)
			ended(shape, rb, cb, did)
			sa.trade, sb.trade = nil, nil
			shown(saved, ra)
			shown(saved, rb)
			kept = did
		end
		-- A trade that changes nothing was refused by its own lines.
		if not ran or not (ta.any or tb.any) then
			finish(false)
			if not ran then
				error(err, 0)
			end
			return false
		end
		local at = crash.epoch
		local id = HttpService:GenerateGUID(false)
		ta.id, tb.id = id, id
		sa.trade, sb.trade = ta, tb
		shown(saved, ra)
		shown(saved, rb)
		-- In a thread of its own: what ends the thread that asked, a
		-- Lifetime or a stop, must not leave the trade half made.
		task.spawn(function()
			-- Written only where no key is: a try that lands late, once the
			-- trade is done and its key removed, must not bring it back.
			local begun = false
			if not attempt(function()
				trade_store():UpdateAsync(id, function(old)
					return if old == nil and not begun then "pending" else nil
				end)
			end, at) then
				begun = true
				finish(false)
				return
			end
			begun = true
			wrote(at)
			ta.marked, tb.marked = true, true
			local written, left = 0, 2
			for _, side in { sa, sb } do
				task.spawn(function()
					if save_now(saved, side, true) then
						written += 1
					end
					left -= 1
				end)
			end
			while left > 0 do
				task.wait()
			end
			finish(settle(id, written == 2, at) == "done")
		end)
		while kept == nil do
			task.wait()
		end
		return kept
	end
	for _, saved in kinds do
		saved.trade = trade
	end
	--rivet:end trade
	local function user_of(who: any): number
		return if type(who) == "number" then who else who.UserId
	end
	-- `await Garden.save(player)`. With no save to write it still waits a
	-- moment, so a game that asks in a loop doesn't stop the server.
	for _, saved in kinds do
		saved.save = function(_, who: any): boolean
			local session = saved.sessions[user_of(who)]
			if session == nil or not session.live then
				task.wait()
				return false
			end
			return save_now(saved, session)
		end
		--rivet:play
		saved.told = {}
		--rivet:end play
	end
	--rivet:hold
	-- `await Garden.hold(user, until: body)`: this server has the save, with
	-- the player here or not, until `ends` runs. Gives it, or nil where it
	-- can't have it.
	for _, saved in kinds do
		saved.hold = function(_, who: any, ends: any): any
			local user = user_of(who)
			local over, session = false, nil
			ends:Connect(function()
				if over then
					return
				end
				over = true
				if session ~= nil then
					session.holds -= 1
					release(saved, session)
				end
			end)
			if over then
				return nil
			end
			session = saved.sessions[user] or saved.loading[user]
			if session == nil then
				session = start(saved, user, nil, 1)
			else
				session.holds += 1
				-- The next write, a moment from now, tells other servers.
				session.due = 0
			end
			while saved.loading[user] == session and not over do
				task.wait()
			end
			if session.epoch ~= crash.epoch then
				hang()
			end
			return if over or not session.live or session.final then nil else session.record
		end
	end
	--rivet:end hold
	--rivet:ask
	-- What a `saved remote fn` was given, as the values it takes.
	local function given_of(ruling: any, given: any): ...any
		local out = {}
		for i, value in ruling.given do
			local fits, v = rivet_decode(value[2], given[value[1]])
			if not fits then
				error(`it was called without a \`{value[1]}\` this version of the game can read`, 0)
			end
			out[i] = v
		end
		return table.unpack(out, 1, #ruling.given)
	end
	-- Runs what one ask is on a record, and keeps its answer.
	local function ruled_on(saved, record, ask: any)
		local ruling = saved.asks[ask.name]
		if ruling == nil then
			error(`another server called \`{ask.name}\`, which this version of the game doesn't have`, 0)
		end
		local out = {}
		ruling.run(out, record, given_of(ruling, ask.given))
		local answer = { at = DateTime.now().UnixTimestamp, ok = true, gives = nil }
		if ruling.gives ~= nil then
			local fits, value = rivet_encode(ruling.gives, out[1], true)
			if not fits then
				error(`what \`{ask.name}\` gave was NaN, infinite or not UTF-8`, 0)
			end
			answer.gives = value
		end
		ask.answer = answer
	end
	local MessagingService = game:GetService("MessagingService")
	-- Tells a server to look at what is asked of a save, or that its ask `id`
	-- is answered. One that never comes costs time and nothing else.
	local function say(server: any, message: { any }, at: number)
		task.spawn(pcall, function()
			if at == crash.epoch then
				MessagingService:PublishAsync(`RivetSaves-{server}`, message)
			end
		end)
	end
	-- Does what is asked of a save this server has, for servers far away and
	-- for this one, oldest first: all that waits in one write, however much
	-- that is, with the answers. What it does is kept apart as a trade's is,
	-- until it is there. One whose lines stop does nothing, and the others
	-- are done again without it, as when one was taken out meanwhile.
	function answer(saved, session)
		if session.answering then
			return
		end
		session.answering = true
		local shape = { fields = saved.fields }
		while true do
			traded(session)
			local here = session.here
			session.here = {}
			if not session.live or session.final or saved.leaving[session.user] == session then
				-- The store knows whether they were done, or who does them.
				for _, ask in here do
					ask.over = true
				end
				break
			end
			local list = here
			for id, open in session.open do
				if not session.did[id] then
					table.insert(list, {
						id = id, at = open.at, n = open.n or 0, name = open.name, given = open.given,
						far = true, from = open.from,
					})
				end
			end
			if #list == 0 then
				break
			end
			table.sort(list, function(a, b)
				if a.at ~= b.at then
					return a.at < b.at
				end
				return a.n < b.n or (a.n == b.n and a.id < b.id)
			end)
			local record = session.record
			local was, before = noted(shape, record), encoded(saved, record)
			local now, i, far = before, 1, false
			while i <= #list do
				local ask = list[i]
				local ran, err = true, nil
				if not ask.stopped then
					ran, err = pcall(ruled_on, saved, record, ask)
				end
				if ran then
					local did = changes(saved, session, now)
					ask.changed, now = did.any, did.after
					far = far or ask.far
					i += 1
				else
					local _, change = split(shape, was, record, true)
					ended(shape, record, change, false)
					was = noted(shape, record)
					now, i = before, 1
					ask.stopped, ask.answer = true, { at = DateTime.now().UnixTimestamp }
					task.spawn(error, err, 0)
				end
			end
			local trade = changes(saved, session, before)
			if trade.any or far then
				local _, change = split(shape, was, record, true)
				trade.asks = list
				session.trade = trade
				shown(saved, record)
				while session.live and trade.did == nil do
					if not save_now(saved, session, true) and trade.did == nil and session.live then
						task.wait(if closing then 1 else 5)
					end
				end
				if trade.did == nil then
					-- Another server took the save, whose key says.
					table.move(list, 1, #list, #session.here + 1, session.here)
					continue
				end
				ended(shape, record, change, trade.did)
				session.trade = nil
				shown(saved, record)
			else
				trade.did = true
			end
			for _, ask in list do
				local ruling = saved.asks[ask.name]
				if not trade.did and not ask.gone then
					if not ask.far then
						table.insert(session.here, ask)
					end
					continue
				end
				if ask.far then
					session.did[ask.id] = true
					say(ask.from, { ask.id }, session.epoch)
				else
					session.heard[ask.id] = true
					ask.did, ask.over = not ask.stopped, true
				end
				if trade.did and ask.changed and ruling.done ~= nil then
					local player = if session.player ~= nil and session.player.Parent ~= nil then session.player else nil
					task.spawn(ruling.done, player, record, given_of(ruling, ask.given))
				end
			end
		end
		session.answering = false
	end
	-- Another server says that it asks something of a save this one has.
	local function look(saved, session)
		if session.looking then
			session.again = true
			return
		end
		session.looking = true
		repeat
			session.again = false
			attempt(function()
				local data, info = renew(saved, "player_" .. session.user)
				if info ~= nil and info:GetMetadata().rivet_lock == session.lock then
					session.open = open_in(asks_in(data))
				end
			end, session.epoch)
		until not session.again or not session.live
		session.looking = false
		answer(saved, session)
	end
	-- By its ask, each thread that waits for an answer: whether to look now.
	local waiting = {}
	task.spawn(function()
		local wait = 1
		while not pcall(function()
			MessagingService:SubscribeAsync(`RivetSaves-{SERVER}`, function(message)
				local id, name, user = table.unpack(message.Data)
				if name == nil then
					if waiting[id] ~= nil then
						waiting[id] = true
					end
					return
				end
				for _, saved in kinds do
					local session = saved.sessions[user]
					if saved.name == name and session ~= nil then
						look(saved, session)
					end
				end
			end)
		end) do
			task.wait(wait)
			wait = math.min(wait * 2, 60)
		end
	end)
	-- The server that has a save is given ANSWER seconds to do what is asked,
	-- and is looked for every LOOK when no message comes.
	local ANSWER, LOOK = 30, 5
	-- Asks something of a user's save, wherever it is: gives whether it was
	-- done, and what it gave.
	local function asking(saved, user: number, ask: any): (boolean, any)
		local at, began = crash.epoch, os.clock()
		local id, key = ask.id, "player_" .. user
		-- What lets go of the save, where this server took it to do it.
		local let_go_of: (() -> ())? = nil
		-- Whether the store may hold the ask: then only it knows whether
		-- that was done. One sent there that nobody said has come may still
		-- come, until the key is written again.
		local there, sent, over = false, false, false
		local function told(why: string): boolean
			warn(`\`{ask.name}\` wasn't done to {saved.name} of user {user}: {why}`)
			return false
		end
		local function go(): (boolean, any)
			while true do
				local session = saved.sessions[user]
				if not there and session ~= nil and session.live and not session.final and saved.leaving[user] == nil then
					ask.did, ask.over = nil, false
					table.insert(session.here, ask)
					-- Once all that is asked now is there.
					task.defer(answer, saved, session)
					while not ask.over do
						task.wait()
					end
					if ask.did ~= nil then
						return ask.did, ask.answer.gives
					end
					there = true
				end
				while saved.leaving[user] ~= nil do
					task.wait()
				end
				local state, answered, wrote_it, on = nil, nil, false, nil
				waiting[id] = false
				local ok = attempt(function()
					answered = asks_in((renew(saved, key))).done[id]
					if answered ~= nil then
						state = "done"
						return
					end
					store(saved):UpdateAsync(key, function(data, info)
						if over or info == nil then
							state = "free"
							return nil
						end
						local meta = info:GetMetadata()
						local lock, asks = meta.rivet_lock, asks_in(data)
						answered, wrote_it, on = asks.done[id], false, asks.on
						if answered ~= nil then
							state = "done"
							return nil
						end
						if lock == nil or DateTime.now().UnixTimestampMillis - wrote_at(data, info, lock) > (if meta.rivet_held then SILENT else STALE) * 1000 then
							state = "free"
						elseif asks.by ~= lock then
							state = "deaf"
						elseif closing or os.clock() - began >= ANSWER then
							state = "late"
						else
							state = "open"
						end
						local has = asks.open[id] ~= nil
						if has == (state == "open") and (has or not sent) then
							return nil
						end
						sent = sent or state == "open"
						-- The key's own time was when its server last wrote.
						if asks.by == lock and asks.since == nil then
							asks.since = info.UpdatedTime
						end
						asks.open[id] = if state == "open"
							then { at = ask.at, n = ask.n, name = ask.name, given = ask.given, from = SERVER }
							else nil
						data.rivet_asks, wrote_it = asks, true
						return data, info:GetUserIds(), meta
					end)
				end, at)
				if ok and wrote_it then
					wrote(at)
				end
				there, sent = not ok or state == "open", sent and not ok
				if not ok then
					task.wait(LOOK)
				elseif state == "done" then
					if answered.ok ~= true then
						return told("its lines stopped on the server that has it, whose log says where")
					end
					return true, answered.gives
				elseif state == "deaf" then
					return told("the server that has it runs a version of the game that can't be asked")
				elseif state == "late" then
					return told(`the server that has it didn't answer in {ANSWER} s`)
				elseif state == "open" then
					say(on, { id, saved.name, user }, at)
					local since = os.clock()
					while not waiting[id] and os.clock() - since < LOOK do
						task.wait()
					end
				elseif closing then
					return told("this server closes")
				else
					-- No server has it, so this one takes it.
					if let_go_of ~= nil then
						let_go_of()
					end
					if saved:hold(user, {
						Connect = function(_, f)
							let_go_of = f
						end,
					}) == nil then
						if os.clock() - began >= ANSWER then
							return told("it didn't load")
						end
						task.wait(1)
					end
				end
			end
		end
		local did, gives = go()
		over, waiting[id] = true, nil
		if let_go_of ~= nil then
			let_go_of()
		end
		return did, gives
	end
	-- `await strike(user, why)`: what it gave, or nil when nobody did it, and
	-- where it gives nothing, whether it was done.
	local asked = 0
	for _, saved in kinds do
		saved.ask = function(_, who: any, name: string, ...: any): any
			local ruling = saved.asks[name]
			local none = if ruling.gives == nil then false else nil
			local given, epoch = {}, crash.epoch
			for i, value in ruling.given do
				local v = select(i, ...)
				if v ~= nil then
					local fits, json = rivet_encode(value[2], v, true)
					if not fits then
						warn(`\`{name}\` wasn't done: its \`{value[1]}\` was NaN, infinite or not UTF-8`)
						task.wait()
						return none
					end
					given[value[1]] = json
				end
			end
			asked += 1
			local over, did, gives = false, false, nil
			-- In a thread of its own: what ends the thread that asked, a
			-- Lifetime or a stop, must not leave it half done.
			local user = user_of(who)
			task.spawn(function()
				did, gives = asking(saved, user, {
					id = HttpService:GenerateGUID(false), name = name, given = given, far = false,
					at = DateTime.now().UnixTimestampMillis / 1000, n = asked,
				})
				over = true
			end)
			repeat
				task.wait()
			until over
			if epoch ~= crash.epoch then
				hang()
			end
			if not did then
				return none
			elseif ruling.gives == nil then
				return true
			end
			local _, value = rivet_decode(ruling.gives, gives)
			return value
		end
	end
	--rivet:end ask
	local function join(player)
		local user = player.UserId
		for _, saved in kinds do
			local loading = saved.loading[user]
			if loading ~= nil then
				loading.player, loading.name, loading.since = player, player.Name, os.clock()
				loading.holder = nil
			else
				start(saved, user, player, 0)
			end
		end
	end
	Players.PlayerAdded:Connect(join)
	-- A purchase of a product: given once, in the player's save, which is
	-- written before Roblox hears it was given. If anything fails, Roblox
	-- is told it is not given yet, and asks again later, on this server or
	-- the next one the player joins.
	if products ~= nil then
		local NOT_YET = Enum.ProductPurchaseDecision.NotProcessedYet
		game:GetService("MarketplaceService").ProcessReceipt = function(info)
			local product = products[info.ProductId]
			if product == nil then
				warn(`a purchase of product {info.ProductId}, which this game doesn't sell, waits`)
				return NOT_YET
			end
			local saved, give = product[1], product[3]
			local player = Players:GetPlayerByUserId(info.PlayerId)
			-- Bought outside the game, it comes as they join: wait for their save.
			local started = os.clock()
			while player ~= nil and player.Parent ~= nil and saved.sessions[info.PlayerId] == nil and os.clock() - started < 60 do
				task.wait(0.5)
			end
			local session = if player ~= nil then saved.sessions[info.PlayerId] else nil
			if session == nil or not session.live then
				return NOT_YET
			end
			local id = tostring(info.PurchaseId)
			if not session.receipts[id] then
				local given, err = pcall(give, player, session.record)
				if not given then
					task.spawn(error, err, 0)
					return NOT_YET
				end
				session.receipts[id] = true
				table.insert(session.bought, id)
				if #session.bought > 100 then
					session.receipts[table.remove(session.bought, 1)] = nil
				end
			end
			if save_now(saved, session) then
				return Enum.ProductPurchaseDecision.PurchaseGranted
			end
			return NOT_YET
		end
	end
	for _, player in Players:GetPlayers() do
		join(player)
	end
	-- Roblox runs the handler that came last first, and this one comes after
	-- the game's: it lets them all run, so they still have the save.
	Players.PlayerRemoving:Connect(function(player)
		task.defer(function()
			for _, saved in kinds do
				local session, loading = saved.sessions[player.UserId], saved.loading[player.UserId]
				if loading ~= nil and loading.player == player then
					loading.player = nil
				end
				if session ~= nil and session.player == player then
					session.player = nil
					release(saved, session)
				end
			end
		end)
	end)
	-- Roblox says this server will restart, for an update or for its own
	-- maintenance, usually some minutes ahead: every save is written at
	-- once, and keeps its lock, since the players are still here.
	game.ServerRestartScheduled:Connect(function()
		for _, saved in kinds do
			for _, session in saved.sessions do
				task.spawn(save, saved, session, false)
			end
		end
	end)
	game:BindToClose(function()
		closing = true
		for _, saved in kinds do
			for _, session in saved.sessions do
				task.spawn(save, saved, session, true)
			end
		end
		local started = os.clock()
		while busy > 0 and os.clock() - started < 25 do
			task.wait(0.1)
		end
	end)
end"#;

/// Player structs: one for each player while they are in the game. Each
/// kind holds every player's by the Player (`of`), made from `fresh` as they
/// join, before any of the game's own handlers of the join run, and for
/// those here when the game starts. `added` runs a handler for each, those
/// here already first. A player's go once every handler of their leave has
/// run. A reset sets each player's keys again from a fresh one, in place, so
/// a name held for one stays good.
///
/// A kind with `@life` fields has their keys, and `life`, which runs its
/// handlers with a player and theirs when one of the player's lives ends:
/// when the Humanoid's health reaches 0 or it dies, when the character is
/// removed or destroyed, whichever comes first, once each character. They
/// run once every handler of that end has, so those still read the life's
/// values. A test's build doesn't hear `Died`, which neither the stand-in
/// nor a Luau execution task fires: a test player dies at 0 health.
pub fn per_player(lives: bool, play: bool) -> String {
    let mut out = String::new();
    let (mut life, mut died) = (true, true);
    for line in PER_PLAYER.lines() {
        match line.trim() {
            "--rivet:life" => life = lives,
            "--rivet:died" => died = !play,
            "--rivet:end life" => life = true,
            "--rivet:end died" => died = true,
            _ if life && died => {
                out.push_str(line);
                out.push('\n');
            }
            _ => {}
        }
    }
    out.pop();
    out
}

const PER_PLAYER: &str = r#"local rivet_joined = {}
local rivet_per_players = {}
local function rivet_per_player(fresh: () -> any, keys: { string }, life: { string }?)
	local handlers = {}
	local kind = { of = {}, fresh = fresh, keys = keys }
	--rivet:life
	if life ~= nil then
		local heard = {}
		kind.life_keys = life
		kind.life_heard = heard
		kind.life = {
			Connect = function(_, f)
				table.insert(heard, f)
			end,
		}
		function kind.life_reset(x: any)
			local new = fresh()
			for _, k in life do
				x[k] = new[k]
			end
		end
	end
	--rivet:end life
	kind.added = {
		Connect = function(_, f)
			table.insert(handlers, f)
			for _, p in rivet_joined do
				local x = kind.of[p]
				if x ~= nil then
					task.spawn(f, p, x)
				end
			end
			return {
				Disconnect = function()
					local i = table.find(handlers, f)
					if i ~= nil then
						table.remove(handlers, i)
					end
				end,
			}
		end,
	}
	kind.handlers = handlers
	table.insert(rivet_per_players, kind)
	return kind
end
local function rivet_join(p: Player)
	if table.find(rivet_joined, p) ~= nil then
		return
	end
	table.insert(rivet_joined, p)
	for _, kind in rivet_per_players do
		local x = kind.fresh()
		kind.of[p] = x
		for _, f in kind.handlers do
			task.spawn(f, p, x)
		end
	end
end
local function rivet_per_player_start()
	local Players = game:GetService("Players")
	--rivet:life
	local function life_ended(p: Player)
		task.defer(function()
			for _, kind in rivet_per_players do
				local x = kind.of[p]
				if x ~= nil and kind.life ~= nil then
					for _, f in kind.life_heard do
						f(p, x)
					end
				end
			end
		end)
	end
	local function watch(p: Player)
		local ends = {}
		local function each(body: Model)
			if ends[body] ~= nil then
				return
			end
			local links = {}
			local ended = false
			local function done()
				if ended then
					return
				end
				ended = true
				ends[body] = nil
				for _, c in links do
					c:Disconnect()
				end
				life_ended(p)
			end
			ends[body] = done
			local function heard(h: Instance)
				if not h:IsA("Humanoid") then
					return false
				end
				local humanoid = h :: Humanoid
				table.insert(links, humanoid:GetPropertyChangedSignal("Health"):Connect(function()
					if humanoid.Health <= 0 then
						done()
					end
				end))
				--rivet:died
				table.insert(links, humanoid.Died:Connect(done))
				--rivet:end died
				if humanoid.Health <= 0 then
					done()
				end
				return true
			end
			local h = body:FindFirstChildOfClass("Humanoid")
			if h == nil or not heard(h) then
				local waiting
				waiting = body.ChildAdded:Connect(function(x)
					if heard(x) then
						waiting:Disconnect()
					end
				end)
				table.insert(links, waiting)
			end
			table.insert(links, body.Destroying:Connect(done))
		end
		p.CharacterAdded:Connect(each)
		p.CharacterRemoving:Connect(function(body)
			local f = ends[body]
			if f ~= nil then
				f()
			end
		end)
		if p.Character ~= nil then
			each(p.Character)
		end
	end
	Players.PlayerAdded:Connect(watch)
	for _, p in Players:GetPlayers() do
		watch(p)
	end
	--rivet:end life
	Players.PlayerAdded:Connect(rivet_join)
	Players.PlayerRemoving:Connect(function(p)
		task.defer(function()
			local i = table.find(rivet_joined, p)
			if i ~= nil then
				table.remove(rivet_joined, i)
			end
			for _, kind in rivet_per_players do
				kind.of[p] = nil
			end
		end)
	end)
	for _, p in Players:GetPlayers() do
		rivet_join(p)
	end
end
local function rivet_reset(kind: any)
	for _, x in kind.of do
		local fresh = kind.fresh()
		for _, k in kind.keys do
			x[k] = fresh[k]
		end
	end
end"#;

pub mod hidden;

/// Properties and blocks that follow what they read (`crate::follow`). Each
/// thing followed has a set of functions, which run in the order they joined
/// it; a change runs `rivet_show` with the set of what it changes, or
/// `rivet_show_sets` with several. A change to one field of one item of a list
/// passes the item and the field too, and a list's kept rows set again only
/// what reads that field; every other function ignores them. One that joins
/// while a set runs waits for the next change; one that leaves is skipped at
/// once, and the set is compacted when half of it has left. A property's
/// function sets the property itself; it leaves when its Instance is
/// destroyed, or when the block that made it is made again or goes; a remade
/// block's, when its owner is, or when a block around it is made again, and
/// then what it made goes too. A block joins before what it makes, so a
/// change remakes it first: a row it takes away never runs on a list that
/// no longer holds its item.
const FOLLOW: &str = r##"local rivet_scope: { any }? = nil
type RivetSet = {
	list: { (any?, string?) -> () },
	live: { [(any?, string?) -> ()]: boolean },
	dead: number,
	one: ((any?, string?) -> ())?,
@hear 	hears: boolean?,
@waits 	block: boolean?,
}
@plain local function rivet_set(): RivetSet
@plain 	return { list = {}, live = {}, dead = 0, one = nil }
@hear local function rivet_set(hears: boolean?): RivetSet
@hear 	return { list = {}, live = {}, dead = 0, one = nil, hears = hears }
end
local function rivet_show_each(set: RivetSet, item: any?, field: any?)
	local list, live = set.list, set.live
	for j = 1, #list do
		local show = list[j]
		if live[show] then
			show(item, field)
		end
	end
end
-- Small enough that Luau writes it in place at -O2.
local function rivet_show(set: RivetSet, item: any?, field: any?)
	local one = set.one
	if one ~= nil then
		one(item, field)
	else
		rivet_show_each(set, item, field)
	end
end
-- What follows several of the changes runs once.
local function rivet_show_sets(item: any?, field: any?, ...: RivetSet)
	local ran = {}
	for i = 1, select("#", ...) do
		local set = select(i, ...)
		local list, live = set.list, set.live
		for j = 1, #list do
			local show = list[j]
			if live[show] and not ran[show] then
				ran[show] = true
				show(item, field)
			end
		end
	end
end
-- A set with one function runs it alone, with no walk.
local function rivet_join(sets: { RivetSet }, show: (any?, string?) -> ())
	for _, set in sets do
		table.insert(set.list, show)
		set.live[show] = true
		set.one = if #set.list - set.dead == 1 then show else nil
	end
end
local function rivet_leave(sets: { RivetSet }, show: (any?, string?) -> ())
	for _, set in sets do
		if set.live[show] then
			set.live[show] = nil
			set.dead += 1
			if set.dead * 2 > #set.list then
				local list = {}
				for _, f in set.list do
					if set.live[f] then
						table.insert(list, f)
					end
				end
				set.list = list
				set.dead = 0
			end
			set.one = nil
			if #set.list - set.dead == 1 then
				for _, f in set.list do
					if set.live[f] then
						set.one = f
					end
				end
			end
		end
	end
end
@hear -- What is being worked out, where it reads what Roblox changes.
@hear local rivet_hearing: any = nil
@hear -- An Instance whose property is read next: what is being worked out is
@hear -- worked out again when its changed signal comes. "+" is what goes in it.
@hear local function rivet_see<T>(item: T, name: string): T
@hear 	local h = rivet_hearing
@hear 	if h ~= nil then
@hear 		local links = h.links[item]
@hear 		if links == nil then
@hear 			links = {}
@hear 			h.links[item] = links
@hear 		end
@hear 		local link = links[name]
@hear 		if link == nil then
@hear 			local one = item :: any
@hear 			local signal = if name == "+" then one.DescendantAdded else one:GetPropertyChangedSignal(name)
@hear 			link = { signal:Connect(h.again), 0 }
@hear 			links[name] = link
@hear 			h.count += 1
@hear 		end
@hear 		if link[2] ~= h.turn then
@hear 			link[2] = h.turn
@hear 			h.seen += 1
@hear 		end
@hear 	end
@hear 	return item
@hear end
@hear -- `work`, listening to what it read last; and what ends that. When none of
@hear -- the sets hears, as when a call gave a plain value, `work` itself.
@hear local function rivet_hear(sets: { RivetSet }, work: () -> (), again: (() -> ())?): (() -> (), (() -> ())?)
@hear 	local hears = false
@hear 	for _, set in sets do
@hear 		hears = hears or set.hears == true
@hear 	end
@hear 	if not hears then
@hear 		return work, nil
@hear 	end
@hear 	local h = { links = {}, turn = 0, count = 0, seen = 0, again = nil :: any }
@hear 	local function leave(all: boolean)
@hear 		for item, links in h.links do
@hear 			for name, link in links do
@hear 				if all or link[2] ~= h.turn then
@hear 					link[1]:Disconnect()
@hear 					links[name] = nil
@hear 					h.count -= 1
@hear 				end
@hear 			end
@hear 			if next(links) == nil then
@hear 				h.links[item] = nil
@hear 			end
@hear 		end
@hear 	end
@hear 	local function run()
@hear 		h.turn += 1
@hear 		h.seen = 0
@hear 		local outer = rivet_hearing
@hear 		rivet_hearing = h
@hear 		local ok, err = pcall(work)
@hear 		rivet_hearing = outer
@hear 		if h.seen < h.count then
@hear 			leave(false)
@hear 		end
@hear 		if not ok then
@hear 			error(err, 0)
@hear 		end
@hear 	end
@hear 	local more = again or run
@hear 	h.again = function()
@hear 		more()
@hear 	end
@hear 	return run, function()
@hear 		leave(true)
@hear 	end
@hear end
local function rivet_follow(instance: Instance, show: () -> (), ...: RivetSet)
@plain 	show()
	local sets = { ... }
@waits 	local told: any, entry: any
@hear 	local quiet
@hear @always 	show, quiet = rivet_hear(sets, show)
@hear @waits 	show, quiet = rivet_hear(sets, show, function()
@hear @waits 		told()
@hear @waits 	end)
@hear 	show()
@waits 	told, entry = rivet_wait(sets, show, instance)
@waits 	rivet_join(sets, told)
@always 	rivet_join(sets, show)
	local function stop()
@waits 		rivet_leave(sets, told)
@waits 		rivet_quit(entry)
@always 		rivet_leave(sets, show)
@hear 		if quiet ~= nil then
@hear 			quiet()
@hear 		end
	end
	-- A block that takes its Instance away stops it at once: Destroying may
	-- come later, after a change it can no longer read.
	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end
	rivet_until({ Disconnect = stop }, instance)
end
@once local function rivet_remake(owner: Instance, body: () -> (), ...: RivetSet)
@costs local function rivet_remake(owner: Instance, body: () -> (), name: string?, ...: RivetSet)
	local sets = { ... }
@waits 	local told: any, entry: any
	local made, inner = {}, {}
	-- What it made goes, with what the blocks inside it made since.
	local function clear(made: { Instance }, inner: { any })
		for _, stop in inner do
			stop()
		end
		table.clear(inner)
		for _, child in made do
			child:Destroy()
		end
		table.clear(made)
	end
	local function run()
		local before = {}
		for _, child in owner:GetChildren() do
			before[child] = true
		end
		local outer = rivet_scope
		rivet_scope = inner
@waits 		local block = rivet_block
@waits 		rivet_block = entry ~= nil
		local ok, err = pcall(body)
@waits 		rivet_block = block
		rivet_scope = outer
		for _, child in owner:GetChildren() do
			if not before[child] then
				table.insert(made, child)
			end
		end
		if not ok then
			error(err, 0)
		end
	end
	local function show()
		clear(made, inner)
		run()
	end
@costs-begin
	if name ~= nil then
		local all = show
		show = function()
			if rivet_clock ~= nil and #made >= 32 then
				rivet_loop(name, all)
			else
				all()
			end
		end
	end
@costs-end
@hear 	local quiet
@hear @always 	body, quiet = rivet_hear(sets, body, show)
@hear @waits 	body, quiet = rivet_hear(sets, body, function()
@hear @waits 		told()
@hear @waits 	end)
	local function stop()
@waits 		rivet_leave(sets, told)
@waits 		rivet_quit(entry)
@always 		rivet_leave(sets, show)
@hear 		if quiet ~= nil then
@hear 			quiet()
@hear 		end
		clear(made, inner)
	end
@waits 	told, entry = rivet_wait(sets, show, owner)
@waits 	rivet_join(sets, told)
@always 	rivet_join(sets, show)
	run()
	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end
	rivet_until({ Disconnect = stop }, owner)
end"##;

/// What the screens on one side need of the runtime.
#[derive(Clone, Copy, Default)]
pub struct Screens {
    /// One reads a property of an Instance (`rivet_see`).
    pub hears: bool,
    /// One waits while its `ScreenGui` is switched off (`hidden`).
    pub waits: bool,
    /// One follows the clock, and what each frame takes is told
    /// (`hidden::COSTS`).
    pub costs: bool,
}

/// [`FOLLOW`], as these screens need it.
pub fn follow(of: Screens) -> String {
    pick(FOLLOW, of)
}

/// An `if` or `match` among an Instance's children: the head gives the number
/// of the part to make, and the children are made again only when it gives
/// another, however often what it reads is set.
const PART: &str = r#"local function rivet_part(owner: Instance, head: () -> number, body: (number) -> (), ...: RivetSet)
	local part = -1
	local turned = rivet_set()
@waits 	turned.block = rivet_block or table.find({ ... }, rivet_clocked) ~= nil
	-- Before the block is made, so that a change makes it again before
	-- anything in it reads what its head asked for.
	local function ask()
		local now = head()
		if now ~= part then
			part = now
			rivet_show(turned)
		end
	end
	rivet_follow(owner, ask, ...)
	rivet_remake(owner, function()
		body(part)
@once 	end, turned)
@costs 	end, nil, turned)
end"#;

/// [`PART`], as these screens need it.
pub fn part_alone(of: Screens) -> String {
    pick(PART, of)
}

/// [`PART`], where the head gives names too: `if let foe = target` gives the
/// part and the foe, and the children are made again only when it gives
/// another part or another foe. `how` says when a name's value is the same:
/// `"is"`, when it is the one it was; for a struct, list or map `"holds"`,
/// when it holds what that did as the children were made, so a change inside
/// it is seen; and `"both"`, where the children change it or ask for it.
const PART_NAMED: &str = r##"local function rivet_part_named(owner: Instance, head: () -> ...any, body: (...any) -> (), how: string, ...: RivetSet)
	local given: { any } = {}
	local was, n = given, 0
	local turned = rivet_set()
@waits 	turned.block = rivet_block or table.find({ ... }, rivet_clocked) ~= nil
	local function ask(...: any)
		local same = n > 0
		n = select("#", ...)
		for i = 1, n do
			local now = (select(i, ...))
			if how ~= "holds" and given[i] ~= now or how ~= "is" and not rivet_same(was[i], now) then
				same = false
			end
		end
		if not same then
			given = { ... }
			was = if how == "is" then given else rivet_copy(given, 0)
			rivet_show(turned)
		end
	end
	local function run()
		ask(head())
	end
	rivet_follow(owner, run, ...)
	rivet_remake(owner, function()
		body(table.unpack(given, 1, n))
@once 	end, turned)
@costs 	end, nil, turned)
end"##;

/// [`PART_NAMED`], as these screens need it.
pub fn part_named(of: Screens) -> String {
    pick(PART_NAMED, of)
}

/// A line as these screens need it: one after `@hear ` where a screen listens
/// to Roblox's own Instances, after `@plain ` where none does; after `@waits `
/// where a screen that is off waits, after `@always ` where none does; after
/// `@costs ` where each frame's cost is told, after `@once ` where it isn't.
fn picked(line: &str, of: Screens) -> Option<&str> {
    let marks = [
        ("@hear ", of.hears),
        ("@plain ", !of.hears),
        ("@waits ", of.waits),
        ("@always ", !of.waits),
        ("@costs ", of.costs),
        ("@once ", !of.costs),
    ];
    for (mark, on) in marks {
        if let Some(rest) = line.strip_prefix(mark) {
            return if on { picked(rest, of) } else { None };
        }
    }
    Some(line)
}

fn pick(text: &str, of: Screens) -> String {
    let mut out = Vec::new();
    let mut on = true;
    for l in text.lines() {
        match l {
            "@costs-begin" => on = of.costs,
            "@costs-end" => on = true,
            _ if on => out.extend(picked(l, of)),
            _ => {}
        }
    }
    out.join("\n")
}

/// What a function's parameter a screen follows was given (`Program::lazy`):
/// the sets a call gives beside the value, joined with those of where the
/// value is read, and a property that follows them, or is set once when the
/// call gave none.
pub const GIVEN: &str = r##"-- The sets a value given to a function follows: those of where it is read,
-- then each list its parameters were given, none when a call gave none.
local function rivet_given(own: { RivetSet }, ...: { RivetSet }?): { RivetSet }
	local out = own
	for i = 1, select("#", ...) do
		local sets = select(i, ...)
		if sets ~= nil then
			if out == own then
				out = table.clone(own)
			end
			table.move(sets, 1, #sets, #out + 1, out)
		end
	end
	return out
end
-- A property that reads what a function was given: it follows the sets its
-- call gave, and is set once when the value given follows nothing.
local function rivet_follow_given(instance: Instance, show: () -> (), sets: { RivetSet }?)
	if sets == nil or #sets == 0 then
		show()
	else
		rivet_follow(instance, show, table.unpack(sets))
	end
end"##;

/// A property that follows the clock is a row of its line's columns, which
/// one function of that line works out every frame: `list[1]` holds each
/// row's Instance, `list[2]` the value it set last, `list[3]` its handle,
/// whose `[1]` is its place, and the rest the names the property reads from
/// around it. A row that goes takes the last one's place, so the columns keep
/// no holes; while the frame's loops run, it goes after them, so no loop
/// loses its place. It gives back the row's handle.
///
/// A line's function is given the columns it goes over: where a screen that
/// is off waits, each screen has its own (`hidden::HIDDEN`), and the handle
/// says which its row is in.
const TICK: &str = r##"@always local rivet_ticking = false
@always local rivet_tick_gone: { () -> () } = {}
@always local function rivet_tick(list: { { any } }, instance: Instance, last: any, ...: any): { number? }
@waits local function rivet_tick(list: { { any } }, instance: Instance, last: any, ...: any): any
	local insts = list[1]
	local n = #insts + 1
@always 	local handle: { number? } = { n }
@waits 	local handle: any = { n, list = list }
	insts[n] = instance
	list[2][n] = last
	list[3][n] = handle
	for k = 1, select("#", ...) do
		list[k + 3][n] = (select(k, ...))
	end
	local function stop()
		if rivet_ticking then
			table.insert(rivet_tick_gone, stop)
			return
		end
		local at = handle[1]
		if at ~= nil then
			handle[1] = nil
@waits 			rivet_tick_out(handle.list, at)
@always 			local m = #insts
@always 			for _, column in list do
@always 				column[at] = column[m]
@always 				column[m] = nil
@always 			end
@always 			if at ~= m then
@always 				list[3][at][1] = at
@always 			end
		end
	end
	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end
	rivet_until({ Disconnect = stop }, instance)
	return handle
end
@always local rivet_tick_runs: { ({ { any } }) -> () } = {}
@always local function rivet_tick_end()
@always 	rivet_ticking = false
@always 	if #rivet_tick_gone > 0 then
@always 		local gone = rivet_tick_gone
@always 		rivet_tick_gone = {}
@always 		for _, stop in gone do
@always 			stop()
@always 		end
@always 	end
@always end
@always @costs local function rivet_tick_line(k: number, list: { { any } })
@always @costs 	if #list[1] >= 32 then
@always @costs 		rivet_loop(rivet_tick_names[k], rivet_tick_runs[k], list)
@always @costs 	else
@always @costs 		rivet_tick_runs[k](list)
@always @costs 	end
@always @costs end
@always -- A frame that stopped on an error ends its rows first. Blocks are made again
@always -- before the rows, some of which may go with them.
@always @native local function rivet_tick_all(set: RivetSet)
@always 	rivet_tick_end()
@always 	if #set.list > 0 then
@always 		rivet_show(set)
@always 	end
@always 	rivet_ticking = true
@always 	for k = 1, #rivet_tick_runs do
@always @costs 		rivet_tick_line(k, rivet_ticks[k])
@always @once 		rivet_tick_runs[k](rivet_ticks[k])
@always 	end
@always 	rivet_tick_end()
@always end"##;

/// [`TICK`], as these screens need it.
pub fn tick(of: Screens) -> String {
    pick(TICK, of)
}

/// A value as it is now, to see later whether something in it changed.
pub const COPY: &str = r##"local function rivet_copy(v: any, depth: number): any
	if typeof(v) ~= "table" then
		return v
	elseif depth > 32 then
		return {}
	end
	local out = {}
	for k, x in v do
		out[k] = rivet_copy(x, depth + 1)
	end
	return out
end"##;

/// Rows kept by their item: `for x in list` among an Instance's children, when
/// each row depends only on `x`. When the list changes, a row whose item is
/// the same as the one it was made for stays, with its Instances and what
/// follows in them; the rest go, and new items get new rows. An item is
/// copied when its row is made, so a change inside it is seen: `"flat"`, a
/// struct whose fields hold no tables, is copied as one table; `"deep"` stops
/// 32 tables deep, and an item deeper than that always gets a new row.
///
/// A row is made by one function, given the item and the row's own table,
/// which holds the stops of what follows inside it and the Instances it made
/// in the owner. A `listed` row names those itself (`rivet_made`), since its
/// lines are the only ones that put anything in the owner; any other has the
/// owner's children read after it is made.
///
/// `fields` names the item's fields a row reads only in properties made with
/// `rivet_field`: a change to one of them in one item (`rivet_show` with the
/// item and the field), or in any the list still holds as it runs again,
/// sets those properties of that item's row again and keeps the row.
///
/// `order` is given where a list lays the rows out: they take the numbers
/// after it as their `LayoutOrder`, each higher than the row's before it, so
/// a row that goes or comes last sets no other's (`crate::order`).
const ROWS: &str = r##"local rivet_row: (any, (any, any, number?) -> (), number?) -> () = nil :: any
local function rivet_made(row: any, instance: Instance)
	if row.made == nil then
		row.made = instance
	elseif row.more == nil then
		row.more = { instance }
	else
		table.insert(row.more, instance)
	end
end
@fields-begin
local function rivet_field(row: any, set: (any) -> (), field: any)
	local fields = row.fields
	if fields == nil then
		row.fields = { [field] = set }
	else
		local before = fields[field]
		fields[field] = if before == nil
			then set
			else function(item)
				before(item)
				set(item)
			end
	end
end
@fields-end
@order-begin
local function rivet_place(r: any, n: number)
	r.at = n
	if r.made ~= nil and r.made:IsA("GuiObject") then
		r.made.LayoutOrder = n
	end
	if r.more ~= nil then
		for _, child in r.more do
			if child:IsA("GuiObject") then
				child.LayoutOrder = n
			end
		end
	end
end
@order-end
@head
	local sets = { ... }
@waits 	local told: any, entry: any
	local flat = copy == "flat"
	local rows = {}
@fields 	-- Each item's row, or false when the item has two.
@fields 	local by_item = {}
	-- What a row made goes, with what follows inside it. When its owner was
	-- destroyed, what is still in the owner went with it.
	local function drop(child: Instance, gone: boolean?)
		if gone then
			local at = child.Parent
			if at == nil or at == owner then
				return
			end
		end
		child:Destroy()
	end
	local function clear(r, gone: boolean?)
		for i = 1, #r do
			r[i]()
		end
		if r.made ~= nil then
			drop(r.made, gone)
		end
		if r.more ~= nil then
			for _, child in r.more do
				drop(child, gone)
			end
		end
	end
	local function run(item: any?, field: any?)
@fields-begin
		-- One item's field changed: its row's properties that read it are
		-- set again, and the row stays. Anything else runs the whole list.
		if field ~= nil and fields ~= nil and fields[field] then
			local r = by_item[item]
			if r then
				r.item[field] = if flat then item[field] else rivet_copy(item[field], 1)
				local setters = r.fields
				local set = setters and setters[field]
				if set ~= nil then
					set(item)
				end
				return
			end
		end
@fields-end
		local old, new, taken = rows, {}, {}
		local known = if listed then nil else {}
		if known ~= nil then
			for _, child in owner:GetChildren() do
				known[child] = true
			end
		end
@fields-begin
		local was = by_item
		by_item = {}
		local function keep(r, item)
			by_item[item] = if by_item[item] == nil then r else false
			table.insert(new, r)
		end
		-- The same item, with other values only in fields that nothing but
		-- its row's properties reads: they are set again, and the row stays.
		local function patch(r, item): boolean
			local copy, changed = r.item, nil
			if fields == nil or type(copy) ~= "table" then
				return false
			end
			for k, v in item do
				if not rivet_same(copy[k], v) then
					if not fields[k] then
						return false
					end
					changed = changed or {}
					table.insert(changed, k)
				end
			end
			for k in copy do
				if item[k] == nil then
					if not fields[k] then
						return false
					end
					changed = changed or {}
					table.insert(changed, k)
				end
			end
			if changed ~= nil then
				for _, k in changed do
					copy[k] = if flat then item[k] else rivet_copy(item[k], 1)
				end
				for _, k in changed do
					local set = r.fields and r.fields[k]
					if set ~= nil then
						set(item)
					end
				end
			end
			return true
		end
@fields-end
		-- A row is kept while its item is the same, and over `enumerate()`
		-- its place too.
		local function stays(r, item: any, place: number?): boolean
@own 			-- One that changes its item, or asks for it, has the very one.
@own 			if own and r.of ~= item then
@own 				return false
@own 			end
			return not taken[r] and r.place == place and rivet_same(r.item, item)
		end
		local function row(item: any, make: (any, any, number?) -> (), place: number?)
			local r = old[#new + 1]
			if r ~= nil and stays(r, item, place) then
				taken[r] = true
@fields 				keep(r, item)
@plain 				table.insert(new, r)
				return
			end
@fields-begin
			r = was[item]
			if r and not taken[r] and r.place == place and patch(r, item) then
				taken[r] = true
				keep(r, item)
				return
			end
@fields-end
			for _, r in old do
				if stays(r, item, place) then
					taken[r] = true
@fields 					keep(r, item)
@plain 					table.insert(new, r)
					return
				end
			end
			r = { item = if flat then table.clone(item) else rivet_copy(item, 0), place = place }
@own 			r.of = item
			local outer = rivet_scope
			rivet_scope = r
			make(item, r, place)
			rivet_scope = outer
			if known ~= nil then
				for _, child in owner:GetChildren() do
					if not known[child] then
						known[child] = true
						rivet_made(r, child)
					end
				end
			end
@fields 			keep(r, item)
@plain 			table.insert(new, r)
		end
		-- A stop in a row leaves the list as it was before this run.
		local outer, scope = rivet_row, rivet_scope
		rivet_row = row
@waits 		local block = rivet_block
@waits 		rivet_block = entry ~= nil
		local ok, err = pcall(body)
		rivet_row, rivet_scope = outer, scope
@waits 		rivet_block = block
		rows = new
		for _, r in old do
			if not taken[r] then
				clear(r)
			end
		end
@order-begin
		if order ~= nil then
			local last = order
			for _, r in new do
				if r.at == nil or r.at <= last then
					rivet_place(r, last + 1)
				end
				last = r.at
			end
			if last > order + 10000 then
				for i, r in new do
					rivet_place(r, order + i)
				end
			end
		end
@order-end
		if not ok then
			error(err, 0)
		end
	end
@costs-begin
	if name ~= nil then
		local all = run
		run = function(item, field)
			if rivet_clock ~= nil and #rows >= 32 then
				rivet_loop(name, all, item, field)
			else
				all(item, field)
			end
		end
	end
@costs-end
@hear 	local quiet
@hear @always 	body, quiet = rivet_hear(sets, body, run)
@hear @waits 	body, quiet = rivet_hear(sets, body, function()
@hear @waits 		told()
@hear @waits 	end)
	local function stop(gone: boolean?)
@waits 		rivet_leave(sets, told)
@waits 		rivet_quit(entry)
@always 		rivet_leave(sets, run)
@hear 		if quiet ~= nil then
@hear 			quiet()
@hear 		end
		for _, r in rows do
			clear(r, gone)
		end
		table.clear(rows)
@fields 		table.clear(by_item)
	end
@waits 	told, entry = rivet_wait(sets, run, owner)
@waits 	rivet_join(sets, told)
@always 	rivet_join(sets, run)
	run()
	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end
	rivet_until({
		Disconnect = function()
			stop(true)
		end,
	}, owner)
end"##;

/// [`ROWS`], with the lines that set one item's field again (`rivet_field`,
/// `rivet_show_item`) when some kept row on this side has them, those that
/// number the rows when a list lays some out, those for a row that holds on
/// to its item itself, and those these screens need (`picked`).
pub fn rows(fields: bool, order: bool, own: bool, of: Screens) -> String {
    let mut out = Vec::new();
    let mut keep = true;
    let mut params = String::new();
    if order {
        params += "order: number?, ";
    }
    if own {
        params += "own: boolean, ";
    }
    if fields {
        params += "fields: { [any]: boolean }?, ";
    }
    if of.costs {
        params += "name: string?, ";
    }
    let head = format!(
        "local function rivet_rows(owner: Instance, body: () -> (), listed: boolean, copy: string, {params}...: RivetSet)"
    );
    for line in ROWS.lines() {
        match line {
            "@fields-begin" => keep = fields,
            "@order-begin" => keep = order,
            "@costs-begin" => keep = of.costs,
            "@fields-end" | "@order-end" | "@costs-end" => keep = true,
            "@head" => out.push(head.as_str()),
            _ if !keep => {}
            _ if ["@hear ", "@waits ", "@always "]
                .iter()
                .any(|m| line.starts_with(m)) =>
            {
                out.extend(picked(line, of));
            }
            _ if line.starts_with("@own ") => {
                out.extend(line.strip_prefix("@own ").filter(|_| own));
            }
            _ => match (line.strip_prefix("@fields "), line.strip_prefix("@plain ")) {
                (Some(l), _) if fields => out.push(l),
                (_, Some(l)) if !fields => out.push(l),
                (None, None) => out.push(line),
                _ => {}
            },
        }
    }
    out.join("\n")
}

/// `Progress.mine` on a client: the record the server sends, copied into the
/// same tables each time, so every name held for it or for what it holds
/// stays good; then what follows it runs.
const MINE: &str = r#"local function rivet_merge(shape: any, old: any, new: any): any
	if type(shape) ~= "table" or shape.cases or shape.tags then
		return new
	elseif shape.maybe then
		if new == nil then
			return nil
		end
		return rivet_merge(shape.maybe, old, new)
	elseif type(old) ~= "table" or type(new) ~= "table" then
		return new
	elseif shape.list then
		local n = #old
		for i, item in new do
			old[i] = rivet_merge(shape.list, old[i], item)
		end
		for i = #new + 1, n do
			old[i] = nil
		end
--rivet:set
	elseif shape.map or shape.set then
--rivet:else set
	elseif shape.map then
--rivet:end set
		for k in old do
			if new[k] == nil then
				old[k] = nil
			end
		end
		for k, item in new do
--rivet:set
			old[k] = if shape.set then true else rivet_merge(shape.map, old[k], item)
--rivet:else set
			old[k] = rivet_merge(shape.map, old[k], item)
--rivet:end set
		end
	else
		for _, field in shape.fields do
			old[field[1]] = rivet_merge(field[2], old[field[1]], new[field[1]])
		end
	end
	return old
end
local function rivet_mine(name: string, fresh: () -> any, fields: { any }, ...: RivetSet)
	local shows = { ... }
	local mine = { record = fresh() }
	local remote = game:GetService("ReplicatedStorage"):WaitForChild("RivetSaved"):WaitForChild(name)
	remote.OnClientEvent:Connect(function(raw)
		if type(raw) ~= "table" then
			return
		end
		local record = mine.record
		local gone = raw["-nil"]
		for _, field in fields do
			local v = raw[field[1]]
			if v == nil and type(gone) == "table" and type(field[2]) == "table" and field[2].maybe
				and table.find(gone, field[1]) then
				record[field[1]] = nil
			elseif v ~= nil then
				local fits, value = rivet_decode(field[2], v)
				if fits then
					record[field[1]] = rivet_merge(field[2], record[field[1]], value)
				end
			end
		end
		-- With nothing that follows a field, `rivet_show_sets` isn't written.
		if #shows > 0 then
			rivet_show_sets(nil, nil, table.unpack(shows))
		end
	end)
	return mine
end"#;

/// The tests' module, off Roblox: a Vector3 is Luau's vector, as on Roblox,
/// made through a stand-in of `Vector3.new`; `rivet_expect` stops a test
/// with where it failed and, for a comparison, both sides.
/// What a Result needs: the mark an `Err`'s table holds first, so it is told
/// from an `Ok` holding a table, and `==` on two Results.
pub const RESULT: &str = r#"local rivet_err = table.freeze({})
local function rivet_result_eq(a: any, b: any): boolean
	local err = type(a) == "table" and a[1] == rivet_err
	if err ~= (type(b) == "table" and b[1] == rivet_err) then
		return false
	end
	if err then
		return a[2] == b[2]
	end
	return a == b
end"#;

/// What a module of tests has besides the tests, off Roblox or on it:
/// `rivet_expect`, which fails a test and shows both sides of a comparison.
pub const EXPECT: &str = r#"local function rivet_shown(v: any, how: string): string
	if string.sub(how, 1, 1) == "R" then
		local bar = string.find(how, "|", 1, true) :: number
		if type(v) == "table" then
			return `Err({rivet_shown(v[2], string.sub(how, bar + 1))})`
		end
		return `Ok({rivet_shown(v, string.sub(how, 2, bar - 1))})`
	elseif how == "u" then
		return ""
	elseif v == nil then
		return "nil"
	elseif string.sub(how, 1, 1) == "e" then
		return "." .. string.split(string.sub(how, 2), ",")[v + 1]
	elseif how == "s" then
		return string.format("%q", v)
	elseif how == "v" then
		return `Vector3({v.X}, {v.Y}, {v.Z})`
	end
	return tostring(v)
end
local function rivet_expect(at: string, what: string, l: any?, r: any?, lhow: string?, rhow: string?): never
	local text = `{at}: {what}`
	if lhow ~= nil then
		text ..= `\n  left:  {rivet_shown(l, lhow)}\n  right: {rivet_shown(r, rhow :: string)}`
	end
	error({ rivet_expect = text }, 0)
end"#;

/// The places a test's stop passed through, a line each below its message,
/// which `tests::stopped` names in Rivet: of the thread that stopped, or of
/// the running one, called by `xpcall`'s handler, down to the function
/// `last`. A stop `rivet_thread` reported names them already.
pub const WHERE: &str = r#"local function rivet_where(message: any, thread: thread?, last: any, own: { [any]: any }?): any
	local failed = type(message) == "table" and message.rivet_expect
	local text = failed or message
	if type(text) ~= "string" or string.find(text, "\n  in the ", 1, true) then
		return message
	end
	local out = { text }
	local level = if thread == nil then 3 else 0
	while true do
		local s, l, name, f
		if thread == nil then
			s, l, name, f = debug.info(level, "slnf")
		else
			s, l, name, f = debug.info(thread, level, "slnf")
		end
		if s == nil then
			break
		end
		-- `own` are Rivet's own calls, `rivet_play.join`: a stop in one is the line's that called it.
		local rivets = false
		for _, g in own or {} do
			rivets = rivets or f == g
		end
		if l > 0 and not rivets then
			local how = if l < debug.info(f, "l") then "called in" else "in"
			table.insert(out, if name ~= "" then `  at {s}:{l}, {how} {name}` else `  at {s}:{l}`)
		end
		if f == last then
			break
		end
		level += 1
	end
	local all = table.concat(out, "\n")
	return if failed then { rivet_expect = all } else all
end"#;

/// The tests' own stand-ins off Roblox: a Vector3 made by Luau's vector, a
/// `warn` that prints, and a clock of their own. A test that waits moves the clock to the next thread
/// due, in frames of 1/60 s, and runs nothing in between, so a minute of game
/// time takes no time at all. `task` is Roblox's on that clock, and `os.clock`
/// and `os.time` read it. Threads due at the same frame run in the order they
/// began to wait. A stop in any thread, as in the test's own lines, fails the
/// test.
pub const TESTS: &str = r#"local Vector3 = {
	new = function(x: number?, y: number?, z: number?): vector
		return vector.create(x or 0, y or 0, z or 0)
	end,
	zero = vector.zero,
	one = vector.one,
	xAxis = vector.create(1, 0, 0),
	yAxis = vector.create(0, 1, 0),
	zAxis = vector.create(0, 0, 1),
	-- What `a.Lerp(b, t)`, `a.Min(b)` and `a.Max(b)` are written as here.
	Lerp = function(a: vector, b: vector, t: number): vector
		return a + (b - a) * t
	end,
	Min = function(a: vector, ...: vector): vector
		local x, y, z = a.x, a.y, a.z
		for _, b in { ... } do
			x = if x < b.x then x else b.x
			y = if y < b.y then y else b.y
			z = if z < b.z then z else b.z
		end
		return vector.create(x, y, z)
	end,
	Max = function(a: vector, ...: vector): vector
		local x, y, z = a.x, a.y, a.z
		for _, b in { ... } do
			x = if x > b.x then x else b.x
			y = if y > b.y then y else b.y
			z = if z > b.z then z else b.z
		end
		return vector.create(x, y, z)
	end,
}
local function warn(...: any)
	print("warning:", ...)
end
-- The frame the test's clock is at, the threads waiting for a later one as
-- {frame, order, thread, values}, and the first stop of any thread.
local rivet_frame, rivet_waiting, rivet_order, rivet_stop = 0, {}, 0, nil
local rivet_epoch = os.time()
local function rivet_resume(thread: thread, ...: any)
	local ok, message = coroutine.resume(thread, ...)
	if not ok and rivet_stop == nil then
		rivet_stop = { rivet_where(message, thread, nil) }
	end
end
local function rivet_later(frames: number, thread: thread, ...: any)
	rivet_order += 1
	table.insert(rivet_waiting, { rivet_frame + frames, rivet_order, thread, table.pack(...) })
end
-- Roblox resumes a wait on the first frame at or past its time, and never
-- on the frame it began.
local function rivet_frames(seconds: number?): number
	return math.max(1, math.ceil((seconds or 0) * 60 - 1e-9))
end
local function rivet_new(f: any): thread
	return if type(f) == "thread" then f else coroutine.create(f)
end
local task = {
	wait = function(seconds: number?): number
		local frames = rivet_frames(seconds)
		rivet_later(frames, coroutine.running())
		coroutine.yield()
		return frames / 60
	end,
	spawn = function(f: any, ...: any): thread
		local thread = rivet_new(f)
		rivet_resume(thread, ...)
		return thread
	end,
	defer = function(f: any, ...: any): thread
		local thread = rivet_new(f)
		rivet_later(0, thread, ...)
		return thread
	end,
	delay = function(seconds: number?, f: any, ...: any): thread
		local thread = rivet_new(f)
		rivet_later(rivet_frames(seconds), thread, ...)
		return thread
	end,
	cancel = function(thread: thread)
		for i, w in rivet_waiting do
			if w[3] == thread then
				table.remove(rivet_waiting, i)
				break
			end
		end
		coroutine.close(thread)
	end,
}
local os = table.clone(os)
function os.clock(): number
	return rivet_frame / 60
end
function os.time(): number
	return rivet_epoch + rivet_frame // 60
end
-- `Moment.now()`, on the same clock. Roblox's server time moves between two
-- reads in one frame, by about a microsecond, so each read is a microsecond
-- past the last.
local rivet_now_last = 0
local function rivet_now(): number
	rivet_now_last = math.max(rivet_now_last + 1e-6, rivet_epoch + rivet_frame / 60)
	return rivet_now_last
end
-- A handler, timer or `spawn` block: a stop in it names where it started.
local function rivet_thread(
	started: string,
	f: (...any) -> ...any,
	_timed: boolean?,
	stopped: ((...any) -> ())?
): (...any) -> ()
	return function(...)
		local ok, message = pcall(f, ...)
		if not ok then
			if stopped then
				pcall(stopped, ...)
			end
			if type(message) == "table" and message.rivet_expect then
				message.rivet_expect ..= `\n  in the {started}`
			else
				message = `{message}\n  in the {started}`
			end
			error(message, 0)
		end
	end
end"#;

/// A `bench`'s `measure` loop, in the tests' module, before `TESTS`, so its
/// clock is the machine's. With no budget, as `rivet test` runs it, the loop
/// runs once. With one, its second value, as `rivet bench` runs it, the loop
/// runs in batches, each long enough for the clock to time, the batch
/// doubling until it is, until the budget's seconds are spent and five
/// batches are timed; each batch's time a run is one sample. Only a batch's
/// end reads the clock, so a run costs the loop one call and a count.
pub const BENCH: &str = r#"local rivet_clock = os.clock
local rivet_budget: number? = tonumber((select(2, ...)))
local rivet_bench: any = nil
local function rivet_measuring(): boolean
	local b = rivet_bench
	if b == nil then
		local now = rivet_clock()
		rivet_bench = { runs = 0, count = 0, batch = 1, from = now, at = now, samples = {} }
		return true
	end
	b.runs += 1
	local budget = rivet_budget
	if budget == nil then
		return false
	end
	local count = b.count + 1
	if count < b.batch then
		b.count = count
		return true
	end
	local now = rivet_clock()
	local took = now - b.at
	b.count = 0
	if took < 0.002 then
		b.batch *= 2
	else
		table.insert(b.samples, took / b.batch)
	end
	local spent = now - b.from
	if (spent >= budget and #b.samples >= 5) or (spent >= budget * 10 and #b.samples >= 1) then
		return false
	end
	b.at = rivet_clock()
	return true
end
-- How the bench went, after `--rivet--`: as a test, `ok`; timed, `bench`,
-- then the middle sample, the first and third quarter's, and the runs.
local function rivet_benched(): string
	local b = rivet_bench
	if b == nil then
		return "--rivet--\nerror\nthe bench ended before its `measure` block"
	end
	if rivet_budget == nil then
		return "--rivet--\nok"
	end
	local s = b.samples
	if #s == 0 then
		return "--rivet--\nerror\nthe bench's `measure` block ran no full batch"
	end
	table.sort(s)
	local function at(q: number): number
		return s[math.clamp(math.round(q * (#s - 1)) + 1, 1, #s)]
	end
	return `--rivet--\nbench\n{at(0.5)}\n{at(0.25)}\n{at(0.75)}\n{b.runs}`
end"#;

/// A `bench`'s `measure` loop in the game with its tests on Roblox: once,
/// as a test.
pub const BENCH_ONCE: &str = r#"local rivet_measured = false
local function rivet_measuring(): boolean
	rivet_measured = not rivet_measured
	return rivet_measured
end"#;

/// A client's copy of its saved struct in a story: its defaults, which the
/// story may change; no server sends it.
pub const MINE_STORY: &str = r#"local function rivet_mine(_name: string, fresh: () -> any, _fields: { any }, ...: any)
	return { record = fresh() }
end"#;

/// The end of the client's module with its stories: with a story's number
/// as its first value it shows that story, and with none it lists them. The
/// screen the story gives goes into a ScreenGui, unless it is one, in the
/// StarterGui, as a player's would; then each Instance in it is printed a
/// line each, indented by depth: its class, its name where it isn't the
/// class's, its text, and where it sits and how big it is.
pub const STORIES: &str = r#"local rivet_pick = tonumber((...))
if rivet_pick == nil then
	for _, s in rivet_stories do
		print(s[1])
	end
	return nil
end
local rivet_shown = rivet_stories[rivet_pick][2]()
if not rivet_shown:IsA("LayerCollector") then
	local screen = Instance.new("ScreenGui")
	screen.Name = "Story"
	rivet_shown.Parent = screen
	rivet_shown = screen
end
rivet_shown.Parent = game:GetService("Players").LocalPlayer.PlayerGui
-- What opens with a motion has opened.
task.wait(1)
-- A UDim2 as written: a 32-bit scale to 6 digits, so 0.7 shows as 0.7.
local function rivet_udim2(u: UDim2): string
	local function scale(x: number): string
		return tostring(tonumber(string.format("%.6g", x)))
	end
	return `\{{scale(u.X.Scale)}, {u.X.Offset}}, \{{scale(u.Y.Scale)}, {u.Y.Offset}}`
end
local function rivet_line(x: Instance, depth: number)
	local parts = { string.rep("  ", depth) .. x.ClassName }
	if x.Name ~= x.ClassName then
		table.insert(parts, `"{x.Name}"`)
	end
	if x:IsA("TextLabel") or x:IsA("TextButton") or x:IsA("TextBox") then
		table.insert(parts, `text "{x.Text}"`)
	end
	if x:IsA("ImageLabel") or x:IsA("ImageButton") then
		table.insert(parts, `image {x.Image}`)
	end
	if x:IsA("GuiObject") then
		if x.Position ~= UDim2.new(0, 0, 0, 0) then
			table.insert(parts, `at {rivet_udim2(x.Position)}`)
		end
		table.insert(parts, `size {rivet_udim2(x.Size)}`)
		if not x.Visible then
			table.insert(parts, "hidden")
		end
	end
	print(table.concat(parts, "  "))
	-- Of a long run of bare Frames, as a map is drawn with, the first few.
	local bare = 0
	local function rest()
		if bare > 8 then
			print(`{string.rep("  ", depth + 1)}and {bare - 8} more like it`)
		end
		bare = 0
	end
	for _, child in x:GetChildren() do
		if child.ClassName == "Frame" and child.Name == "Frame" and #child:GetChildren() == 0 then
			bare += 1
		else
			rest()
		end
		if bare <= 8 then
			rivet_line(child, depth + 1)
		end
	end
	rest()
end
print("--rivet-story--")
rivet_line(rivet_shown, 0)
rivet_s.story_shown(rivet_shown)
return nil"#;

/// The end of the tests' module: it runs the test whose number is its first
/// value, and says how it went after a line `--rivet--`. With none, the
/// module's first lines print each test's name, one a line. The test runs as
/// a thread, and while it waits the clock moves to the next thread due. A test
/// ends when its own lines do; threads still waiting then never run.
pub const TEST_RUNNER: &str = r#"local rivet_pick = tonumber((...)) :: number
do
	local test = coroutine.create(rivet_tests[rivet_pick][2])
	rivet_resume(test)
	while rivet_stop == nil and coroutine.status(test) ~= "dead" do
		local soonest = 0
		for i, w in rivet_waiting do
			local s = rivet_waiting[soonest]
			if s == nil or w[1] < s[1] or (w[1] == s[1] and w[2] < s[2]) then
				soonest = i
			end
		end
		if soonest == 0 then
			rivet_stop = { "the test waits for something no thread will do" }
			break
		end
		local w = table.remove(rivet_waiting, soonest)
		if w[1] > 5184000 then
			rivet_stop = { "the test waited past a day of game time" }
			break
		end
		rivet_frame = w[1]
		rivet_resume(w[3], table.unpack(w[4], 1, w[4].n))
	end
	local stop = rivet_stop and rivet_stop[1]
	local checked = rivet_tests[rivet_pick][5]
	if stop == nil and checked ~= nil and not checked[1] then
		print("--rivet--\nunchecked\n" .. rivet_tests[rivet_pick][4])
	elseif stop == nil then
		print(if rivet_tests[rivet_pick][3] then rivet_benched() else "--rivet--\nok")
	elseif type(stop) == "table" and stop.rivet_expect then
		print("--rivet--\nexpect\n" .. stop.rivet_expect)
	else
		print("--rivet--\nerror\n" .. tostring(stop))
	end
end
return nil"#;

/// A test on Roblox runs as a Luau execution task: the game's server module
/// is the body of `rivet_program(game, Instance, InstanceHandle, rivet_play)`,
/// and this follows it. It stands in for `Players`, whose players are tables, and for
/// RemoteEvents, which the test fires as a player's client and reads what
/// was sent; everything else is the real server's. It starts the game, runs
/// the test `RIVET_PICK` names, and prints how it went after `--rivet--`. A
/// stop in any thread fails the test, and so does a test still running after
/// RIVET_LIMIT seconds. RIVET_STORES gives it data stores with the limits of a
/// server with its players: on Roblox those of its own (`OWN_STORES`), which
/// are emptied afterwards, and otherwise the stand-in's.
pub const PLAY: &str = r#"local rivet_real_game, rivet_real_instance = game, Instance
local rivet_players_real = game:GetService("Players")
local function rivet_signal()
	local s = { list = {} }
	function s.Connect(_, f)
		local c = { Connected = true, f = f }
		function c.Disconnect(self)
			self.Connected = false
		end
		table.insert(s.list, c)
		return c
	end
	function s.Once(self, f)
		local c
		c = s.Connect(self, function(...)
			c:Disconnect()
			f(...)
		end)
		return c
	end
	function s.Wait()
		local me = coroutine.running()
		s.Once(s, function(...)
			task.spawn(me, ...)
		end)
		return coroutine.yield()
	end
	-- As on Roblox, the one that came last runs first.
	function s.fire(...)
		local list = table.clone(s.list)
		for i = #list, 1, -1 do
			if list[i].Connected then
				task.spawn(list[i].f, ...)
			end
		end
	end
	return s
end
-- The stand-in server's own players and remotes, which are Instances (`standin/people.luau`). On Roblox there are none,
-- and tables stand for them.
local rivet_here = RIVET_HERE
local rivet_list = {}
local rivet_ids = {}
local rivet_used = {}
local rivet_stand = {
	PlayerAdded = rivet_signal(),
	PlayerRemoving = rivet_signal(),
	LocalPlayer = nil,
}
function rivet_stand.GetPlayers()
	return table.clone(rivet_list)
end
function rivet_stand.GetPlayerByUserId(_, id)
	-- Roblox takes a `User` or its number.
	id = if typeof(id) == "User" then id.Id else id
	for _, p in rivet_list do
		if p.UserId == id then
			return p
		end
	end
	return nil
end
function rivet_stand.GetPlayerFromCharacter(_, body)
	for _, p in rivet_list do
		if body ~= nil and p.rivet_held.Character == body then
			return p
		end
	end
	return nil
end
-- A test player's id is no account of Roblox's, so its name is said here.
function rivet_stand.GetNameFromUserIdAsync(_, id)
	task.wait()
	for name, one in rivet_ids do
		if one == id then
			return name
		end
	end
	return rivet_players_real:GetNameFromUserIdAsync(id)
end
setmetatable(rivet_stand, {
	__index = function(_, k)
		local v = rivet_players_real[k]
		if type(v) == "function" then
			return function(_, ...)
				return v(rivet_players_real, ...)
			end
		end
		return v
	end,
})
local rivet_remotes = {}
-- What was sent through a remote, for a test to read.
local function rivet_wire(r)
	return if rivet_here ~= nil then rivet_here.kept(r) else r
end
-- Tells of a player's event, or of the service's.
local function rivet_tell(x, name, ...)
	if rivet_here ~= nil then
		rivet_here.tell(x, name, ...)
	else
		x[name].fire(...)
	end
end
-- A player's character as it is, also where asking for one that isn't there is written down.
local function rivet_body(p)
	return if rivet_here ~= nil then rivet_here.body(p) else p.rivet_held.Character
end
-- A call a remote sent, `to` a player or, `false`, to all. A test reads the
-- newest to each player (`rivet_play_sent`), so the ones before are let go now
-- and then, except while a call waits for its answer.
local function rivet_keep_sent(r, to, values)
	r = rivet_wire(r)
	table.insert(r.sent, { to, values, if RIVET_WEIGH and not to then table.clone(rivet_list) else nil })
	if #r.sent < r.room or r.asks > 0 or RIVET_WEIGH then
		return
	end
	local kept, seen = {}, {}
	for i = #r.sent, 1, -1 do
		local s = r.sent[i]
		if s[1] == false or not seen[s[1]] then
			table.insert(kept, 1, s)
			seen[s[1]] = true
		end
		if s[1] == false then
			break
		end
	end
	r.sent, r.room = kept, math.max(64, #kept * 2)
end
-- The test's player, also where the code gave Roblox's own Instance of them.
local function rivet_whose(p)
	for _, q in rivet_list do
		if q.rivet_root == p then
			return q
		end
	end
	return p
end
local function rivet_remote(class)
	local r = { ClassName = class, Name = class, Parent = nil, handlers = {}, sent = {}, room = 64, asks = 0 }
	table.insert(rivet_remotes, r)
	if rivet_sides ~= nil then
		rivet_sides.remote(r)
	end
	r.OnServerEvent = {
		Connect = function(_, f)
			table.insert(r.handlers, f)
			return { Connected = true, Disconnect = function() end }
		end,
	}
	function r.FireClient(_, p, ...)
		p = rivet_whose(p)
		rivet_keep_sent(r, p, table.pack(...))
		if rivet_sides ~= nil then
			rivet_sides.call(r, p, ...)
		end
	end
	function r.FireAllClients(_, ...)
		rivet_keep_sent(r, false, table.pack(...))
		if rivet_sides ~= nil then
			rivet_sides.call(r, nil, ...)
		end
	end
	function r.IsA(_, c)
		return c == class or c == "Instance"
	end
	return r
end
local rivet_stand_instance = {
	new = function(class, parent)
		if class == "RemoteEvent" or class == "UnreliableRemoteEvent" then
			return rivet_remote(class)
		end
		return rivet_real_instance.new(class, parent)
	end,
	fromExisting = rivet_real_instance.fromExisting,
}
-- A test player and a remote are tables here, whose handle Roblox won't make.
local rivet_real_handle = InstanceHandle
local rivet_stand_handle = {
	new = function(i)
		if type(i) ~= "table" then
			return rivet_real_handle.new(i)
		end
		return {
			rivet_handle = true,
			Get = function()
				return i
			end,
		}
	end,
}
local rivet_stores = RIVET_STORES
local rivet_stand_game = setmetatable({
	GetService = function(_, name)
		if name == "Players" then
			return rivet_stand
		elseif name == "DataStoreService" then
			return rivet_stores.service
		end
		return rivet_real_game:GetService(name)
	end,
}, {
	__index = function(_, k)
		local v = rivet_real_game[k]
		if type(v) == "function" then
			return function(_, ...)
				return v(rivet_real_game, ...)
			end
		end
		return v
	end,
})
local rivet_play = { kinds = {}, game = rivet_real_game }
-- Roblox's own script `Health` in every body, which a game replaces by one of that name: a hundredth of `MaxHealth` comes
-- back each second.
local function rivet_play_heals(body, humanoid)
	local health = body:FindFirstChild("Health")
	if health == nil then
		health = rivet_real_instance.new("Script")
		health.Name = "Health"
		health.Parent = body
		task.spawn(function()
			while health.Parent == body and not health.Disabled do
				if humanoid.Health > 0 and humanoid.Health < humanoid.MaxHealth then
					local dt = task.wait(1)
					if health.Parent == body and not health.Disabled and humanoid.Health > 0 then
						humanoid.Health = math.min(humanoid.Health + dt * humanoid.MaxHealth / 100, humanoid.MaxHealth)
					end
				else
					humanoid.HealthChanged:Wait()
				end
			end
		end)
	end
end
-- A test player's body, standing at `at`: a root, a head and a Humanoid, and what Roblox's server gives every body
-- (as Studio's play mode showed it, 0.751, 2026-12-21).
local function rivet_play_body(p, at)
	-- A game's own body for everybody, as on Roblox.
	local starts = rivet_real_game:GetService("StarterPlayer")
	local own = starts:FindFirstChild("StarterCharacter")
	local body, humanoid
	if own ~= nil then
		body = own:Clone()
		body.Name = p.Name
		body:PivotTo(CFrame.new(at))
		humanoid = body:FindFirstChildOfClass("Humanoid")
	else
		body = rivet_real_instance.new("Model")
		body.Name = p.Name
		local root = rivet_real_instance.new("Part")
		root.Name = "HumanoidRootPart"
		root.Size = Vector3.new(2, 2, 1)
		root.Anchored = true
		root.CanCollide = false
		root.CFrame = CFrame.new(at)
		root.Parent = body
		local head = rivet_real_instance.new("Part")
		head.Name = "Head"
		head.Size = Vector3.new(2, 1, 1)
		head.Anchored = true
		head.CanCollide = false
		head.CFrame = CFrame.new(at + Vector3.new(0, 1.5, 0))
		head.Parent = body
		humanoid = rivet_real_instance.new("Humanoid")
		humanoid.RequiresNeck = false
		humanoid.BreakJointsOnDeath = false
		humanoid.UseJumpPower, humanoid.WalkSpeed = starts.CharacterUseJumpPower, starts.CharacterWalkSpeed
		humanoid.JumpHeight, humanoid.JumpPower = starts.CharacterJumpHeight, starts.CharacterJumpPower
		humanoid.MaxSlopeAngle = starts.CharacterMaxSlopeAngle
		humanoid.Parent = body
		body.PrimaryPart = root
		if rivet_here ~= nil then
			rivet_here.stands(p, root)
			rivet_here.stands(p, head)
		end
	end
	local scripts = starts:FindFirstChildOfClass("StarterCharacterScripts")
	for _, one in if scripts ~= nil then scripts:GetChildren() else {} do
		local copy = one:Clone()
		if copy ~= nil then
			copy.Parent = body
		end
	end
	if humanoid ~= nil then
		humanoid.DisplayName = p.DisplayName
		if humanoid:FindFirstChildOfClass("Animator") == nil then
			rivet_real_instance.new("Animator").Parent = humanoid
		end
		rivet_play_heals(body, humanoid)
	end
	if body:FindFirstChild("Animate") == nil then
		local animate = rivet_real_instance.new("LocalScript")
		animate.Name = "Animate"
		animate.Parent = body
	end
	body.Archivable = false
	return body, own ~= nil
end
-- The players whose character the game read when they had none, for as long as anything knows them.
local rivet_bodiless = setmetatable({}, { __mode = "k" })
-- Where each who joined stands at first. Who joined without a place has none, and no body.
local rivet_place = setmetatable({}, { __mode = "k" })
-- As on Roblox: the old body's `CharacterRemoving`, it leaves the world and is destroyed a second on, then `CharacterAdded`
-- for a new one, which stands where the old one stood, and the first where the test said.
function rivet_play.load(p, at)
	local old = p.Character
	if old ~= nil then
		local root = old:FindFirstChild("HumanoidRootPart")
		if root ~= nil then
			at = at or root.Position
		end
		rivet_tell(p, "CharacterRemoving", old)
		old.Parent = nil
		task.delay(1, function()
			old:Destroy()
		end)
	end
	-- A body, and with it the bag and the screens of a new life.
	local body, own = rivet_play_body(p, at or rivet_place[p] or Vector3.zero)
	if rivet_here ~= nil then
		rivet_here.packs(p)
		rivet_here.set(p, "Character", body, own)
	else
		p.Character = body
	end
	body.Parent = workspace
	rivet_tell(p, "CharacterAdded", body)
end
local function rivet_person(name, id, locale)
	if rivet_here ~= nil then
		return rivet_here.person(name, id, locale)
	end
	local root = rivet_real_instance.new("Folder")
	root.Name = name
	local p = {
		Name = name, DisplayName = name, UserId = id, Parent = nil, Character = nil, Team = nil,
		Neutral = true, AccountAge = 0, ClassName = "Player", rivet_root = root, LocaleId = locale or "en-us",
		Destroying = rivet_signal(), CharacterAdded = rivet_signal(), CharacterRemoving = rivet_signal(),
		Chatted = rivet_signal(), DescendantAdded = root.DescendantAdded, ChildAdded = root.ChildAdded,
		Presence = Enum.PlayerPresence.Loading, rivet_presence = rivet_signal(),
	}
	local pack = rivet_real_instance.new("Backpack")
	pack.Parent = root
	for _, m in { "FindFirstChild", "FindFirstChildOfClass", "FindFirstChildWhichIsA", "WaitForChild",
		"GetChildren", "GetDescendants", "GetAttribute", "SetAttribute", "GetAttributes",
		"GetAttributeChangedSignal" } do
		p[m] = function(_, ...)
			return root[m](root, ...)
		end
	end
	-- What a test player starts without, its character and team, tells when
	-- it is set, as its Presence does.
	local held, told = {}, { Presence = p.rivet_presence }
	p.rivet_held = held
	function p.GetPropertyChangedSignal(_, name)
		told[name] = told[name] or rivet_signal()
		return told[name]
	end
	function p.IsA(_, class)
		return class == "Player" or class == "Instance"
	end
	function p.GetFullName()
		return "Players." .. name
	end
	-- A test player sends nothing over a network, unless `--ping` gives one.
	function p.GetNetworkPing()
		return if rivet_sides ~= nil then rivet_sides.ping() else 0
	end
	function p.IsDescendantOf(_, x)
		return x == rivet_stand or x == rivet_stand_game
	end
	function p.Kick()
		task.spawn(rivet_play.leave, p)
	end
	-- From the head, and 0 without a character, as on Roblox.
	function p.DistanceFromCharacter(_, point)
		local head = p.Character and p.Character:FindFirstChild("Head")
		return if head ~= nil then (head.Position - point).Magnitude else 0
	end
	function p.LoadCharacterAsync()
		rivet_play.load(p)
	end
	return setmetatable(p, {
		__tostring = function()
			return name
		end,
		__index = function(_, key)
			local v = held[key]
			if v == nil and key == "Character" then
				rivet_bodiless[p] = true
			elseif v == nil and key ~= "Team" and key ~= "Parent" and type(key) == "string" and string.sub(key, 1, 6) ~= "rivet_" then
				-- Nil would be an answer, and Roblox's is another. A `Team` of nil is one, and so is the `Parent` of who left.
				error(`a test's player can't say what \`Player.{key}\` is: on Roblox it is no real player, whom only a person makes. Run the test here, without --roblox`, 2)
			end
			return v
		end,
		__newindex = function(_, key, v)
			held[key] = v
			if told[key] ~= nil then
				told[key].fire()
			end
		end,
	})
end
function rivet_play.is_player(v)
	if rivet_here ~= nil then
		return rivet_here.is_player(v)
	end
	return type(v) == "table" and v.rivet_root ~= nil
end
function rivet_play.real(v)
	if type(v) == "table" and v.rivet_root ~= nil then
		return v.rivet_root
	end
	return v
end
-- The test player an Instance stands in for, or the Instance itself.
function rivet_play.player_of(v)
	if rivet_here ~= nil then
		return v
	end
	for _, p in rivet_used do
		if p.rivet_root == v then
			return p
		end
	end
	return v
end
function rivet_play.join(name, at, loading, locale)
	local id = rivet_ids[name]
	if id == nil then
		id = 4000000000 + math.random(1, 999999999)
		rivet_ids[name] = id
	end
	local p = rivet_person(name, id, locale)
	rivet_place[p] = at
	table.insert(rivet_used, p)
	if rivet_here == nil then
		p.Parent = rivet_stand
	end
	table.insert(rivet_list, p)
	rivet_stores.crowd(#rivet_list)
	if rivet_sides ~= nil then
		rivet_sides.join(p, rivet_list)
	end
	if rivet_here ~= nil then
		rivet_here.enter(p)
	else
		rivet_stand.PlayerAdded.fire(p)
	end
	-- As on Roblox, the player can play only after `PlayerAdded`: at once,
	-- or once they have loaded (or their pre-roll ad ended).
	local function connected()
		if p.Parent ~= nil then
			if rivet_here ~= nil then
				rivet_here.set(p, "Presence", Enum.PlayerPresence.Connected)
			else
				p.Presence = Enum.PlayerPresence.Connected
				p.rivet_presence.fire()
			end
		end
	end
	if loading ~= nil and loading > 0 then
		task.delay(loading, connected)
	else
		connected()
	end
	-- The body comes in a later frame than `PlayerAdded`, and also after one that the game loaded itself.
	if at ~= nil then
		task.wait()
		if p.Parent ~= nil and (p.Character == nil or rivet_real_game:GetService("Players").CharacterAutoLoads) then
			rivet_play.load(p, at)
		end
	end
	local started = os.clock()
	for _, kind in rivet_play.kinds do
		while kind.saves[p] == nil and not kind.told[p] do
			if os.clock() - started > 60 then
				error(`{name}'s {kind.name} did not load in 60 s`, 0)
			end
			task.wait()
		end
	end
	while rivet_play.joined ~= nil and table.find(rivet_play.joined, p) == nil do
		if os.clock() - started > 60 then
			error(`{name} did not join in 60 s`, 0)
		end
		task.wait()
	end
	while rivet_sides ~= nil and not rivet_sides.ready(p) do
		task.wait()
	end
	return p
end
function rivet_play.leave(p)
	local i = table.find(rivet_list, p)
	if i == nil then
		return
	end
	table.remove(rivet_list, i)
	rivet_stores.crowd(#rivet_list)
	if rivet_sides ~= nil then
		rivet_sides.leave(p)
	end
	local sessions = {}
	for _, kind in rivet_play.kinds do
		sessions[kind] = kind.sessions[p.UserId]
	end
	rivet_tell(rivet_stand, "PlayerRemoving", p)
	-- The saves are let go once every handler ran (`rivet_saved_start`).
	task.defer(coroutine.running())
	coroutine.yield()
	local started = os.clock()
	for kind, session in sessions do
		-- One held on stays here, and isn't waited for.
		while session.live and not session.refused and kind.sessions[p.UserId] ~= session do
			if os.clock() - started > 60 then
				error(`{p.Name}'s {kind.name} was not saved in 60 s`, 0)
			end
			task.wait()
		end
	end
	while rivet_play.joined ~= nil and table.find(rivet_play.joined, p) ~= nil do
		if os.clock() - started > 60 then
			error(`{p.Name} did not leave in 60 s`, 0)
		end
		task.wait()
	end
	local body = rivet_body(p)
	if body ~= nil then
		rivet_tell(p, "CharacterRemoving", body)
		body:Destroy()
	end
	if rivet_here ~= nil then
		if body ~= nil then
			rivet_here.set(p, "Character", nil)
		end
		p:Destroy()
		return
	end
	p.Character = nil
	p.Destroying.fire()
	p.Parent = nil
	p.rivet_root:Destroy()
end
-- What a test's player sends. Over a network with a delay (`--ping`), the
-- test goes on once the server has heard it, unless told not to wait.
function rivet_play.from(p, r, on)
	return {
		FireServer = function(_, ...)
			if rivet_sides ~= nil and rivet_sides.from(p, r, ...) then
				if not on then
					rivet_sides.heard(p)
				end
				return
			end
			if rivet_here ~= nil then
				rivet_here.tell(r, "OnServerEvent", p, ...)
				return
			end
			for _, f in r.handlers do
				task.spawn(f, p, ...)
			end
		end,
	}
end
local rivet_asks = 0
function rivet_play.ask(p, r, reply, name, ...)
	rivet_asks += 1
	local n = rivet_asks
	reply = rivet_wire(reply)
	local from = #reply.sent
	reply.asks += 1
	rivet_play.from(p, r, true):FireServer(n, ...)
	local started = os.clock()
	while true do
		for i = from + 1, #reply.sent do
			local s = reply.sent[i]
			if s[1] == p and s[2][1] == n then
				reply.asks -= 1
				if rivet_sides ~= nil and rivet_sides.back(p) > 0 then
					task.wait(rivet_sides.back(p))
				end
				if s[2][2] == true then
					return if s[2][4] ~= nil then s[2][3]:Get() else s[2][3]
				elseif s[2][2] == false then
					error(`the server stopped in the remote \`{name}\``, 2)
				end
				error(`the server dropped this call to \`{name}\`: a value it would not take, or a call past its limit`, 2)
			end
		end
		if os.clock() - started > 60 then
			reply.asks -= 1
			error(`the server did not answer \`{name}\` in 60 s`, 2)
		end
		task.wait()
	end
end
-- What a client remote gives back, asked by a test: the player's side runs it once the call has come there. Who comes
-- again is another player with the same UserId, and their new side counts from 1.
local rivet_told_all = {}
function rivet_play.tell(r, told, name, sure, p, ...)
	if rivet_told_all[told] == nil then
		rivet_told_all[told] = {}
		told.OnServerEvent:Connect(function(from, what, n, ok, value)
			local theirs = rivet_told_all[told][from]
			if theirs ~= nil then
				theirs.came[`{what} {n}`] = { ok, value }
			end
		end)
	end
	local theirs = rivet_told_all[told][p] or { asked = {}, came = {} }
	rivet_told_all[told][p] = theirs
	local n = (theirs.asked[name] or 0) + 1
	theirs.asked[name] = n
	r:FireClient(p, ...)
	local started = os.clock()
	while true do
		local came = theirs.came[`{name} {n}`]
		if came ~= nil then
			theirs.came[`{name} {n}`] = nil
			if came[1] ~= true then
				error(`{p.Name}'s side stopped in the remote \`{name}\``, 2)
			elseif sure and came[2] == nil then
				error(`{p.Name}'s side gave back an Instance that the server doesn't have, in \`{name}\``, 2)
			end
			return came[2]
		elseif not rivet_sides.runs(p) then
			error(`{p.Name}'s side doesn't run, so it can't answer \`{name}\``, 2)
		elseif os.clock() - started > 300 then
			error(`{p.Name}'s side did not answer \`{name}\` in 300 s`, 2)
		end
		task.wait()
	end
end
local function rivet_play_sent(r, p)
	local sent = rivet_wire(r).sent
	for i = #sent, 1, -1 do
		local s = sent[i]
		if s[1] == p or s[1] == false then
			return s[2]
		end
	end
	return nil
end
-- A client remote's values as sent, each Instance in its handle's place.
function rivet_play.there(...)
	local values = table.pack(...)
	local sent = values
	if type(values[1]) == "buffer" then
		sent = table.clone(values[2]) -- the call stays as it was sent
		values[2] = sent
	end
	for k, v in sent do
		local t = typeof(v)
		if t == "InstanceHandle" or t == "table" and v.rivet_handle then
			sent[k] = v:Get()
		elseif t == "table" then
			sent[k] = if v[2] then v[1] else v[1]:Get()
		end
	end
	return table.unpack(values, 1, values.n)
end
-- The last call the player heard; for an `@latest` remote, the newer by its
-- number of the last that went unreliably and the last that went reliably.
function rivet_play.last(r, p, unpack, sure)
	local call = rivet_play_sent(r, p)
	if sure ~= nil then
		local other = rivet_play_sent(sure, p)
		if call == nil or (other ~= nil and (buffer.readu16(other[1], 0) - buffer.readu16(call[1], 0)) % 65536 < 32768) then
			call = other
		end
	end
	if call == nil then
		return nil
	elseif unpack ~= nil then
		return (unpack(table.unpack(call, 1, call.n)))
	end
	return call[1]
end
-- A test's keys: what each player holds of each action, part by part, and
-- the action's state worked out from it as Roblox's Input Action System
-- does; a change of state is sent as that player's client sends it, by
-- what the server hears of the action.
local rivet_held = {}
local rivet_states = {}
-- Where a test's press of an `Aim` aims: a point, or a part, at its position.
local function rivet_play_aim(v): (any, any)
	if typeof(v) == "Instance" then
		return v.Position, v
	end
	return v, nil
end
-- A test's heads and hands: where each player's client last had each, and
-- what it sends of them, numbered, as a client does before each press.
local rivet_posed = {}
local rivet_pose_numbers = {}
local function rivet_play_poses(p, heard)
	if heard.sure == nil then
		return
	end
	local mine = rivet_posed[p] and rivet_posed[p][heard] or {}
	local values = {}
	for i, a in heard.tracked do
		values[i] = mine[a[1]] or heard.resting(p, a[4])
	end
	rivet_pose_numbers[p] = (rivet_pose_numbers[p] or 0) + 1
	rivet_play.from(p, heard.sure, true):FireServer(rivet_pose_numbers[p], table.unpack(values, 1, #heard.tracked))
end
local rivet_quiet = setmetatable({}, { __mode = "k" })
-- A key goes down for all its actions, and then up. `IsKeyDown` knows it from before they hear it.
function rivet_play.input(p, verb, moves, value, key)
	for _, one in if verb == "press" then { "hold", "release" } else { verb } do
		if rivet_sides ~= nil and key ~= nil then
			rivet_sides.holds(p, key, one == "hold")
		end
		rivet_play.moved(p, one, moves, value)
	end
	if rivet_sides ~= nil and verb ~= "pose" then
		rivet_sides.heard(p)
	end
end
function rivet_play.moved(p, verb, moves, value)
	if verb == "pose" then
		for _, m in moves do
			local heard, i = m[1], m[2]
			rivet_posed[p] = rivet_posed[p] or {}
			rivet_posed[p][heard] = rivet_posed[p][heard] or {}
			rivet_posed[p][heard][heard.actions[i][1]] = value
			rivet_play_poses(p, heard)
		end
		return
	end
	-- What a menu over the game keeps for itself reaches no action under it, and none that is off hears a key: it is only
	-- down (`IsKeyDown`), and letting go of it tells nothing either.
	local through = nil
	if rivet_sides ~= nil and verb ~= "release" then
		local names = {}
		for k, m in moves do
			names[k] = if type(m[1]) == "string" then m[1] else string.sub(m[1].actions[m[2]][4].Name, 7)
		end
		through = rivet_sides.through(p, names)
	end
	for n, m in moves do
		local heard, i, part = m[1], m[2], m[3]
		-- An action the player's own client alone reads comes as its name
		-- and its kind.
		local own = type(heard) == "string"
		local key = if own then heard else tostring(heard) .. "/" .. i
		rivet_held[p] = rivet_held[p] or {}
		rivet_states[p] = rivet_states[p] or {}
		local held = rivet_held[p][key] or {}
		rivet_held[p][key] = held
		local kind, hears, remote = i, nil, nil
		if not own then
			kind, hears, remote = heard.actions[i][2], heard.actions[i][3], heard.actions[i][4]
		end
		-- A key is pressed or not, and a trigger anything between, also as one
		-- of a pair.
		local function far(k): number
			local v = held[k]
			return if v == true then 1 elseif type(v) == "number" then v else 0
		end
		local function state()
			if kind == "Bool" or kind == "Aim" then
				for k, v in held do
					if v == true or (type(v) == "number" and v >= 0.5) then
						return true
					end
				end
				return false
			elseif kind == "Direction1D" then
				return if far("") ~= 0 then far("") else far("+") - far("-")
			end
			if typeof(held[""]) == "Vector2" and held[""] ~= Vector2.zero then
				return held[""]
			end
			return Vector2.new(far("right") - far("left"), far("up") - far("down"))
		end
		local function send()
			local now = state()
			local was = rivet_states[p][key]
			if was == nil then
				was = if kind == "Bool" or kind == "Aim" then false elseif kind == "Direction1D" then 0 else Vector2.zero
			end
			if now == was then
				return
			end
			rivet_states[p][key] = now
			local quiet = rivet_quiet[held]
			if through ~= nil then
				quiet = not through[n]
				rivet_quiet[held] = quiet
			end
			if rivet_sides ~= nil then
				rivet_sides.input(p, if own then heard else string.sub(remote.Name, 7), now, (rivet_play_aim(value)), quiet)
			end
			if own or quiet then
				return
			end
			if kind == "Bool" or kind == "Aim" then
				rivet_play_poses(p, heard)
			end
			local client = rivet_play.from(p, remote, true)
			if hears == "presses" then
				if now == true and kind == "Aim" then
					client:FireServer(rivet_play_aim(value))
				elseif now == true then
					client:FireServer()
				end
			elseif hears == "releases" then
				if now == false then
					client:FireServer()
				end
			elseif now == true and kind == "Aim" then
				client:FireServer(now, rivet_play_aim(value))
			else
				client:FireServer(now)
			end
		end
		if verb == "tilt" then
			held[part] = value
			send()
		elseif verb == "release" then
			held[part] = nil
			send()
		else
			held[part] = true
			send()
		end
	end
end
function rivet_play.screen(p, words)
	if rivet_sides ~= nil then
		rivet_sides.press(p, words)
		rivet_sides.heard(p)
	end
end
if rivet_here ~= nil then
	rivet_stand = rivet_players_real
	rivet_stand_game, rivet_stand_instance, rivet_stand_handle = rivet_real_game, rivet_real_instance, rivet_real_handle
	-- One a player, or to all of them.
	function rivet_play.send(r, p, ...)
		rivet_keep_sent(r, p or false, table.pack(...))
		if rivet_sides ~= nil then
			rivet_sides.call(r, p, ...)
		end
	end
	rivet_here.begin(rivet_play, rivet_ids, rivet_remotes, rivet_bodiless)
end
local rivet_failed = nil
rivet_real_game:GetService("ScriptContext").Error:Connect(function(message)
	if rivet_failed == nil then
		rivet_failed = message
	end
end)
local rivet_result = nil
local rivet_began = os.clock()
rivet_play.pick = RIVET_PICK
local rivet_ok, rivet_tests = pcall(rivet_program, rivet_stand_game, rivet_stand_instance, rivet_stand_handle, rivet_play)
if not rivet_ok then
	rivet_result = "error\nthe game stopped as it started: " .. tostring(rivet_tests)
else
	local test = rivet_tests[rivet_play.pick]
	task.spawn(function()
		local ok, message = xpcall(test[2], function(message)
			return rivet_where(message, nil, test[2], rivet_play)
		end)
		if ok then
			rivet_result = "ok"
		elseif type(message) == "table" and message.rivet_expect then
			rivet_result = "expect\n" .. message.rivet_expect
		else
			rivet_result = "error\n" .. tostring(message)
		end
	end)
	local started = os.clock()
	while rivet_result == nil and rivet_failed == nil and os.clock() - started < RIVET_LIMIT do
		task.wait()
	end
	if rivet_sides ~= nil then
		rivet_sides.finish()
	end
	if rivet_failed ~= nil and (rivet_result == nil or rivet_result == "ok") then
		rivet_result = "error\n" .. rivet_failed
	elseif rivet_result == nil then
		rivet_result = "error\nthe test still ran after RIVET_LIMIT s"
	elseif rivet_result == "ok" and test[5] ~= nil and not test[5][1] then
		-- It ran none of the `expect`s it holds: the first is there.
		rivet_result = "unchecked\n" .. test[4]
	end
	if string.find(rivet_result, "^expect") then
		for _, p in rivet_used do
			if rivet_bodiless[p] and rivet_place[p] == nil then
				local what, came = rivet_result, ""
				local at = string.find(what, "\n  at ", 1, true)
				if at ~= nil then
					what, came = string.sub(what, 1, at - 1), string.sub(what, at)
				end
				rivet_result = `{what}\n  {p.Name} joined without \`at:\`, so their \`Character\` was nil{came}`
			end
		end
	end
end
-- With `rivet test --verbose`: the bytes the server sent each player, weighed
-- by RemotePacketSizeCounter's model (PysephWasntAvailable, MIT, Copyright
-- (c) 2023 PysephRBX), as bench/targets/snapshot ports it: 9 bytes a call,
-- each value by its kind, a buffer whole. A kind it has no size for is
-- counted apart and named. Only for a test a second long or more, since a
-- rate over less says little.
local rivet_lasted = os.clock() - rivet_began
if RIVET_WEIGH and #rivet_used > 0 and rivet_lasted >= 1 then
	local seconds = rivet_lasted
	local fixed = { ["nil"] = 0, boolean = 1, number = 8, Vector3 = 12, vector = 12, EnumItem = 4 }
	local unweighed = {}
	local seen = {}
	local function size(value: any): number
		local kind = typeof(value)
		-- A test's player, or the stand-in's Players, goes as an Instance, and so
		-- does a handle: one takes the bytes of the other.
		if kind == "InstanceHandle" or kind == "table" and (getmetatable(value) ~= nil or rawget(value, "ClassName") ~= nil or rawget(value, "rivet_handle")) then
			kind = "Instance"
		end
		if fixed[kind] then
			return fixed[kind]
		elseif kind == "string" or kind == "buffer" then
			local n = if kind == "string" then #value else buffer.len(value)
			return math.max(math.ceil(math.log(n + 1, 128)), 1) + n
		elseif kind == "table" then
			if seen[value] then
				return 0
			end
			seen[value] = true
			local total, keys, array = 0, 1, value[1] ~= nil
			for key, item in value do
				keys += 1
				if not array then
					total += size(key) + 1
				end
				total += size(item) + 1
			end
			return math.max(math.ceil(math.log(keys + 1, 128)), 1) + total
		end
		unweighed[kind] = (unweighed[kind] or 0) + 1
		return 0
	end
	local bytes, calls, by = {}, {}, {}
	for _, p in rivet_used do
		bytes[p], calls[p] = 0, 0
	end
	for _, r in rivet_remotes do
		local name = tostring(r.Name)
		for _, s in rivet_wire(r).sent do
			local weight = 9
			table.clear(seen)
			for i = 1, s[2].n do
				weight += size(s[2][i]) + 1
			end
			for _, p in (if s[1] then { s[1] } else s[3] or rivet_used) do
				if bytes[p] then
					bytes[p] += weight
					calls[p] += 1
					by[name] = (by[name] or 0) + weight
				end
			end
		end
	end
	local total, most, count = 0, 0, 0
	for _, p in rivet_used do
		total += bytes[p]
		count += calls[p]
		most = math.max(most, bytes[p])
	end
	local n = #rivet_used
	local apart = {}
	for kind, k in unweighed do
		table.insert(apart, `{k} {kind}`)
	end
	table.sort(apart)
	local names = {}
	for name in by do
		table.insert(names, name)
	end
	table.sort(names, function(a, b)
		return by[a] > by[b]
	end)
	local most_sent = {}
	for i = 1, math.min(5, #names) do
		table.insert(most_sent, string.format("%s %d", names[i], by[names[i]] / #rivet_used / seconds))
	end
	print(string.format(
		"sent: %d bytes a second to each of %d players, most %d, in %.1f calls a second, over %.1f s%s",
		total / n / seconds, n, most / seconds, count / n / seconds, seconds,
		if #apart > 0 then "; not weighed: " .. table.concat(apart, ", ") else ""
	))
	print("sent most: " .. table.concat(most_sent, ", "))
end
print("--rivet--\n" .. rivet_result)
rivet_stores.empty()
return nil"#;

/// The data stores of one test on Roblox: the game's own by name, each in a
/// scope of the test's, so that it finds nothing of a test before it or of one
/// on another server, and leaves nothing: `empty` removes what it kept.
/// `crowd` says how many players the test has.
pub const OWN_STORES: &str = r#"(function()
	local real = game:GetService("DataStoreService")
	local own = string.sub(string.gsub(game:GetService("HttpService"):GenerateGUID(false), "-", ""), 1, 16)
	local opened = {}
	-- A test's players aren't Roblox's: the server counts none, and would take
	-- as few requests as an empty one. So it takes the most there are. The
	-- stand-in is the one that counts them.
	for _, kind in { "StandardRead", "StandardWrite", "StandardList", "StandardRemove", "OrderedRead", "OrderedWrite", "OrderedList", "OrderedRemove" } do
		real:SetRateLimitForRequestType((Enum.DataStoreRequestType :: any)[kind], 10000, 0)
	end
	local function nothing() end
	local service = setmetatable({
		SetRateLimitForRequestType = nothing,
		GetDataStore = function(_, name, scope, options)
			if options ~= nil then
				return real:GetDataStore(name, scope, options)
			end
			local at = `{own}/{scope or "global"}`
			local store = real:GetDataStore(name, at)
			opened[`{name}/{at}`] = store
			return store
		end,
		GetOrderedDataStore = function(_, name, scope)
			local at = `{own}/{scope or "global"}`
			local store = real:GetOrderedDataStore(name, at)
			opened[`{name}/{at}/ordered`] = store
			return store
		end,
	}, {
		__index = function(_, k)
			local v = real[k]
			if type(v) == "function" then
				return function(_, ...)
					return v(real, ...)
				end
			end
			return v
		end,
	})
	local function empty()
		for _, store in opened do
			pcall(function()
				local ordered = store:IsA("OrderedDataStore")
				local pages = if ordered then store:GetSortedAsync(true, 100) else store:ListKeysAsync()
				while true do
					for _, item in pages:GetCurrentPage() do
						store:RemoveAsync(if ordered then item.key else item.KeyName)
					end
					if pages.IsFinished then
						break
					end
					pages:AdvanceToNextPageAsync()
				end
			end)
		end
	end
	return { service = service, empty = empty, crowd = nothing }
end)()"#;

/// What each player's client sends of an `input struct` the server hears.
/// Each action is its name, its kind, what the server hears of it, its
/// RemoteEvent, its `@limit` (or nil), and the numbers of its `Pressed` and
/// `Released` among the calls a stop names: an action heard only
/// `"presses"` or only `"releases"` comes with no value, and fires that
/// event; one heard as `"changes"` comes with its state, checked as its type
/// says (a `bool`, a finite `number` from -1 to 1, a `Vector2` with both
/// from -1 to 1), kept for each player, and fires `Pressed`, `Released` and
/// `StateChanged`, with the player first. More than 60 calls a second from
/// one player, over all the struct's actions, are dropped, as is one that
/// doesn't fit, and a press past the action's own limit, whose release then
/// changes nothing. A line that starts `@aim` is written only into a game
/// with an `Aim` the server hears, and `@ring` only where a stop names the
/// last calls heard; `@!aim` and `@!ring` only where not (`input_heard`).
const INPUT_HEARD: &str = r#"@!pose local function rivet_heard(actions: { any })
@pose local function rivet_heard(actions: { any }, sure: RemoteEvent?, stream: UnreliableRemoteEvent?)
	local heard = { states = {}, actions = actions }

	local function event()
		local list = {}
		local e = {}

		function e.Connect(_, f)
			local c = { Connected = true }

			function c.Disconnect()
				c.Connected = false
			end

			table.insert(list, { c, f })
			return c
		end

		function e.fire(...)
			for _, h in table.clone(list) do
				if h[1].Connected then
					task.spawn(h[2], ...)
				end
			end
		end

		return e
	end

@!aim	local rest = { Bool = false, Direction1D = 0, Direction2D = Vector2.zero }
@aim	local rest = { Bool = false, Aim = false, Direction1D = 0, Direction2D = Vector2.zero }
@aim
@aim	-- Where a client says its player aimed: a point with a length, and a part or
@aim	-- nothing; the press is dropped otherwise.
@aim	local function aimed(at, part)
@aim		if typeof(at) ~= "Vector3" or vector.dot(at, at) * 0 ~= 0 then
@aim			return nil
@aim		elseif part ~= nil and not (typeof(part) == "Instance" and part:IsA("BasePart")) then
@aim			return nil
@aim		end
@aim
@aim		return { at = at, part = part }
@aim	end
@pose
@pose	-- The heads and hands the server hears, in the order a client sends
@pose	-- them, and where each is before its client sent one: from the
@pose	-- character, the head over its root and the hands before it.
@pose	local tracked = {}
@pose
@pose	for _, a in actions do
@pose		if a[2] == "Pose" and a[3] ~= nil then
@pose			table.insert(tracked, a)
@pose		end
@pose	end
@pose
@pose	heard.tracked = tracked
@pose	heard.sure = sure
@pose
@pose	local function root_of(player)
@pose		local c = player.Character
@pose		local root = c and (c:FindFirstChild("HumanoidRootPart") or c.PrimaryPart)
@pose		return if root ~= nil and root:IsA("BasePart") then root else nil
@pose	end
@pose
@pose	local function head_of(player, root)
@pose		local h = player.Character and player.Character:FindFirstChild("Head")
@pose		return if h ~= nil and h:IsA("BasePart") then h.CFrame else root.CFrame * CFrame.new(0, 1.5, 0)
@pose	end
@pose
@pose	local function resting(player, track)
@pose		local root = root_of(player)
@pose
@pose		if root == nil then
@pose			return CFrame.identity
@pose		end
@pose
@pose		local head = head_of(player, root)
@pose
@pose		if track == "Head" then
@pose			return head
@pose		end
@pose
@pose		return head * CFrame.new(if track == "LeftHand" then -1 else 1, -1.5, -1)
@pose	end
@pose
@pose	heard.resting = resting
@pose	local named = {}
@pose
@pose	for _, a in actions do
@pose		named[a[1]] = a
@pose	end
@pose
@!pose	local function fresh()
@pose	local function fresh(player)
		local t = {}

		for _, a in actions do
@!pose			if a[3] == "changes" then
@pose			if a[3] == "changes" and a[2] ~= "Pose" then
				t[a[1]] = rest[a[2]]
			end
		end
@pose
@pose		setmetatable(t, {
@pose			__index = function(_, k)
@pose				local a = named[k]
@pose				return if a ~= nil and a[2] == "Pose" then resting(player, a[4]) else nil
@pose			end,
@pose		})

		return t
	end

	-- A player whose client sent nothing yet holds every action at rest.
	function heard.of(player)
@!pose		return heard.states[player] or fresh()
@pose		return heard.states[player] or fresh(player)
	end

	local calls = {}

	-- At most 60 calls a second from one player over the whole struct, and
	-- as many as an action's own limit lets through.
	local function allowed(player, limit): boolean
		local now = os.clock()
		local c = calls[player]

		if c == nil or now - c[1] >= 1 then
			c = { now, 0 }
			calls[player] = c
		end

		c[2] += 1
		return c[2] <= 60 and (limit == nil or limit(player))
	end
@ring
@ring	-- A press or release goes among the last calls the server heard, which
@ring	-- a stop names: `n` is its event's number there, `aim` where it aimed.
@ring	local function noted(player, n, aim)
@ring		local r = rivet_ring
@ring		rivet_ring, r[2], r[3], r[4] = r[1], player, rivet_stamp + n, aim
@ring	end

	for _, a in actions do
@!ring		local n, kind, hears, remote, limit = a[1], a[2], a[3], a[4], a[5]
@ring		local n, kind, hears, remote, limit, pressed, released = a[1], a[2], a[3], a[4], a[5], a[6], a[7]

@pose		if kind == "Pose" then
@pose			heard[n] = { StateChanged = event() }
@pose			continue
@pose		end
@pose
		if remote == nil then
			continue
		end

		local s = { Pressed = event(), Released = event(), StateChanged = event() }
		heard[n] = s

@aim		if hears == "presses" and kind == "Aim" then
@aim			remote.OnServerEvent:Connect(function(player, at, part)
@aim				local aim = aimed(at, part)
@aim
@aim				if allowed(player, limit) and aim ~= nil then
@aim@ring					noted(player, pressed, aim)
@aim					s.Pressed.fire(player, aim)
@aim				end
@aim			end)
@aim
@aim			continue
@aim		elseif hears == "presses" then
@!aim		if hears == "presses" then
			remote.OnServerEvent:Connect(function(player)
				if allowed(player, limit) then
@ring					noted(player, pressed)
					s.Pressed.fire(player)
				end
			end)

			continue
		elseif hears == "releases" then
			remote.OnServerEvent:Connect(function(player)
				if allowed(player, limit) then
@ring					noted(player, released)
					s.Released.fire(player)
				end
			end)

			continue
		end

@!aim		remote.OnServerEvent:Connect(function(player, v)
@!aim			if not allowed(player) then
@!aim				return
@!aim			elseif kind == "Bool" then
@!aim				if type(v) ~= "boolean" then
@!aim					return
@!aim				end
@aim		remote.OnServerEvent:Connect(function(player, v, at, part)
@aim			local aim = nil
@aim
@aim			if not allowed(player) then
@aim				return
@aim			elseif kind == "Bool" or kind == "Aim" then
@aim				if type(v) ~= "boolean" then
@aim					return
@aim				elseif kind == "Aim" and v then
@aim					aim = aimed(at, part)
@aim
@aim					if aim == nil then
@aim						return
@aim					end
@aim				end
			elseif kind == "Direction1D" then
				if type(v) ~= "number" or not (v >= -1 and v <= 1) then
					return
				end
			elseif typeof(v) ~= "Vector2" or not (math.abs(v.X) <= 1 and math.abs(v.Y) <= 1) then
				return
			end

			local state = heard.states[player]

			if state == nil then
@!pose				state = fresh()
@pose				state = fresh(player)
				heard.states[player] = state
			end

			if state[n] == v or (v == true and limit ~= nil and not limit(player)) then
				return
			end

			state[n] = v

@!aim			if kind == "Bool" then
@!aim				if v then
@ring@!aim					noted(player, pressed)
@!aim					s.Pressed.fire(player)
@aim			if kind == "Bool" or kind == "Aim" then
@aim				if v then
@ring@aim					noted(player, pressed, aim)
@aim					s.Pressed.fire(player, aim)
				else
@ring					noted(player, released)
					s.Released.fire(player)
				end
			end

			s.StateChanged.fire(player, v)
		end)
	end

@pose	-- A client's heads and hands, numbered so an older one that arrives
@pose	-- late changes nothing: each a finite CFrame, the head pulled back to
@pose	-- its reach of the character's root and each hand to its reach of the
@pose	-- head. All are dropped while the player has no character.
@pose	local numbers = {}
@pose	local streamed = {}
@pose
@pose	local function pulled(cf: CFrame, from: Vector3, reach: number): CFrame
@pose		local d = cf.Position - from
@pose
@pose		if vector.magnitude(d) <= reach then
@pose			return cf
@pose		end
@pose
@pose		return cf.Rotation + (from + vector.normalize(d) * reach)
@pose	end
@pose
@pose	local function took(player, n, ...)
@pose		local last = numbers[player]
@pose
@pose		if type(n) ~= "number" or not (n > (last or -math.huge)) or select('#', ...) ~= #tracked then
@pose			return
@pose		end
@pose
@pose		local root = root_of(player)
@pose
@pose		if root == nil then
@pose			return
@pose		end
@pose
@pose		local got = { ... }
@pose
@pose		for i = 1, #tracked do
@pose			local v = got[i]
@pose
@pose			if typeof(v) ~= "CFrame" then
@pose				return
@pose			end
@pose
@pose			local x, y, z, a, b, c, d, e, f, g, h, k = v:GetComponents()
@pose
@pose			-- Roblox's vectors are 32 bits: the length of a longer one is infinite.
@pose			local squares = x * x + y * y + z * z + a * a + b * b + c * c + d * d + e * e + f * f + g * g + h * h + k * k
@pose
@pose			if not (squares < 3.4e38) then
@pose				return
@pose			end
@pose		end
@pose
@pose		numbers[player] = n
@pose		local head = nil
@pose
@pose		for i, a in tracked do
@pose			if a[4] == "Head" then
@pose				got[i] = pulled(got[i], root.Position, a[5])
@pose				head = got[i]
@pose			end
@pose		end
@pose
@pose		head = head or head_of(player, root)
@pose
@pose		for i, a in tracked do
@pose			if a[4] ~= "Head" then
@pose				got[i] = pulled(got[i], head.Position, a[5])
@pose			end
@pose		end
@pose
@pose		local state = heard.states[player]
@pose
@pose		if state == nil then
@pose			state = fresh(player)
@pose			heard.states[player] = state
@pose		end
@pose
@pose		for i, a in tracked do
@pose			if rawget(state, a[1]) ~= got[i] then
@pose				state[a[1]] = got[i]
@pose				heard[a[1]].StateChanged.fire(player, got[i])
@pose			end
@pose		end
@pose	end
@pose
@pose	if sure ~= nil and stream ~= nil then
@pose		-- With each press, as it goes; between them, at most 30 a second.
@pose		sure.OnServerEvent:Connect(function(player, ...)
@pose			if allowed(player) then
@pose				took(player, ...)
@pose			end
@pose		end)
@pose
@pose		stream.OnServerEvent:Connect(function(player, ...)
@pose			local now = os.clock()
@pose			local c = streamed[player]
@pose
@pose			if c == nil or now - c[1] >= 1 then
@pose				c = { now, 0 }
@pose				streamed[player] = c
@pose			end
@pose
@pose			c[2] += 1
@pose
@pose			if c[2] <= 30 then
@pose				took(player, ...)
@pose			end
@pose		end)
@pose	end
@pose
	game:GetService("Players").PlayerRemoving:Connect(function(player)
		heard.states[player] = nil
		calls[player] = nil
@pose		numbers[player] = nil
@pose		streamed[player] = nil
	end)

	return heard
end"#;

/// `INPUT_HEARD` as a game needs it: with the `Aim` lines when a struct the
/// server hears has an `Aim`, so a game with none sends nothing of it, with
/// the `@ring` lines when a stop names the last calls heard, and the `@pose`
/// lines when it hears a head or hand.
pub fn input_heard(aim: bool, ring: bool, pose: bool) -> String {
    tagged(INPUT_HEARD, &[("aim", aim), ("ring", ring), ("pose", pose)])
}

/// `INPUT_CLIENT` as a game needs it: with the `@vr` lines when an action
/// names a headset's button, and the `@pose` lines when a struct the server
/// hears tracks a head or hand, so a press sends where they are first.
pub fn input_client(vr: bool, pose: bool) -> String {
    tagged(INPUT_CLIENT, &[("vr", vr), ("pose", pose)])
}

/// `INPUT_AIM` as a game needs it: with the `@pose` lines when a struct the
/// server hears tracks a head or hand, which a press sends first.
pub fn input_aim(pose: bool) -> String {
    tagged(INPUT_AIM, &[("pose", pose)])
}

/// Fixed Luau whose lines may start with tags: `@name` keeps a line only
/// when `name` is on, `@!name` only when it is off. A tag before a line with
/// no indent is followed by a space.
fn tagged(text: &str, tags: &[(&str, bool)]) -> String {
    let mut out = String::new();
    for line in text.lines() {
        let mut rest = line;
        let mut keep = true;
        while let Some(t) = rest.strip_prefix('@') {
            let end = t.find(['@', '\t', ' ']).unwrap_or(t.len());
            let (tag, after) = t.split_at(end);
            let after = after.strip_prefix(' ').unwrap_or(after);
            let (not, name) = match tag.strip_prefix('!') {
                Some(name) => (true, name),
                None => (false, tag),
            };
            let on = tags
                .iter()
                .find(|(n, _)| *n == name)
                .unwrap_or_else(|| panic!("no tag `@{tag}` here"))
                .1;
            keep &= not != on;
            rest = after;
        }
        if keep {
            out.push_str(rest);
            out.push('\n');
        }
    }
    out.pop();
    out
}

/// A client's `Aim`s, after `INPUT_CLIENT` has made their actions, each a
/// `Bool`: where the player aims as each is pressed, a ray from the camera
/// 1,000 studs long past their own character, as Roblox's `Mouse.Hit` and
/// `Mouse.Target` are: through the mouse with a keyboard and mouse, through
/// the middle of the screen otherwise, where a dot shows on a gamepad. On
/// touch, a tap on the world (`TouchTapInWorld`, which skips the screen's
/// buttons) presses the `Aim` picked last with its button, the first until
/// then, through a `Scriptable` binding, at the tap. Each `Aim`'s `Pressed`
/// is Rivet's, with the aim; an `Aim` the server hears sends the aim with
/// the press.
const INPUT_AIM: &str = r#"local rivet_aim_input = game:GetService("UserInputService")
local rivet_aim_taps = {}
local rivet_aim_dotted = false

local function rivet_aim_through(ray: Ray)
	local params = RaycastParams.new()
	local player = game:GetService("Players").LocalPlayer
	local character = player and player.Character

	if character ~= nil then
		params.FilterDescendantsInstances = { character }
	end

	local found = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)

	if found ~= nil then
		return { at = found.Position, part = found.Instance }
	end

	return { at = ray.Origin + ray.Direction * 1000, part = nil }
end

local function rivet_aim_now()
	local camera = workspace.CurrentCamera

	if rivet_aim_input.PreferredInput == Enum.PreferredInput.KeyboardAndMouse then
		local mouse = rivet_aim_input:GetMouseLocation()
		return rivet_aim_through(camera:ViewportPointToRay(mouse.X, mouse.Y))
	end

	local size = camera.ViewportSize
	return rivet_aim_through(camera:ViewportPointToRay(size.X / 2, size.Y / 2))
end

local function rivet_aim_dot()
	if rivet_aim_dotted then
		return
	end

	rivet_aim_dotted = true
	local player = game:GetService("Players").LocalPlayer
	local gui = player and player:WaitForChild("PlayerGui", math.huge)

	if gui == nil then
		return
	end

	local screen = Instance.new("ScreenGui")
	screen.Name = "Rivet aim"
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = true
	screen.Enabled = rivet_aim_input.PreferredInput == Enum.PreferredInput.Gamepad

	rivet_aim_input:GetPropertyChangedSignal("PreferredInput"):Connect(function()
		screen.Enabled = rivet_aim_input.PreferredInput == Enum.PreferredInput.Gamepad
	end)

	local dot = Instance.new("Frame")
	dot.Name = "Dot"
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.Position = UDim2.fromScale(0.5, 0.5)
	dot.Size = UDim2.fromOffset(8, 8)
	dot.BackgroundColor3 = Color3.new(1, 1, 1)
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0.5, 0)
	round.Parent = dot
	local edge = Instance.new("UIStroke")
	edge.Thickness = 1.5
	edge.Color = Color3.new(0, 0, 0)
	edge.Parent = dot
	dot.Parent = screen
	screen.Parent = gui
end

@!pose local function rivet_aims(context: InputContext, actions: { [string]: InputAction }, defs: { any })
@pose local function rivet_aims(context: InputContext, actions: { [string]: InputAction }, defs: { any }, before: (() -> ())?)
	local out = {}
@pose
@pose	local function fire(remote, ...)
@pose		if before ~= nil then
@pose			before()
@pose		end
@pose
@pose		remote:FireServer(...)
@pose	end
	local aims = {}
	local picked = nil

	local function shade()
		for _, a in aims do
			if a.button ~= nil then
				a.button.BackgroundTransparency = if a == (picked or aims[1]) then 0.1 else 0.45
			end
		end
	end

	for _, d in defs do
		local action = actions[d[1]]
		local text, hears, remote = d[2], d[3], d[4]
		local list = {}
		local pressed = {}

		function pressed.Connect(_, f)
			local c = { Connected = true }

			function c.Disconnect()
				c.Connected = false
			end

			table.insert(list, { c, f })
			return c
		end

		out[d[1]] = pressed
		local tap = Instance.new("InputBinding")
		tap.Name = "Tap"
		tap.Type = Enum.InputBindingType.Scriptable
		tap.Parent = action
		local aim = { action = action, tap = tap }
		table.insert(aims, aim)

		action.Pressed:Connect(function()
			local t = rivet_aim_taps[action]
			rivet_aim_taps[action] = nil
			local where = if t ~= nil and os.clock() - t[2] < 0.5 then t[1] else rivet_aim_now()

			for _, h in table.clone(list) do
				if h[1].Connected then
					task.spawn(h[2], where)
				end
			end
		end)

		if remote ~= nil then
			if hears == "presses" then
				pressed:Connect(function(where)
@!pose					remote:FireServer(where.at, where.part)
@pose					fire(remote, where.at, where.part)
				end)
			elseif hears == "releases" then
				action.Released:Connect(function()
@!pose					remote:FireServer()
@pose					fire(remote)
				end)
			else
				pressed:Connect(function(where)
@!pose					remote:FireServer(true, where.at, where.part)
@pose					fire(remote, true, where.at, where.part)
				end)

				action.Released:Connect(function()
@!pose					remote:FireServer(false)
@pose					fire(remote, false)
				end)
			end
		end

		if text ~= nil then
			task.spawn(function()
				local holder = {}
				rivet_touch_button(text, holder, context)
				aim.button = holder.UIButton

				if aim.button ~= nil then
					aim.button.Activated:Connect(function()
						picked = aim
						shade()
					end)

					shade()
				end
			end)
		end
	end

	rivet_aim_input.TouchTapInWorld:Connect(function(position: Vector2, processed: boolean)
		local aim = picked or aims[1]

		if processed or aim == nil or not context.Enabled or not aim.action.Enabled then
			return
		end

		local camera = workspace.CurrentCamera
		rivet_aim_taps[aim.action] = { rivet_aim_through(camera:ScreenPointToRay(position.X, position.Y)), os.clock() }
		aim.tap:Fire(true)
		aim.tap:Fire(false)
	end)

	task.spawn(rivet_aim_dot)
	return out
end"#;

/// An `input struct` on a client: its `InputContext` in ReplicatedStorage,
/// an `InputAction` for each action with an `InputBinding` for each of its
/// keys, and a touch button for each `touch:`, shown only while the player
/// plays by touch. An action the server hears comes with what it hears and
/// its RemoteEvent, and sends that: each press alone, each release alone,
/// or each change, a `bool` at once and a `number` or `Vector2` at most 20
/// times a second, the newest last.
const INPUT_CLIENT: &str = r#"local rivet_touch_place: Frame? = nil

local function rivet_touch_button(text: string, binding: InputBinding, context: InputContext)
	local place = rivet_touch_place

	if place == nil then
		local input = game:GetService("UserInputService")
		local player = game:GetService("Players").LocalPlayer
		local gui = player and player:WaitForChild("PlayerGui", math.huge)

		if gui == nil then
			return
		end

		local screen = Instance.new("ScreenGui")
		screen.Name = "Rivet touch"
		screen.ResetOnSpawn = false
		screen.Enabled = input.PreferredInput == Enum.PreferredInput.Touch

		input:GetPropertyChangedSignal("PreferredInput"):Connect(function()
			screen.Enabled = input.PreferredInput == Enum.PreferredInput.Touch
		end)

		-- At the right, above Roblox's jump button: three high, the first
		-- nearest the thumb, then the next column to the left.
		place = Instance.new("Frame")
		place.Name = "Buttons"
		place.AnchorPoint = Vector2.new(1, 1)
		place.Position = UDim2.new(1, -16, 0.6, 0)
		place.Size = UDim2.new(0.6, 0, 0.6, 0)
		place.SizeConstraint = Enum.SizeConstraint.RelativeYY
		place.BackgroundTransparency = 1
		local most = Instance.new("UISizeConstraint")
		most.MaxSize = Vector2.new(230, 230)
		most.Parent = place
		local grid = Instance.new("UIGridLayout")
		grid.CellSize = UDim2.new(0.31, 0, 0.31, 0)
		grid.CellPadding = UDim2.new(0.035, 0, 0.035, 0)
		grid.FillDirection = Enum.FillDirection.Vertical
		grid.FillDirectionMaxCells = 3
		grid.StartCorner = Enum.StartCorner.BottomRight
		grid.VerticalAlignment = Enum.VerticalAlignment.Bottom
		grid.HorizontalAlignment = Enum.HorizontalAlignment.Right
		grid.SortOrder = Enum.SortOrder.LayoutOrder
		grid.Parent = place
		place.Parent = screen
		screen.Parent = gui
		rivet_touch_place = place
	end

	local button = Instance.new("TextButton")
	button.Name = text
	button.Text = text
	button.LayoutOrder = #place:GetChildren()
	button.BackgroundColor3 = Color3.new(0, 0, 0)
	button.BackgroundTransparency = 0.45
	button.TextColor3 = Color3.new(1, 1, 1)
	button.TextScaled = true
	button.FontFace = Font.fromEnum(Enum.Font.GothamBold)
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0.5, 0)
	round.Parent = button
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0.15, 0)
	pad.PaddingRight = UDim.new(0.15, 0)
	pad.Parent = button
	button.Visible = context.Enabled
	button.Parent = place
	binding.UIButton = button

	-- A game's keys turned off take their buttons along.
	context:GetPropertyChangedSignal("Enabled"):Connect(function()
		button.Visible = context.Enabled
	end)
end

@vr -- A headset's controllers report as a gamepad, so while one is worn an
@vr -- action with a `vr:` button has that bound in place of its gamepad's.
@vr local rivet_vr = game:GetService("VRService")
@vr
@vr local function rivet_pad(keys): boolean
@vr	for _, v in keys do
@vr		if typeof(v) == "EnumItem" and ((v.Value >= 1000 and v.Value <= 1025) or (v.Value >= 1051 and v.Value <= 1056)) then
@vr			return true
@vr		end
@vr	end
@vr
@vr	return false
@vr end
@vr
@!pose local function rivet_input(name: string, actions: { any })
@pose local function rivet_input(name: string, actions: { any }, before: (() -> ())?)
	local context = Instance.new("InputContext")
	context.Name = name
	local out = {}
@pose
@pose	-- Where the server hears a head or hand, it goes before each press.
@pose	local function fire(remote, ...)
@pose		if before ~= nil then
@pose			before()
@pose		end
@pose
@pose		remote:FireServer(...)
@pose	end

	for _, a in actions do
		local action = Instance.new("InputAction")
		action.Name = a[1]
		action.Type = Enum.InputActionType[a[2]]
@vr		local pad, vr = {}, {}

		for _, keys in a[3] do
			local binding = Instance.new("InputBinding")

			for k, v in keys do
				binding[k] = v
			end

			binding.Parent = action
@vr
@vr			if a[7] ~= nil and rivet_pad(keys) then
@vr				table.insert(pad, binding)
@vr			end
		end
@vr
@vr		-- `vr: nil` is `false`: no button while a headset is worn.
@vr		if a[7] ~= nil then
@vr			if a[7] then
@vr				local binding = Instance.new("InputBinding")
@vr				binding.Name = "VR"
@vr
@vr				for k, v in a[7] do
@vr					binding[k] = v
@vr				end
@vr
@vr				table.insert(vr, binding)
@vr			end
@vr
@vr			local function worn()
@vr				for _, b in pad do
@vr					b.Parent = if rivet_vr.VREnabled then nil else action
@vr				end
@vr
@vr				for _, b in vr do
@vr					b.Parent = if rivet_vr.VREnabled then action else nil
@vr				end
@vr			end
@vr
@vr			worn()
@vr			rivet_vr:GetPropertyChangedSignal("VREnabled"):Connect(worn)
@vr		end

		if a[4] ~= nil then
			local binding = Instance.new("InputBinding")
			binding.Name = "Touch"
			binding.Parent = action
			task.spawn(rivet_touch_button, a[4], binding, context)
		end

		action.Parent = context
		out[a[1]] = action
		local hears, remote = a[5], a[6]

		if remote ~= nil then
			if hears == "presses" then
				action.Pressed:Connect(function()
@!pose					remote:FireServer()
@pose					fire(remote)
				end)
			elseif hears == "releases" then
				action.Released:Connect(function()
@!pose					remote:FireServer()
@pose					fire(remote)
				end)
			elseif a[2] == "Bool" then
				action.StateChanged:Connect(function(v)
@!pose					remote:FireServer(v == true)
@pose					fire(remote, v == true)
				end)
			else
				local last, waiting = -1, false

				local function send()
					waiting = false
					last = os.clock()
					remote:FireServer(action:GetState())
				end

				action.StateChanged:Connect(function()
					if waiting then
						return
					end

					local wait = last + 0.05 - os.clock()

					if wait <= 0 then
						send()
					else
						waiting = true
						task.delay(wait, send)
					end
				end)
			end
		end
	end

	context.Parent = game:GetService("ReplicatedStorage")
	return context, out
end"#;

/// A game that binds Shift: Roblox locks the mouse on the same key, unless
/// `EnableMouseLockOption` is off when a player joins. Only the server can
/// turn it off, and in Studio the player may be there before it runs.
pub const INPUT_SHIFT: &str = r#"-- Shift is one of this game's keys, so it doesn't lock the mouse too.
game:GetService("StarterPlayer").EnableMouseLockOption = false

for _, player in game:GetService("Players"):GetPlayers() do
	player.DevEnableMouseLock = false
end"#;

/// A client's heads and hands (`Pose`s): each a table whose `GetState()` is
/// where it is in the world now. With a headset, the `UserCFrame` Roblox
/// tracks, from the camera and its `HeadScale`, as Roblox's `VRService`
/// docs place it. Without one, or while it doesn't track that hand, the
/// head is the camera, the left hand before it, low, and the right hand
/// along the ray through the mouse, or the middle of the screen, looking
/// where it points. Those the server hears go to it: each press first sends
/// them reliably, numbered (`send`), and between presses they go when one
/// moved, at most 20 times a second, unreliably. `StateChanged` fires on a
/// frame where it moved.
pub const INPUT_POSES: &str = r#"local rivet_pose_vr = game:GetService("VRService")
local rivet_pose_input = game:GetService("UserInputService")

local function rivet_pose(track: Enum.UserCFrame): CFrame
	local camera = workspace.CurrentCamera

	if rivet_pose_vr.VREnabled and rivet_pose_vr:GetUserCFrameEnabled(track) then
		local o = rivet_pose_vr:GetUserCFrame(track)
		return camera.CFrame * (o.Rotation + o.Position * camera.HeadScale)
	end

	local view = camera.CFrame

	if track == Enum.UserCFrame.Head then
		return view
	elseif track == Enum.UserCFrame.LeftHand then
		return view * CFrame.new(-0.9, -1, -1.6)
	end

	local ray

	if rivet_pose_input.PreferredInput == Enum.PreferredInput.KeyboardAndMouse then
		local mouse = rivet_pose_input:GetMouseLocation()
		ray = camera:ViewportPointToRay(mouse.X, mouse.Y)
	else
		local size = camera.ViewportSize
		ray = camera:ViewportPointToRay(size.X / 2, size.Y / 2)
	end

	local at = ray.Origin + ray.Direction * 2.2 - view.UpVector * 0.5
	return CFrame.lookAt(at, ray.Origin + ray.Direction * 200)
end

local function rivet_moved(a: CFrame, b: CFrame?): boolean
	return b == nil
		or vector.magnitude(a.Position - b.Position) > 0.01
		or vector.dot(a.LookVector, b.LookVector) < 0.99995
		or vector.dot(a.UpVector, b.UpVector) < 0.99995
end

local function rivet_poses(defs: { any }, sure: RemoteEvent?, stream: UnreliableRemoteEvent?)
	local out = {}
	local heard = {}

	for _, d in defs do
		local track = Enum.UserCFrame[d[2]]
		local pose = {}
		local list = {}
		local watching = false

		function pose.GetState(_)
			return rivet_pose(track)
		end

		local changed = {}

		function changed.Connect(_, f)
			local c = { Connected = true }

			function c.Disconnect()
				c.Connected = false
			end

			table.insert(list, { c, f })

			if not watching then
				watching = true
				local was = nil

				game:GetService("RunService").RenderStepped:Connect(function()
					local now = rivet_pose(track)

					if not rivet_moved(now, was) then
						return
					end

					was = now

					for _, h in table.clone(list) do
						if h[1].Connected then
							task.spawn(h[2], now)
						end
					end
				end)
			end

			return c
		end

		pose.StateChanged = changed
		out[d[1]] = pose

		if d[3] then
			table.insert(heard, track)
		end
	end

	if sure == nil or stream == nil or #heard == 0 then
		return out, nil
	end

	local n, sent, last = 0, {}, -1

	local function now()
		local v = table.create(#heard)

		for i, track in heard do
			v[i] = rivet_pose(track)
		end

		return v
	end

	game:GetService("RunService").Heartbeat:Connect(function()
		local clock = os.clock()

		if clock - last < 0.05 then
			return
		end

		local v = now()
		local moved = false

		for i, cf in v do
			if rivet_moved(cf, sent[i]) then
				moved = true
				break
			end
		end

		if moved then
			last = clock
			n += 1
			sent = v
			stream:FireServer(n, table.unpack(v))
		end
	end)

	return out, function()
		n += 1
		sent = now()
		sure:FireServer(n, table.unpack(sent))
	end
end"#;

/// Asset structs (`asset struct Axe`): each field a table of its name,
/// class, id and what to set, whose template `Animation` or `Sound` is made the first
/// time it is used, so a program that never plays one makes none, and off
/// Roblox no Instance is needed; a model's is in the place, under the name
/// of its struct, `of` (`assets::PLACE`). `rivet_asset(item, x)` is `Axe.of(x).chop`:
/// on the first read for that Instance, an `AnimationTrack` loaded on its
/// `Animator`, or a `Sound` put inside it, whose copies `rivet_voices` keeps
/// (`VOICES`); after that, the same one. What
/// it holds for an Instance goes when the Instance is destroyed. A server
/// makes an `Animator` a rig lacks, as Roblox's docs ask, so every client
/// sees what it plays; a client waits for the server's. The `...` keeps Luau
/// from inlining them, so a stop names the line that read the asset.
pub const ASSETS: &str = r#"local function rivet_template(item: any): Instance
	local t = item.template
	if t == nil and item.of ~= nil then
		-- A model that has only begun to reach a player would be copied in
		-- part. A server that runs one task never counts as loaded.
		if game:GetService("RunService"):IsClient() and not game:IsLoaded() then
			game.Loaded:Wait()
		end
		local all = game:GetService("ReplicatedStorage"):WaitForChild("Rivet")
		t = all:WaitForChild(item.of):WaitForChild(item.name)
		item.template = t
	elseif t == nil then
		t = Instance.new(item.class)
		t.Name = item.name
		if item.class == "Animation" then
			t.AnimationId = item.id
		else
			t.SoundId = item.id
			for k, v in item.props do
				t[k] = v
			end
		end
		item.template = t
	end
	return t
end
local function rivet_animator(x: Instance, ...): Animator
	if x:IsA("Animator") then
		return x
	end
	local holder = x
	if x:IsA("Model") then
		holder = x:FindFirstChildOfClass("Humanoid") or x:FindFirstChildOfClass("AnimationController")
		if holder == nil then
			error(`{x:GetFullName()} has no Humanoid or AnimationController to play an animation`, 3)
		end
	end
	local a = holder:FindFirstChildOfClass("Animator")
	if a == nil then
		if game:GetService("RunService"):IsClient() then
			error(`{holder:GetFullName()} has no Animator yet: the server makes it`, 3)
		end
		a = Instance.new("Animator")
		a.Parent = holder
	end
	return a
end
local rivet_held = setmetatable({}, { __mode = "k" })
local rivet_voices = setmetatable({}, { __mode = "k" })
local function rivet_asset(item: any, x: Instance, ...): any
	local held = rivet_held[x]
	if held == nil then
		held = {}
		rivet_held[x] = held
		x.Destroying:Connect(function()
			rivet_held[x] = nil
		end)
	end
	local v = held[item]
	if v == nil then
		if item.class == "Animation" then
			v = rivet_animator(x):LoadAnimation(rivet_template(item))
			for k, value in item.props do
				v[k] = value
			end
		else
			v = rivet_template(item):Clone()
			v.Parent = x
			rivet_voices[v] = {}
		end
		held[item] = v
	end
	return v
end"#;

/// An asset struct's sound played again while it plays:
/// `rivet_sound_play(s)` is `s.Play()` on any `Sound`. One `Sound` is one
/// voice, and Roblox's `Play` starts it over, so a sound the asset struct
/// holds that is still playing plays a copy of itself beside it, as it is
/// now (a speed the game set stays), which goes when it ends. A looped
/// sound starts over, as Roblox's does, since two loops would never end.
/// `rivet_sound_stop(s)` stops the sound and ends its copies. A play after
/// the last has ended copies nothing, and costs what Roblox's `Play` does.
pub const VOICES: &str = r#"local function rivet_sound_play(s: Sound)
	local copies = rivet_voices[s]
	if copies == nil or not s.IsPlaying or s.Looped then
		s:Play()
		return
	end
	local copy = s:Clone()
	copy.TimePosition = 0
	copy.Parent = s.Parent
	copies[copy] = true
	copy.Ended:Once(function()
		copies[copy] = nil
		copy:Destroy()
	end)
	copy:Play()
end
local function rivet_sound_stop(s: Sound)
	s:Stop()
	local copies = rivet_voices[s]
	if copies ~= nil then
		for copy in copies do
			copy:Destroy()
		end
		table.clear(copies)
	end
end"#;

/// `Heavy.animate(body)`: each character keeps a list of the asset structs
/// that gave it moves, newest last, and Roblox's `Animate` script plays, for
/// each move, the newest one's, or the character's own. Rivet puts them
/// under `Animate` as Roblox's docs show, but swaps the `Animation` for a
/// new one rather than changing its id: `Animate` hears that, and plays the
/// new one at the character's next move, with no state forced. The
/// character's own are kept the first time, and put back once nothing gives
/// that move. Each call gives a connection, whose `Disconnect` takes its
/// moves off, so `until` ends it as it ends a handler. A character that gets
/// its `Animate` later gets the moves then.
pub const MOVES: &str = r#"local RIVET_MOVES = {
	idle = { "idle", "Animation1" },
	walk = { "walk", "WalkAnim" },
	run = { "run", "RunAnim" },
	jump = { "jump", "JumpAnim" },
	fall = { "fall", "FallAnim" },
	climb = { "climb", "ClimbAnim" },
	swim = { "swim", "Swim" },
	swim_idle = { "swimidle", "SwimIdle" },
	sit = { "sit", "SitAnim" },
}
local rivet_moving = setmetatable({}, { __mode = "k" })
local function rivet_moves_apply(rig: Instance, m: any)
	local animate = rig:FindFirstChild("Animate")
	if animate == nil then
		return
	end
	if m.own == nil then
		m.own, m.shown = {}, {}
		for move, at in RIVET_MOVES do
			local value = animate:FindFirstChild(at[1])
			if value ~= nil then
				local kept = {}
				for _, a in value:GetChildren() do
					if a:IsA("Animation") then
						table.insert(kept, a:Clone())
					end
				end
				m.own[move] = kept
			end
		end
	end
	for move, at in RIVET_MOVES do
		local value = animate:FindFirstChild(at[1])
		if value == nil then
			continue
		end
		local want = nil
		for i = #m.sets, 1, -1 do
			want = m.sets[i].set[move]
			if want ~= nil then
				break
			end
		end
		if m.shown[move] == want then
			continue
		end
		m.shown[move] = want
		for _, a in value:GetChildren() do
			if a:IsA("Animation") then
				a:Destroy()
			end
		end
		if want ~= nil then
			local a = rivet_template(want):Clone()
			a.Name = at[2]
			a.Parent = value
		else
			for _, a in m.own[move] or {} do
				a:Clone().Parent = value
			end
		end
	end
end
local function rivet_animate(set: any, rig: Instance): any
	if rig:IsA("Humanoid") then
		rig = rig.Parent :: Instance
	end
	local m = rivet_moving[rig]
	if m == nil then
		m = { sets = {} }
		rivet_moving[rig] = m
		rig.ChildAdded:Connect(function(c)
			if c.Name == "Animate" then
				m.own = nil
				rivet_moves_apply(rig, m)
			end
		end)
	end
	for i, e in m.sets do
		if e.set == set then
			table.remove(m.sets, i)
			break
		end
	end
	local entry = { set = set }
	function entry.Disconnect()
		local i = table.find(m.sets, entry)
		if i ~= nil then
			table.remove(m.sets, i)
			rivet_moves_apply(rig, m)
		end
	end
	table.insert(m.sets, entry)
	rivet_moves_apply(rig, m)
	return entry
end
local function rivet_animates(set: any, rig: Instance): boolean
	if rig:IsA("Humanoid") then
		rig = rig.Parent :: Instance
	end
	local m = rivet_moving[rig]
	if m == nil then
		return false
	end
	for _, e in m.sets do
		if e.set == set then
			return true
		end
	end
	return false
end"#;

/// A play build's numbers (`crate::numbers`), after the table that holds
/// them, `rivet_n`: `rivet dev` changes them while a match runs.
///
/// The server hears what they are to be from Rivet's Studio plugin, in a
/// StringValue of ServerStorage, and tells every client in another. Both hold lines whose first
/// names the code, so another build's numbers are never taken. A change that comes
/// while `rivet.act` runs steps holds from a step a little ahead of them all:
/// `rivet_numbers_at` is told each step before it runs, and puts in what
/// holds at it, so a client that goes back and runs old steps again runs them
/// on the old numbers. With no steps a change holds as it is heard.
///
/// `rivet_tuned` takes the functions that write a changed number into the
/// values the game's top level keeps, which compare with `rivet_was`.
pub fn numbers(server: bool) -> String {
    let own = if server {
        NUMBERS_SERVER
    } else {
        NUMBERS_CLIENT
    };
    NUMBERS.replace("\t-- RIVET_SIDE", own)
}

/// The same for a play build's tests off Roblox, where nothing changes them.
pub const NUMBERS_KEPT: &str = r#"local rivet_was: {number} = rivet_n
local function rivet_numbers_at(_name: string, _step: number, _ahead: (() -> number)?) end"#;

const NUMBERS: &str = r#"local rivet_was: {number} = table.clone(rivet_n)
local rivet_tuned, rivet_numbers_at
do
	local code = "RIVET_CODE"
	local store = game:GetService("ReplicatedStorage")
	local writes, changes, steps = {}, {}, {}
	-- What holds before the first of `changes`, where it isn't as built; and
	-- what holds after the last.
	local base, last = {}, table.clone(rivet_n)

	local function put(values: { [number]: number })
		for n, value in values do
			rivet_was[n] = rivet_n[n]
			rivet_n[n] = value
		end
		for _, write in writes do
			write()
		end
		for n in values do
			rivet_was[n] = rivet_n[n]
		end
	end

	local function turn(change: any, on: boolean)
		if change.on ~= on then
			change.on = on
			put(if on then change.to else change.from)
		end
	end

	-- A new change: at once with no steps to wait for, else at its step, or
	-- after two seconds where that step never comes.
	local function add(change: any)
		change.from, change.on, change.heard = {}, false, os.clock()
		for n, value in change.to do
			change.from[n] = last[n]
			last[n] = value
		end
		while changes[1] and changes[1].on and os.clock() - changes[1].heard > 10 do
			for n, value in table.remove(changes, 1).to do
				base[n] = value
			end
		end
		table.insert(changes, change)
		if next(change.at) == nil then
			turn(change, true)
		else
			task.delay(2, turn, change, true)
		end
	end

	function rivet_tuned(write: () -> ())
		table.insert(writes, write)
	end

	function rivet_numbers_at(name: string, step: number, ahead: (() -> number)?)
		steps[name] = { step = step, ahead = ahead, heard = os.clock() }
		for i = #changes, 1, -1 do
			local at = changes[i].at[name]
			if at and step < at then
				turn(changes[i], false)
			end
		end
		for _, change in changes do
			local at = change.at[name]
			if at and step >= at then
				turn(change, true)
			end
		end
	end

	-- What a StringValue says, line by line, when it is of this code: its
	-- first line is the code's name. An attribute holds 50 characters.
	local function read(value: StringValue): { string }?
		local lines = string.split(value.Value, "\n")
		return if lines[1] == code then lines else nil
	end

	-- RIVET_SIDE
end"#;

const NUMBERS_SERVER: &str = r#"	-- A change waits until the client farthest ahead has heard it: its own
	-- steps run ahead by the way there and back, which its hands told, and
	-- these many more are for a message that comes late.
	local SPARE = 3
	local MOST = 45
	local count = 0

	local function write_pairs(values: { [number]: number }): string
		local parts = {}
		for n, value in values do
			table.insert(parts, `{n} {value}`)
		end
		return table.concat(parts, " ")
	end

	local function named(name: string, parent: Instance): StringValue
		local value = Instance.new("StringValue")
		value.Name = name
		value.Parent = parent
		return value
	end
	local told = named("RivetNumbers", store)
	local asked = named("RivetNumbersAsk", game:GetService("ServerStorage"))
	asked:GetPropertyChangedSignal("Value"):Connect(function()
		local said = read(asked)
		if said == nil then
			return
		end
		local to = {}
		for n, text in string.split(said[2], " ") do
			local value = tonumber(text)
			if value and last[n] ~= nil and last[n] ~= value then
				to[n] = value
			end
		end
		if next(to) == nil then
			return
		end
		local at = {}
		for name, ran in steps do
			if os.clock() - ran.heard < 1 then
				local ahead = if ran.ahead then ran.ahead() else 0
				at[name] = ran.step + math.min(ahead + SPARE, MOST)
				-- Never before a change asked for earlier, which it replaces.
				for _, change in changes do
					at[name] = math.max(at[name], change.at[name] or 0)
				end
			end
		end
		count += 1
		add({ count = count, to = to, at = at })
		-- The code, what held before the changes, and three lines for each
		-- change: its count, its values, and the step it waits for by name.
		local lines = { code, write_pairs(base) }
		for _, change in changes do
			table.insert(lines, tostring(change.count))
			table.insert(lines, write_pairs(change.to))
			local waits = {}
			for name, step in change.at do
				table.insert(waits, `{step} {name}`)
			end
			table.insert(lines, table.concat(waits, "\t"))
		end
		told.Value = table.concat(lines, "\n")
	end)
	-- Told last: the plugin asks as soon as it reads it, and once more where a
	-- match of the same code starts again.
	store:SetAttribute("RivetCode", nil)
	store:SetAttribute("RivetCode", code)"#;

const NUMBERS_CLIENT: &str = r#"	local count = nil

	local function read_pairs(text: string): { [number]: number }
		local values = {}
		for n, value in string.gmatch(text, "(%S+) (%S+)") do
			values[tonumber(n) :: number] = tonumber(value) :: number
		end
		return values
	end

	local function hear(told: StringValue)
		local said = read(told)
		if said == nil then
			return
		end
		if count == nil then
			count = 0
			local values = read_pairs(said[2])
			for n, value in values do
				last[n] = value
			end
			put(values)
		end
		for i = 3, #said, 3 do
			local this = tonumber(said[i]) :: number
			if this > count then
				count = this
				local at = {}
				for step, name in string.gmatch(said[i + 2], "(%d+) ([^\t]+)") do
					at[name] = tonumber(step)
				end
				add({ to = read_pairs(said[i + 1]), at = at })
			end
		end
	end
	local function found(child: Instance)
		if child.Name == "RivetNumbers" and child:IsA("StringValue") then
			child:GetPropertyChangedSignal("Value"):Connect(function()
				hear(child)
			end)
			hear(child)
		end
	end
	store.ChildAdded:Connect(found)
	for _, child in store:GetChildren() do
		found(child)
	end"#;
