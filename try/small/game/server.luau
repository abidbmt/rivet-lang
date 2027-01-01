--!optimize 2
--!nocheck
-- A Roblox server off Roblox, for the tests that reach Roblox: `rivet test`
-- runs each on it, unless `--roblox` sends them to a real server. A test's
-- task runs here as it runs in a Luau execution task on Roblox, with this
-- module's `game`, `Instance`, `task` and data types in place of Roblox's.
--
-- The rule: anything here gives Roblox's answer, or stops the test as one
-- this server can't run (a gap), never another answer. A gap is a property
-- read before the game sets it with no default known here, a method or
-- service not written here, an event Roblox fires that this server never
-- would (a touch, a death), and where a loose part is, since Roblox's
-- physics moves it. The facts copied here were read on Roblox 0.750 through
-- Open Cloud on 2026-12-14 (`tests/roblox/standin.py` asks both the same questions).
--
-- Its clock counts frames of 16,667 µs; a wait moves it on at once, and each
-- look at it by a tenth of a microsecond. Events are
-- deferred, as on the test place: a handler runs once the thread that fired
-- it yields or ends. Random numbers start from the same seed each run.
--
-- Each player who joins a test has a side of their own beside the server's
-- (`players.luau`): a world, with its own `game`, Instances, tags and threads.
-- What runs now is on one side, `current`; an Instance belongs to the side
-- that made it, and code of another that reaches it is this file's mistake.

local data = require("./data")

local S = {}

-- A frame is 16,667 µs, at least what Roblox's take at 60 a second, so a
-- wait always covers its time, as on Roblox.
local FRAME = 0.016667
local frame = 0
local epoch = os.time() -- the first run's clock on Roblox, so dates look real

---------------------------------------------------------------------------
-- Sides
---------------------------------------------------------------------------

local server = {
	server = true, name = "the server", services = rivet_native.for_the_world({}), tags = {}, tag_added = {}, tag_removed = {},
	waiting = {}, driven = {}, class_methods = {}, server_time = 0,
}
S.server_side = server
local current = server
-- What tells the players' sides of the server's changes, once one is on.
local touched = nil

---------------------------------------------------------------------------
-- Gaps
---------------------------------------------------------------------------

local own_source = debug.info(1, "s")
local own_sources = { [own_source] = true }
for _, name in { "near", "screen", "shown", "limits", "letters", "marks" } do
	own_sources[(string.gsub(own_source, "server", name))] = true
end

-- The first line of the test's task (not of this server) on the stack.
local function where(): string
	for level = 2, 60 do
		local source, line = debug.info(level, "sl")
		if source == nil then
			break
		end
		-- What plays the players stands under the program, in one file with it.
		if not own_sources[source] and source ~= "[C]" and line ~= nil and line > 0 and not (source == S.play_in and line >= S.play_from) then
			return `{string.gsub(source, "^@", "")}:{line}`
		end
	end
	return ""
end

local new_instance_service
local roblox_typeof

local function gap(what: string): never
	if S.asking then
		-- A file of questions (`rivet standin`) hears it as an answer, and asks on. Where one catches it without a word, whoever
		-- compares the answers must hear of it all the same (`tests/standin/outside.py`).
		if S.asking == "aloud" then
			print(`--gap-- {what}`)
		end
	elseif S.on_gap ~= nil then
		-- Random play goes on past one (`random.luau`): only its thread ends.
		S.on_gap(what, where())
	elseif current.gap == nil then
		current.gap = { what, where() }
	end
	error(setmetatable({ rivet_gap = what }, {
		__tostring = function()
			return `the stand-in server {what}`
		end,
	}), 0)
end

-- `doing` is what physics would do, as "fire `Part.Touched`": the server
-- `rivet test --roblox` runs a test on has physics.
local function needs_physics(doing: string): never
	gap(`runs no physics, so it can't {doing}`)
end

-- An error Roblox gives, at the line of the test's task that caused it.
local function fail(message: string): never
	local level = 2
	while true do
		local source, called = debug.info(level, "sf")
		-- A frame's sums go through `compiler/stand`, which is C to Luau.
		if own_sources[source] or source == "[C]" and called ~= pcall and called ~= xpcall and debug.info(level + 1, "s") ~= nil then
			level += 1
		else
			break
		end
	end
	if string.find(message, "^invalid argument #") or string.find(message, "^missing argument #") or string.find(message, "^attempt to ") and not string.find(message, "incompatible value type", 1, true) or string.find(message, "^wrong number of arguments") or string.find(message, "^cannot register a finalizer") or string.find(message, "^stack overflow") then
		error(message, level)
	end
	-- Only the words of Luau's own kind have their place before them on Roblox (`tests/standin/README.md`). Of the others
	-- the place is told here where nobody catches them, and whoever does gets the words alone.
	local source, line = debug.info(level, "sl")
	S.refused = message
	S.refused_at = if line ~= nil and line > 0 then `{source}:{line}: {message}` else message
	error(S.refused_at, 0)
end
S.fail = fail

-- A value of any kind that says it's a gap when used.
local function gap_value(what: string)
	return setmetatable({}, {
		__index = function(_, k)
			gap(`has no {string.sub(what, 1, -2)}.{k}\``)
		end,
		__call = function()
			gap(`has no {what}`)
		end,
	})
end

---------------------------------------------------------------------------
-- Numbers as Roblox keeps them
---------------------------------------------------------------------------

-- Luau's vectors hold 32-bit floats, as Roblox's properties do.
local function f32(n: number): number
	return vector.create(n, 0, 0).x
end

---------------------------------------------------------------------------
-- The clock and threads
---------------------------------------------------------------------------

-- What a script's clock says: on Roblox it goes on while a script works, so a
-- loop that waits for it ends. It takes some 50 ns to look, and more to do
-- something with it.
S.looks, S.looked, S.last_look = 0, -1, 0
function S.clock(): number
	if S.looked ~= frame then
		S.looked, S.looks = frame, 0
	end
	S.looks += 1
	-- Never back: who worked past the end of a frame begins the next one late.
	S.last_look = math.max(frame * FRAME + S.looks * 1e-7, S.last_look + 1e-9)
	return S.last_look
end

-- A side's `waiting` holds { at, order, thread, values, due }.
local order = 0
local deferred = {} -- { thread, values, side, depth }
-- How many events and `task.defer`s stand behind what runs now, each fired by the one before. At 80 Roblox stops it.
local depth = 0
S.deepest = 80
local errored = nil -- the server's ScriptContext.Error signal, once made

-- A Luau vector has none of a Vector3's own methods, so an error for one is
-- the stand-in's gap, not the game's; any other name is the game's own error.
-- On the server, `outcome` in
-- `standin.rs` reads it; a player's side stops here.
local VECTOR = {
	Magnitude = true, Unit = true, Abs = true, Ceil = true, Floor = true, Sign = true, Cross = true, Angle = true,
	Dot = true, FuzzyEq = true, Lerp = true, Max = true, Min = true, magnitude = true, unit = true, lerp = true, isClose = true,
}
local function vector_gap(message: string)
	local method = string.match(message, "attempt to index vector with '(%w+)'")
	if method ~= nil and not VECTOR[method] then
		return
	end
	if method ~= nil and S.on_gap ~= nil then
		S.on_gap(`has no \`Vector3.{method}\``, string.match(message, "[%w%./_-]+:%d+") or "")
	elseif method ~= nil and current ~= server and current.gap == nil then
		current.gap = { `has no \`Vector3.{method}\``, string.match(message, "[%w%./_-]+:%d+") or "" }
	end
end

-- What the running side prints and warns, by whose it is when it's a player's.
-- A side that reached a gap warns no more: its thread's stop is the stand-in's.
-- What a player's side writes in its log is heard there, all of it right after the frame's `Heartbeat`. What is written as
-- the log is told of isn't: Roblox writes it down nowhere (0.753, and r-engine's recordings of Studio's play mode).
S.logs = setmetatable({}, { __mode = "k" }) -- by side
function S.logged(kind: string, line: string)
	local log = S.logs[current]
	if log == nil or S.now_telling == log then
		return
	end
	local entry = { message = line, messageType = kind, timestamp = epoch + math.floor(frame * FRAME) }
	table.insert(log.all, entry)
	table.insert(log.new, entry)
end
-- An error is followed by the lines that it came through.
function S.log_lines(thread: thread, untold: boolean?): { string }
	local trace = {}
	for line in string.gmatch(S.lines_of(thread), "[^\n]+") do
		local at, number, name = string.match(line, "^(.-):(%d+)(.*)$")
		if at ~= nil then
			name = if name ~= "" then ` -{name}` else ""
			if not untold then
				S.logged("MessageInfo", `Script '{at}', Line {number}{name}`)
			end
			table.insert(trace, `{at}, line {number}{name}\n`)
		end
	end
	return trace
end
function S.log_error(message: any, thread: thread?)
	if S.logs[current] == nil then
		return
	end
	if message == S.refused_at and message ~= nil then
		message = S.refused -- its place stands in the stack alone
	end
	S.logged("MessageError", if type(message) == "string" then message else "Error occurred, no output from Luau.")
	local heard = S.logs[current].errors
	if type(message) ~= "string" then
		heard = nil
	end
	if thread == nil or S.finals[thread] then
		if heard ~= nil then
			heard["\0fire"](message, "", nil)
		end
	end
	if thread == nil then
		return
	end
	S.logged("MessageInfo", "Stack Begin")
	if S.finals[thread] then
		-- Then Roblox tells of it twice, at first without its lines (0.753).
		S.logged("MessageInfo", "Stack End")
		S.logged("MessageError", if type(message) == "string" then message else "Error occurred, no output from Luau.")
		S.logged("MessageInfo", "Stack Begin")
	end
	local trace = S.log_lines(thread)
	S.logged("MessageInfo", "Stack End")
	if heard ~= nil then
		heard["\0fire"](message, table.concat(trace), nil)
	end
end
function S.tell_log(side)
	local log = S.logs[side]
	if log == nil or #log.new == 0 then
		return
	end
	local new = log.new
	log.new = {}
	for _, entry in if log.signal ~= nil then new else {} do
		log.signal["\0fire"](entry.message, S.Enum.MessageType[entry.messageType], {})
	end
end

local function say(line: string)
	S.logged("MessageOutput", line)
	if S.on_say then
		S.on_say(line)
		return
	end
	print(if current == server then line else `{current.name}: {line}`)
end
-- Tells whoever runs the test, and no script hears of it.
function S.tell_tester(line: string)
	if S.on_warning then
		S.on_warning(line)
		return
	end
	if current == server or current.gap == nil then
		print(`[warning] {if current == server then "" else `{current.name}: `}{line}`)
	end
end
local function say_warning(line: string, kind: string?)
	S.logged(kind or "MessageWarning", line)
	vector_gap(line)
	S.tell_tester(line)
end
-- What Roblox writes in red while the script goes on.
function S.told_error(line: string)
	S.logged("MessageError", line)
	if S.asking then
		print(`[ERROR] {line}`) -- as Roblox's Output has it
	else
		S.tell_tester(line)
	end
end

local function report(message: any, thread: thread?)
	if S.asking then
		print(`[error] {message}`)
	end
	S.log_error(message, thread)
	vector_gap(tostring(message))
	pcall(S.own_error, message)
	if type(message) == "table" and message.rivet_gap or current ~= server and current.gap ~= nil then
		return
	end
	if errored then
		if message == S.refused_at and message ~= nil then
			message = S.refused -- its place stands in the trace alone
		end
		message = if type(message) == "string" then message else "Error occurred, no output from Luau."
		local trace = if thread ~= nil then table.concat(S.log_lines(thread, true)) else ""
		errored["\0fire"](if current == server then message else `on {current.name}'s side: {message}`, trace, nil)
	end
end

-- What fails in this server's own files isn't Roblox's answer: what Roblox does there, it can't say.
function S.own_error(message: any)
	-- Here a vector has none of its methods, wherever that is heard.
	local method = if type(message) == "string" then string.match(message, "attempt to index vector with '(%w+)'") else nil
	if method ~= nil and VECTOR[method] then
		gap(`has no \`Vector3.{method}\``)
	end
	local source, said = string.match(if type(message) == "string" then message else "", "^(.-):%d+: (.*)$")
	if source ~= nil and own_sources[source] then
		gap(`can't say what Roblox does here, where it fails itself: {said}`)
	end
end
-- Luau's own errors call a Vector3 and an Instance what they are here.
function S.as_named(message: any): any
	if message == S.refused_at then
		return S.refused
	end
	if type(message) ~= "string" then
		return message
	elseif string.find(message, "invalid value (", 1, true) then
		return (string.gsub(string.gsub(message, "%(userdata%)", "(Instance)"), "%(vector%)", "(Vector3)"))
	end
	-- What Luau says of a vector's member, Roblox says otherwise. Luau calls it a vector where one is read, and a Vector3
	-- (`luau.patch`) where one is written.
	local read, name = string.match(message, "attempt to index vector with '([^']*)'"), string.match(message, "attempt to index Vector3 with '([^']*)'")
	local called = string.match(message, "attempt to call '([^']*)' of vector") -- by `luau.patch`
	if called ~= nil then
		return `{called} is not a valid member of Vector3`
	elseif read ~= nil and tonumber(read) ~= nil then
		return (string.gsub(message, "attempt to index vector with '[^']*'", "invalid argument #2 (string expected, got number)"))
	elseif read ~= nil and not VECTOR[read] then
		return `{read} is not a valid member of Vector3`
	elseif name ~= nil then
		return `{name} cannot be assigned to`
	elseif string.find(message, "attempt to index Vector3 with ", 1, true) then
		return (string.gsub(message, "attempt to index Vector3 with (%w+)", "invalid argument #2 (string expected, got %1)"))
	end
	return message
end
function S.heard_error(ok: boolean, ...): ...any
	if ok then
		return ok, ...
	end
	local message = ...
	if S.asking then
		-- A file of questions hears it as an answer.
		local _, said = pcall(S.own_error, message)
		said = said or message
		return ok, if type(said) == "table" and rawget(said, "rivet_gap") ~= nil then tostring(said) else S.as_named(said)
	end
	S.own_error(message)
	return ok, S.as_named(message)
end
S.pcall = function(...): ...any
	if select("#", ...) == 0 then
		fail("missing argument #1")
	end
	return S.heard_error(pcall(...))
end
S.xpcall = function(f: any, handler: any, ...): ...any
	if type(handler) ~= "function" then
		fail(if handler == nil then "missing argument #2 to 'xpcall' (function expected)"
			else `invalid argument #2 to 'xpcall' (function expected, got {S.typeof(handler)})`)
	end
	local first: any = nil
	local function done(...): ...any
		S.own_error(first)
		return ...
	end
	return done(xpcall(f, function(message)
		first = message
		return handler(S.as_named(message))
	end, ...))
end
S.getmetatable = function(...): any
	local v = ...
	local m = getmetatable(...)
	local kind = type(v)
	return if kind == "string" or kind == "vector" or type(m) == "table" and rawget(m, "rivet_own") then "The metatable is locked" else m
end
S.collectgarbage = function(...: any): any
	if select("#", ...) == 0 then
		fail("missing argument #1 to 'collectgarbage' (string expected)")
	elseif ... == nil then
		fail("invalid argument #1 to 'collectgarbage' (string expected, got nil)")
	elseif ... ~= "count" then
		fail("collectgarbage must be called with 'count'; use gcinfo() instead")
	end
	return collectgarbage("count")
end
S.loadstring = function()
	fail("loadstring() is not available")
end

-- What Roblox's messages call an event: with the class that it is of (0.753, `tests/standin/deep.luau`).
function S.whole_name(s): string
	local name = s["\0name"]
	local i = rawget(s, "\0its") ~= nil and s["\0its"].it
	local c = i and S.class_of(i)
	if not c then
		return name
	elseif c.home[name] ~= nil and c.kind[name] == "e" then
		return `{if name == "Changed" and not c.is.ValueBase then "Object" else c.home[name]}.{name}`
	end
	return `{if string.sub(name, -16) == "AttributeChanged" then "Instance" else "Object"}.{name}`
end
-- A handler, as such a message names it.
function S.handler_name(heard: any): string
	if heard == nil then
		return "a thread that waits"
	end
	local source, line, name = debug.info(heard, "sln")
	return `{if name == "" then "anonymous function" else name} on line {line} in {source}`
end
function S.report_growth(what: string, dropped: number, from: number, to: number)
	S.logged("MessageError", `Exponential deferred event growth detected {what}`)
	if S.asking then
		print(`[ERROR] Exponential deferred event growth detected {what}`)
	else
		S.tell_tester(`Roblox drops {dropped} threads and handlers here, since what is deferred doubled again and again, from {from} to {to}: "Exponential deferred event growth detected"`)
	end
end
-- Roblox says it in the log alone, and whoever fired goes on.
function S.report_deep(of: string, heard: any?)
	if current ~= server and heard == nil then
		S.logged("MessageError", `Maximum re-entrancy depth ({S.deepest}) exceeded`) -- of a thread that waited for the event
	elseif current ~= server then
		S.logged("MessageError", `Maximum event re-entrancy depth exceeded for {of} when calling {S.handler_name(heard)}`)
	end
	if S.asking then
		print(`[ERROR] Maximum event re-entrancy depth exceeded for {of}`)
	else
		S.tell_tester(`{of} fired itself, or through others, {S.deepest} times over, and Roblox stops there: "Maximum event re-entrancy depth exceeded"`)
	end
end

-- Resumes a thread on its side. A side that reached a gap runs no more: what
-- it would do from there, this server can't say.
S.profiles = 0 -- how many `debug.profilebegin` the thread that runs has open: when it waits they end
S.planned = setmetatable({}, { __mode = "k" }) -- threads that wait with values, and the line each stood at
local function resume_on(side, thread: thread, ...)
	local mark = S.planned[thread]
	if mark ~= nil then
		S.planned[thread] = nil
		if coroutine.status(thread) == "suspended" and (debug.info(thread, 1, "l") or 0) == mark then
			-- As it was when it was planned.
		elseif S.asking then
			print("--gap-- a thread that was planned with values and resumed before its time")
		else
			gap("can't say what becomes of a thread that was planned with values and resumed before its time")
		end
	end
	if side.gap ~= nil and side ~= server or side.gone then
		return
	end
	local was, open = current, S.profiles
	current = side
	S.profiles = 0
	if coroutine.status(thread) ~= "suspended" then
		-- Of one that an error ended, Roblox says where that was, and of any other nothing (`tests/standin/dead.luau`).
		if coroutine.status(thread) == "dead" and rivet_native.failed(thread) then
			report("cannot resume non-suspended coroutine", thread)
		end
		current, S.profiles = was, open
		return
	end
	-- Random play times what runs in one go, and what it runs inside.
	local outer = S.on_resume and S.on_resume()
	local ok, message = coroutine.resume(thread, ...)
	if S.on_resume ~= nil then
		S.on_resumed(outer, side)
	end
	if not ok then
		report(message, thread)
	end
	current, S.profiles = was, open
end
local function resume(thread: thread, ...)
	resume_on(current, thread, ...)
end

-- A thread that isn't waiting takes no values with it, and one that runs can't be begun again.
-- Each thread that `task` holds already, and as what: nothing else takes it until then.
S.held = setmetatable({}, { __mode = "k" })
S.category = setmetatable({}, { __mode = "k" }) -- of a thread's memory, where it is known
local function thread_of(how: string, f: any, ...): thread
	-- A thread that waits has room for one more than one that begins, where the function itself takes a place.
	if select("#", ...) > (if type(f) == "thread" and debug.info(f, 1, "f") ~= nil then 8000 else 7999) then
		fail("stack overflow (too many arguments)")
	end
	if type(f) == "function" then
		local made = coroutine.create(f)
		S.category[made] = S.category[coroutine.running()]
		if how ~= "spawn" and select("#", ...) > 0 then
			S.planned[made] = 0
		end
		return made
	elseif type(f) ~= "thread" then
		fail(`invalid argument #{if how == "delay" then 2 else 1} to '{how}' (function or thread expected)`)
	elseif S.held[f] ~= nil then
		fail(`Cannot call task.{how} on a thread that is already '{S.held[f]}' in the task library`)
	end
	local status = coroutine.status(f)
	if status ~= "suspended" and (select("#", ...) > 0 or how == "spawn" and (status ~= "dead" or rivet_native.failed(f))) then
		fail(`cannot {how} non-suspended coroutine with arguments`)
	end
	if how ~= "spawn" and select("#", ...) > 0 then
		S.planned[f] = debug.info(f, 1, "l") or 0
	end
	return f
end

local function later(seconds: number, frames: number, thread: thread, ...)
	order += 1
	table.insert(current.waiting, { frame + frames, order, thread, table.pack(...), frame * FRAME + S.worked() + seconds })
end


-- What was kept for later, up to the 8,000 values that a thread has room for: `table.unpack` itself, with what it is
-- told, gives back three fewer (`tests/standin/hid.luau`).
function S.all_of(kept)
	if kept.n > 7990 then
		return S.after_three(kept, table.unpack(kept, 4, kept.n))
	end
	return table.unpack(kept, 1, kept.n)
end
function S.after_three(kept, ...)
	return kept[1], kept[2], kept[3], ...
end

-- Runs every deferred thread and handler, and those they defer, as Roblox
-- does at a resumption point. After the threads that waited, it runs only
-- those there are (`once`): what they defer comes after `Heartbeat`
-- (`tests/standin/order.luau`). So does what `between` fires: it changes
-- things before those hear of anything, as a tween does.
local run_deferred
S.answered = {} :: { any } -- who asked a function that waited, and has its answer now (`answer_of`)
function S.is_answered(thread: thread)
	table.insert(S.answered, { thread, current })
end
function run_deferred(once: boolean?, between: (() -> ())?)
	local rounds = 0
	local held = {} -- how much each round held
	while #deferred > 0 and not (once and rounds > 0) or between ~= nil do
		rounds += 1
		local list = deferred
		-- Work that doubles again and again: after four rounds of which each held at least twice the one before, and the
		-- second 100 or more, Roblox drops all that comes next, whatever it is (`tests/standin/fans.luau`).
		local a, b, c, d = held[rounds - 4], held[rounds - 3], held[rounds - 2], held[rounds - 1]
		if a ~= nil and b >= 100 and b >= 2 * a and c >= 2 * b and d >= 2 * c then
			-- Since 0.753 it names the first that was too many.
			local first = list[1]
			local of = if first[5] ~= nil then S.whole_name(first[5]) else nil
			S.inside.on(first[3], S.report_growth, if of == nil then "calling task.defer" else `for {of} when calling {S.handler_name(first[6])}`, #list, a, d)
			deferred = {}
			break
		end
		held[rounds] = #list
		deferred = {}
		if between ~= nil then
			between()
			between = nil
		end
		for _, d in list do
			if d[4] > S.deepest then
				local of = d[5]
				S.inside.on(d[3], S.report_deep, if of ~= nil then S.whole_name(of) else "an event", d[6])
				continue
			end
			depth = d[4]
			S.held[d[1]] = nil
			if d[5] ~= nil then
				S.now_telling = rawget(d[5], "\0log")
				resume_on(d[3], d[1], S.all_of(d[2]))
				S.now_telling = nil
			else
				resume_on(d[3], d[1], S.all_of(d[2]))
			end
		end
		depth = 0
	end
	if not once and #S.answered > 0 then
		local list = S.answered
		S.answered = {}
		for _, a in list do
			resume_on(a[2], a[1])
		end
		run_deferred()
	end
end

-- Roblox resumes a wait on the first frame at or past its time, and never on
-- the frame it began.
-- What begins before a frame's threads were woken (`S.early`) may wake with them.
local function frames_for(seconds: number): number
	if S.early and seconds <= 0 then
		return 0
	end
	return math.max(1, math.ceil((seconds + S.worked()) / FRAME - 1e-9))
end
-- How far into its frame a script is that worked for a while before it asked: its wait counts from there, as on Roblox.
function S.worked(): number
	local into = S.last_look - frame * FRAME
	return if into > 2e-4 then into else 0
end
-- Whole or not, a text that is a number too, and nothing for 0. Without end it is 0.
function S.seconds_of(how: string, seconds: any): number
	local s = if seconds == nil then 0 elseif type(seconds) == "string" or type(seconds) == "number" then tonumber(seconds) else nil
	if s == nil then
		fail(`invalid argument #1 to '{how}' (number expected, got {S.typeof(seconds)})`)
	end
	return if s ~= s or s == math.huge then 0 else math.max(s, 0)
end

-- Roblox wakes some a little before the others in each frame: who waits for a child, and those of the old `wait`, `spawn`
-- and `delay` (`tests/standin/wakes.luau`). A side's `old` holds them: `run` with what it is told, from `due` on.
function S.old_way(seconds: number, run: (any) -> (), more: any?): any
	order += 1
	local began = frame * FRAME + (if S.early then 0 else 2e-4)
	local w = more or {}
	w.order, w.began, w.due, w.run = order, frame, began + seconds, run
	current.old = current.old or {}
	table.insert(current.old, w)
	return w
end
function S.wake(side)
	local list = side.old
	if list == nil or #list == 0 then
		return
	end
	local due = {}
	for _, w in table.clone(list) do
		if w.look ~= nil then
			w.look(w)
		end
	end
	for k = #list, 1, -1 do
		local w = list[k]
		if w.due <= frame * FRAME + 1e-9 then
			table.insert(due, table.remove(list, k))
		end
	end
	if #due == 0 then
		return
	end
	table.sort(due, function(a, b)
		return if a.due == b.due then a.order < b.order else a.due < b.due
	end)
	local was = current
	current = side
	for _, w in due do
		w.run(w)
	end
	current = was
	run_deferred()
end
-- The old ones, of at least 0.03 seconds. What isn't a number is none.
function S.old_seconds(seconds: any): number
	local s = tonumber(seconds) or 0
	return if s ~= s or s == math.huge then 0.03 else math.max(s, 0.03)
end
function S.wait(seconds: any): (number, number)
	local me = coroutine.running()
	if not coroutine.isyieldable() then
		fail("thread is not yieldable")
	end
	S.old_way(S.old_seconds(seconds), function(w)
		resume(me, (frame - w.began) * FRAME, frame * FRAME)
	end)
	return coroutine.yield()
end
function S.spawn(...)
	if select("#", ...) == 0 then
		fail("Spawn function requires 1 argument")
	end
	S.runs_later(..., 0.03)
end
-- They look at what they are to call only then, and take a table that can be called, which `task` doesn't.
function S.runs_later(f: any, seconds: number)
	S.old_way(seconds, function(w)
		local meta: any = if type(f) == "table" then getmetatable(f :: any) else nil
		if type(f) ~= "function" and (type(meta) ~= "table" or meta.__call == nil) then
			report(`attempt to call a {S.typeof(f)} value`)
			return
		end
		resume(coroutine.create(if type(f) == "function" then f else function(...)
			f(...)
		end), (frame - w.began) * FRAME, frame * FRAME)
	end)
end
function S.delay(...)
	if select("#", ...) < 2 then
		fail("delay function requires 2 arguments")
	end
	local seconds, f = ...
	S.runs_later(f, S.old_seconds(seconds))
end

local task = {}
function task.spawn(f: any, ...): thread
	local thread = thread_of("spawn", f, ...)
	resume(thread, ...)
	return thread
end
function task.defer(f: any, ...): thread
	local thread = thread_of("defer", f, ...)
	if depth >= S.deepest then
		-- Roblox says it in the log alone, and the thread that never runs is given back all the same (0.753,
		-- `tests/standin/deep.luau`).
		S.told_error(`Maximum re-entrancy depth ({S.deepest}) exceeded calling task.defer`)
		if S.logs[current] ~= nil then
			S.logged("MessageInfo", "Stack Begin")
			S.log_lines(coroutine.running())
			S.logged("MessageInfo", "Stack End")
		end
		return thread
	end
	S.held[thread] = "deferred"
	table.insert(deferred, { thread, table.pack(...), current, depth + 1 })
	return thread
end
function task.delay(seconds: number?, f: any, ...): thread
	local s = S.seconds_of("delay", seconds)
	local thread = thread_of("delay", f, ...)
	S.held[thread] = "delayed"
	later(s, frames_for(s), thread, ...)
	return thread
end
function task.wait(seconds: number?): number
	local me = coroutine.running()
	if not coroutine.isyieldable() then
		fail("thread is not yieldable")
	end
	local s = S.seconds_of("wait", seconds)
	if S.held[me] ~= nil then
		fail(`Cannot call task.wait on a thread that is already '{S.held[me]}' in the task library`)
	end
	local frames = frames_for(s)
	S.held[me] = "waiting"
	later(s, frames, me, frames * FRAME - S.worked())
	return (coroutine.yield())
end
function task.cancel(...)
	local thread = ...
	if type(thread) ~= "thread" then
		fail(if select("#", ...) == 0
			then "missing argument #1 to 'cancel' (thread expected)"
			else `invalid argument #1 to 'cancel' (thread expected, got {S.typeof(thread)})`)
	end
	local waiting = current.waiting
	for i = #waiting, 1, -1 do
		if waiting[i][3] == thread then
			table.remove(waiting, i)
		end
	end
	for i = #deferred, 1, -1 do
		if deferred[i][1] == thread then
			table.remove(deferred, i)
		end
	end
	local status = coroutine.status(thread)
	if status == "running" or status == "normal" then
		error("cannot cancel thread", 2)
	end
	S.held[thread] = nil
	coroutine.close(thread)
	return -- no value: `coroutine.close` would say one
end
function task.synchronize()
	gap("has no `task.synchronize`")
end
function task.desynchronize()
	gap("has no `task.desynchronize`")
end

local os = table.clone(os)
function os.clock(): number
	return S.clock()
end
function os.time(t: any): number
	if t ~= nil then
		gap("has no `os.time` of a date")
	end
	return epoch + math.floor(S.clock())
end

---------------------------------------------------------------------------
-- Signals
---------------------------------------------------------------------------

local signal_meta = { __type = "RBXScriptSignal", rivet_own = true }
local connection_meta = { __type = "RBXScriptConnection", rivet_own = true }
connection_meta.__tostring = function()
	return "Connection"
end
-- What a script reads is another signal each time, `\0same` the one that it stands for: equal, and not the same key of a
-- table. So `connected[part.Touched]` is never found again (`tests/standin/fields.luau`).
local function the_signal(s: any): any
	return rawget(s, "\0same") or s
end
function S.seen(s: any): any
	return setmetatable({ ["\0same"] = the_signal(s) }, signal_meta)
end
signal_meta.__eq = function(a, b)
	return rawequal(the_signal(a), the_signal(b))
end
signal_meta.__tostring = function(s)
	return `Signal {the_signal(s)["\0name"]}`
end
local signal_methods, connection_methods, types = {}, {}, nil
-- Roblox makes such a method anew at each read: `signal.Connect == signal.Connect` is false.
local function made_anew(f: any): any
	return function(...)
		return f(...)
	end
end
signal_meta.__index = function(_, k)
	return made_anew(signal_methods[k] or types.no_member("RBXScriptSignal", k))
end
connection_meta.__index = function(c, k)
	if k == "Connected" or k == "connected" then
		-- Its Instance may have been cleared away, since a connection doesn't hold it (`S.of_its`).
		local its = rawget(c, "\0its")
		return c["\0on"] and (its == nil or its.it ~= nil)
	end
	return made_anew(connection_methods[k] or types.no_member("RBXScriptConnection", k))
end
for _, m in { signal_meta, connection_meta } do
	m.__newindex = function(_, k)
		types.named(k)
		fail(`{k} is not a valid member of {m.__type}`)
	end
end

-- Let go of by a script, it hears nothing more, not even what was fired before and not yet told. The end of its Instance
-- takes only what comes after.
function S.no_more(c)
	c["\0on"] = false
	-- Let go of, as Roblox does: a server is long.
	local k = table.find(c["\0of"], c)
	if k ~= nil then
		table.remove(c["\0of"], k)
	end
	if rawget(c, "\0touch") then
		S.hears_touch(c["\0its"].it, -1)
	end
end
function connection_methods.Disconnect(...)
	types.given("Disconnect", { "RBXScriptConnection" }, 1, ...)
	local c = ...
	c["\0let_go"] = true
	S.no_more(c)
end

-- A signal's handlers in the order Roblox runs them: the newest first, for
-- every event it was asked about (`tests/standin/probe.luau`, "handlers of").
local function newest_first(s): { any }
	local list = {}
	for i = #s["\0list"], 1, -1 do
		table.insert(list, s["\0list"][i])
	end
	return list
end

-- A signal: `fire` defers each handler, as Roblox does with deferred events;
-- `now` runs them at once, as a frame's own events run.
--
-- What Roblox keeps to itself has a name that begins with `\0` here, in every such value: a game that asks for
-- `signal.list` or writes it is told that there is no such member, as on Roblox.
local function signal(name: string?)
	-- `own` gives each who listens values of their own.
	local s = { ["\0list"] = {}, ["\0name"] = name or "Event", ["\0held"] = false :: any, ["\0own"] = false :: any } :: any
	s["\0fire"] = function(...)
		for _, c in newest_first(s) do
			if c["\0on"] then
				if c["\0once"] then
					S.no_more(c)
				end
				if depth >= S.deepest and rawget(c, "\0waits") then
					-- Of a thread that waits Roblox says so at once, and it waits for ever.
					S.report_deep(S.whole_name(s))
					continue
				end
				table.insert(deferred, { coroutine.create(function(...)
					if not c["\0let_go"] then
						c["\0f"](...)
					end
				end), if s["\0own"] then table.pack(s["\0own"](...)) else table.pack(...), c["\0side"], depth + 1, s, if rawget(c, "\0waits") then nil else c["\0f"] })
			end
		end
	end
	s["\0now"] = function(...)
		S.run_all(newest_first(s), ...)
	end
	return setmetatable(s, signal_meta)
end
function S.run_all(list, ...)
	for _, c in list do
		if c["\0on"] then
			if c["\0once"] then
				S.no_more(c)
			end
			depth = 1
			resume_on(c["\0side"], coroutine.create(c["\0f"]), ...)
			depth = 0
		end
	end
end
-- `Stepped` and `PreSimulation` are one moment, and so are `RenderStepped` and `PreRender`: who hears the second is settled
-- before the first is told (r-engine's `frame_event_connects`, from Studio's play mode).
function S.both_now(first, second, dt: number, time: number?)
	local list = if second ~= nil then newest_first(second) else {}
	if first ~= nil and time ~= nil then
		S.run_all(newest_first(first), time, dt)
	elseif first ~= nil then
		S.run_all(newest_first(first), dt)
	end
	S.run_all(list, dt)
end
-- An event of this Instance, whose connections name it and don't hold it.
function S.of_its(i, s): any
	rawset(s, "\0its", rivet_native.only_names({ it = i }))
	return s
end
function S.listen(s, f, once: boolean?)
	-- Roblox says so, and gives a connection that hears nothing.
	if type(f) ~= "function" then
		S.told_error("Attempt to connect failed: Passed value is not a function")
		return setmetatable({ ["\0on"] = false, ["\0once"] = false, ["\0let_go"] = true, ["\0side"] = current, ["\0of"] = {} }, connection_meta)
	end
	local c = setmetatable({
		["\0on"] = true, ["\0once"] = once == true, ["\0let_go"] = false, ["\0f"] = f, ["\0side"] = current, ["\0of"] = s["\0list"],
		["\0its"] = rawget(s, "\0its"),
	}, connection_meta)
	table.insert(s["\0list"], c)
	if rawget(s, "\0touch") then
		rawset(c, "\0touch", true)
		S.hears_touch(s["\0its"].it, 1)
	end
	-- What a remote kept until something listened.
	local held = s["\0held"]
	if held then
		s["\0held"] = false
		for _, values in held do
			s["\0fire"](table.unpack(values, 1, values.n))
		end
	end
	return c
end
-- It hears no more from the moment that the event fires, and is told a little later.
local function its_own(name: string, ...): any
	local s = ...
	if type(s) ~= "table" or getmetatable(s) ~= signal_meta then
		fail(if select("#", ...) == 0 then `missing argument #1 to '{name}' (RBXScriptSignal expected)`
			else `invalid argument #1 to '{name}' (RBXScriptSignal expected, got {roblox_typeof(s)})`)
	end
	return the_signal(s)
end
function signal_methods.Once(...)
	local _, f = ...
	return S.listen(its_own("Once", ...), f, true)
end
function signal_methods.Connect(...)
	local _, f = ...
	return S.listen(its_own("Connect", ...), f)
end
function signal_methods.Wait(...)
	local s = its_own("Wait", ...)
	local me = coroutine.running()
	if not coroutine.isyieldable() then
		fail("thread cannot be yielded to Wait")
	end
	rawset(signal_methods.Once(s, function(...)
		resume(me, ...)
	end), "\0waits", true)
	return coroutine.yield()
end
function signal_methods.ConnectParallel()
	gap("has no `ConnectParallel`")
end
signal_methods.connect, signal_methods.wait = signal_methods.Connect, signal_methods.Wait
signal_methods.connectParallel, connection_methods.disconnect = signal_methods.ConnectParallel, connection_methods.Disconnect

---------------------------------------------------------------------------
-- Data types
---------------------------------------------------------------------------

types = require("./types")({
	by_colon = rivet_native.by_colon,
	S = S, own_sources = own_sources, fail = fail, gap = gap, f32 = f32, types = data.types, warn = say_warning,
	typeof = function(v)
		return roblox_typeof(v)
	end,
})
local typed = types.typed
types.misused(signal_meta, "RBXScriptSignal")
types.misused(connection_meta, "RBXScriptConnection")

-- Vector3 is Luau's vector, as on Roblox.
local Vector3 = {
	new = function(x: any, y: any, z: any)
		if type(x) == "number" and type(y) == "number" and type(z) == "number" then
			return vector.create(x, y, z)
		end
		return vector.create(types.number(x), types.number(y), types.number(z))
	end,
	zero = vector.create(0, 0, 0),
	one = vector.create(1, 1, 1),
	xAxis = vector.create(1, 0, 0),
	yAxis = vector.create(0, 1, 0),
	zAxis = vector.create(0, 0, 1),
	FromNormalId = function(side): vector
		local ways = {
			Right = vector.create(1, 0, 0), Top = vector.create(0, 1, 0), Back = vector.create(0, 0, 1),
			Left = vector.create(-1, 0, 0), Bottom = vector.create(0, -1, 0), Front = vector.create(0, 0, -1),
		}
		return ways[types.cast("NormalId", if type(side) == "string" then string.gsub(side, "^%l", string.upper) else side, 1).Name]
	end,
	FromAxis = function(axis): vector
		axis = types.cast("Axis", axis, 1)
		return vector.create(
			if axis.Name == "X" then 1 else 0,
			if axis.Name == "Y" then 1 else 0,
			if axis.Name == "Z" then 1 else 0
		)
	end,
	max = vector.max,
	min = vector.min,
}
Vector3.fromNormalId, Vector3.fromAxis = Vector3.FromNormalId, Vector3.FromAxis
setmetatable(Vector3, {
	__index = function(_, k)
		gap(`has no \`Vector3.{k}\``)
	end,
})

-- Roblox's own arithmetic, to its last digit (`tests/standin/math.luau` asks
-- both): 32-bit floats, a step at a time, and the C library's functions.
-- In Rust, as all of a CFrame is (`compiler/stand`).
local native = rivet_native
if native == nil or native.made_of ~= require("./made_of") then
	error("these tests run in the Luau that comes with this Rivet, and this is another: `rivet update` brings it, or `sh tools/build-luau.sh` in Rivet's repository", 0)
end
local cosf, sinf, atan2f, acosf = native.cosf, native.sinf, native.atan2f, native.acosf
local dot, cross, unit = native.dot, native.cross, native.unit
local function sum(a: number, b: number): number
	return f32(a + b)
end
local function times(a: number, b: number): number
	return f32(a * b)
end
local FUZZY = 1e-5
local function near(a: number, b: number, eps: number): boolean
	local apart = f32(math.abs(f32(a - b)))
	return a == b or apart < math.huge and apart <= times(eps, sum(math.abs(a), 1))
end
local function fuzzy(eps: number?, wide: boolean?): number
	local e = f32(tonumber(eps) or FUZZY)
	if not (e > 0 and (wide or e <= f32(0.1))) then
		fail("The eps value provided to FuzzyEq should be a small positive value <= 0.1")
	end
	return e
end

-- The methods of a Vector3 that a Luau vector hasn't.
local vector_methods = {}
do
	local one, two = { "Vector3" }, { "Vector3", "Vector3" }
	for name, f in { Abs = vector.abs, Ceil = vector.ceil, Floor = vector.floor, Sign = vector.sign } do
		vector_methods[name] = function(...): vector
			types.given(name, one, 1, ...)
			return f(...)
		end
	end
	for name, f in { Dot = dot, Cross = cross } do
		vector_methods[name] = function(...): any
			types.given(name, two, 2, ...)
			return f(...)
		end
	end
	-- Luau's own ends at `b` itself, and keep the other value beside a NaN.
	for _, name in { "Lerp", "lerp" } do
		vector_methods[name] = function(...): vector
			types.given(name, { "Vector3", "Vector3", "number" }, 3, ...)
			local a, b, t = ...
			return a + (b - a) * t
		end
	end
	for name, first in { Min = function(p, q) return p < q end, Max = function(p, q) return p > q end } do
		vector_methods[name] = function(...): vector
			types.given(name, one, nil, ...)
			local a = ...
			local x, y, z = a.x, a.y, a.z
			for n = 2, select("#", ...) do
				local b = select(n, ...)
				x = if first(x, b.x) then x else b.x
				y = if first(y, b.y) then y else b.y
				z = if first(z, b.z) then z else b.z
			end
			return vector.create(x, y, z)
		end
	end
	function vector_methods.Angle(...): number
		local a, b, axis = ...
		local count = select("#", ...)
		if count < 2 then
			fail(`Invalid number of arguments: {count}, Vector3.Angle expect 2 or 3`)
		end
		types.given("Angle", table.create(math.min(count, 3), "Vector3"), 3, ...)
		local c = cross(a, b)
		if c == vector.zero and dot(a, b) < 0 then
			return math.pi
		end
		local angle = atan2f(f32(math.sqrt(dot(c, c))), dot(a, b))
		return if axis ~= nil and dot(c, axis) < 0 then -angle else angle
	end
	function vector_methods.FuzzyEq(...): boolean
		types.given("FuzzyEq", two, 2, ...)
		local a, b, eps = ...
		local e = fuzzy(eps, true)
		return near(a.x, b.x, e) and near(a.y, b.y, e) and near(a.z, b.z, e)
	end
end
vector_methods.isClose = vector_methods.FuzzyEq
native.vectors(vector_methods)

local V2 = typed("Vector2")
local Vector2
Vector2 = {
	new = function(x: number?, y: number?)
		return table.freeze(setmetatable({ X = f32(types.number(x)), Y = f32(types.number(y)) }, V2))
	end,
}
setmetatable(Vector2, {
	__index = function(_, k)
		types.no_member("Vector2", k)
	end,
})
Vector2.zero = Vector2.new(0, 0)
Vector2.one = Vector2.new(1, 1)
Vector2.xAxis = Vector2.new(1, 0)
Vector2.yAxis = Vector2.new(0, 1)
-- Its numbers as a Luau vector, for Luau's 32-bit arithmetic.
local function wide(v): vector
	return vector.create(v.X, v.Y, 0)
end
local function all_wide(a: any, ...): ...vector
	if a == nil then
		return
	end
	return wide(a), all_wide(...)
end
local function each_of(f)
	return function(a)
		return Vector2.new(f(a.X), f(a.Y))
	end
end
local v2_methods = {
	Dot = function(a, b): number
		return dot(wide(a), wide(b))
	end,
	Cross = function(a, b): number
		return cross(wide(a), wide(b)).z
	end,
	Abs = each_of(math.abs), Ceil = each_of(math.ceil), Floor = each_of(math.floor), Sign = each_of(math.sign),
	Angle = function(a, b, signed: boolean?): number
		local turn = cross(wide(a), wide(b)).z
		return atan2f(if signed then turn else math.abs(turn), dot(wide(a), wide(b)))
	end,
	Lerp = function(a, b, t: number)
		local v = vector_methods.Lerp(wide(a), wide(b), t)
		return Vector2.new(v.x, v.y)
	end,
	FuzzyEq = function(a, b, eps: number?): boolean
		local e = fuzzy(eps)
		return near(a.X, b.X, e) and near(a.Y, b.Y, e)
	end,
	Min = function(a, ...)
		local v = vector_methods.Min(wide(a), all_wide(...))
		return Vector2.new(v.x, v.y)
	end,
	Max = function(a, ...)
		local v = vector_methods.Max(wide(a), all_wide(...))
		return Vector2.new(v.x, v.y)
	end,
}
for name, m in table.clone(v2_methods) do
	local most = if name == "Min" or name == "Max" then nil else 1
	v2_methods[name] = function(...): any
		if name == "Lerp" or name == "Dot" or name == "Cross" then
			types.given_cast({ "Vector2", "Vector2", if name == "Lerp" then "float" else nil }, ...)
			if name == "Lerp" then
				local a, b, t = ...
				return m(a, b, types.take("float", t, 3))
			end
		elseif name == "Angle" or name == "FuzzyEq" then
			local count = select("#", ...)
			if count < 2 then
				fail(`Invalid number of arguments: {count}, Vector2.{name} expects 2 or 3.`)
			end
			local kinds = { "Vector2", "Vector2", if name == "Angle" then "boolean" else "number" }
			types.given(name, if count > 2 then kinds else { kinds[1], kinds[2] }, 3, ...)
		else
			types.given(name, { "Vector2" }, most, ...)
		end
		return m(...)
	end
end
V2.__index = function(v, k)
	if k == "Magnitude" then
		return f32(math.sqrt(dot(wide(v), wide(v))))
	elseif k == "Unit" then
		local u = unit(wide(v))
		return Vector2.new(u.x, u.y)
	end
	return if k == "x" then v.X elseif k == "y" then v.Y elseif k == "magnitude" then v.Magnitude elseif k == "unit" then v.Unit
		else types.method(k, v2_methods[k]) or types.no_member("Vector2", k)
end
v2_methods.lerp = v2_methods.Lerp
rawset(Vector2, "min", v2_methods.Min)
rawset(Vector2, "max", v2_methods.Max)
V2.__add = function(a, b)
	types.takes(1, a, "Vector2")
	types.takes(2, b, "Vector2")
	return Vector2.new(a.X + b.X, a.Y + b.Y)
end
V2.__sub = function(a, b)
	types.takes(1, a, "Vector2")
	types.takes(2, b, "Vector2")
	return Vector2.new(a.X - b.X, a.Y - b.Y)
end
-- Times and through: two of them side by side, or one and a number, which a text may hold too.
local function v2_sides(v: any, what: string): (number, number)
	local n = if type(v) == "string" then tonumber(v) else v
	if type(n) == "number" then
		return n, n
	elseif roblox_typeof(v) ~= "Vector2" then
		fail(`attempt to {what} a Vector2 with an incompatible value type or nil`)
	end
	return v.X, v.Y
end
V2.__mul = function(a, b)
	if type(a) == "number" then
		return Vector2.new(a * b.X, a * b.Y)
	elseif type(b) == "number" then
		return Vector2.new(a.X * b, a.Y * b)
	end
	local ax, ay = v2_sides(a, "multiply")
	local bx, by = v2_sides(b, "multiply")
	return Vector2.new(ax * bx, ay * by)
end
V2.__div = function(a, b)
	if type(b) == "number" then
		return Vector2.new(a.X / b, a.Y / b)
	end
	local ax, ay = v2_sides(a, "divide")
	local bx, by = v2_sides(b, "divide")
	return Vector2.new(ax / bx, ay / by)
end
V2.__idiv = function(a, b)
	local ax, ay = v2_sides(a, "floor divide")
	local bx, by = v2_sides(b, "floor divide")
	return Vector2.new(ax // bx, ay // by)
end
V2.__unm = function(a)
	return Vector2.new(-a.X, -a.Y)
end
V2.__eq = function(a, b)
	return a.X == b.X and a.Y == b.Y
end
V2.__tostring = function(a)
	-- One without an end is in capitals here, and only here.
	return (string.gsub(`{types.long(a.X)}, {types.long(a.Y)}`, "inf", "INF"))
end

-- CFrame: a position and a rotation matrix, in 32-bit floats as Roblox's. All of it is Rust (`compiler/stand/src/
-- frame.rs`), and a userdata as on Roblox. What Rust can't answer,
-- such as a wrong argument, the functions in `slow` do.
local CF = typed("CFrame")
local cf_methods = {}
local frames
local function three(v): vector
	return vector.create(v.x, v.y, v.z)
end
-- One value for each it is given, as Roblox gives.
local function each(name: string, kind: string, f)
	local function go(c, v, ...)
		if select("#", ...) == 0 then
			return f(c, v)
		end
		return f(c, v), go(c, ...)
	end
	return function(...)
		if select("#", ...) == 1 then
			types.given(name, { "CFrame" }, 1, ...)
			return f((...), if kind == "CFrame" then frames.new() else vector.zero)
		end
		types.given(name, { "CFrame", kind }, nil, ...)
		return go(...)
	end
end
local function no_frame(c)
	types.takes(1, c, "CFrame")
end
local slow = {
	__index = function(c, k)
		no_frame(c)
		types.no_member("CFrame", k)
	end,
	__mul = function(a, b)
		if type(b) == "vector" or roblox_typeof(b) == "CFrame" then
			types.takes(1, a, "CFrame")
		end
		types.takes(2, b, "Vector3")
	end,
	__add = function(a, v)
		types.takes(1, a, "CFrame")
		types.takes(2, v, "Vector3")
	end,
	__eq = function()
		return false
	end,
	new = function(...)
		local n = select("#", ...)
		local a, b, c = ...
		if n <= 2 then
			local place = if type(a) ~= "vector" then 1 else 2
			fail(`invalid argument #{place} to 'new' (Vector3 expected, got {roblox_typeof((select(place, ...)))})`)
		elseif n == 3 then
			return frames.new(types.number(a), types.number(b), types.number(c))
		elseif n == 7 or n == 12 then
			local all = { ... }
			for k = 1, n do
				all[k] = f32(all[k])
			end
			return frames.new(table.unpack(all, 1, n))
		end
		error("Invalid number of arguments: " .. n, 0)
	end,
	lookAt = function(at: vector, target: vector, up: vector?)
		if target == nil then
			fail(`missing argument #{if at == nil then 1 else 2} to 'lookAt' (Vector3 expected)`)
		end
		return frames.lookAlong(at, three(target - at), up and three(up))
	end,
	lookAlong = function(at: vector, way: vector, up: vector?)
		return frames.lookAlong(three(at), three(way), up and three(up))
	end,
	Angles = function(rx, ry, rz)
		types.all_given(rx, ry, rz)
		return frames.Angles(f32(rx), f32(ry), f32(rz))
	end,
	fromOrientation = function(rx, ry, rz)
		types.all_given(rx, ry, rz)
		return frames.fromOrientation(f32(rx), f32(ry), f32(rz))
	end,
	in_order = function(order: string, rx, ry, rz)
		return frames.in_order(order, f32(rx), f32(ry), f32(rz))
	end,
	axes = function(p, x, y, z)
		return frames.axes(three(p), three(x), three(y), three(z))
	end,
	ToWorldSpace = each("ToWorldSpace", "CFrame", function(c, o)
		return c * o
	end),
	ToObjectSpace = each("ToObjectSpace", "CFrame", function(c, o)
		return frames.Inverse(c) * o
	end),
	PointToWorldSpace = each("PointToWorldSpace", "Vector3", function(c, v)
		return frames.PointToWorldSpace(c, v)
	end),
	PointToObjectSpace = each("PointToObjectSpace", "Vector3", function(c, v)
		return frames.PointToObjectSpace(c, v)
	end),
	VectorToWorldSpace = each("VectorToWorldSpace", "Vector3", function(c, v)
		return frames.VectorToWorldSpace(c, v)
	end),
	VectorToObjectSpace = each("VectorToObjectSpace", "Vector3", function(c, v)
		return frames.VectorToObjectSpace(c, v)
	end),
	Lerp = function(...)
		types.given_cast({ "CoordinateFrame", "CoordinateFrame", "float" }, ...)
		local a, b, t = ...
		return frames.Lerp(a, b, f32(types.take("float", t, 3)))
	end,
	Inverse = function(...)
		types.given_cast({ "CoordinateFrame" }, ...)
	end,
}
for _, name in { "Orthonormalize", "GetComponents" } do
	slow[name] = function(...)
		types.given(name, { "CFrame" }, 1, ...)
	end
end
slow.__sub = slow.__add
for _, name in { "angles_of", "moved_to", "bent", "kept", "on_axis", "broken", "unsure", "sound", "reach", "copy", "exact_inverse" } do
	slow[name] = no_frame
end
frames = native.frames(CF, slow, cf_methods)
local apply, turn, inverse, exact_inverse = frames.PointToWorldSpace, frames.VectorToWorldSpace, frames.Inverse, frames.exact_inverse
local angles_of = frames.angles_of
S.copy, S.reach, S.moved_to, S.on_axis = frames.copy, frames.reach, frames.moved_to, frames.on_axis
-- The angles Roblox shows as Orientation, in degrees to three places.
local function orientation(c): vector
	local rx, ry, rz = angles_of(c, "YXZ")
	local function deg(r)
		local d = math.round(math.deg(r) * 1000) / 1000 + 0
		return if d == -180 then 180 else d
	end
	return vector.create(deg(rx), deg(ry), deg(rz))
end

local CFrame = {
	new = frames.new,
	identity = frames.new(),
	Angles = frames.Angles,
	fromEulerAnglesXYZ = frames.Angles,
	fromOrientation = frames.fromOrientation,
	fromEulerAnglesYXZ = frames.fromOrientation,
	lookAt = frames.lookAt,
	lookAlong = frames.lookAlong,
}
function CFrame.fromEulerAngles(rx: number, ry: number, rz: number, ...)
	return frames.in_order(if select("#", ...) == 0 then "XYZ" else types.item("RotationOrder", (...)).Name, rx, ry, rz)
end
function CFrame.fromAxisAngle(axis: vector, t: number)
	local u = unit(axis)
	local c, s = cosf(t), sinf(t)
	local k = sum(1, -c)
	local x, y, z = u.x, u.y, u.z
	local xy, xz, yz = times(times(x, y), k), times(times(x, z), k), times(times(y, z), k)
	local xs, ys, zs = times(x, s), times(y, s), times(z, s)
	return frames.new(
		0, 0, 0,
		sum(times(times(x, x), k), c), xy - zs, xz + ys,
		xy + zs, sum(times(times(y, y), k), c), yz - xs,
		xz - ys, yz + xs, sum(times(times(z, z), k), c)
	)
end
function CFrame.fromMatrix(p: vector, x: vector, y: vector, z: vector?)
	if y == nil then
		fail(`missing argument #{if p == nil then 1 elseif x == nil then 2 else 3} to 'fromMatrix' (Vector3 expected)`)
	end
	if z == nil then
		-- Two that lie along each other give none, and two that are very short a short one.
		local v = cross(x, y)
		z = if dot(v, v) > 5e-13 then unit(v) else v
	end
	return frames.axes(p, x, y, z)
end
function CFrame.fromRotationBetweenVectors(...)
	types.given("fromRotationBetweenVectors", { "Vector3", "Vector3" }, 2, ...)
	local from: vector, to: vector = ...
	local c = dot(from, to)
	local long = f32(math.sqrt(times(dot(from, from), dot(to, to))))
	local v, w = cross(from, to), sum(c, long)
	if w < 1e-5 * long then
		-- Half a turn, about an axis across the first.
		v = if math.abs(from.x) > math.abs(from.y)
			then vector.create(-from.z, 0, from.x)
			else vector.create(0, -from.z, from.y)
		w = 0
	end
	-- One long, and once more where a frame is made of it, as Roblox does.
	local k = f32(1 / f32(math.sqrt(sum(sum(times(v.x, v.x), times(v.y, v.y)), sum(times(v.z, v.z), times(w, w))))))
	return frames.new(0, 0, 0, times(v.x, k), times(v.y, k), times(v.z, k), times(w, k))
end
setmetatable(CFrame, {
	__index = function(_, k)
		gap(`has no \`CFrame.{k}\``)
	end,
})

for _, name in {
	"Inverse", "GetComponents", "ToWorldSpace", "ToObjectSpace", "PointToWorldSpace", "PointToObjectSpace", "VectorToWorldSpace",
	"VectorToObjectSpace", "Orthonormalize", "Lerp",
} do
	cf_methods[name] = frames[name]
end
for name, order in { ToOrientation = "YXZ", ToEulerAnglesYXZ = "YXZ", ToEulerAnglesXYZ = "XYZ" } do
	cf_methods[name] = function(...)
		types.given(name, { "CFrame" }, 1, ...)
		return angles_of((...), order)
	end
end
function cf_methods.ToEulerAngles(...)
	types.given("ToEulerAngles", { "CFrame" }, 1, ...)
	return angles_of((...), if select("#", ...) == 1 then "XYZ" else types.item("RotationOrder", (select(2, ...))).Name)
end
function cf_methods.ToAxisAngle(...): (vector, number)
	types.given("ToAxisAngle", { "CFrame" }, 1, ...)
	local _, _, _, a, xy, xz, yx, b, yz, zx, zy, d = frames.GetComponents((...))
	local angle = f32(math.acos(math.clamp(times(sum(sum(sum(a, b), d), -1), 0.5), -1, 1)))
	if angle == 0 then
		return vector.create(1, 0, 0), 0
	elseif angle < f32(math.pi) then
		-- A turn so small that rounding ate its axis has none.
		local axis = vector.create(zy - yz, xz - zx, yx - xy)
		return if axis == vector.zero then axis else unit(axis), angle
	end
	-- Half a turn, whose axis the matrix says only twice over.
	local function long(p, q, r)
		return times(f32(math.sqrt(sum(sum(sum(p, -q), -r), 1))), 0.5)
	end
	if a >= b and a >= d then
		local x = long(a, b, d)
		local k = f32(0.5 / x)
		return vector.create(x, k * xy, k * xz), angle
	elseif a < b and b >= d then
		local y = long(b, a, d)
		local k = f32(0.5 / y)
		return vector.create(k * xy, y, k * yz), angle
	end
	local z = long(d, a, b)
	local k = f32(0.5 / z)
	return vector.create(k * xz, k * yz, z), angle
end
-- In 64 bits, unlike the rest.
function cf_methods.AngleBetween(...): number
	local c, o = ...
	if select("#", ...) ~= 2 then
		fail(`Invalid number of arguments. CFrame:AngleBetween expected 2, got {select("#", ...)}.`)
	end
	types.given("AngleBetween", { "CFrame", "CFrame" }, 2, ...)
	local dot, first, second = 0, { frames.GetComponents(c) }, { frames.GetComponents(o) }
	for i = 4, 12 do
		dot += first[i] * second[i]
	end
	return math.acos(math.clamp((dot - 1) / 2, -1, 1))
end
function cf_methods.FuzzyEq(...): boolean
	local c, o, eps = ...
	local count = select("#", ...)
	if count < 2 then
		fail(`Invalid number of arguments: {count}, CFrame.FuzzyEq expects 2 or 3.`)
	elseif roblox_typeof(c) ~= "CFrame" then
		fail(`invalid argument #1 to 'FuzzyEq' (CFrame expected, got {roblox_typeof(c)})`)
	elseif roblox_typeof(o) ~= "CFrame" then
		fail(`invalid argument #2{types.to("FuzzyEq")} (CFrame expected, got {roblox_typeof(o)})`)
	elseif count > 2 and tonumber(eps) == nil then
		fail(`invalid argument #3{types.to("FuzzyEq")} (number expected, got {roblox_typeof(eps)})`)
	end
	-- 0 and what is below it count here, unlike for a vector.
	local e = f32(tonumber(eps) or FUZZY)
	if math.abs(e) > f32(0.1) then
		fuzzy(1)
	elseif e ~= e then
		return false
	end
	e = math.abs(e)
	if not (near(c.X, o.X, e) and near(c.Y, o.Y, e) and near(c.Z, o.Z, e)) then
		return false
	end
	-- How the second one is turned, seen from the first: what that differs by from not being turned at all
	-- (`tests/standin/tried.luau`, u80).
	local turn, off = { frames.GetComponents(c:Inverse() * o) }, 0
	for i = 4, 12 do
		local d = f32(turn[i] - (if i % 4 == 0 then 1 else 0))
		off = f32(off + f32(d * d))
	end
	return off == 0 or off < f32(2 * f32(e * e))
end
cf_methods.components = cf_methods.GetComponents
-- Those that Roblox also knows with a small letter (`tests/standin/letters.luau`).
for name, m in table.clone(cf_methods) do
	if name == "Inverse" or name == "Lerp" or name == "ToAxisAngle" or name == "ToOrientation" or string.find(name, "Space$") or string.find(name, "^ToEuler") then
		cf_methods[string.lower(string.sub(name, 1, 1)) .. string.sub(name, 2)] = m
	end
end
CF.__tostring = function(c)
	local parts: { any } = { frames.GetComponents(c) }
	for i, n in parts do
		parts[i] = if n == n then types.long(n) else "NAN"
	end
	return table.concat(parts, ", ")
end

-- Color3, in 32-bit floats; a part keeps its colour as bytes.
local C3 = typed("Color3")
local Color3 = {}
local function color(r, g, b)
	return table.freeze(setmetatable({ R = f32(types.number(r)), G = f32(types.number(g)), B = f32(types.number(b)) }, C3))
end
function Color3.new(r, g, b)
	return color(r or 0, g or 0, b or 0)
end
function Color3.fromRGB(r, g, b)
	return color(f32(types.number(r)) / 255, f32(types.number(g)) / 255, f32(types.number(b)) / 255)
end
function Color3.fromHSV(h, s, v)
	h, s, v = types.number(h), types.number(s), types.number(v)
	-- A hue over 1 goes on past the last sixth, and one below 0 is black.
	if h < 0 then
		return color(0, 0, 0)
	end
	h, s, v = f32(h), f32(s), f32(v)
	local sixth = f32(h * 6)
	if sixth ~= sixth or sixth >= 2 ^ 31 then
		return color(0, 0, 0)
	end
	local i = math.min(math.floor(sixth), 5)
	local f = f32(sixth - i)
	local p, q, t = v * f32(1 - s), v * f32(1 - f32(f * s)), v * f32(1 - f32(f32(1 - f) * s))
	if i == 0 then
		return color(v, t, p)
	elseif i == 1 then
		return color(q, v, p)
	elseif i == 2 then
		return color(p, v, t)
	elseif i == 3 then
		return color(p, q, v)
	elseif i == 4 then
		return color(t, p, v)
	end
	return color(v, p, q)
end
setmetatable(Color3, {
	__index = function(_, k)
		gap(`has no \`Color3.{k}\``)
	end,
})
local c3_methods = {
	Lerp = function(...)
		types.given_cast({ "Color3", "Color3", "float" }, ...)
		local a, b = ...
		local t = f32(types.take("float", select(3, ...), 3))
		return color(a.R + (b.R - a.R) * t, a.G + (b.G - a.G) * t, a.B + (b.B - a.B) * t)
	end,
	ToHSV = function(...)
		types.given("ToHSV", { "Color3" }, 1, ...)
		local c = ...
		if math.max(c.R, c.G, c.B) > 1 or math.min(c.R, c.G, c.B) < 0 then
			S.warn("When converting to HSV, color values must be within the range of [0, 1]. Out-of-range values have been clamped.")
			c = color(math.clamp(c.R, 0, 1), math.clamp(c.G, 0, 1), math.clamp(c.B, 0, 1))
		end
		local mx, mn = math.max(c.R, c.G, c.B), math.min(c.R, c.G, c.B)
		local d = mx - mn
		local h = 0
		if d ~= 0 then
			-- How far each colour is from the strongest, step by step in 32 bits as Roblox does it.
			local r, g, b = f32(f32(mx - c.R) / f32(d)), f32(f32(mx - c.G) / f32(d)), f32(f32(mx - c.B) / f32(d))
			h = if mx == c.R then f32(b - g) elseif mx == c.G then f32(2 + f32(r - b)) else f32(4 + f32(g - r))
			-- A red with as much green as blue is at the end of the circle, not at its start.
			if h <= 0 then
				h = f32(h + 6)
			end
			h /= 6
		end
		return f32(h), f32(if mx == 0 then 0 else f32(d) / mx), mx
	end,
	ToHex = function(...)
		types.given("ToHex", { "Color3" }, 1, ...)
		local c = ...
		if c.R ~= c.R or c.G ~= c.G or c.B ~= c.B then
			fail("Unable to convert color to valid hex code")
		end
		local clamped = false
		local function byte(x: number): string
			clamped = clamped or x < 0 or x > 1
			return string.format("%02x", math.floor(math.clamp(x, 0, 1) * 255 + 0.5))
		end
		local hex = byte(c.R) .. byte(c.G) .. byte(c.B)
		if clamped then
			S.warn("When converting to Hex, color values must be within the range of [0, 1]. Out-of-range values have been clamped.")
		end
		return hex
	end,
}
Color3.toHSV = c3_methods.ToHSV
function Color3.fromHex(hex: string)
	local digits = string.match(hex, "^#?(%x+)$")
	if digits ~= nil and #digits == 3 then
		digits = string.gsub(digits, "%x", "%0%0")
	elseif digits == nil or #digits ~= 6 then
		fail("Unable to convert characters to hex value")
	end
	local n = tonumber(digits, 16) :: number
	return Color3.fromRGB(n // 65536, n // 256 % 256, n % 256)
end
c3_methods.lerp = c3_methods.Lerp
C3.__index = function(c, k)
	return types.method(k, c3_methods[k]) or if k == "r" then c.R elseif k == "g" then c.G elseif k == "b" then c.B else types.no_member("Color3", k)
end
C3.__eq = function(a, b)
	return a.R == b.R and a.G == b.G and a.B == b.B
end
C3.__tostring = function(c)
	return `{string.format("%.6g", c.R)}, {string.format("%.6g", c.G)}, {string.format("%.6g", c.B)}`
end
-- What a part keeps of a colour: 0.5 becomes 127 of 255, as on Roblox.
local function as_bytes(c)
	local function byte(x)
		return math.clamp(math.floor(x * 255 + 1e-4), 0, 255) / 255
	end
	return color(byte(c.R), byte(c.G), byte(c.B))
end

-- BrickColor: every one of Roblox's, by number, name and bytes, then the
-- numbers of the palette of 128 that `palette` and `random` pick from (0.751,
-- 2026-12-24).
local BC = typed("BrickColor")
local BRICKS = "1:White:242:243:243|2:Grey:161:165:162|3:Light yellow:249:233:153|5:Brick yellow:215:197:154|\
6:Light green (Mint):194:218:184|9:Light reddish violet:232:186:200|11:Pastel Blue:128:187:219|\
12:Light orange brown:203:132:66|18:Nougat:204:142:105|21:Bright red:196:40:28|\
22:Med. reddish violet:196:112:160|23:Bright blue:13:105:172|24:Bright yellow:245:205:48|\
25:Earth orange:98:71:50|26:Black:27:42:53|27:Dark grey:109:110:108|28:Dark green:40:127:71|\
29:Medium green:161:196:140|36:Lig. Yellowich orange:243:207:155|37:Bright green:75:151:75|\
38:Dark orange:160:95:53|39:Light bluish violet:193:202:222|40:Transparent:236:236:236|\
41:Tr. Red:205:84:75|42:Tr. Lg blue:193:223:240|43:Tr. Blue:123:182:232|44:Tr. Yellow:247:241:141|\
45:Light blue:180:210:228|47:Tr. Flu. Reddish orange:217:133:108|48:Tr. Green:132:182:141|\
49:Tr. Flu. Green:248:241:132|50:Phosph. White:236:232:222|100:Light red:238:196:182|\
101:Medium red:218:134:122|102:Medium blue:110:153:202|103:Light grey:199:193:183|\
104:Bright violet:107:50:124|105:Br. yellowish orange:226:155:64|106:Bright orange:218:133:65|\
107:Bright bluish green:0:143:156|108:Earth yellow:104:92:67|110:Bright bluish violet:67:84:147|\
111:Tr. Brown:191:183:177|112:Medium bluish violet:104:116:172|113:Tr. Medi. reddish violet:229:173:200|\
115:Med. yellowish green:199:210:60|116:Med. bluish green:85:165:175|118:Light bluish green:183:215:213|\
119:Br. yellowish green:164:189:71|120:Lig. yellowish green:217:228:167|\
121:Med. yellowish orange:231:172:88|123:Br. reddish orange:211:111:76|\
124:Bright reddish violet:146:57:120|125:Light orange:234:184:146|\
126:Tr. Bright bluish violet:165:165:203|127:Gold:220:188:129|128:Dark nougat:174:122:89|\
131:Silver:156:163:168|133:Neon orange:213:115:61|134:Neon green:216:221:86|135:Sand blue:116:134:157|\
136:Sand violet:135:124:144|137:Medium orange:224:152:100|138:Sand yellow:149:138:115|\
140:Earth blue:32:58:86|141:Earth green:39:70:45|143:Tr. Flu. Blue:207:226:247|\
145:Sand blue metallic:121:136:161|146:Sand violet metallic:149:142:163|\
147:Sand yellow metallic:147:135:103|148:Dark grey metallic:87:88:87|149:Black metallic:22:29:50|\
150:Light grey metallic:171:173:172|151:Sand green:120:144:130|153:Sand red:149:121:119|\
154:Dark red:123:46:47|157:Tr. Flu. Yellow:255:246:123|158:Tr. Flu. Red:225:164:194|\
168:Gun metallic:117:108:98|176:Red flip/flop:151:105:91|178:Yellow flip/flop:180:132:85|\
179:Silver flip/flop:137:135:136|180:Curry:215:169:75|190:Fire Yellow:249:214:46|\
191:Flame yellowish orange:232:171:45|192:Reddish brown:105:64:40|193:Flame reddish orange:207:96:36|\
194:Medium stone grey:163:162:165|195:Royal blue:70:103:164|196:Dark Royal blue:35:71:139|\
198:Bright reddish lilac:142:66:133|199:Dark stone grey:99:95:98|200:Lemon metalic:130:138:93|\
208:Light stone grey:229:228:223|209:Dark Curry:176:142:68|210:Faded green:112:149:120|\
211:Turquoise:121:181:181|212:Light Royal blue:159:195:233|213:Medium Royal blue:108:129:183|\
216:Rust:144:76:42|217:Brown:124:92:70|218:Reddish lilac:150:112:159|219:Lilac:107:98:155|\
220:Light lilac:167:169:206|221:Bright purple:205:98:152|222:Light purple:228:173:200|\
223:Light pink:220:144:149|224:Light brick yellow:240:213:160|225:Warm yellowish orange:235:184:127|\
226:Cool yellow:253:234:141|232:Dove blue:125:187:221|268:Medium lilac:52:43:117|\
301:Slime green:80:109:84|302:Smoky grey:91:93:105|303:Dark blue:0:16:176|304:Parsley green:44:101:29|\
305:Steel blue:82:124:174|306:Storm blue:51:88:130|307:Lapis:16:42:220|308:Dark indigo:61:21:133|\
309:Sea green:52:142:64|310:Shamrock:91:154:76|311:Fossil:159:161:172|312:Mulberry:89:34:89|\
313:Forest green:31:128:29|314:Cadet blue:159:173:192|315:Electric blue:9:137:207|316:Eggplant:123:0:123|\
317:Moss:124:156:107|318:Artichoke:138:171:133|319:Sage green:185:196:177|320:Ghost grey:202:203:209|\
321:Lilac:167:94:155|322:Plum:123:47:123|323:Olivine:148:190:129|324:Laurel green:168:189:153|\
325:Quill grey:223:223:222|327:Crimson:151:0:0|328:Mint:177:229:166|329:Baby blue:152:194:219|\
330:Carnation pink:255:152:220|331:Persimmon:255:89:89|332:Maroon:117:0:0|333:Gold:239:184:56|\
334:Daisy orange:248:217:109|335:Pearl:231:231:236|336:Fog:199:212:228|337:Salmon:255:148:148|\
338:Terra Cotta:190:104:98|339:Cocoa:86:36:36|340:Wheat:241:231:199|341:Buttermilk:254:243:187|\
342:Mauve:224:178:208|343:Sunrise:212:144:189|344:Tawny:150:85:85|345:Rust:143:76:42|\
346:Cashmere:211:190:150|347:Khaki:226:220:188|348:Lily white:237:234:234|349:Seashell:233:218:218|\
350:Burgundy:136:62:62|351:Cork:188:155:93|352:Burlap:199:172:120|353:Beige:202:191:163|\
354:Oyster:187:179:178|355:Pine Cone:108:88:75|356:Fawn brown:160:132:79|357:Hurricane grey:149:137:136|\
358:Cloudy grey:171:168:158|359:Linen:175:148:131|360:Copper:150:103:102|361:Medium brown:86:66:54|\
362:Bronze:126:104:63|363:Flint:105:102:92|364:Dark taupe:90:76:66|365:Burnt Sienna:106:57:9|\
1001:Institutional white:248:248:248|1002:Mid gray:205:205:205|1003:Really black:17:17:17|\
1004:Really red:255:0:0|1005:Deep orange:255:176:0|1006:Alder:180:128:255|1007:Dusty Rose:163:75:75|\
1008:Olive:193:190:66|1009:New Yeller:255:255:0|1010:Really blue:0:0:255|1011:Navy blue:0:32:96|\
1012:Deep blue:33:84:185|1013:Cyan:4:175:236|1014:CGA brown:170:85:0|1015:Magenta:170:0:170|\
1016:Pink:255:102:204|1017:Deep orange:255:175:0|1018:Teal:18:238:212|1019:Toothpaste:0:255:255|\
1020:Lime green:0:255:0|1021:Camo:58:125:21|1022:Grime:127:142:100|1023:Lavender:140:91:159|\
1024:Pastel light blue:175:221:255|1025:Pastel orange:255:201:201|1026:Pastel violet:177:167:255|\
1027:Pastel blue-green:159:243:233|1028:Pastel green:204:255:204|1029:Pastel yellow:255:255:204|\
1030:Pastel brown:255:204:153|1031:Royal purple:98:37:209|1032:Hot pink:255:0:191"
local PALETTE = string.split("141,301,107,26,1012,303,1011,304,28,1018,302,305,306,307,308,1021,309,310,1019,135,102,23,1010,312,313,\
37,1022,1020,1027,311,315,1023,1031,316,151,317,318,319,1024,314,1013,1006,321,322,104,1008,119,323,324,\
325,320,11,1026,1016,1032,1015,327,1005,1009,29,328,1028,208,45,329,330,331,1004,21,332,333,24,334,226,\
1029,335,336,342,343,338,1007,339,133,106,340,341,1001,1,9,1025,337,344,345,1014,105,346,347,348,349,\
1030,125,101,350,192,351,352,353,354,1002,5,18,217,355,356,153,357,358,359,360,38,361,362,199,194,363,\
364,365,1003", ",")
local bricks, brick_list, brick_bytes = {}, {}, {}
for _, row in string.split(BRICKS, "|") do
	local number, name, r, g, b = table.unpack(string.split(string.gsub(row, "\n", ""), ":"))
	-- A palette colour is its bytes times 1/255, in 32 bits.
	local step = f32(1 / 255)
	local c = color(tonumber(r) * step, tonumber(g) * step, tonumber(b) * step)
	local brick = table.freeze(setmetatable({ Name = name, Number = tonumber(number), Color = c, r = c.R, g = c.G, b = c.B }, BC))
	brick_bytes[brick] = vector.create(tonumber(r) :: number, tonumber(g) :: number, tonumber(b) :: number)
	table.insert(brick_list, brick)
	bricks[name] = brick
	bricks[brick.Number] = brick
end
-- Of two with one name, the palette's is called by it.
for _, n in PALETTE do
	local brick = bricks[tonumber(n)]
	bricks[brick.Name] = brick
end
-- The nearest BrickColor, by the three channels' differences added up, and
-- the lowest number of those as near.
local function nearest_brick(c)
	local best, near = nil, math.huge
	for _, b in brick_list do
		local d = f32(f32(f32(math.abs(b.r - c.R)) + f32(math.abs(b.g - c.G))) + f32(math.abs(b.b - c.B)))
		if d < near then
			best, near = b, d
		end
	end
	return best
end
-- A part's is found by its colour's bytes (all of r-engine's 988 answers and 8,128 of colours by themselves, `odds`).
function S.part_brick(c)
	local r, g, b = math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255)
	local best, near = nil, math.huge
	for _, one in brick_list do
		local bytes = brick_bytes[one]
		local d = math.abs(bytes.x - r) + math.abs(bytes.y - g) + math.abs(bytes.z - b)
		if d < near then
			best, near = one, d
		end
	end
	return best
end
BC.__index = function(b, k)
	return if k == "name" then b.Name elseif k == "number" then b.Number else types.no_member("BrickColor", k)
end
BC.__eq = function(a, b)
	return a.Number == b.Number
end
BC.__tostring = function(b)
	return b.Name
end
local BrickColor = {
	new = function(...)
		if select("#", ...) == 0 then
			return bricks["Really black"]
		end
		local x: any, g, b = ...
		if g ~= nil then
			x = color(x, g, b)
		end
		if type(x) == "table" and getmetatable(x) == C3 then
			return nearest_brick(x) or bricks["Medium stone grey"]
		end
		return types.read(bricks[x] or bricks[math.modf(tonumber(x) or 0.5) // 1] or bricks["Medium stone grey"])
	end,
	palette = function(n: number)
		n = math.round(n)
		if PALETTE[n + 1] == nil then
			fail(`palette index out of bounds ({n})`)
		end
		return bricks[tonumber(PALETTE[n + 1])]
	end,
	random = function()
		return bricks[tonumber(PALETTE[math.random(1, 128)])]
	end,
	Red = function()
		return bricks["Bright red"]
	end,
	Blue = function()
		return bricks["Bright blue"]
	end,
	White = function()
		return bricks.White
	end,
	Black = function()
		return bricks.Black
	end,
	Yellow = function()
		return bricks["Bright yellow"]
	end,
	Green = function()
		return bricks["Dark green"]
	end,
	DarkGray = function()
		return bricks["Dark stone grey"]
	end,
	Gray = function()
		return bricks["Medium stone grey"]
	end,
}
BrickColor.Random, BrickColor.New = BrickColor.random, BrickColor.new
setmetatable(BrickColor, {
	__index = function(_, k)
		gap(`has no \`BrickColor.{k}\``)
	end,
})

-- Values that only carry their fields.
local function record_type(name: string, fields: { string }, make: ((...any) -> { [string]: any })?)
	local m = typed(name)
	m.__index = function(_, k)
		types.no_member(name, k)
	end
	m.__eq = function(a, b)
		for _, f in fields do
			if a[f] ~= b[f] then
				return false
			end
		end
		return true
	end
	local t = {
		new = function(...)
			local v: any
			if make then
				v = make(...)
			else
				v = {}
				for i, f in fields do
					v[f] = (select(i, ...))
				end
			end
			return table.freeze(setmetatable(v, m))
		end,
	}
	return setmetatable(t, {
		__index = function(_, k)
			gap(`has no \`{name}.{k}\``)
		end,
	}), m
end

local UDim, UD = record_type("UDim", { "Scale", "Offset" }, function(s, o)
	o = types.number(o)
	-- What a whole number of 32 bits can't hold becomes the lowest one.
	if not (o > -2147483649 and o < 2147483648) then
		o = -2147483648
	end
	return { Scale = f32(types.number(s)), Offset = if o >= 0 then math.floor(o) else math.ceil(o) + 0 } -- never -0
end)
UD.__tostring = function(u)
	return `{types.long(u.Scale)}, {u.Offset}`
end
UD.__add = function(a, b)
	types.takes(1, a, "UDim")
	types.takes(2, b, "UDim")
	return UDim.new(a.Scale + b.Scale, a.Offset + b.Offset)
end
UD.__sub = function(a, b)
	types.takes(1, a, "UDim")
	types.takes(2, b, "UDim")
	return UDim.new(a.Scale - b.Scale, a.Offset - b.Offset)
end
UD.__unm = function(a)
	return UDim.new(-a.Scale, -a.Offset)
end
local UDim2, UD2 = record_type("UDim2", { "X", "Y" }, function(xs, xo, ys, yo)
	if getmetatable(xs) == UD then
		return { X = xs, Y = xo or UDim.new(0, 0) }
	end
	return { X = UDim.new(xs, xo), Y = UDim.new(ys, yo) }
end)
do
	-- The same at once, for the numbers that nearly every game gives it.
	local any = UDim2.new
	rawset(UDim2, "new", function(xs, xo, ys, yo)
		if
			type(xs) == "number" and type(xo) == "number" and type(ys) == "number" and type(yo) == "number"
			and xo % 1 == 0 and yo % 1 == 0 and math.abs(xo) < 2147483648 and math.abs(yo) < 2147483648
		then
			local x, y = setmetatable({ Scale = f32(xs), Offset = xo }, UD), setmetatable({ Scale = f32(ys), Offset = yo }, UD)
			return table.freeze(setmetatable({ X = table.freeze(x), Y = table.freeze(y) }, UD2))
		end
		return any(xs, xo, ys, yo)
	end)
end
UD2.__eq = function(a, b)
	local ax, bx, ay, by = a.X, b.X, a.Y, b.Y
	return ax.Scale == bx.Scale and ax.Offset == bx.Offset and ay.Scale == by.Scale and ay.Offset == by.Offset
end
UD2.__index = function(u, k)
	if k == "Width" then
		return u.X
	elseif k == "Height" then
		return u.Y
	elseif k == "Lerp" or k == "lerp" then
		return function(...)
			types.given_cast({ "UDim2", "UDim2", "float" }, ...)
			local a, b = ...
			local t = types.take("float", select(3, ...), 3)
			local function between(x: number, y: number): number
				local at = x + (y - x) * t
				return if at >= 0 then math.floor(at + 0.5) else math.ceil(at - 0.5) + 0
			end
			return UDim2.new(
				a.X.Scale + (b.X.Scale - a.X.Scale) * t, between(a.X.Offset, b.X.Offset),
				a.Y.Scale + (b.Y.Scale - a.Y.Scale) * t, between(a.Y.Offset, b.Y.Offset)
			)
		end
	end
	types.no_member("UDim2", k)
end
UD2.__tostring = function(u)
	return `\{{types.long(u.X.Scale)}, {u.X.Offset}}, \{{types.long(u.Y.Scale)}, {u.Y.Offset}}`
end
UD2.__add = function(a, b)
	types.takes(1, a, "UDim2")
	types.takes(2, b, "UDim2")
	return UDim2.new(a.X.Scale + b.X.Scale, a.X.Offset + b.X.Offset, a.Y.Scale + b.Y.Scale, a.Y.Offset + b.Y.Offset)
end
UD2.__unm = function(a)
	return UDim2.new(-a.X, -a.Y)
end
UD2.__sub = function(a, b)
	types.takes(1, a, "UDim2")
	types.takes(2, b, "UDim2")
	return UDim2.new(a.X.Scale - b.X.Scale, a.X.Offset - b.X.Offset, a.Y.Scale - b.Y.Scale, a.Y.Offset - b.Y.Offset)
end
rawset(UDim2, "fromScale", function(x, y)
	return UDim2.new(x, 0, y, 0)
end)
rawset(UDim2, "fromOffset", function(x, y)
	return UDim2.new(0, x, 0, y)
end)

local NumberRange, NumberSequenceKeypoint, NumberSequence, ColorSequenceKeypoint, ColorSequence, TweenInfo, PhysicalProperties
do
	-- What changes over a time: a list of keypoints from 0 to 1, copied on its way in and out.
	local function sequence(name: string, key: any, key_meta: any, value: string, bound: (any) -> any, wrong: (any) -> string?)
		local own = record_type(name, {}, function() end) -- for its answers to a wrong use
		local m = select(2, record_type(name, {}, function() end))
		m.__index = function(v, k)
			if k == "Keypoints" then
				return table.clone(rawget(v, "\0keys"))
			end
			types.no_member(name, k)
		end
		m.__eq = function(a, b)
			a, b = rawget(a, "\0keys"), rawget(b, "\0keys")
			if #a ~= #b then
				return false
			end
			for n, x in a do
				if x ~= b[n] then
					return false
				end
			end
			return true
		end
		m.__tostring = function(v)
			local out = {}
			for _, x in rawget(v, "\0keys") do
				table.insert(out, tostring(x))
			end
			return table.concat(out)
		end
		rawset(own, "new", function(a, b)
			local keys
			if roblox_typeof(a) == value then
				-- Here what is out of its bounds is moved inside them, and in a list of keypoints it is refused.
				keys = { key.new(0, bound(a)), key.new(1, bound(if b == nil then a else b)) }
			elseif type(a) ~= "table" or roblox_typeof(a) ~= "table" then
				fail(`{name}.new(): table {if value == "number" then "of NumberSequenceKeypoints " else ""}expected.`)
			else
				keys = table.clone(a)
				for n, x in keys do
					if getmetatable(x) ~= key_meta then
						fail(`{name}.new(): expected '{key_meta.__type}' at index {n}{if value == "number" then "" else "."}`)
					end
				end
				if #keys < 2 then
					fail(`{name}: requires at least 2 keypoints`)
				elseif #keys > 20 then
					fail(`{name}.new(): table is too long.`)
				end
				for n, x in keys do
					local why = if x.Time ~= x.Time then "time must be a valid number" else wrong(x)
					if why ~= nil then
						fail(`{name}: {why}`)
					elseif n > 1 and x.Time < keys[n - 1].Time then
						fail(`{name}: all keypoints must be ordered by time`)
					end
				end
				-- As near as a ten-thousandth, which it then moves to the end.
				local first, last = keys[1], keys[#keys]
				if math.abs(first.Time) > 1e-4 then
					fail(`{name} must start at time=0.0`)
				elseif math.abs(last.Time - 1) > 1e-4 then
					fail(`{name} must end at time=1.0`)
				end
				if first.Time ~= 0 or last.Time ~= 1 then
					local kind = if name == "NumberSequence" then NumberSequenceKeypoint else ColorSequenceKeypoint
					keys = table.clone(keys)
					keys[1] = kind.new(0, first.Value, if name == "NumberSequence" then first.Envelope else nil)
					keys[#keys] = kind.new(1, last.Value, if name == "NumberSequence" then last.Envelope else nil)
				end
			end
			return setmetatable({ ["\0keys"] = keys }, m)
		end)
		return own
	end
	local short = types.short
	local RM, NKM, CKM, TM, PM
	NumberRange, RM = record_type("NumberRange", { "Min", "Max" }, function(a, b)
		if a == nil then
			fail("missing argument #1 to 'new' (number expected)")
		end
		a = tonumber(a) or fail(`invalid argument #1 to 'new' (number expected, got {roblox_typeof(a)})`)
		a, b = f32(a), f32(tonumber(b) or a)
		if b < a then
			fail("NumberRange: invalid range")
		end
		return { Min = a, Max = b }
	end)
	RM.__tostring = function(v)
		return `{short(v.Min)} {short(v.Max)} `
	end
	NumberSequenceKeypoint, NKM = record_type("NumberSequenceKeypoint", { "Time", "Value", "Envelope" }, function(t, v, e)
		return { Time = f32(t), Value = f32(v), Envelope = f32(e or 0) }
	end)
	-- The same without a list of the fields: a game makes forty for one look at a beam.
	rawset(NumberSequenceKeypoint, "new", function(t, v, e)
		return table.freeze(setmetatable({ Time = f32(t), Value = f32(v), Envelope = f32(e or 0) }, NKM))
	end)
	NKM.__eq = function(a, b)
		return a.Time == b.Time and a.Value == b.Value and a.Envelope == b.Envelope
	end
	NKM.__tostring = function(v)
		return `{short(v.Time)} {short(v.Value)} {short(v.Envelope)} `
	end
	NumberSequence = sequence("NumberSequence", NumberSequenceKeypoint, NKM, "number", function(v)
		return if v ~= v then v else math.clamp(v, -1e22, 1e22)
	end, function(x)
		return if x.Envelope < 0 then "envelope must be non-negative" else nil
	end)
	ColorSequenceKeypoint, CKM = record_type("ColorSequenceKeypoint", { "Time", "Value" }, function(t, v)
		return { Time = f32(t), Value = v }
	end)
	CKM.__tostring = function(v)
		return `{short(v.Time)} {short(v.Value.R)} {short(v.Value.G)} {short(v.Value.B)} 0 `
	end
	local function part(v: number): number
		return if v ~= v then v else math.clamp(v, 0, 1)
	end
	ColorSequence = sequence("ColorSequence", ColorSequenceKeypoint, CKM, "Color3", function(v)
		return Color3.new(part(v.R), part(v.G), part(v.B))
	end, function(x)
		local v = x.Value
		return if math.min(v.R, v.G, v.B) < 0 or math.max(v.R, v.G, v.B) > 1 then "color value out of range" else nil
	end)
	TweenInfo, TM = record_type(
		"TweenInfo",
		{ "Time", "EasingStyle", "EasingDirection", "RepeatCount", "Reverses", "DelayTime" },
		function(...)
			local time, style, direction, again, back, wait = ...
			if select("#", ...) > 0 and type(time) ~= "number" then
				fail("TweenInfo.new first argument expects a number for time.")
			end
			-- An `Enum` item, or its number. Left out is fine, but nothing in its place isn't.
			local function item(place: number, v: any, enum: string)
				if type(v) == "number" then
					v = S.Enum[enum]:FromValue(math.modf(v))
				end
				if roblox_typeof(v) ~= "EnumItem" or v.EnumType ~= S.Enum[enum] then
					fail(`TweenInfo.new {if place == 2 then "second" else "third"} argument expects Enum.{enum} input`)
				end
				return v
			end
			local n = select("#", ...)
			local eased = if n >= 2 then item(2, style, "EasingStyle") else S.Enum.EasingStyle.Quad
			if eased.Name == "Spring" or eased.Name == "Bezier" then
				fail("TweenInfo.new does not support Enum.EasingStyle.Spring or Enum.EasingStyle.Bezier")
			end
			local toward = if n >= 3 then item(3, direction, "EasingDirection") else S.Enum.EasingDirection.Out
			if n >= 4 and type(again) ~= "number" then
				fail("TweenInfo.new fourth arg should be a number for RepeatCount.")
			elseif n >= 5 and type(back) ~= "boolean" then
				fail("TweenInfo.new fifth arg should be a boolean for Reverses.")
			elseif n >= 6 and type(wait) ~= "number" then
				fail("TweenInfo.new sixth arg should be a number for DelayTime.")
			end
			return {
				Time = f32(time or 1), EasingStyle = eased, EasingDirection = toward, RepeatCount = types.int(again or 0), Reverses = back == true,
				DelayTime = f32(wait or 0),
			}
		end
	)
	TM.__tostring = function(v)
		return `Time:{short(v.Time)} DelayTime:{short(v.DelayTime)} RepeatCount:{v.RepeatCount} Reverses:{if v.Reverses then "True" else "False"} EasingDirection:{v.EasingDirection.Name} EasingStyle:{v.EasingStyle.Name}`
	end
	-- What Roblox says of too few or too many arguments, with its own tabs.
	S.four_ways = string.gsub([[Four ways to call PhysicalProperties.new:
|1. new(material: Material)  -- returns default properties for the given material
|2. new(density: number, friction: number, elasticity: number)
|3. new(density: number, friction: number, elasticity: number, frictionWeight: number, elasticityWeight: number)
|4. new(density: number, friction: number, elasticity: number, frictionWeight: number, elasticityWeight: number, acousticAbsorption: number)
]], "|", "\t\t\t\t\t")
	PhysicalProperties, PM = record_type(
		"PhysicalProperties",
		{ "Density", "Friction", "Elasticity", "FrictionWeight", "ElasticityWeight", "AcousticAbsorption" },
		function(...)
			local n = select("#", ...)
			local first = ...
			if n == 1 then
				-- Of anything but a material it is one that says nothing, as a part without any.
				local kind = roblox_typeof(first)
				if kind ~= "EnumItem" then
					return { Density = 0, Friction = 0, Elasticity = 0, FrictionWeight = 0, ElasticityWeight = 0, AcousticAbsorption = 0 }
				end
				local all = S.materials[first.Name]
				if first.EnumType ~= S.Enum.Material or not all then
					fail("PhysicalProperties.new with 1 argument expects Enum.Material inputs")
				end
				return { Density = all[1], Friction = all[2], Elasticity = all[3], FrictionWeight = all[4], ElasticityWeight = all[5], AcousticAbsorption = all[6] }
			elseif n ~= 3 and n ~= 5 and n ~= 6 then
				fail(`Invalid number of arguments: {n}. {S.four_ways}`)
			end
			local _, friction, bounce, friction_weight, bounce_weight, heard = ...
			return {
				Density = f32(math.clamp(first, 0.0001, 100)), Friction = f32(math.clamp(friction, 0, 2)),
				Elasticity = f32(math.clamp(bounce, 0, 1)), FrictionWeight = f32(math.clamp(friction_weight or 1, 0, 100)),
				ElasticityWeight = f32(math.clamp(bounce_weight or 1, 0, 100)), AcousticAbsorption = f32(math.clamp(heard or 1, 0, 1)),
			}
		end
	)
	PM.__tostring = function(v)
		if v.Density == 0 then
			return "default"
		end
		local out = {}
		for n, k in { "Density", "Friction", "Elasticity", "FrictionWeight", "ElasticityWeight", "AcousticAbsorption" } do
			out[n] = types.long(v[k])
		end
		return table.concat(out, ", ")
	end
end
-- What a part shows: a mesh or a picture made in the game, one by its address, or none (asked of Roblox 0.751, 2026-12-25).
local Content, User, Rect, DateTime
do
	local RayM
	S.Ray, RayM = record_type("Ray", { "Origin", "Direction" }, function(at, way)
		return { Origin = at or vector.zero, Direction = way or vector.zero }
	end)
	-- The place on a ray that is nearest to one, and how far that is, reckoned in 64 bits (`tests/standin/singles.luau`).
	local function nearest(r, p: vector): (number, number, number)
		local o, d = r.Origin, r.Direction
		local long = d.x * d.x + d.y * d.y + d.z * d.z
		local t = if long > 0 then math.max(((p.x - o.x) * d.x + (p.y - o.y) * d.y + (p.z - o.z) * d.z) / long, 0) else 0
		return o.x + d.x * t, o.y + d.y * t, o.z + d.z * t
	end
	local its = {
		ClosestPoint = function(...)
			types.given("ClosestPoint", { "Ray", "Vector3" }, 2, ...)
			return vector.create(nearest(...))
		end,
		Distance = function(...)
			types.given("Distance", { "Ray", "Vector3" }, 2, ...)
			local x, y, z = nearest(...)
			local p = select(2, ...)
			return math.sqrt((p.x - x) ^ 2 + (p.y - y) ^ 2 + (p.z - z) ^ 2)
		end,
	}
	RayM.__index = function(r, k)
		if its[k] ~= nil then
			return types.method(k, its[k])
		end
		return if k == "Unit" or k == "unit" then S.Ray.new(r.Origin, unit(r.Direction)) else types.no_member("Ray", k)
	end
	RayM.__tostring = function(r)
		local function shown(v: vector): string
			local each = {}
			for i, n in { v.x, v.y, v.z } do
				each[i] = if n ~= n then "NAN" elseif n == math.huge then "INF" elseif n == -math.huge then "-INF" else types.long(n)
			end
			return `\{{table.concat(each, ", ")}}`
		end
		return `{shown(r.Origin)}, {shown(r.Direction)}`
	end
	local own, CM, UM, RM
	own, CM = record_type("Content", { "Object", "Uri" })
	S.content = own.new
	-- One that holds a shape of its own, which only Roblox can read: each is another.
	S.opaque = setmetatable({}, { __mode = "k" })
	local same = CM.__eq
	CM.__eq = function(a, b)
		return rawequal(a, b) or S.opaque[a] == nil and S.opaque[b] == nil and same(a, b)
	end
	CM.__index = function(c, k)
		if k == "SourceType" then
			return S.Enum.ContentSourceType[if S.opaque[c] then "Opaque" elseif c.Uri ~= nil then "Uri" elseif c.Object ~= nil then "Object" else "None"]
		elseif k ~= "Object" and k ~= "Uri" then
			types.no_member("Content", k)
		end
		return nil
	end
	CM.__tostring = function(c)
		return if c.Uri ~= nil then `Content\{SourceType=Uri, Uri={c.Uri}}` elseif c.Object ~= nil then gap("can't write a `Content` of an object as text") elseif S.opaque[c] then "Content{SourceType=Opaque}" else "Content{SourceType=None}"
	end
	Content = {
		none = own.new(),
		fromObject = function(...: any)
			local object = ...
			if object == nil then
				fail(if select("#", ...) == 0 then "Invalid number of arguments." else "Expected Object, got nil.")
			elseif roblox_typeof(object) == "Instance" and string.sub(object.ClassName, 1, 8) ~= "Editable" then
				gap(`can't say in which words Roblox refuses a \`Content\` of a \`{object.ClassName}\``)
			end
			return own.new(object)
		end,
		fromUri = function(uri: string)
			return if uri == "" then own.new() else own.new(nil, uri)
		end,
		fromAssetId = function(id: number)
			if id ~= id or math.abs(id) == math.huge then
				fail("Invalid id. Expected a finite value.")
			end
			-- To the nearest whole one, a half away from 0. What 64 bits don't hold becomes another number.
			local size = math.abs(id)
			local near = if size >= 2 ^ 63 then nil elseif size >= 2 ^ 52 or size % 1 == 0 then id else math.sign(id) * math.floor(size + (if size % 1 >= 0.5 then 0.5 else 0))
			return own.new(nil, `rbxassetid://{if near ~= nil then string.format("%d", near) else "-9223372036854775808"}`)
		end,
	}
	User, UM = record_type("User", { "Id" })
	local user = User.new
	UM.__tostring = function()
		return gap("can't say a `User` as a text, which has more in it than their number")
	end
	rawset(User, "fromId", function(...)
		local id: any = ...
		if select("#", ...) == 0 then
			fail("Invalid number of arguments. Expected either (domainUserId) or (domainUserId, domainType, domainId).")
		elseif select("#", ...) > 1 then
			gap("can't make a `User` of another domain")
		end
		local n = if type(id) == "string" then tonumber(id) else id
		if type(n) ~= "number" then
			fail(`invalid argument #1 to 'fromId' (number expected, got {roblox_typeof(id)})`)
		end
		return user(if n < 0 then math.ceil(n) else math.floor(n))
	end)
	Rect, RM = record_type("Rect", { "Min", "Max" }, function(a, b, c, d)
		if type(a) == "number" and c ~= nil then
			a, b = Vector2.new(a, b), Vector2.new(c, d)
		elseif a == nil then
			a, b = Vector2.zero, Vector2.zero
		elseif roblox_typeof(a) ~= "Vector2" then
			fail(`invalid argument #1 to 'new' (Vector2 expected, got {roblox_typeof(a)})`)
		end
		-- With `0 / 0` in it the first of the two stays.
		return {
			Min = Vector2.new(if b.X < a.X then b.X else a.X, if b.Y < a.Y then b.Y else a.Y),
			Max = Vector2.new(if a.X < b.X then b.X else a.X, if a.Y < b.Y then b.Y else a.Y),
		}
	end)
	RM.__index = function(r, k)
		return if k == "Width" then f32(r.Max.X - r.Min.X) elseif k == "Height" then f32(r.Max.Y - r.Min.Y) else types.no_member("Rect", k)
	end
	RM.__tostring = function(r)
		return `{r.Min}, {r.Max}`
	end

	local DM
	DateTime, DM = record_type("DateTime", { "UnixTimestampMillis" }, function(ms)
		if not (ms >= -17987443200000 and ms <= 253402300799999) then
			fail("Error interpreting timestampMillis as a precise point in time. Fields out of range. UnixTimestampMillis should be between -17987443200000 and 253402300799999.")
		end
		return { UnixTimestampMillis = ms, UnixTimestamp = (math.modf(ms / 1000)) }
	end)
	DM.__tostring = function(d)
		return tostring(d.UnixTimestampMillis)
	end
	-- Whole seconds, by the calendar that has always been as it is now.
	local function iso(...): string
		types.given_cast({ "DateTime" }, ...)
		local d = ...
		local seconds = (if type(d) == "string" then tonumber(string.match(d, "^%s*[-+]?%d+")) or 0 else d.UnixTimestampMillis) // 1000
		local z = seconds // 86400 + 719468
		local era = z // 146097
		local day = z - era * 146097
		local year = (day - day // 1460 + day // 36524 - day // 146096) // 365
		local left = day - (365 * year + year // 4 - year // 100)
		local month = (5 * left + 2) // 153
		local m = if month < 10 then month + 3 else month - 9
		return string.format(
			"%04d-%02d-%02dT%02d:%02d:%02dZ", year + era * 400 + (if m <= 2 then 1 else 0), m, left - (153 * month + 2) // 5 + 1,
			seconds // 3600 % 24, seconds // 60 % 60, seconds % 60
		)
	end
	DM.__index = function(_, k)
		return if k == "ToIsoDate" then types.method(k, iso) else types.no_member("DateTime", k)
	end
	local of = DateTime.new
	local function whole(x: number): number
		return if x >= 0 then math.floor(x) else math.ceil(x) + 0 -- never -0
	end
	DateTime = setmetatable({
		now = function()
			return of(epoch * 1000 + math.floor(S.clock() * 1000))
		end,
		fromUnixTimestamp = function(s)
			s = whole(if s == nil then 0 else s)
			if not (s >= -17987443200 and s <= 253402300799) then
				fail("Error interpreting timestamp as a precise point in time. Fields out of range. UnixTimestamp should be between -17987443200 and 253402300799.")
			end
			return of(s * 1000)
		end,
		fromUnixTimestampMillis = function(ms)
			return of(whole(ms or 0))
		end,
	}, getmetatable(DateTime))
end

-- Random: Roblox's own numbers, to the last digit (`tests/standin/random.luau`). It is PCG32, by Melissa O'Neill, as
-- in Luau's `math.random`: 64 bits of state, times 6364136223846793005 and plus 105 each time. Here the state is two
-- numbers of 32 bits, `hi` and `lo`, since a number of Luau holds no more than 53.
local Random
do
	local RN = typed("Random")
	local TWO32 = 4294967296
	local TIMES_HI, TIMES_LO = 0x5851F42D, 0x4C957F2D

	-- The last 32 bits of a product. Half of one number at a time, so that nothing passes 2^53.
	local function low32(a, b)
		return ((a // 65536 * b % 65536) * 65536 + a % 65536 * b) % TWO32
	end

	-- And what comes before its last 32 bits.
	local function high32(a, b)
		return (a // 65536 * b + a % 65536 * b // 65536) // 65536
	end

	local function whole(x)
		return if x < 0 then math.ceil(x) else math.floor(x)
	end

	-- The next 32 bits.
	local function next32(r)
		local hi, lo = r["\0hi"], r["\0lo"]
		local first = lo % 65536 * TIMES_LO + 105
		local second = lo // 65536 * TIMES_LO + first // 65536
		r["\0lo"] = second % 65536 * 65536 + first % 65536
		r["\0hi"] = (second // 65536 + low32(lo, TIMES_HI) + low32(hi, TIMES_LO)) % TWO32

		local mixed_hi = bit32.bxor(bit32.rshift(hi, 18), hi)
		local mixed_lo = bit32.bxor(bit32.bor(bit32.lshift(hi, 14), bit32.rshift(lo, 18)), lo)
		return bit32.rrotate(bit32.bor(bit32.lshift(mixed_hi, 5), bit32.rshift(mixed_lo, 27)), bit32.rshift(hi, 27))
	end

	-- The next one from 0 to 1, of 64 bits.
	local function next_number(r)
		local lo = next32(r)
		return (next32(r) * TWO32 + lo) / (TWO32 * TWO32)
	end

	-- A seed's fraction goes, and one past 2^53 is 0 with a warning. What is no number at all becomes the lowest one of 64
	-- bits, without a word (`tests/standin/hid.luau`).
	local function seeded(seed)
		if seed ~= seed then
			seed = -9223372036854775808
		elseif math.abs(seed) > 9007199254740991 then
			S.warn(`Seed '{seed}', passed to Random.new(), clamped to 0. For consistent cross-platform behavior seed should be within the range of [-9007199254740991, 9007199254740991]`)
			seed = 0
		end
		seed = whole(seed)
		local r = setmetatable({ ["\0hi"] = 0, ["\0lo"] = 0 }, RN)
		next32(r)
		local lo = r["\0lo"] + seed % TWO32
		r["\0lo"] = lo % TWO32
		r["\0hi"] = (r["\0hi"] + seed // TWO32 + lo // TWO32) % TWO32
		next32(r)
		return r
	end
	local its = {} :: any
	RN.__index = function(_, k)
		return types.method(k, its[k]) or types.no_member("Random", k)
	end
	RN.__eq = function(a, b)
		return a["\0hi"] == b["\0hi"] and a["\0lo"] == b["\0lo"]
	end
	RN.__tostring = function()
		return "Random"
	end
	Random = {
		new = function(...)
			local seed = ...
			if seed ~= nil then
				types.given("new", { "number" }, 1, ...)
				seed = tonumber(seed)
			end
			-- Without a seed each one draws other numbers than the one before.
			if seed == nil then
				S.unseeded = (S.unseeded or 0) + 1
				seed = (S.luck or 1) + (S.unseeded - 1) * 7919
			end
			return seeded(seed)
		end,
	}
	function its.NextNumber(...)
		local r, a, b = ...
		if not (getmetatable(r) == RN and type(a) == "number" and type(b) == "number") then
			if select("#", ...) == 2 and roblox_typeof(r) == "Random" then
				fail("Random:NextNumber requires 0 or 2 arguments")
			end
			types.given("NextNumber", if select("#", ...) > 1 then { "Random", "number", "number" } else { "Random" }, 3, ...)
		end
		local x = next_number(r)
		if a == nil then
			return x
		end
		a, b = math.min(a, b), math.max(a, b)
		return a * (1 - x) + b * x
	end
	-- A whole number, of two that are numbers.
	local function next_integer(r, a, b)
		a, b = whole(math.min(a, b)), whole(math.max(a, b))
		local many = b - a + 1
		if many < TWO32 - 1 then
			return a + high32(next32(r), many)
		elseif not (many <= 9007199254740992) then
			gap("has no `NextInteger` over more than 2^53 numbers")
		end
		-- Of a wide range Roblox leaves out what the parts of the product carry, so it is up to two lower.
		local lo, hi = next32(r), next32(r)
		return a + hi * (many // TWO32) + high32(hi, many % TWO32) + high32(lo, many // TWO32)
	end
	function its.NextInteger(...)
		local r, a, b = ...
		if not (getmetatable(r) == RN and type(a) == "number" and type(b) == "number") then
			types.given("NextInteger", { "Random", "number", "number" }, 3, ...)
		end
		return next_integer(r, a, b)
	end
	function its.NextUnitVector(...)
		types.given("NextUnitVector", { "Random" }, 1, ...)
		local r = ...
		local around = f32(f32(f32(next32(r)) / TWO32) * f32(2 * math.pi))
		local z = f32(2 * f32(f32(next32(r)) / TWO32) - 1)
		local wide = f32(math.sqrt(f32(1 - f32(z * z))))
		return Vector3.new(wide * cosf(around), wide * sinf(around), z)
	end
	function its.Clone(...)
		types.given("Clone", { "Random" }, 1, ...)
		local r = ...
		return setmetatable({ ["\0hi"] = r["\0hi"], ["\0lo"] = r["\0lo"] }, RN)
	end
	-- Roblox's: a Fisher-Yates shuffle of the list part in place, one
	-- NextInteger a place from the last to the second; an error on a hole.
	function its.Shuffle(...)
		types.given("Shuffle", { "Random", "table" }, 2, ...)
		local r, tb = ...
		local n = rawlen(tb)
		for i = 1, n do
			if rawget(tb, i) == nil then
				fail("Attempted to shuffle table containing nil values. This is not allowed because the table length may change.")
			end
		end
		if table.isfrozen(tb) then
			fail("attempt to modify a readonly table")
		end
		for i = n, 2, -1 do
			local j = next_integer(r, 1, i)
			local a, b = rawget(tb, i), rawget(tb, j)
			rawset(tb, i, b)
			rawset(tb, j, a)
		end
	end
end

-- Enum items, read from Roblox's API for the enums the program names.
local EI = typed("EnumItem")
local EN = typed("Enum")
local enum_items = {}
EI.__index = function(i, k)
	types.named(k)
	if k == "IsA" then
		return function(...)
			types.given("\0IsA", { "EnumItem", "string" }, 2, ...)
			local _, name = ...
			return name == "EnumItem" or name == tostring(i.EnumType)
		end
	end
	fail(`{k} is not a valid member of "{i}"`)
end
EI.__newindex = function(_, k)
	types.named(k)
	fail(`{k} is not a valid member of EnumItem`)
end
EI.__tostring = function(i)
	return `Enum.{tostring(i.EnumType)}.{i.Name}`
end
EN.__tostring = function(e)
	return rawget(e, "\0rivet_name")
end
local Enum = {}
setmetatable(Enum, types.misused({
	__index = function(t, name)
		types.named(name)
		if name == "GetEnums" then
			return function(...)
				types.given("\0GetEnums", { "Enums" }, 1, ...)
				gap("knows only the enums that the game names, not all of Roblox's")
			end
		end
		local items = data.enums[name]
		if items == nil then
			gap(`has no \`Enum.{name}\``)
		end
		local e = setmetatable({ ["\0rivet_name"] = name }, EN)
		local list = {}
		for item, value in string.gmatch(items, "([%w_]+)=(%-?%d+)") do
			local i = table.freeze(setmetatable({ Name = item, Value = tonumber(value), EnumType = e }, EI))
			rawset(e, item, i)
			table.insert(list, i)
		end
		-- `Blacklist>Exclude`: an item's old name, that Roblox still takes for it.
		for was, item in string.gmatch(items, "([%w_%%]+)>([%w_]+)") do
			rawset(e, (string.gsub(was, "%%20", " ")), rawget(e, item))
		end
		table.sort(list, function(a, b)
			return a.Value < b.Value
		end)
		enum_items[e] = list
		table.freeze(e)
		rawset(t, name, e)
		return e
	end,
	__newindex = function(_, k)
		types.named(k)
		fail(`{k} is not a valid member of Enums`)
	end,
	__type = "Enums",
	rivet_own = true,
	__tostring = function()
		return "Enums"
	end,
}, "Enums"))
EN.__index = function(e, k)
	types.named(k)
	if k == "GetEnumItems" then
		return function(...)
			types.given("\0GetEnumItems", { "Enum" }, 1, ...)
			return table.clone(enum_items[...])
		end
	elseif k == "FromName" then
		return function(...)
			types.given("\0FromName", { "Enum", "string!" }, 2, ...)
			local self, n = ...
			local item = rawget(self, n)
			return if type(item) == "string" then nil else item
		end
	elseif k == "FromValue" then
		return function(...)
			local self, v = ...
			types.given("\0FromValue", { "Enum", "number!" }, 2, ...)
			v = math.modf(v)
			for _, i in enum_items[self] do
				if i.Value == v then
					return i
				end
			end
			return nil
		end
	end
	fail(`{k} is not a valid member of "Enum.{rawget(e, "\0rivet_name")}"`)
end

---------------------------------------------------------------------------
-- Classes, as Roblox's API names their members
---------------------------------------------------------------------------

local classes = {}

-- A class's members, its own and those it inherits: `kind[name]` is "p" for
-- a property, "e" an event, "m" a method, "c" a callback; `ty[name]` is a
-- property's type, "n" a number, "i" a whole number, "o" an Instance, "x"
-- anything else.
local function class(name: string)
	local c = classes[name]
	if c ~= nil then
		return c
	end
	local d = data.classes[name]
	if d == nil then
		return nil
	end
	local super = if d[1] ~= "" then class(d[1]) else nil
	c = {
		name = name,
		super = super,
		creatable = d[6],
		service = d[7],
		kind = if super then table.clone(super.kind) else {},
		others = if super then table.clone(super.others) else {}, -- what Roblox has besides, under an old name
		needs = if super then table.clone(super.needs) else {}, -- of a method, the kinds that it takes: `string,bool?`
		home = if super then table.clone(super.home) else {}, -- of a method or an event, the class that it is of
		called = {},
		ty = if super then table.clone(super.ty) else {},
		chain = { name },
		is = { Instance = true },
		rules = {}, -- what is known of its properties (`values.luau`)
	}
	if super then
		for _, n in super.chain do
			table.insert(c.chain, n)
		end
	end
	for _, n in c.chain do
		c.is[n] = true
	end
	for prop, t in string.gmatch(d[2], "([%w_]+):(%a)") do
		c.kind[prop] = "p"
		c.ty[prop] = t
	end
	for word in string.gmatch(d[3], "[%w_]+") do
		c.kind[word] = "e"
		c.home[word] = name
	end
	for word in string.gmatch(d[9], "[%w_]+") do
		c.others[word] = true
	end
	for word, needed in string.gmatch(d[4], "([%w_]+):?([%w_.,?]*)") do
		c.kind[word] = "m"
		c.home[word] = name
		c.needs[word] = if needed ~= "" then needed else nil
	end
	for word in string.gmatch(d[5], "[%w_]+") do
		c.kind[word] = "c"
	end
	classes[name] = c
	return c
end

local function is_a(c, name: string): boolean
	return c.is[name] == true
end

-- What a property is before the game sets it, where `values.txt` and `begins.txt` don't say:
-- of what no script can make, and of what isn't as on a new one.
local defaults = {
	-- Nothing is drawn or loaded here, and what waits for the first picture or for a sound goes on.
	["Stats.SceneTriangleCount"] = 1, -- a player's; the server's is 0 (`worked.luau`)
	["ContentProvider.RequestQueueSize"] = 0,
	["AnimationTrack.IsPlaying"] = false,
	["AnimationTrack.Speed"] = 1,
	["AnimationTrack.TimePosition"] = 0,
	["AnimationTrack.WeightTarget"] = 0,
	["AnimationTrack.WeightCurrent"] = 0, -- no file of an animation is loaded here
}
-- Properties Roblox keeps as 64-bit numbers; the rest of the numbers are 32-bit.
local doubles = { ["NumberValue.Value"] = true, ["DoubleConstrainedValue.Value"] = true, ["Sound.TimePosition"] = true }

-- Events this server fires as Roblox does, and those nothing fires in a test
-- on either, since only a real client's input fires them.
local driven = {
	Destroying = true, ChildAdded = true, ChildRemoved = true, DescendantAdded = true,
	DescendantRemoving = true, AncestryChanged = true, Changed = true, AttributeChanged = true,
	Heartbeat = true, Error = true, Stepped = true, PreSimulation = true, PostSimulation = true,
	ServerRestartScheduled = true, Activated = true, Deactivated = true, MouseClick = true,
	RightMouseClick = true, MouseHoverEnter = true, MouseHoverLeave = true, Triggered = true,
	TriggerEnded = true, PromptButtonHoldBegan = true, PromptButtonHoldEnded = true,
	PlayerAdded = true, PlayerRemoving = true, Stopped = true, HealthChanged = true, Event = true,
	Focused = true, FocusLost = true, TextBoxFocused = true, TextBoxFocusReleased = true, Pressed = true, Released = true, StateChanged = true,
	Completed = true, StateEnabledChanged = true, TagAdded = true, TagRemoved = true, LightingChanged = true,
}
-- Events only Roblox's physics fires, by class: this server never does, and
-- the one `rivet test --roblox` starts does. There (Roblox 0.751, 2026-12-24)
-- a falling part touched the floor, a Humanoid walked where `MoveTo` said and
-- died at 0 health, an Explosion hit a part, a track looped and ended, and
-- each of RunService's frame events fired. A Humanoid's `HealthChanged` and a
-- track's `Stopped` fire without physics.
local physics_events = {
	BasePart = { Touched = true, TouchEnded = true },
	Humanoid = {
		Died = true, StateChanged = true, Running = true, Jumping = true, FreeFalling = true,
		Climbing = true, GettingUp = true, FallingDown = true, Ragdoll = true, Seated = true,
		PlatformStanding = true, Swimming = true, Strafing = true, MoveToFinished = true,
		Touched = true,
	},
	Explosion = { Hit = true },
	AnimationTrack = { Ended = true, DidLoop = true, KeyframeReached = true },
}

-- Sounds: every one that plays, in the order they began, and what one fires as it plays (`class_methods.Sound`), which
-- other classes' events of the same name don't.
local sounds = {
	playing = {},
	events = {
		Sound = { Played = true, Paused = true, Resumed = true, Ended = true, DidLoop = true, Loaded = true },
		AudioPlayer = { Ended = true, Looped = true }, AudioTextToSpeech = { Ended = true, Looped = true },
	} :: any,
}

---------------------------------------------------------------------------
-- Instances
---------------------------------------------------------------------------

local NIL = {} -- a property set to nil
local UNSURE = {} -- one whose value after it was set Roblox hasn't told us
-- A value kept from Studio that this server has no way to make, such as a
-- `PhysicalProperties` or a BrickColor it doesn't know: reading it is a gap.
local KEPT_AS_READ = {}
local function kept_as_read(v): boolean
	return type(v) == "table" and getmetatable(v) == KEPT_AS_READ
end
-- Each Instance's record. An Instance is held by a script that has it, by its parent, and by what listens to its events where
-- that names it. What its own record names, its parent or the `Part0` of a weld, it doesn't hold: when nothing else does
-- either, Luau clears it away, and the name with it, as on Roblox (`tests/standin/forgotten.luau`).
-- A list of children, and what else has an Instance because it is in the world, doesn't count as a script's hold on it: a
-- script's weak table loses it once no script has it, though it stays where it is. So a list of Instances that this server
-- keeps, and that holds none, is one of these, never a plain weak table.
function S.by_instance(): any
	return rivet_native.own_weak(setmetatable({}, { __mode = "k" }))
end
local rec = S.by_instance()
function S.class_of(i): any
	local r = rec[i]
	return r and r.class
end
do
	-- What does hold the Instance that is set there.
	local HOLDS: { [string]: string } = {
		Adornee = "SurfaceGuiBase", CameraSubject = "Camera", Attachment0 = "PathfindingLink", Attachment1 = "PathfindingLink",
		SelectionImageObject = "GuiObject", ActiveController = "ControllerManager", ClimbSensor = "ControllerManager",
		GroundSensor = "ControllerManager", RootPart = "ControllerManager", BoundingUI = "UIDragDetector",
		ReferenceUIInstance = "UIDragDetector", WalkToPart = "Humanoid", ChainRoot = "IKControl", EndEffector = "IKControl",
		Pole = "IKControl", Target = "IKControl RocketPropulsion TextChannelWindow", ListenerObject = "SoundService",
		TargetTextChannel = "ChatInputBarConfiguration", Instance = "AccessoryDescription BodyPartDescription MakeupDescription",
	}
	-- Keeps what a property names, where the property holds it.
	function S.hold(r, key: string, v: any)
		local by, is = HOLDS[key], r.class.is
		local holds = is.HumanoidRigDescription or is.DigitsRigDescription
		for class in string.gmatch(by or "", "%S+") do
			holds = holds or is[class]
		end
		if holds then
			r.holds = r.holds or {}
			r.holds[key] = v
		end
	end
end
S.near = require("./near")(rec)
-- Nothing hangs together until `together.luau` is there.
S.together = { parented = function() end, moved = function() end, turns = function() end, take_up = function() end, watched = function() end, copied_all = function() end, moves = {}, steps = 0 }
S.grid = require("./grid")(S, rec, function(i, r, key: string)
	return S.inside.get(i, r, key)
end, function(i, r): vector
	return (S.bounds(i, r))
end)
require("./rules")(S, rec, data, fail, gap, own_sources)
local instance_meta = {}

local function record(i)
	return rec[i]
end

local function full_name(i): string
	local r = rec[i]
	local name = r.props.Name
	local p = r.parent
	while p ~= nil and not rec[p].top do
		name = rec[p].props.Name .. "." .. name
		p = rec[p].parent
	end
	return name
end

local function in_game(i): boolean
	local p = i
	while p ~= nil do
		local r = rec[p]
		if r.top then
			return true
		end
		p = r.parent
	end
	return false
end

local function each_below(i, f)
	for _, k in rec[i].kids do
		f(k)
		each_below(k, f)
	end
end

local function event(i, name: string)
	local r = rec[i]
	local s = r.signals[name]
	if s == nil then
		s = S.of_its(i, signal(name))
		r.signals[name] = s
		if (name == "Touched" or name == "TouchEnded") and r.class.is.BasePart then
			rawset(s, "\0touch", true)
		end
	end
	return s
end

-- An event of this Instance that someone listens to, fired (deferred).
local function fire(i, name: string, ...)
	local s = rec[i].signals[name]
	if s ~= nil then
		s["\0fire"](...)
	end
end

-- A side's `tags`: tag -> { [Instance]: true }.
-- A tag that nothing in the game has is forgotten once the last one that had it leaves and nobody listens for it. One that
-- was only asked for is there too (`tests/standin/ends.luau`).
function S.has_holder(side, tag: string): boolean
	for i in rawget(side.tags, tag) or {} do
		if in_game(i) then
			return true
		end
	end
	return false
end
function S.asks_tag(side, tag: string)
	side.asked_tags = side.asked_tags or {}
	side.asked_tags[tag] = true
end
function S.tag_left(side, tag: string)
	if side.asked_tags == nil or not side.asked_tags[tag] then
		return
	end
	for _, name in { "tag_added", "tag_removed" } do
		for _, c in if side[name][tag] then side[name][tag]["\0list"] else {} do
			if c["\0on"] then
				return
			end
		end
	end
	if not S.has_holder(side, tag) then
		side.asked_tags[tag] = nil
	end
end
local function tag_signal(list, tag, what: string)
	local s = list[tag]
	if s == nil then
		s = signal(tag .. what)
		list[tag] = s
	end
	return s
end

-- Counts every change, so a screen is laid out again only after one.
local stir = 0
local get
local as_it_was, changed, set_parent
do
	-- Those of these classes tell only of what is another now. Others tell of all that a setting can change.
	local ONLY_NEW = { "Attachment", "ScreenGui", "UICorner", "TextLabel", "TextButton", "TextBox", "SpecialMesh", "BodyColors" }
	-- What a listener of a property's change hears of it, before it changes (nil: whatever is told).
	function as_it_was(i, r, prop: string)
		if next(r.signals) == nil and next(r.prop_signals) == nil then
			return nil
		end
		local rule = S.values.rule(r.class, prop)
		local asked = prop
		prop = rule.kept or prop
		local told = if rule.kept ~= nil then S.values.rule(r.class, prop).told else rule.told
		if told == nil then
			return nil
		end
		for _, class in ONLY_NEW do
			if r.class.is[class] then
				local was = {}
				for _, t in told do
					-- Where it is in the world changes with where it is in its part.
					local name = string.match(t.name, "^World(%a+)$") or t.name
					was[t.name] = if t.name ~= prop and r.class.kind[name] == "p" then { name, get(i, r, name) } else nil
				end
				if asked == "Text" then
					was.ContentText = nil -- told of also where the same text is left of it
				elseif r.class.is.Attachment then
					return { asked = asked, at = get(i, r, "CFrame") }
				end
				return was
			end
		end
		return nil
	end
	function S.stirred(i, r, prop: string)
		stir += 1
		if touched ~= nil and r.side == server then
			touched(i, r, prop)
		end
	end
	-- Roblox lays screens out on the server too, and `Changed` tells where things came to lie, in one that is in the game.
	-- Without a screen nothing is laid out here (`tests/standin/learned.luau`).
	local LAYS = { Size = true, Position = true, Rotation = true, AnchorPoint = true, CanvasSize = true, AutomaticSize = true, SizeConstraint = true, Text = true, TextSize = true }
	function S.lies_anew(side, i, prop: string)
		for heard, s in side.heard_guis do
			local at, inside, screen = heard, false, false
			while at ~= nil do
				inside = inside or at == i
				screen = screen or rec[at].class.is.LayerCollector
				at = rec[at].parent
			end
			if inside and screen and in_game(heard) and #s["\0list"] > 0 then
				gap(`can't say what \`{rec[heard].class.name}.Changed\` tells once \`{prop}\` was set: only a side with a screen knows where things lie on it`)
			end
		end
	end
	-- Tells of a change, to whom Roblox tells it and in its order (`values.txt`, behind `~`).
	function changed(i, prop: string, was: any)
		local r = rec[i]
		-- The hour is told of by its own names first, any other light by `LightingChanged` first (`tests/standin/services.luau`).
		if prop == "ClockTime" and r.side.heard_light ~= nil and not S.lit_after then
			S.lit_after = true
			changed(i, prop, was)
			S.lit_after = false
			S.lit(i, r, prop)
			return
		end
		S.stirred(i, r, prop)
		if r.side.heard_guis ~= nil and LAYS[prop] and is_a(r.class, "GuiBase2d") then
			S.lies_anew(r.side, i, prop)
		end
		if r.side.heard_light ~= nil and not S.lit_after then
			S.lit(i, r, prop)
		end
		if prop == "CanTouch" and r.touches ~= nil then
			S.hears_touch(i, 0)
		end
		if next(r.signals) == nil and next(r.prop_signals) == nil then
			return
		end
		local rule = S.values.rule(r.class, prop)
		local told = if S.with_others then nil else rule.told
		if rule.told_in_world ~= nil and S.in_world(i) then
			told = rule.told_in_world
		end
		if prop == "CanvasPosition" and r.side.screen ~= nil then
			told = nil -- which a server alone never tells
		end
		local all = r.signals.Changed
		if told == nil then
			local own = r.prop_signals[prop]
			if r.class.is.ValueBase then
				-- A value's `Changed` hears only of its value, and after the signal of that alone.
				if own ~= nil then
					own["\0fire"]()
				end
				if all ~= nil and prop == "Value" then
					all["\0fire"](get(i, r, prop))
				end
				return
			end
			if all ~= nil then
				all["\0fire"](prop)
			end
			if own ~= nil then
				own["\0fire"]()
			end
			return
		end
		local only, again = was and was.only, nil
		if was ~= nil and was.at ~= nil then
			only, again = S.turned(was.asked, was.at, get(i, r, "CFrame"))
		end
		for _, t in told do
			local before = was and was[t.name]
			local tells
			if only ~= nil then
				tells = only[t.name]
			else
				-- The ground's BrickColor never is another one, and yet Roblox says so with each new Color.
				tells = before == nil or before[2] ~= get(i, r, before[1]) or r.class.name == "Terrain"
			end
			if tells then
				if all ~= nil then
					all["\0fire"](t.name)
				end
				local own = r.prop_signals[t.name]
				if own ~= nil and not t.quiet then
					own["\0fire"]()
				end
			end
		end
		if again ~= nil then
			changed(i, prop, { only = again })
		end
	end

	-- An Instance and all in it, itself first, and itself last with what is in a thing before the thing.
	local function with_all(i): { any }
		local out = { i }
		each_below(i, function(d)
			table.insert(out, d)
		end)
		return out
	end
	local function leaves_first(i, out: { any }): { any }
		for _, k in rec[i].kids do
			leaves_first(k, out)
		end
		table.insert(out, i)
		return out
	end
	-- Those above one place, that and the nearest first, but not above another.
	local function above(p, other): { any }
		local theirs, out = {}, {}
		while other ~= nil do
			theirs[other] = true
			other = rec[other].parent
		end
		while p ~= nil and not theirs[p] do
			table.insert(out, p)
			p = rec[p].parent
		end
		return out
	end
	local function tell_tags(i, list: string)
		local r = rec[i]
		for tag in r.tags do
			local s = r.side[list][tag]
			if s ~= nil then
				s["\0fire"](i)
			end
			if r.side.tag_counts ~= nil then
				S.count_tag(r.side, tag, if list == "tag_added" then 1 else -1)
			end
		end
	end
	-- A model whose first part left it has none, and its own pivot is where that part had it.
	local function first_part_left(up)
		local r = rec[up]
		local first = r.props.PrimaryPart
		if first == nil or first == NIL or rec[first] == nil then
			return
		end
		local p = rec[first].parent
		while p ~= nil do
			if p == up then
				return
			end
			p = rec[p].parent
		end
		local at = rec[first].props
		r.props.WorldPivot = (at.CFrame or CFrame.identity) * (at.PivotOffset or CFrame.identity)
		r.props.PrimaryPart = NIL
		changed(up, "WorldPivot")
		changed(up, "PrimaryPart")
	end

	-- Services whose `Parent` a script is told it can't set. The others say theirs is locked.
	local FIXED = {}
	for name in string.gmatch("Lighting ReplicatedFirst ReplicatedStorage ServerScriptService ServerStorage StarterPlayer Teams SoundService HttpService "
		.. "TextChatService MarketplaceService InsertService BadgeService PathfindingService MessagingService GuiService UserInputService "
		.. "LocalizationService PolicyService GroupService Chat AnalyticsService ScriptContext LogService SocialService VoiceChatService "
		.. "AvatarEditorService DataStoreService MaterialService HapticService VRService "
		.. "AdService AnimationFromVideoCreatorService AssetDeliveryProxy AvatarCreationService BrowserService CaptureService "
		.. "ChangeHistoryService CommerceService ConfigService CoreGuiConfiguration CreatorStoreService EncodingService "
		.. "ExperienceNotificationService FeatureMatchingService FeatureRestrictionManager FriendService GamePassService GamepadService "
		.. "GenerationService GenericChallengeService Geometry GeometryService HeapProfilerService HttpRbxApiService "
		.. "IncrementalPatchBuilder InstanceExtensionsService InstanceRegistryService IntegrityService JointsService MLService "
		.. "MatchmakingService MemStorageService MicroProfilerService ModerationService MomentsService MouseService "
		.. "NotificationService OpenCloudService PackageService Packages PlacesService PlayerDataService PlayerViewService "
		.. "PluginManagementService PointsService PopLatencyService Preloaded PublishService QueueService RecommendationService "
		.. "ReflectionService RemoteCommandService SceneAnalysisService ScriptProfilerService SelectionHighlightManager "
		.. "ServiceVisibilityService SessionCheckService SharedTableRegistry SlimContentProvider StartupMessageService "
		.. "StudioTestService StylingService TextBoxService TimerService TraceRouteService UGCValidationService "
		.. "UIDragDetectorService UniqueIdLookupService UserService VRStatusService VideoCaptureService VideoScreenCaptureService "
		.. "VideoService VirtualUser VisibilityCheckDispatcher Visit VisualizationModeService VoiceChatInternal", "%a+") do
		FIXED[name] = true
	end

	-- In the order Roblox tells of it (`tests/standin/order.luau`).
	function set_parent(i, parent)
		local r = rec[i]
		if r.fixed or r.class.service and FIXED[r.class.name] then
			fail(`Cannot change Parent of type {r.class.name}`)
		end
		local old = r.parent
		if parent == old and not (r.locked and old == nil) then
			return
		end
		if r.locked then
			if parent == nil and old == nil then
				return
			end
			fail(
				`The Parent property of {r.props.Name} is locked, current parent: {if old then rec[old].props.Name else "NULL"}, new parent {if parent then rec[parent].props.Name else "NULL"}`
			)
		end
		if parent ~= nil then
			local p = parent
			while p ~= nil do
				if p == i then
					if parent == i then
					fail(`Attempt to set {full_name(i)} as its own parent`)
				end
				fail(`Attempt to set parent of {full_name(i)} to {full_name(parent)} would result in circular reference`)
				end
				p = rec[p].parent
			end
			S.can_be_in(r.class, rec[parent].class, rec[parent].props.Name)
		end
		local was, now = old ~= nil and in_game(i), parent ~= nil and in_game(parent)
		local writes = r.side.writes ~= nil and S.hands.written_in(i, r.side)
		if writes and not now then
			S.hands.release(writes)
		end
		local all = with_all(i)
		-- A model without a first part remembers which part it lies as, until one is added or leaves.
		local parts = false
		for _, d in all do
			parts = parts or rec[d].class.is.BasePart == true
		end
		if old ~= nil then
			local before = above(old, parent)
			for _, up in if parts then before else {} do
				rec[up].lies = nil
			end
			for _, d in all do
				for _, up in before do
					fire(up, "DescendantRemoving", d)
				end
				if was and not now then
					tell_tags(d, "tag_removed")
				end
			end
			-- Of more than twenty the last takes its place, of fewer all behind it move up.
			local kids = rec[old].kids
			local at = table.find(kids, i)
			if #kids > 20 then
				kids[at] = kids[#kids]
				kids[#kids] = nil
			else
				table.remove(kids, at)
			end
			fire(old, "ChildRemoved", i)
			r.parent = parent
			for _, up in before do
				first_part_left(up)
			end
			S.root_left(i, old)
			if r.side.screen ~= nil and (r.class.is.GuiObject or r.class.name == "Folder") and rec[S.laid_in(i, old)].class.is.LayerCollector then
				r.off_screen = true -- where it stood last stays, until it lies on a screen again
			end
		end
		r.parent = parent
		if S.moves_to ~= nil then
			S.moves_to(i, r, old, parent)
		end
		if parent ~= nil then
			table.insert(rec[parent].kids, i)
			-- So that nobody looks through a thousand parts for a Humanoid that was never among them.
			if r.class.is.Humanoid then
				rec[parent].has_body = true
			end
			S.root_came(i, parent)
			S.came(i, parent)
			local after = above(parent, old)
			for _, up in if parts then after else {} do
				rec[up].lies = nil
			end
			for _, d in all do
				for _, up in after do
					fire(up, "DescendantAdded", d)
				end
				if now and not was then
					tell_tags(d, "tag_added")
				end
			end
			fire(parent, "ChildAdded", i)
		end
		if was and not now and r.side.asked_tags ~= nil then
			for _, d in all do
				for tag in rec[d].tags do
					S.tag_left(r.side, tag)
				end
			end
		end
		S.near.parent(i, parent)
		if S.grid.on and r.side ~= server then
			S.grid.parent(i, parent)
		end
		for _, d in leaves_first(i, {}) do
			fire(d, "AncestryChanged", i, parent)
			if rec[d].class.name == "InputAction" then
				S.hands.left(d)
			end
		end
		if writes and now then
			S.hands.release(writes)
		end
		local words: any = nil
		for _, d in if was ~= now then all else {} do
			local called = rec[d].class.name
			if called == "Sound" then
				sounds.told(d, rec[d], was, now)
			elseif called == "AudioPlayer" and now then
				if rec[d].auto then
					rec[d].auto = nil
					S.plays(d, rec[d], true)
				end
				S.player_loads(d, rec[d])
			elseif called == "AudioTextToSpeech" and now and get(d, rec[d], "Text") ~= "" then
				words = words or {}
				table.insert(words, d)
			elseif called == "Clouds" and now then
				S.clouds_came(d, rec[d])
			end
		end
		if parent ~= nil and r.class.name == "InputBinding" then
			S.hands.bound(i)
		end
		if was and now and r.class.name == "Clouds" then
			S.clouds_came(i, r)
		end
		if now and not was and r.side ~= server and r.side.heard_guis ~= nil then
			S.lies_anew(r.side, i, "Parent") -- a player's screen lays out what comes onto it at once
		end
		if r.side == server then
			S.together.parented(i, all, now and not was)
		end
		changed(i, "Parent")
		for _, d in words or {} do -- what is to be read out was made
			changed(d, "IsLoaded")
			changed(d, "TimeLength")
		end
		if S.bodies then
			S.body_moved(i, old, all, was)
		end
	end
end

local function rotation_of(c)
	return c.Rotation
end

-- `Clouds` are seen in the ground alone, and only the first of several. Roblox says so as they come (0.753, 2026-12-30).
function S.clouds_came(i, r)
	local all = r.side.clouds or S.by_instance()
	r.side.clouds = all
	all[i] = true
	for other in all do
		local above = other ~= i and rec[other].parent
		while above and rec[above].class.name ~= "Workspace" do
			above = rec[above].parent
		end
		if above then
			say_warning("More than one Cloud instance in workspace, first enabled one is used.")
			break
		end
	end
	if rec[r.parent].class.name ~= "Terrain" then
		say_warning("Cloud instance must exist under Terrain node in workspace to be visible.")
	end
end

-- Where a part is, when Roblox's physics can't have moved it. In random play
-- a loose part stays where the game put it, so the game goes on.
local function where_part(i, r, prop: string)
	if r.named ~= nil and not string.find(prop, "Velocity", 1, true) then
		S.together.place(i)
	end
	if S.random_fires == nil and r.props.Anchored ~= true and not r.stands and in_game(i) and not (r.side ~= server and r.side.own_body(i)) then
		local p = i
		while p ~= nil and not rec[p].top do
			if rec[p].class.name == "Workspace" and not (r.side == server and S.together.rests(i, prop)) then
				needs_physics(`move a loose part (\`{r.class.name}.{prop}\`)`)
			end
			p = rec[p].parent
		end
	end
	return r.props.CFrame or CFrame.identity
end

-- Where a screen's objects are and how big, on a side whose screen is known (`side.screen`): `screen.luau` lays the
-- screen out as Roblox does.
local LAID = {
	AbsolutePosition = true, AbsoluteSize = true, AbsoluteContentSize = true, AbsoluteCanvasSize = true,
	AbsoluteWindowSize = true, TextBounds = true, TextFits = true, AbsoluteRotation = true, AbsoluteCellSize = true, AbsoluteCellCount = true,
}
S.IN_TEXT = { TextBounds = true, TextFits = true }
S.NOT_LAID = { TextFits = false, AbsoluteRotation = 0 }
local layout = nil
function S.layout()
	layout = layout or require("./screen")(S, require("./letters"), function() return require("./marks") end)
	return layout
end
local function laid_out(root, side, asked: boolean?)
	local r = rec[root]
	if asked then
		if r.asked == nil or r.asked_at ~= side.pictures then
			r.asked, r.asked_at = 0, side.pictures
		end
		r.asked += 1
	end
	if r.laid == nil or r.laid_at ~= stir then
		if asked and r.asked > 100 then
			gap("can't say where things lie on a screen that is asked more than 100 times between two pictures while it changes: Roblox stops laying it out anew")
		end
		r.laid = S.layout().lay(root, S.screen_of(root, side), is_a(r.class, "GuiObject") and not in_game(root))
		r.laid_at = stir
		-- A canvas that became smaller than it is scrolled holds the scrolling in.
		for list, to in r.laid.held do
			rec[list].props.CanvasPosition = to
			if asked ~= false then
				side.held = side.held or {}
				table.insert(side.held, list)
			end
		end
		if asked and (side.watched ~= nil or side.watched_all ~= nil) then
			S.tell_moved(side, root)
		end
	end
	return r.laid
end
S.laid_out = laid_out
-- A `ScreenGui` that lies nowhere is 800 by 600 (0.753, `tests/cases/test-apart.rivet`), and a sign as large as its canvas.
S.NO_SCREEN = { size = Vector2.new(800, 600), insets = { 0, 0, 0, 0 }, top = 0, buttons = 0 }
function S.screen_of(root, side): any
	local r = rec[root]
	if side == server or not is_a(r.class, "LayerCollector") then
		return side.screen
	elseif r.class.name == "SurfaceGui" then
		if get(root, r, "SizingMode") ~= Enum.SurfaceGuiSizingMode.FixedSize then
			gap("can't say how large a `SurfaceGui` is that goes by `PixelsPerStud`")
		end
		return { size = get(root, r, "CanvasSize"), insets = { 0, 0, 0, 0 }, top = 0, buttons = 0 }
	elseif r.class.name ~= "ScreenGui" then
		gap(`can't say how large a \`{r.class.name}\` is`)
	elseif not in_game(root) then
		return S.NO_SCREEN
	elseif side.screen.changed_top and get(root, r, "ScreenInsets") == Enum.ScreenInsets.TopbarSafeInsets then
		gap(S.CHANGED_TOP)
	end
	return side.screen
end
S.CHANGED_TOP = "can't say how much of the top bar Roblox's buttons take once `SetCoreGuiEnabled` took some away"
-- The screen or sign that `i` lies on, or the outermost object around it where there is none. Only a Folder lets through.
function S.laid_in(i, from: any): any
	local top, at = i, from or rec[i].parent
	while at ~= nil do
		local class = rec[at].class
		if is_a(class, "LayerCollector") then
			return at
		elseif is_a(class, "GuiObject") then
			top = at
		elseif class.name ~= "Folder" then
			break
		end
		at = rec[at].parent
	end
	return top
end
-- Of two layouts in one object only the one that came first lays out (0.753, 2026-12-31, `tests/screens/ordered.luau`).
function S.lays_out(i, r): boolean
	if not is_a(r.class, "UILayout") then
		return true
	end
	for _, k in if r.parent == nil then {} else rec[r.parent].kids do
		if is_a(rec[k].class, "UILayout") then
			return k == i
		end
	end
	return false
end
local function laid(i, r, key: string)
	local none = if S.NOT_LAID[key] ~= nil then S.NOT_LAID[key] else Vector2.zero
	if key == "AbsoluteCellSize" then
		local cell = get(i, r, "CellSize")
		none = Vector2.new(cell.X.Offset, cell.Y.Offset)
	end
	local root = i
	if not is_a(r.class, "LayerCollector") then
		root = S.laid_in(i)
		if not S.lays_out(i, r) then
			return none
		elseif not is_a(rec[root].class, "GuiBase2d") then
			if is_a(r.class, "UILayout") then
				gap(`can't say what a \`{r.class.name}\` lays out that is on no screen`)
			end
			return none
		end
	end
	local all = laid_out(root, r.side, true)
	if all.unsure[1] ~= nil and root ~= i then
		gap(all.unsure[1])
	end
	if S.IN_TEXT[key] and not S.telling and (r.prop_signals.TextBounds or r.prop_signals.TextFits or r.side.watched_all and r.side.watched_all[i]) then
		S.tell_moved(r.side, root, i)
	end
	if is_a(r.class, "UILayout") then
		local up = r.parent and (all.at[r.parent] or all.folds[r.parent])
		return up and (if key == "AbsoluteCellSize" then up.cell elseif key == "AbsoluteCellCount" then up.cells else up.content) or none
	end
	local at = all.at[i]
	local up = at
	while up ~= nil do
		if up.lost == "size" and key ~= "TextBounds" then
			gap("can't say how large an object is that is hidden in a list that wraps or flexes: Roblox leaves it as it was when it was last shown")
		elseif up.lost and key == "AbsolutePosition" then
			gap("can't say where an object stands that is hidden in a list or grid: Roblox leaves it where it last stood")
		end
		up = up.up
	end
	if at == nil then
		return none
	elseif key == "AbsolutePosition" then
		if is_a(rec[root].class, "GuiObject") then
			local up = i
			while up ~= nil and not rec[up].off_screen do
				up = rec[up].parent
			end
			if up ~= nil then
				gap("can't say where an object stands that was taken off its screen")
			end
		end
		local x, y = at.x, at.y
		if at.up ~= nil and at.up.turned then
			x, y = S.goes_with(at, if is_a(rec[root].class, "GuiObject") then root else nil)
		end
		return Vector2.new(x - all.zero.X, y - all.zero.Y)
	elseif key == "AbsoluteRotation" then
		return if is_a(rec[root].class, "GuiObject") then at.turn - get(root, rec[root], "Rotation") else at.turn or 0
	elseif key == "AbsoluteCanvasSize" then
		return at.canvas
	elseif key == "AbsoluteWindowSize" then
		return at.window
	elseif key == "TextBounds" or key == "TextFits" then
		local lost = not in_game(i)
		if lost and r.off_screen and key == "TextFits" then
			gap("can't say whether a text fits that was taken off its screen")
		elseif lost and key == "TextFits" then
			return false
		elseif key == "TextBounds" then
			if at.said.cut then
				gap("can't say the `TextBounds` of a text that its `TextTruncate` cuts off")
			elseif at.said.unsure then
				gap(layout.how_wide(at.said.unsure))
			end
			return Vector2.new(at.said.wide, at.said.high)
		end
		local fits = layout.fits(at.said)
		if fits == nil then
			gap(layout.how_wide(at.said.unsure))
		end
		return fits
	end
	return Vector2.new(at.w, at.h)
end

-- What a ScrollingFrame of `w` by `h` shows of a canvas of `cw` by `ch`: the canvas as it becomes, its window, how far it
-- goes, which bars it needs, and the room for what is in it (4,000 made by chance, on Roblox's server, 30 December 2026).
function S.scrolled(x, w: number, h: number, cw: number, ch: number, scale: number)
	local off = (x.ScrollBarThickness + x.BorderSizePixel) * scale
	local way, tall, wide = x.ScrollingDirection, x.VerticalScrollBarInset, x.HorizontalScrollBarInset
	local X, Y = way == Enum.ScrollingDirection.X, way == Enum.ScrollingDirection.Y
	local down, over = ch > h + 0.01, cw > w + 0.01
	if down and not Y and cw >= w - off then
		over = true
	end
	if over and not X and ch >= h - off then
		down = true
	end
	local bar_down, bar_over = down and not X, over and not Y
	local function room(whole: number, inset, bar: boolean): number
		return if inset == Enum.ScrollBarInset.Always or bar and inset == Enum.ScrollBarInset.ScrollBar then math.abs(whole - off) else whole
	end
	local see_w, see_h = if bar_down then math.abs(w - off) else w, if bar_over then math.abs(h - off) else h
	local room_w, room_h = room(w, tall, bar_down), room(h, wide, bar_over)
	cw, ch = math.max(cw, room_w), math.max(ch, room_h)
	return cw, ch, see_w, see_h, if over then math.max(0, cw - see_w) else 0, if down then math.max(0, ch - see_h) else 0, down, over, room_w, room_h
end
-- How large a screen object is where no screen is, if only its `Size` says it: a screen is 800 by 600 there. And the room in
-- what is around it: nil for one that is alone, false where more than sizes says it (0.753, `tests/standin/canvas.luau`).
S.PLAIN_UI = { UICorner = true, UIStroke = true, UIGradient = true, UIListLayout = true }
function S.big_without_screen(i, r): (number?, number?)
	local size = get(i, r, "Size")
	local w, h = S.room_without_screen(r.parent)
	if not w and (size.X.Scale ~= 0 or size.Y.Scale ~= 0) or get(i, r, "AutomaticSize") ~= Enum.AutomaticSize.None
		or get(i, r, "SizeConstraint") ~= Enum.SizeConstraint.RelativeXY then
		return nil, nil
	end
	return size.X.Scale * (w or 0) + size.X.Offset, size.Y.Scale * (h or 0) + size.Y.Offset
end
function S.room_without_screen(p): (any, any)
	local r = p ~= nil and rec[p]
	if not r or not r.class.is.GuiBase2d then
		return nil, nil
	end
	for _, k in r.kids do
		if rec[k].class.is.UIBase and not S.PLAIN_UI[rec[k].class.name] then
			return false, false
		end
	end
	if r.class.name == "ScreenGui" then
		return 800, 600
	elseif r.class.name == "Frame" or r.class.name == "CanvasGroup" then
		local w, h = S.big_without_screen(p, r)
		return w or false, h or false
	end
	return false, false
end
-- Where a ScrollingFrame is scrolled to, once it was asked to go to `to`: Roblox holds it inside the canvas. Without a
-- screen that follows only from sizes in pixels.
function S.scrolled_to(i, r, to)
	r.unheld = nil
	if to.X == 0 and to.Y == 0 then
		return to
	end
	local reach
	if r.side.screen ~= nil then
		local root = i
		while root ~= nil and not is_a(rec[root].class, "ScreenGui") do
			root = rec[root].parent
		end
		local at = root ~= nil and laid_out(root, r.side).at[i]
		reach = if at then at.reach else nil
	end
	if reach == nil and #r.kids == 0 and get(i, r, "AutomaticCanvasSize") == Enum.AutomaticSize.None then
		local w, h = S.big_without_screen(i, r)
		local out_w, out_h = S.room_without_screen(r.parent)
		if w ~= nil and out_w ~= false then
			local canvas = get(i, r, "CanvasSize")
			local _, _, _, _, x, y = S.scrolled(i, w, h, canvas.X.Scale * (out_w or w) + canvas.X.Offset, canvas.Y.Scale * (out_h or h) + canvas.Y.Offset, 1)
			reach = Vector2.new(x, y)
		end
	end
	if reach == nil then
		r.unheld = true
		return to
	end
	return Vector2.new(math.clamp(to.X, 0, reach.X), math.clamp(to.Y, 0, reach.Y))
end

-- What an attachment in `p` moves with: a part's place, or a bone's, moved as
-- its animation moves it (Roblox 0.751, 24 December 2026).
-- What an attachment in `p` counts from: the first thing above it that lies somewhere (`tests/standin/rigs.luau`).
local function under(p)
	local at = p ~= nil and rec[p]
	if not at then
		return CFrame.identity
	elseif at.class.is.WorldRoot then
		return at.props.WorldPivot or CFrame.identity
	elseif at.class.is.Model then
		return S.inside.methods.GetPivot(p)
	elseif at.class.is.Camera then
		return get(p, at, "CFrame")
	elseif is_a(at.class, "BasePart") then
		return get(p, at, "CFrame")
	elseif at.class.is.Attachment then
		return get(p, at, "WorldCFrame") * (at.class.is.Bone and at.props.Transform or CFrame.identity)
	end
	return under(at.parent)
end

function get(i, r, key: string)
	local c = r.class
	local rule = c.rules[key]
	-- What is asked most by far: a property with nothing of its own (`plain`), that was set.
	if rule ~= nil and rule.plain then
		local v = r.props[key]
		local kind = type(v)
		if kind == "number" or kind == "vector" or kind == "boolean" or kind == "userdata" then
			return v
		end
	end
	if LAID[key] and r.side.screen ~= nil and (is_a(c, "GuiBase2d") or is_a(c, "UILayout")) then
		return laid(i, r, key)
	end
	if key == "TopbarInset" and r.side.screen ~= nil and r.side.screen.changed_top then
		gap(S.CHANGED_TOP)
	end
	if key == "CanvasPosition" and r.unheld then
		gap(`can't say how far \`{full_name(i)}\` is scrolled: that hangs on sizes only a screen knows`)
	end
	if key == "Name" then
		return r.props.Name
	elseif key == "Parent" then
		return r.parent
	elseif key == "ClassName" then
		return c.name
	elseif key == "Archivable" then
		return r.props.Archivable ~= false
	end
	if key == "MoveDirection" and r.unsure_move then
		gap("can't say `Humanoid.MoveDirection` on a player's side after a `Move` in a direction shorter than one")
	end
	if key == "RigType" and r.bare ~= nil then
		gap("can't say which rig a player's body has: the game's own settings say it")
	end
	rule = rule or S.values.rule(c, key)
	if rule.get ~= nil then
		return rule.get(i, r)
	end
	rule.plain = not LAID[key] and key ~= "MoveDirection" and key ~= "RigType"
	local v = r.props[key]
	if v == nil and c.name == "MeshPart" and (key == "MeshId" or key == "TextureID") then
		-- A model keeps them under their newer names.
		v = r.props[if key == "MeshId" then "MeshContent" else "TextureContent"]
		if type(v) ~= "string" then
			v = nil
		end
	elseif type(v) == "string" and string.sub(key, -7) == "Content" then
		return S.content(nil, v)
	end
	if v == NIL then
		return nil
	elseif v ~= nil then
		if kept_as_read(v) then
			gap(`can't read \`{c.name}.{key}\` as kept from Studio: it has no {v.what}`)
		elseif v == UNSURE then
			gap(`can't say what Roblox keeps of the \`{c.name}.{key}\` that the game set`)
		end
		return v
	end
	-- Set by another property that says the same.
	local movers = S.values.movers(c)[key]
	if movers ~= nil then
		for _, by in movers do
			if r.props[by] ~= nil then
				return S.values.after(i, r, key, by)
			end
		end
	end
	for _, n in c.chain do
		local d = defaults[n .. "." .. key]
		if d ~= nil then
			return d
		end
	end
	local known, start = S.values.start(c, key, r.side ~= server)
	if known then
		return start
	elseif c.ty[key] == "o" and not rule.fixed then
		return nil
	end
	-- What Roblox works out itself, near enough for random play to go on.
	local near = S.on_read and S.on_read(i, key)
	if near ~= nil then
		return near
	end
	if c.name == "DataModel" and (key == "Workspace" or key == "RunService") then
		return i:GetService(key)
	end
	gap(`can't read \`{c.name}.{key}\` before the game sets it`)
end

-- A frame that is stretched, bent or mirrored, as Roblox straightens it for a part, an Attachment, a joint and a Tool
-- (`stand/src/frame.rs`, "for_part"; `tests/standin/pivots.luau`, `kept.luau`).
local PART, JOINT, ATTACHMENT = 1, 2, 3
S.bends = { CFrame = true, C0 = true, C1 = true, Grip = true, Transform = true }
function S.kept_straight(i, r, key: string, v: any): any
	local is = r.class.is
	if key == "CFrame" and is.Camera then
		-- A camera takes one that is bent, and none that stretches things: it stays where it was.
		local x, y, z = v.RightVector, v.UpVector, v.ZVector
		local sides = vector.max(vector.abs(x), vector.abs(y), vector.abs(z))
		local most = math.max(sides.x, sides.y, sides.z)
		if most > 1.1 and most < 1.2 then
			gap("can't say whether a camera takes a `CFrame` that stretches things by a tenth or a fifth")
		end
		return if most >= 1.2 then get(i, r, key) else v
	elseif key == "Transform" and is.Motor6D then
		if r.side == server then
			S.together.turns(i)
		end
		return if frames.bent(v) > 1.05e-5 then UNSURE else v
	elseif key == "CFrame" and is.BasePart and frames.broken(v) then
		-- A place without end is a million studs down.
		return CFrame.new(0, -1e6, 0)
	elseif key ~= "CFrame" and is.JointInstance then
		return frames.kept(v, JOINT)
	elseif key == "CFrame" and is.Attachment then
		if rawequal(v, S.whole) then
			S.whole = nil
			return v -- made of its own frame by one of its other names (`worked.luau`)
		end
		return frames.kept(v, ATTACHMENT, get(i, r, key))
	elseif key == "CFrame" and is.BasePart then
		return frames.kept(v, PART)
	elseif key == "Grip" and is.Tool then
		-- One axis shorter than a thousandth, and the tool is held a way of Roblox's own.
		for _, axis in { v.XVector, v.YVector, v.ZVector } do
			if vector.magnitude(axis) < 1e-3 then
				return CFrame.new(v.X, v.Y, v.Z, 0, 1, 0, -1, 0, 0, 0, 0, -1)
			end
		end
		return if frames.bent(v) > 1.05e-5 then frames.Orthonormalize(v) else v
	end
	return v
end

-- `free`: `TakeDamage`, which alone leaves a health below 0 or over the most.
local function set(i, r, key: string, v: any, free: boolean?)
	local c = r.class
	if key == "Parent" then
		if c.name == "TouchTransmitter" and r.parent ~= nil and v ~= r.parent then
			fail("Cannot change Parent of type TouchTransmitter")
		end
		set_parent(i, v)
		return
	elseif key == "Name" then
		v = string.sub(tostring(v), 1, 100)
	elseif key == "ClassName" then
		fail("Unable to assign property ClassName. Property is read only")
	end
	local is = c.is
	if is.SpecialMesh and get(i, r, key) == v then
		return -- another mesh or picture makes it a `FileMesh`, and the same one doesn't
	end
	if r.named ~= nil and S.together.moves[key] and S.together.write(i, r, key, v) then
		return
	end
	if key == "Size" and r.named ~= nil and is.BasePart and not S.scaling then
		S.together.place(i) -- it goes where its joint has it before it is another size
	end
	local rule = c.rules[key] or S.values.rule(c, key)
	local was = as_it_was(i, r, key)
	if rule.set ~= nil then
		key, v = rule.set(i, r, v)
		if key == nil then
			return
		end
		rule = c.rules[key] or S.values.rule(c, key)
	end
	if is.BasePart and key == "CFrame" and r.side ~= server and r.side.moved ~= nil then
		r.side.moved(i)
	end
	if is.Humanoid then
		if key == "Health" and not free then
			v = math.clamp(v, 0, get(i, r, "MaxHealth"))
		end
	end
	if S.bends[key] and v ~= nil then
		v = S.kept_straight(i, r, key, v)
	end
	local old = r.props[key]
	if old == nil and v ~= nil then
		-- Set to what it was from the start, it changes nothing, unless another name of it was set since.
		local by = nil
		for _, name in S.values.movers(c)[key] or {} do
			by = by or r.props[name] ~= nil and name or nil
		end
		local known, start = S.values.start(c, key, r.side ~= server)
		if by ~= nil then
			old = S.values.after(i, r, key, by, true)
		elseif known then
			old = start
		end
	end
	if v ~= nil and rule.hold ~= nil and rule.set == nil then
		-- What `rivet place` tells of: Roblox makes it shorter without a word (`traps.rs`).
		if key == "Size" and is.BasePart then
			r.asked = if math.max(v.x, v.y, v.z) > 2048 then v else nil
			if (v.x + v.y + v.z) * 0 ~= 0 then
				return
			end
		end
		v = rule.hold(v, old)
	elseif c.ty[key] == "n" and type(v) == "number" and not rule.double then
		v = f32(v)
	end
	if old == v then
		v = old -- the same but for the sign of a zero: it keeps the one it has
	end
	r.props[key] = if v == nil then NIL elseif rule.odd then UNSURE else v
	if old ~= v and S.stir ~= nil then
		S.stir(r)
	end
	if type(v) == "userdata" or old ~= nil and r.holds ~= nil then
		S.hold(r, key, v)
	end
	S.values.clear(r, key)
	if r.near ~= nil and (key == "CFrame" or key == "Size" or key == "Anchored") then
		S.near.moved(r)
	end
	if key == "CFrame" and is.BasePart then
		S.together.moved(r, old ~= v)
	end
	if old ~= v or key == "WorldPivot" then -- a pivot that is set to where it is tells of it all the same
		if S.grid.on and is.BasePart and S.grid.told[key] then
			S.grid.changed(i, r, key)
		end
		local lost = false
		if key == "SoundId" and c.name == "Sound" and in_game(i) then
			r.props.SoundId = old
			local before = S.sound_long(r) ~= nil and S.has_file(r)
			r.props.SoundId = v
			sounds.told(i, r, before, true)
			lost = before and v ~= "" and S.has_file(r) and S.sound_long(r) == nil
		end
		changed(i, key, was)
		if lost then
			changed(i, "TimeLength")
		end
		if S.bodies and (S.is_bodily(c.name) or key == "Value" and c.name == "NumberValue") then
			S.body_changed(i, r, key)
		end
	end
	if key == "CurrentCamera" and v ~= nil and v ~= old and c.name == "Workspace" then
		-- The world's other cameras go out of it.
		for _, k in table.clone(r.kids) do
			if k ~= v and rec[k].class.name == "Camera" then
				set_parent(k, nil)
			end
		end
	end
	local after = S.hands.after[c.name]
	if after and old ~= v then
		after(i, r, key, v, old)
	end
	if is.Humanoid and old ~= v and (key == "Health" or key == "MaxHealth") then
		fire(i, "HealthChanged", get(i, r, "Health"))
	elseif key == "Name" and old ~= v and r.parent ~= nil then
		S.came(i, r.parent)
		if is.BasePart then
			S.renamed(i, r.parent, old)
		end
	end
	if (key == "Asset" or key == "AutoLoad") and c.name == "AudioPlayer" and in_game(i) then
		S.player_loads(i, r)
	end
	if c.name == "Sound" then
		if key == "Playing" then
			if v then
				sounds.begin(i, r)
			end
		elseif key == "TimePosition" then
			r.begins = v
		end
	elseif key == "AutoPlay" and c.name == "AudioPlayer" then
		r.auto = v and not in_game(i)
	end
end

-- The methods this server has, for whichever class Roblox gives them to, and
-- those a class has its own way.
local methods = {}
local class_methods = {}
local add_tag, remove_tag

-- What Roblox calls a new Instance, or a service, whose name isn't its class
-- (0.751, 2026-12-24 and 29).
local NAMED: { [string]: string } = {}
for _, row in string.split(string.gsub("Bloom=BloomEffect;Blur=BlurEffect;Body Colors=BodyColors;Clothing=Pants \
Shirt;ColorCorrection=ColorCorrectionEffect;ColorGrading=ColorGradingEffect;CornerWedge=CornerWedgePart;DepthOfField=DepthOfFieldEffect;Event=BindableEvent;Folder=GeneratedFolder;Function=BindableFunction;Instance=AnimationGraphDefinition \
AnimationNodeDefinition AnimationValueNodeDefinition AnimationValueOutputDefinition Annotation \
AudioSearchParams BubbleChatMessageProperties CompositeValueCurve CurveAnimation DataStoreGetOptions \
DataStoreIncrementOptions DataStoreOptions DataStoreSetOptions EulerRotationCurve \
ExperienceInviteOptions FloatCurve FunctionalTest GetTextBoundsParams HiddenSurfaceRemovalAsset \
HumanoidController MarkerCurve PartOperationAsset RotationCurve StateMachineTransitionDefinition \
TeleportOptions TextChatMessageProperties ValueCurve Vector3Curve VehicleController \
VisualizationMode VisualizationModeCategory \
WorkspaceAnnotation PathfindingService AnimationFromVideoCreatorService AssetDeliveryProxy \
IncrementalPatchBuilder InstanceRegistryService IntegrityService LinkedInstanceService PackageService PublishService \
TraceRouteService VirtualUser VisibilityCheckDispatcher ServiceVisibilityService VideoScreenCaptureService;Run Service=RunService;Teleport Service=TeleportService;Script Context=ScriptContext;Intersection=IntersectOperation;Mesh=BlockMesh CylinderMesh FileMesh \
SpecialMesh;Message=Hint;NegativePart=NegateOperation;PlaneConstraint=Plane;Pose=NumberPose;Shirt \
Graphic=ShirtGraphic;SunRays=SunRaysEffect;Truss=TrussPart;Union=UnionOperation;Value=BinaryStringValue \
BoolValue BrickColorValue CFrameValue Color3Value DoubleConstrainedValue IntConstrainedValue \
IntValue NumberValue ObjectValue RayValue StringValue Vector3Value;Wedge=WedgePart", "\n", ""), ";") do
	local name, classes = table.unpack(string.split(row, "="))
	for _, c in string.split(classes, " ") do
		NAMED[c] = name
	end
end

local made_count = 0
S.trails = {}
function S.can_make(class_name: string): boolean
	local c = class(class_name)
	return c ~= nil and c.creatable and S.LACKS[class_name] == nil and not S.UNMADE[class_name]
end
-- What was made since the last picture has never been laid out (`S.was_laid`).
function S.pictured(side)
	side.made_then, side.stir_then = made_count, stir
end
local function make(class_name: string, parent: any?, any_class: boolean?)
	local c = class(class_name)
	if not any_class and not S.can_make(class_name) then
		S.not_made(class_name)
	end
	local i = newproxy(true)
	local meta = getmetatable(i)
	for k, v in instance_meta do
		meta[k] = v
	end
	made_count += 1
	S.bodies = S.bodies or S.is_bodily ~= nil and S.is_bodily(class_name)
	rec[i] = rivet_native.record({
		made = made_count, class = c, props = { Name = NAMED[class_name] or class_name }, kids = {}, parent = nil,
		attrs = {}, tags = {}, signals = {}, prop_signals = {}, attr_signals = {}, locked = false, side = current,
	})
	if class_name == "InputAction" then
		current.actions = current.actions or S.by_instance()
		current.actions[i] = true
	end
	if class_name == "Trail" then
		S.trails[i] = true
	end
	if parent ~= nil then
		set_parent(i, parent)
	end
	return i
end
local function new_instance(class_name: string, parent: any?)
	if type(class_name) ~= "string" and type(class_name) ~= "number" then
		fail(`invalid argument #1 to 'new' (string expected, got {roblox_typeof(class_name)})`)
	elseif parent ~= nil and not S.can_make(tostring(class_name)) then
		return make(class_name) -- says why not, before what is wrong with the parent
	elseif parent ~= nil and roblox_typeof(parent) ~= "Instance" then
		fail(`invalid argument #2 to 'new' (Instance expected, got {roblox_typeof(parent)})`)
	end
	local i = make(class_name, parent)
	if S.remote_made ~= nil and current == server and (class_name == "RemoteEvent" or class_name == "UnreliableRemoteEvent") then
		S.remote_made(i)
	end
	return i
end

-- What a method is given, each argument in turn: is it there, and is it of the kind that it takes.
function S.takes_of(c, key: string): ((...any) -> ...any, { string }, { boolean })
	local kinds, may_miss = {}, {}
	local waits = string.find(key, "Async$") ~= nil
	for want, some in string.gmatch(c.needs[key] or "", "([^,?]+)(%??)") do
		table.insert(kinds, if want == "int" and waits then "digits" else want)
		may_miss[#kinds] = some ~= ""
	end
	if kinds[#kinds] == "Tuple" then
		table.remove(kinds)
	end
	if key == "SetCore" or key == "BatchAdd" then
		table.clear(kinds) -- it looks at the value first (`players.luau`)
	end
	if key == "WaitForChild" then
		kinds[1] = "text" -- the only one that says nothing of what is no text
	end
	if key == "PublishAsync" then
		may_miss[2] = true -- a message of nothing goes too
	end
	local loose = c.name == "CollectionService" and S.LOOSE[key] -- `HasTag`, `AddTag`, `RemoveTag`: "some", `GetTags`: "all"
	if key == "SetDistanceAttenuation" or key == "SetAngleAttenuation" then
		table.clear(kinds) -- anything that is no table takes the points away
	end
	local ends = key == "GetSortedAsync" -- it may be asked without its ends, though the API's list says otherwise
	return function(...)
		local n = select("#", ...)
		local all = { ... }
		if loose and n == 0 and loose == "all" or loose and all[1] ~= nil and (rec[all[1]] == nil or loose == "some" and n == 1) then
			-- With something else than an Instance first, or alone, it is the service's own `Instance:AddTag` and its like
			-- that is called: `CollectionService:AddTag("a")` tags the service (`tests/standin/ordered.luau`).
			return S.OWN, if loose == "some" then types.take("string", all[1], 1) else nil
		end
		-- A server takes them from the first to the last and a player's Windows from the last to the first, which tells where
		-- two are wrong (a real server of 0.753, `tests/standin/ordered.luau`, and r-engine's recordings of Studio).
		local first, last, step = 1, #kinds, 1
		if current ~= server and (c.home[key] ~= "WorldRoot" or string.find(key, "CollisionGroup", 1, true) ~= nil) then
			first, last, step = last, first, -1
		end
		for place = first, last, step do
			local want = kinds[place]
			if all[place] ~= nil then
				all[place] = types.take(want, all[place], place)
			elseif not may_miss[place] and not (place <= n and (want == "Object" or want == "Variant")) and not (key == "SetAttribute" and place == 2) and loose ~= "all" and not (ends and place > 2) then
				if want == "Instances" and place <= n then
					fail("Expected table argument, got nil")
				end
				fail(`Argument {if place <= n and loose then place + 1 else place} missing or nil`)
			end
		end
		return table.unpack(all, 1, math.max(n, #kinds))
	end, kinds, may_miss
end
-- A method as a script calls it: with its Instance, and with what it needs.
-- One function for all classes that have the method, as on Roblox (`tests/standin/letters.luau`).
S.called = {}
local function as_called(c, key: string, m)
	local of = S.called[m]
	if of == nil then
		of = {}
		S.called[m] = of
	end
	local home = c.home[key]
	local word = `{home}.{key} {c.needs[key] or ""}`
	local f = of[word]
	if f == nil then
		local given, kinds, may_miss = S.takes_of(c, key)
		local first, second, third = S.PLAIN[kinds[1]], S.PLAIN[kinds[2]], S.PLAIN[kinds[3]]
		local no_second, no_third = may_miss[2], may_miss[3]
		local count = #kinds
		f = function(i, ...)
			local r = rec[i]
			if r == nil or r.class.home[key] ~= home and not r.class.is[home] then
				fail(`Expected ':' not '.' calling member function {key}`)
			elseif count > 0 then
				local a, b, d = ...
				if
					type(a) ~= first
					or count > 1 and type(b) ~= second and not (b == nil and no_second)
					or count > 2 and type(d) ~= third and not (d == nil and no_third)
					or count > 3
				then
					return m(i, given(...))
				end
			end
			return m(i, ...)
		end
		of[word] = f
	end
	return f
end
-- What Luau itself calls the kinds that a method takes most, so that a right one costs nothing.
S.PLAIN = { string = "string", bool = "boolean", float = "number", double = "number", Vector3 = "vector", Function = "function" }
-- These of `CollectionService` take anything for the Instance, and count a missing tag one further
-- (`tests/standin/tagged.luau`).
S.OWN = {}
S.LOOSE = { AddTag = "some", HasTag = "some", RemoveTag = "some", GetTags = "all" }

-- How Roblox names one whose member it can't find: a mesh or a picture that a script makes has no name.
function S.said_as(i, c): string
	return if c.name ~= "EditableMesh" and c.name ~= "EditableImage" then `{c.name} "{full_name(i)}"` else c.name
end

-- What a value's `Changed` tells hangs on who was asked before it at the same place in the code: the value, or, once
-- another class was asked there, the property's name (`tests/standin/odd.luau`).
S.asked_changed = {}
function S.changed_here(c)
	local source, line = debug.info(4, "sl")
	if own_sources[source] then
		return
	end
	local place = `{source}:{line}`
	if not c.is.ValueBase then
		S.asked_changed[place] = true
	elseif S.asked_changed[place] then
		gap(`can't say what \`{c.name}.Changed\` tells at a line that asked another class for its \`Changed\` before`)
	end
end
-- A method by its name, looked for in each class that the Instance is, first among those of its side.
function S.method_of(c, key: string, theirs)
	for _, n in c.chain do
		local own = theirs[n]
		if own and own[key] then
			return own[key]
		end
		own = class_methods[n]
		if own and own[key] then
			return own[key]
		end
	end
	if methods[key] == nil then
		gap(`has no \`{c.name}:{key}\``)
	end
	return methods[key]
end
-- Those found before, by side, class and name. Who adds methods while a game runs lets go of them (`random.luau`).
S.found = {}
instance_meta.__index = function(i, key)
	local r = rec[i]
	if r.side ~= current then
		error(`the stand-in let {current.name} reach {full_name(i)} of {r.side.name}`)
	end
	local c = r.class
	local kind = c.kind[key]
	if kind == "p" or key == "Name" or key == "Parent" or key == "ClassName" then
		local v = get(i, r, key)
		local is = type(v)
		return if is == "table" then types.read(v) elseif is == "userdata" then S.copy(v) else v
	elseif kind == "m" then
		local theirs = r.side.class_methods
		local found = S.found[theirs]
		if found == nil then
			found = {}
			S.found[theirs] = found
		end
		local of = found[c]
		if of == nil then
			of = {}
			found[c] = of
		end
		local f = of[key]
		if f == nil then
			f = as_called(c, key, S.method_of(c, key, theirs))
			of[key] = f
		end
		return f
	elseif (kind == "e" or kind == "c") and rivet_native.seeks_method() then
		fail(`{key} is not a valid member of {S.said_as(i, c)}`)
	elseif kind == "e" then
		-- On a player's side nobody's hands and no physics fire it: it is
		-- heard and never comes, as the run's first lines said.
		if r.side ~= server then
			if key == "OnServerEvent" then
				fail("OnServerEvent can only be used on the server")
			end
			local s = event(i, key)
			if key == "MessageOut" and rawget(s, "\0log") == nil then
				local log = S.logs[r.side]
				log.signal = s
				rawset(s, "\0log", log)
			elseif key == "Error" and c.name == "ScriptContext" then
				S.logs[r.side].errors = s
			end
			S.begins_to_tell(i, r, key, s)
			return S.seen(s)
		end
		for _, n in c.chain do
			local own = physics_events[n]
			if own and own[key] and not r.side.driven[key] then
				if S.on_gap ~= nil and S.random_fires[key] then
					return S.seen(event(i, key))
				end
				needs_physics(`fire \`{c.name}.{key}\``)
			end
		end
		local quiet = S.random_fires ~= nil and S.random_fires[key]
		if not quiet and not driven[key] and not r.side.driven[key] and not (sounds.events[c.name] and sounds.events[c.name][key]) then
			gap(`never fires \`{c.name}.{key}\`: Roblox fires it on its own`)
		end
		local s = event(i, key)
		S.begins_to_tell(i, r, key, s)
		return S.seen(s)
	elseif kind == "c" then
		fail(`{key} is a callback member of {c.name}; you can only set the callback value, get is not available`)
	end
	if c.others[key] then
		-- An old method that this server knows all the same.
		local old = class_methods[c.name]
		if old ~= nil and old[key] ~= nil then
			return as_called(c, key, old[key])
		end
		gap(`has no \`{c.name}.{key}\``)
	elseif type(key) == "number" then
		-- `slots[1]` is the child named "1".
		return instance_meta.__index(i, tostring(key))
	end
	-- `part.position` is `Position` where there is no child of that name; only to read, and only the first letter
	-- (`tests/standin/letters.luau`). A method that is called with a colon comes before such a child.
	if type(key) == "string" and rivet_native.seeks_method() then
		local big = string.gsub(key, "^%l", string.upper)
		if big ~= key and c.kind[big] == "m" then
			return instance_meta.__index(i, big)
		end
	end
	for _, k in r.kids do
		if rec[k].props.Name == key then
			return k
		end
	end
	if type(key) ~= "string" then
		fail(`invalid argument #2 (string expected, got {S.typeof(key)})`)
	end
	if string.find(key, "\0", 1, true) ~= nil then
		return instance_meta.__index(i, (string.match(key, "^[^%z]*")))
	end
	local big = string.gsub(key, "^%l", string.upper)
	if big ~= key and c.kind[big] == "c" and rivet_native.seeks_method() then
		fail(`{key} is not a valid member of {S.said_as(i, c)}`)
	elseif big ~= key and (c.kind[big] or c.others[big] or big == "Name" or big == "Parent") then
		return instance_meta.__index(i, big)
	elseif c.name == "DataModel" then
		if key == "runService" then
			return i:GetService("RunService")
		elseif data.services[key] == "hidden" then
			return nil
		elseif not r.whole and class(key) ~= nil and class(key).service then
			S.whole_game(i)
			return instance_meta.__index(i, key)
		elseif class(key) == nil and table.find(S.from_start, key) ~= nil then
			gap(`has no \`game.{key}\``)
		end
	end
	if r.lacks ~= nil and r.lacks[key] then
		S.unsure_of(i, key)
	end
	S.bare(i, key)
	fail(`{key} is not a valid member of {S.said_as(i, c)}`)
end
do
	-- Most of what a game sets needs only a part of `set`, while nobody listens. These two do that part and say whether they
	-- did. Whatever `set` learns to do for a property they skip is kept out of them here.
	-- What other properties said of this one is let go of, where any does.
	local function clear(r, key: string)
		local moves = r.class.moves
		if moves == nil or moves[key] ~= nil then
			S.values.clear(r, key)
		end
	end
	local sound, stirred = frames.sound, S.stirred
	-- A part's or a bone's frame, as frames are.
	function S.placed(i, r, key: string, v: any): boolean
		local props, is, part = r.props, r.class.is, key == "CFrame"
		local old = props[key]
		if old == nil or r.side ~= current or r.named ~= nil or not (if part then is.BasePart else is.Bone) then
			return false
		end
		-- Whether there is anything in them, without a call.
		for _ in r.signals do
			return false
		end
		for _ in r.prop_signals do
			return false
		end
		if not sound(v) then
			return false
		end
		local other = old ~= v
		if other then
			props[key] = v
			if S.stir ~= nil then
			S.stir(r)
		end
		end
		clear(r, key)
		if part then
			if current ~= server and current.moved ~= nil then
				current.moved(i)
			end
			if r.near ~= nil then
				S.near.moved(r)
			end
			if other and S.grid.on then
				S.grid.changed(i, r, key)
			end
			if props.Anchored ~= true then
				S.together.moved(r)
			end
		end
		if other then
			stirred(i, r, key)
		end
		return true
	end

	-- What a property takes that needs no more than to be kept: a kind of Luau's, the metatable of a value of ours, or false.
	local OWN_WAY = {
		Name = true, Parent = true, ClassName = true, Archivable = true, Anchored = true, Massless = true, RootPriority = true, AutoPlay = true, AspectRatio = true,
		FillDirectionMaxCells = true, CanvasPosition = true, Text = true, AutoLoad = true,
	}
	local OWN_WAYS = {
		"Humanoid", "SpecialMesh", "InputContext", "InputAction", "Sound", "HumanoidDescription", "TextChatMessageProperties", "Terrain", "Player",
		"Camera", "ValueBase", "JointInstance", "WeldConstraint", "Constraint", "Attachment",
	}
	local function kind_of(c, key: string, rule): any
		local is, of = c.is, rule.of
		if
			c.kind[key] ~= "p" or OWN_WAY[key] or rule.set ~= nil or rule.get ~= nil or rule.fixed or rule.odd or S.bends[key]
			or is.BasePart and S.grid.told[key] or S.is_bodily(c.name)
		then
			return false
		end
		for _, name in OWN_WAYS do
			if is[name] then
				return false
			end
		end
		if of == "number" then
			return if c.ty[key] == "n" then "number" else false
		elseif of == "bool" then
			return "boolean"
		elseif of == "string" then
			return "string"
		elseif of == "UDim2" then
			return UD2
		elseif of == "NumberSequence" then
			return getmetatable(NumberSequence.new(0))
		elseif of == "Color3" then
			return getmetatable(Color3.new())
		end
		return false
	end
	-- `kind`: Luau's name for what `v` is, and for a table its metatable.
	function S.kept_plainly(i, r, key: string, v: any, kind: any): boolean
		local rule = r.class.rules[key]
		if rule == nil then
			return false
		end
		local plain = rule.plain_kind
		if plain == nil then
			plain = kind_of(r.class, key, rule)
			rule.plain_kind = plain
		end
		if plain ~= kind or r.side ~= current or r.side.heard_guis ~= nil then
			return false
		end
		for _ in r.signals do
			return false
		end
		for _ in r.prop_signals do
			return false
		end
		local props = r.props
		local old = props[key]
		if type(old) ~= type(v) then
			return false
		elseif old ~= v then
			if kind == "string" then
				return false
			elseif rule.hold ~= nil then
				v = rule.hold(v, old)
			elseif kind == "number" and not rule.double then
				v = f32(v)
			end
		end
		clear(r, key)
		if old ~= v then
			props[key] = v
			if S.stir ~= nil then
			S.stir(r)
		end
			stirred(i, r, key)
		end
		return true
	end
end
instance_meta.__newindex = function(i, key, v)
	-- Roblox takes `0 / 0` without a word: a part is then a million studs down. A test says it, at the line.
	local sum = v
	local kind_of_v = type(v)
	if kind_of_v == "userdata" then
		if (key == "CFrame" or key == "Transform") and S.placed(i, rec[i], key, v) then
			return
		end
		sum = if getmetatable(v) == CF and frames.unsure(v) then 0 / 0 else 0
	else
		if kind_of_v == "table" then
			kind_of_v = getmetatable(v)
			if kind_of_v == UD2 then
				sum = v.X.Scale + v.X.Offset + v.Y.Scale + v.Y.Offset
			end
		end
		if sum == sum and kind_of_v ~= nil and S.kept_plainly(i, rec[i], key, v, kind_of_v) then
			return
		end
	end
	if sum ~= sum then
		if S.asking == "aloud" then
			print("--gap-- what a value of 0 / 0 does")
		end
		fail(`{key} of {full_name(i)} is set to 0 / 0, which is no number. Roblox takes it without a word, and the thing is gone or stays as it was. A frame can take 0 seconds, and two places can be one: ask before you divide`)
	end
	local r = rec[i]
	if r.side ~= current then
		error(`the stand-in let {current.name} set {full_name(i)} of {r.side.name}`)
	end
	local kind = r.class.kind[key]
	if key == "Parent" then
		if v ~= nil and S.typeof(v) ~= "Instance" then
			fail(`invalid argument #3 (Instance expected, got {S.typeof(v)})`)
		end
		set(i, r, key, v)
	elseif kind == "p" or key == "Name" then
		v = S.values.given(r.class, key, v)
		set(i, r, key, if key == "CanvasPosition" and r.class.is.ScrollingFrame then S.scrolled_to(i, r, v) else v)
	elseif kind == "c" then
		if current == server and (r.class.name == "TextChatService" or r.class.name == "TextChannel" and key == "OnIncomingMessage" and in_game(i)) then
			fail(`{r.class.name}.{key} can only be implemented on the client`)
		end
		-- One that is in no game yet takes either (`tests/standin/invokes.luau`).
		local theirs = if current == server then "OnClientInvoke" else "OnServerInvoke"
		if key == theirs and r.class.name == "RemoteFunction" and in_game(i) then
			fail(`{key} can only be implemented on the {if current == server then "client" else "server"}`)
		end
		r.props[key] = v
	else
		if r.class.others[key] then
			gap(`can't set \`{r.class.name}.{key}\``)
		elseif type(key) ~= "string" then
			fail(`invalid argument #2 (string expected, got {S.typeof(key)})`)
		end
		fail(`{key} is not a valid member of {S.said_as(i, r.class)}`)
	end
end
instance_meta.__tostring = function(i)
	return rec[i].props.Name
end
instance_meta.__type, instance_meta.rivet_own = "Instance", true
types.misused(instance_meta, "Instance")
function instance_meta.rivet_miscalled(i, key: string)
	fail(`{key} is not a valid member of {rec[i].class.name} "{full_name(i)}"`)
end

local find
function find(i, f, deep: boolean?)
	for _, k in rec[i].kids do
		if f(k) then
			return k
		end
	end
	if deep then
		for _, k in rec[i].kids do
			local found = find(k, f, true)
			if found then
				return found
			end
		end
	end
	if rec[i].class.name == "DataModel" and not rec[i].whole then
		S.whole_game(i)
		return find(i, f, deep)
	end
	return nil
end

-- What a real player's body holds and a test player's doesn't (`people.luau`): nobody is told that it isn't there.
function S.bare(i, name: string)
	local bare = rec[i].bare
	if bare ~= nil and bare[name] then
		gap(`can't give a test player's body its \`{name}\`: it has a root, a head and a Humanoid with an Animator`)
	end
end
-- What an Instance holds that this server knows is there, or can't rule out: `lacks` has the names.
function S.unsure_of(i, name: string?): never
	local whose = if rec[i].class.name == "DataModel" then "game" else full_name(i)
	gap(if name == nil then `can't say all that \`{whose}\` holds` elseif whose == "game" then `has no \`game.{name}\`` else `can't say whether \`{whose}\` holds a \`{name}\``)
end
function methods.FindFirstChild(i, name: string, deep: boolean?)
	local k = find(i, function(k)
		return rec[k].props.Name == name
	end, deep)
	if k == nil and rec[i].lacks ~= nil and rec[i].lacks[name] then
		S.unsure_of(i, name)
	elseif k == nil then
		S.bare(i, name)
	end
	return k
end
function methods.FindFirstChildOfClass(i, name: string)
	local k = find(i, function(k)
		return rec[k].class.name == name
	end)
	if k == nil and rec[i].lacks ~= nil and rec[i].class.name ~= "DataModel" then
		S.unsure_of(i, name)
	elseif k == nil then
		S.bare(i, name)
	end
	return k
end
function methods.FindFirstChildWhichIsA(i, name: string, deep: boolean?)
	local k = find(i, function(k)
		return is_a(rec[k].class, name)
	end, deep)
	if k == nil and rec[i].lacks ~= nil and rec[i].class.name ~= "DataModel" then
		S.unsure_of(i, name)
	elseif k == nil then
		S.bare(i, name)
	end
	return k
end
function methods.FindFirstDescendant()
	fail("FindFirstDescendant is not enabled")
end
local function ancestor(i, f)
	local p = rec[i].parent
	while p ~= nil do
		if f(p) then
			return p
		end
		p = rec[p].parent
	end
	return nil
end
function methods.FindFirstAncestor(i, name)
	return ancestor(i, function(p)
		return rec[p].props.Name == name
	end)
end
function methods.FindFirstAncestorOfClass(i, name)
	return ancestor(i, function(p)
		return rec[p].class.name == name
	end)
end
function methods.FindFirstAncestorWhichIsA(i, name)
	return ancestor(i, function(p)
		return is_a(rec[p].class, name)
	end)
end
function methods.GetChildren(i)
	S.whole_game(i)
	if rec[i].lacks ~= nil then
		S.unsure_of(i)
	end
	return table.clone(rec[i].kids)
end
function methods.GetDescendants(i)
	S.whole_game(i)
	if rec[i].lacks ~= nil then
		S.unsure_of(i)
	end
	local out = {}
	local whole = rec[i].class.name == "DataModel"
	each_below(i, function(d)
		if rec[d].lacks ~= nil and not whole then
			S.unsure_of(d)
		end
		table.insert(out, d)
	end)
	return out
end
function methods.IsA(i, name)
	return is_a(rec[i].class, name)
end
function methods.IsDescendantOf(i, other)
	if other == nil then
		return true
	end
	local p = rec[i].parent
	while p ~= nil do
		if p == other then
			return true
		end
		p = rec[p].parent
	end
	return false
end
function methods.IsAncestorOf(i, other)
	return other ~= nil and methods.IsDescendantOf(other, i)
end
function methods.GetFullName(i)
	return full_name(i)
end
-- What is destroyed leaves first, then each thing in it is, one after the other (`tests/standin/order.luau`).
local function destroy(i, gone: { any })
	local r = rec[i]
	if r.locked and not r.destroyed then
		return
	end
	-- A second time does all of it again: what was put in since goes too (`tests/standin/order.luau`).
	fire(i, "Destroying")
	if r.parent ~= nil then
		set_parent(i, nil)
	end
	r.locked, r.destroyed = true, true
	table.insert(gone, i)
	for _, k in table.clone(r.kids) do
		destroy(k, gone)
	end
end
function methods.Destroy(i)
	local r = rec[i]
	if r.class.name == "Terrain" then
		fail("Cannot Destroy() Terrain")
	elseif r.top then
		fail("The Parent property of Workspace is locked")
	elseif r.fixed and r.class.name ~= "BubbleChatConfiguration" or r.class.service then
		fail(`The Parent property of {full_name(i)} is locked`)
	end
	local fixed = r.fixed
	r.fixed = false
	local gone = {}
	destroy(i, gone)
	r.fixed = fixed
	-- Whoever listened is told what happened up to here, and then nothing.
	for _, d in gone do
		local dr = rec[d]
		for _, list in { dr.signals, dr.prop_signals, dr.attr_signals } do
			for _, s in list do
				for _, c in s["\0list"] do
					c["\0on"] = false
				end
				table.clear(s["\0list"])
			end
		end
	end
end
-- The last one first.
function methods.ClearAllChildren(i)
	local kids = table.clone(rec[i].kids)
	for k = #kids, 1, -1 do
		methods.Destroy(kids[k])
	end
end
-- A copy of an Instance and everything in it. As on Roblox, a property that
-- names an Instance inside it, such as a Model's `PrimaryPart` or a Weld's
-- `Part0`, names that Instance's copy.
local function copy_of(i, made, alone: boolean?)
	local r = rec[i]
	-- A copy waits for its own touch once it lies in the world.
	if r.props.Archivable == false and not alone or r.class.name == "TouchTransmitter" then
		return nil
	end
	if r.named ~= nil then
		S.together.place(i)
	end
	local copy = new_instance(r.class.name)
	made[i] = copy
	local cr = rec[copy]
	for k, v in r.props do
		-- A function that something asks isn't copied, nor what a thing is only while the game runs.
		if r.class.kind[k] ~= "c" and not (S.LOST[k] and S.lost(r.class, k)) then
			cr.props[k] = v
		end
	end
	if r.class.name == "Sound" and r.props.Playing then
		sounds.begin(copy, cr)
	elseif r.class.name == "AudioPlayer" and r.props.AutoPlay then
		cr.auto = true
	elseif r.class.name == "SpecialMesh" and (get(i, r, "MeshId") ~= "" or get(i, r, "TextureId") ~= "") then
		cr.props.MeshType = nil -- its mesh or picture comes after it, and makes it a `FileMesh`
	end
	cr.attrs = table.clone(r.attrs)
	cr.tags = table.clone(r.tags)
	for tag in cr.tags do
		cr.side.tags[tag][copy] = true
	end
	for _, k in if alone then {} else r.kids do
		local kc = copy_of(k, made)
		if kc then
			set_parent(kc, copy)
		end
	end
	return copy
end
-- What a clone has as a new one has it, whatever it was (`tests/standin/clones.luau`).
S.LOST = {}
for class, keys in {
	Beam = "LocalTransparencyModifier", Decal = "LocalTransparencyModifier", Explosion = "LocalTransparencyModifier",
	Fire = "LocalTransparencyModifier", BasePart = "LocalTransparencyModifier", ParticleEmitter = "LocalTransparencyModifier",
	Smoke = "LocalTransparencyModifier", Sparkles = "LocalTransparencyModifier", Trail = "LocalTransparencyModifier",
	BillboardGui = "DistanceStep", Bone = "Transform", Motor6D = "Transform", Motor = "CurrentAngle", Dialog = "InUse",
	AudioPlayer = "IsPlaying", AudioTextToSpeech = "IsPlaying",
	BubbleChatMessageProperties = "BackgroundColor3 BackgroundTransparency TailVisible TextColor3 TextSize",
	Humanoid = "CameraOffset Jump PlatformStand Sit TargetPoint WalkToPart WalkToPoint", PhysicsActivitySensor = "Position Size",
	TextBox = "CursorPosition SelectionStart", ViewportFrame = "CurrentCamera",
} do
	for key in string.gmatch(keys, "%S+") do
		S.LOST[key] = S.LOST[key] or {}
		S.LOST[key][class] = true
	end
end
function S.lost(c, key: string): boolean
	for class in S.LOST[key] do
		if c.is[class] then
			return true
		end
	end
	return false
end
-- These give nothing, without a word (asked of Roblox 0.751, 2026-12-29).
S.not_copied = " MarketplaceService RunService BadgeService PathfindingService MessagingService GuiService UserInputService ContentProvider "
	.. "PolicyService GroupService TextService AnalyticsService ScriptContext Stats LogService KeyframeSequenceProvider SocialService "
	.. "AvatarEditorService HapticService "
function S.copied(i, alone: boolean?)
	local class = rec[i].class
	if class.name == "DataModel" then
		fail(`{rec[i].props.Name} cannot be cloned`)
	elseif not alone and (class.name == "Player" or class.name == "PlayerGui" or class.name == "PlayerScripts") then
		return nil
	elseif class.name == "Terrain" then
		fail("Cannot Clone() Terrain")
	elseif class.name == "StatsItem" then
		fail(`{full_name(i)} cannot be cloned`)
	elseif rec[i].fixed then
		fail(if alone then `Unable to create an Instance of type "{class.name}"` else `{full_name(i)} cannot be cloned`)
	elseif class.name == "GetTextBoundsParams" then
		return nil
	elseif class.service then
		if string.find(S.not_copied, ` {class.name} `, 1, true) then
			return nil
		end
		fail(`{NAMED[class.name] or class.name} cannot be cloned`)
	end
	if class.is.Model then
		S.look_at(i, rec[i])
	end
	local made = {}
	local copy = copy_of(i, made, alone)
	for from, c in made do
		if rec[from].link ~= nil then
			S.together.copied(from, c, made)
		end
		local props = rec[c].props
		for k, v in props do
			if made[v] ~= nil then
				props[k] = made[v]
			end
			if type(v) == "userdata" then
				S.hold(rec[c], k, props[k])
			end
		end
	end
	if copy ~= nil and next(rec[copy].kids) ~= nil then
		S.together.copied_all(methods.GetDescendants(copy))
	end
	return copy
end
function methods.Clone(i)
	return S.copied(i)
end
-- A child is there, by its name now, for who waits for one of that name, even if it leaves before they wake.
function S.came(i, parent)
	local waiting = rec[parent].awaited
	if waiting ~= nil then
		for k, w in table.clone(waiting) do
			if w.child == nil and not w.over and w.name == rec[i].props.Name then
				order += 1
				w.child, w.order, w.due = i, order, -1
			end
		end
	end
end
function methods.WaitForChild(i, name: string, timeout: number?)
	if type(timeout) ~= "number" then
		timeout = nil
	elseif not (timeout > 0) then
		fail("illegal argument #2 (timeOut must be greater than 0)")
	end
	local k = methods.FindFirstChild(i, name)
	if k ~= nil then
		return k
	end
	-- A story has no server: what its screen would send one is heard by nobody.
	if S.device ~= nil and (name == "RivetRemotes" or rec[i].props.Name == "RivetRemotes") then
		local made = make(if name == "RivetRemotes" then "Folder" else "RemoteEvent", i, true)
		rec[made].props.Name = name
		return made
	elseif not coroutine.isyieldable() then
		fail("thread is not yieldable")
	end
	local me = coroutine.running()
	local r = rec[i]
	r.awaited = r.awaited or {}
	local mine = S.old_way(timeout or math.huge, function(w)
		table.remove(r.awaited, table.find(r.awaited, w))
		resume(me, w.child)
	end, {
		name = name,
		look = function(w)
			-- Whatever puts a child there without a word (`players.luau`) is seen here.
			local there = if w.child == nil and not w.over then methods.FindFirstChild(i, name) else nil
			if there ~= nil then
				S.came(there, i)
			elseif timeout == nil and not w.warned and (frame - w.began) * FRAME >= 5 then
				w.warned = true
				S.inside.on(r.side, say_warning, `Infinite yield possible on '{full_name(i)}:WaitForChild("{name}")'`)
			end
		end,
	})
	-- It is over with some frame's `task.wait`s, with this frame's only where they are still to come and its time is nothing,
	-- and the thread goes on with the frame after.
	mine.due = (frame + 1) * FRAME + math.max(timeout or math.huge, if S.early or S.resuming then 0 else 1e-6)
	table.insert(r.awaited, mine)
	return coroutine.yield()
end
function methods.GetAttribute(i, name: string)
	local v = if name == "RivetAsked" then rec[i].asked else rec[i].attrs[name]
	if kept_as_read(v) then
		gap(`can't read the attribute \`{name}\` as kept from Studio: it has no {v.what}`)
	end
	return types.read(v)
end
function methods.GetAttributes(i)
	local all = {}
	for name in rec[i].attrs do
		all[name] = methods.GetAttribute(i, name)
	end
	return all
end
-- What an attribute that holds an Instance holds, and what names one to a
-- side that may not have it yet: `find` looks for that side's own. On the
-- server `Get()` gives the Instance even once destroyed.
local handle_meta = { __type = "InstanceHandle", rivet_own = true }
types.misused(handle_meta, "InstanceHandle")
types.fresh[handle_meta] = true
handle_meta.__newindex = function(_, key)
	fail(`{key} is not a valid member of InstanceHandle`)
end
local handle_methods = {}
handle_meta.__index = function(_, key)
	if type(key) ~= "string" then
		fail(`invalid argument #2 (string expected, got {roblox_typeof(key)})`)
	end
	return made_anew(handle_methods[key] or fail(`{key} is not a valid member of InstanceHandle`))
end
function handle_methods.Get(h)
	local find, instance = rawget(h, "find"), rawget(h, "instance")
	return if find ~= nil then find(instance) else instance
end
function handle_methods.Wait(h, timeout: number?)
	if timeout ~= nil and tonumber(timeout) == nil then
		fail(`invalid argument #2 (number expected, got {roblox_typeof(timeout)})`)
	elseif timeout ~= nil and not (tonumber(timeout) > 0) then
		fail("illegal argument #2 (timeOut must be greater than 0)")
	end
	local started = frame
	while true do
		local i = h:Get()
		if i ~= nil or timeout ~= nil and (frame - started) * FRAME >= timeout then
			return i
		end
		task.wait()
	end
end
handle_meta.__eq = function(a, b)
	return rawget(a, "instance") == rawget(b, "instance")
end
handle_meta.__tostring = function(h)
	return tostring(h:Get())
end
function methods.ApplyMesh(i, other)
	if rec[other].class.name ~= "MeshPart" then
		gap("can't say what `MeshPart:ApplyMesh` does with anything but a MeshPart")
	end
	for _, key in { "MeshId", "MeshSize", "TextureID", "RenderFidelity", "CollisionFidelity", "FluidFidelity" } do
		local v = rec[other].props[key]
		if v ~= nil then
			set(i, rec[i], key, v, true)
		end
	end
end
local function handle_of(i, find: any)
	return setmetatable({ instance = i, find = find }, handle_meta)
end
-- A part that somebody listens to for touches has a child that says so, until the last one stops or while it can't be
-- touched (asked of a server of 0.753 on 2026-12-30).
function S.hears_touch(i, by: number)
	local r = rec[i]
	if r == nil or r.destroyed then
		return
	end
	local was = r.touches or 0
	r.touches = was + by
	local now = r.touches > 0 and get(i, r, "CanTouch")
	if now and (was == 0 or by == 0) then
		for _, k in r.kids do
			if rec[k].class.name == "TouchTransmitter" then
				return -- a tool's handle has its own
			end
		end
		local t = make("TouchTransmitter", nil, true)
		rec[t].props.Name = "TouchInterest"
		set_parent(t, i)
		r.touch_child = t
	elseif not now and r.touch_child ~= nil then
		local t = r.touch_child
		r.touch_child = nil
		if rec[t] ~= nil and rec[t].parent == i then
			methods.Destroy(t)
		end
	end
end
-- What a value takes of the bytes an Instance's attributes hold, as
-- `attributes.rs` has it: beside it, its name and 6 more.
S.ATTRIBUTE = {
	boolean = 1, number = 8, Vector2 = 8, UDim = 8, Vector3 = 12, Color3 = 12, UDim2 = 16, CFrame = 49,
	EnumItem = 4, BrickColor = 2, InstanceHandle = 5,
}
S.IN_ATTRIBUTES = { string = true, NumberSequence = true, ColorSequence = true, NumberRange = true, Rect = true, Font = true, TweenInfo = true, Instance = true }
for t in S.ATTRIBUTE do
	S.IN_ATTRIBUTES[t] = true
end
-- What Roblox gives on as nil, wherever it goes: in an attribute and with an event.
S.NOWHERE = { thread = true, userdata = true, Enum = true, Enums = true, RotationCurveKey = true }
function S.attribute_bytes(name: string, v: any): number
	local t = roblox_typeof(v)
	return #name + 6 + (if t == "string" then 4 + #v else S.ATTRIBUTE[t] or 0)
end
function methods.SetAttribute(i, name: string, v: any)
	local t = roblox_typeof(v)
	if S.NOWHERE[t] then
		v = nil
	elseif v ~= nil and not S.IN_ATTRIBUTES[t] then
		fail(`{types.kind(v)} is not a supported attribute type`)
	end
	if t == "Instance" then
		v = handle_of(v)
	end
	if name == "" then
		fail(`Attribute name cannot be empty ("")`)
	end
	if #name > 100 then
		fail(`Attribute name exceeds 100 character limit ("{name}")`)
	end
	-- At a letter that is none of English a real server ends without a word.
	local wrong = string.match(name, "[^%w_./-]")
	if wrong ~= nil then
		fail(`Attribute name contains illegal character '{wrong}' ("{name}")`)
	end
	if string.sub(name, 1, 3) == "RBX" then
		fail(`Attempt to assign attribute {name}. CoreScript permission required`)
	end
	-- With `Workspace.NextGenerationReplication` on, which Server Authority needs, an attribute holds less (asked of
	-- 0.752 on 2026-12-24, and of 0.753 with it off on 2026-12-30). It says characters and counts bytes.
	local new = S.authority
	if new and #name > 50 then
		fail(`Attribute name exceeds 50 character limit ("{name}")`)
	end
	if new and t == "string" and #v > 50 then
		fail(`Attribute string value exceeds 50 character limit ("{name}")`)
	end
	local r = rec[i]
	local had = r.attrs[name]
	if had == v then
		return
	end
	-- Asked of a server only.
	if new and v ~= nil and r.side == server and (t == "string" or roblox_typeof(had) ~= t) then
		local count, bytes = 1, S.attribute_bytes(name, v)
		for other, value in r.attrs do
			if other ~= name then
				count += 1
				bytes += S.attribute_bytes(other, value)
			end
		end
		if count > 64 then
			fail("Attribute count exceeds 64 attributes")
		elseif bytes > 1024 then
			fail("Attribute total payload exceeds 1024 bytes")
		end
	end
	r.attrs[name] = v
	if touched ~= nil and r.side == server then
		touched(i, r, "@" .. name)
	end
	if r.side.heard_light ~= nil then
		S.lit(i, r, "an attribute")
	end
	fire(i, "AttributeChanged", name)
	local s = r.attr_signals[name]
	if s ~= nil then
		s["\0fire"]()
	end
end
function methods.GetAttributeChangedSignal(i, name: string)
	local r = rec[i]
	r.attr_signals[name] = r.attr_signals[name] or S.of_its(i, signal(`{name}AttributeChanged`))
	return S.seen(r.attr_signals[name])
end
-- What a place's file holds, and no script.
local HIDDEN = {
	size = "BasePart", Color3uint8 = "BasePart", Origin = "BasePart", Tags = "Instance", Attributes = "Instance",
	HistoryId = "Instance", WorldPivotData = "Model", Contents = "LocalizationTable", State = "WeldConstraint", SignalBehavior = "Workspace",
}
-- What is only reckoned from when somebody first asks for the event that tells it.
function S.begins_to_tell(i, r, key: string, s)
	local side, c = r.side, r.class
	if key == "TagAdded" or key == "TagRemoved" then
		S.counts_tags(side)
	elseif key == "LightingChanged" and side.heard_light == nil then
		side.heard_light = {}
		for _, child in r.kids do
			side.heard_light[rec[child].class.name] = child
		end
	elseif key == "Changed" then
		S.changed_here(c)
		if (is_a(c, "GuiBase2d") or is_a(c, "UILayout")) and side.screen ~= nil then
			S.watch_laid(i, r)
		elseif is_a(c, "GuiBase2d") or is_a(c, "UILayout") then
			side.heard_guis = side.heard_guis or {}
			side.heard_guis[i] = s
		end
	end
end
function methods.GetPropertyChangedSignal(i, name: string)
	local r = rec[i]
	if r.class.kind[name] ~= "p" and name ~= "Name" and name ~= "Parent" then
		if r.class.others[name] then
			gap(`has no \`{r.class.name}.{name}\``)
		end
		local hidden = HIDDEN[name]
		if hidden ~= nil and r.class.is[hidden] then
			fail(`{name} is not a scriptable property.`)
		end
		fail(`{name} is not a valid property name.`)
	end
	r.prop_signals[name] = r.prop_signals[name] or S.of_its(i, signal(`{name}Changed`))
	if LAID[name] and r.side.screen == nil and (is_a(r.class, "GuiBase2d") or is_a(r.class, "UILayout")) then
		gap(`can't tell of \`{r.class.name}.{name}\`: only a side with a screen knows it`)
	elseif LAID[name] and r.side.screen ~= nil then
		r.side.watched = r.side.watched or {}
		r.side.watched[r.prop_signals[name]] = { i, name, S.was_laid(i, r, name) }
	end
	return S.seen(r.prop_signals[name])
end
-- What Roblox last laid it out as: nothing before its first picture, or the first question about anything on its screen
-- (0.753, `tests/cases/test-apart.rivet`). On no screen no picture lays it, so there only a question does.
function S.was_laid(i, r, key: string): any
	local root = if is_a(r.class, "LayerCollector") then i else S.laid_in(i)
	local last = rec[root].laid
	local on = if is_a(r.class, "UILayout") then r.parent else i
	if (last == nil or on == nil or last.at[on] == nil and last.folds[on] == nil) and (not S.lays(i) or r.made > (r.side.made_then or 0)) then
		return if S.NOT_LAID[key] ~= nil then S.NOT_LAID[key] else Vector2.zero
	end
	return get(i, r, key)
end
-- Whether a picture, or a question about something on the screen `asked`, lays it out anew. No picture does with a screen
-- that is switched off (0.753, 2026-12-30, `tests/cases/test-apart.rivet`).
function S.lays(i, asked: any): boolean
	local root = if is_a(rec[i].class, "LayerCollector") then i else S.laid_in(i)
	if asked == nil then
		return in_game(i) and not (is_a(rec[root].class, "LayerCollector") and get(root, rec[root], "Enabled") == false)
	end
	return root == asked
end
-- Where `i` stands on its screen, for the order in which things are told: its number among its kind, from the top down.
function S.way_down(i): { number }
	local way = {}
	local at = i
	while at ~= nil and rec[at].parent ~= nil do
		table.insert(way, 1, table.find(rec[rec[at].parent].kids, at) or 0)
		at = rec[at].parent
	end
	return way
end
-- Once a frame: what lies elsewhere on the screen than it did tells whoever listens, from the outside in
-- (r-engine's `ui_signals`, from Studio's play mode). A question tells of all sizes on the screen that it asks about, and of
-- how a text lies in its room only for the text that is asked (0.753, 2026-12-30, `tests/cases/test-apart.rivet`).
function S.tell_moved(side, only: any, text: any)
	local moved = {}
	local was_telling = S.telling
	S.telling = true
	for s, w in side.watched or {} do
		if w[4] ~= stir and S.lays(w[1], only) and (only == nil or not S.IN_TEXT[w[2]] or w[1] == text) then
			local now = get(w[1], rec[w[1]], w[2])
			w[4] = stir
			if now ~= w[3] then
				w[3] = now
				if #s["\0list"] > 0 then
					table.insert(moved, { i = w[1], key = w[2], s = s })
				end
			end
		end
	end
	for i, was in side.watched_all or {} do
		local s = rec[i].signals.Changed
		if was.stir ~= stir and S.lays(i, only) then
			local later = only ~= nil and i ~= text and was.TextBounds ~= nil
			was.stir = if later then was.stir else stir
			for _, key in S.LAID_ORDER do
				if was[key] ~= nil and not (later and S.IN_TEXT[key]) then
					local now = get(i, rec[i], key)
					if now ~= was[key] then
						was[key] = now
						if #s["\0list"] > 0 then
							table.insert(moved, { i = i, key = key, s = s, all = true })
						end
					end
				end
			end
		end
	end
	for _, held in side.held or {} do
		local r = rec[held]
		for _, s in { r.signals.Changed or false, r.prop_signals.CanvasPosition or false } :: { any } do
			if s and #s["\0list"] > 0 then
				table.insert(moved, { i = held, key = "CanvasPosition", s = s, all = s == r.signals.Changed })
			end
		end
	end
	side.held = nil
	S.telling = was_telling
	if #moved > 1 then
		for _, m in moved do
			m.way = S.way_down(m.i)
			m.at = table.find(S.LAID_ORDER, m.key)
		end
		table.sort(moved, function(a, b)
			for k = 1, math.min(#a.way, #b.way) do
				if a.way[k] ~= b.way[k] then
					return a.way[k] < b.way[k]
				end
			end
			if #a.way ~= #b.way then
				return #a.way < #b.way
			elseif a.at ~= b.at then
				return a.at < b.at
			end
			return a.all == true and b.all ~= true
		end)
	end
	for _, m in moved do
		if m.all then
			m.s["\0fire"](m.key)
		else
			m.s["\0fire"]()
		end
	end
end
S.LAID_ORDER = {
	"AbsolutePosition", "AbsoluteSize", "AbsoluteRotation", "CanvasPosition", "AbsoluteContentSize", "AbsoluteCellSize", "AbsoluteCellCount",
	"AbsoluteCanvasSize", "AbsoluteWindowSize", "TextBounds", "TextFits",
}
-- `Changed` tells it too.
function S.watch_laid(i, r)
	local all = r.side.watched_all or {}
	r.side.watched_all = all
	if all[i] == nil then
		all[i] = {}
		for _, key in S.LAID_ORDER do
			if LAID[key] and r.class.kind[key] == "p" then
				all[i][key] = S.was_laid(i, r, key)
			end
		end
	end
end
-- A tag ends at a zero in it.
local function whole_tag(tag: string): string
	return if string.find(tag, "\0", 1, true) then string.match(tag, "^[^%z]*") else tag
end
function methods.AddTag(i, tag: string)
	add_tag(i, whole_tag(tag))
end
function methods.RemoveTag(i, tag: string)
	remove_tag(i, whole_tag(tag))
end
function methods.HasTag(i, tag: string)
	return rec[i].tags[whole_tag(tag)] == true
end
function methods.GetTags(i)
	local out = {}
	for tag in rec[i].tags do
		table.insert(out, tag)
	end
	table.sort(out)
	return out
end
function methods.GetPivot(i)
	local r = rec[i]
	if is_a(r.class, "BasePart") then
		return get(i, r, "CFrame") * get(i, r, "PivotOffset")
	end
	local primary = r.props.PrimaryPart
	if primary ~= nil and primary ~= NIL then
		return primary.CFrame * primary.PivotOffset
	end
	-- Without one it is the middle of its parts until something moves the model (`worked.luau`, `box`), and from then on
	-- where that put it.
	return get(i, r, "WorldPivot")
end
-- Each model inside goes with it, from where its pivot is now, and has a `WorldPivot` of its own from then on. `went`
-- gives where to (`tests/standin/pivots.luau`).
function S.pivots_go(i, went: (any) -> any)
	local all = {}
	each_below(i, function(d)
		if rec[d].class.is.Model then
			table.insert(all, { d, went(methods.GetPivot(d)) })
		end
	end)
	for _, m in all do
		set(m[1], rec[m[1]], "WorldPivot", m[2])
	end
end
-- Every part below goes too, and tells only of its `CFrame`, not of its `Position` and the rest.
function S.go_below(i, went: (any, any) -> any, firsts: boolean?)
	local parts = {}
	each_below(i, function(d)
		if rec[d].class.is.BasePart then
			table.insert(parts, d)
		end
	end)
	for _, d in if rec[i].side == server then S.together.led(parts, firsts) else parts do
		local dr = rec[d]
		if dr.named ~= nil then
			S.together.place(d)
		end
		local at = went(d, dr)
		S.with_others = true
		set(d, dr, "CFrame", at)
		S.with_others = false
	end
end
function methods.PivotTo(i, to)
	local r = rec[i]
	if roblox_typeof(to) ~= "CFrame" then
		types.cast("CoordinateFrame", to, 1)
	end
	if is_a(r.class, "BasePart") then
		-- What is inside a part goes with it here, and not when its `CFrame` is set.
		local back = if next(r.kids) ~= nil then inverse(methods.GetPivot(i)) else nil
		if back ~= nil then
			S.pivots_go(i, function(at)
				return to * (back * at)
			end)
			S.go_below(i, function(_, dr)
				return to * (back * (dr.props.CFrame or CFrame.identity))
			end)
		end
		set(i, r, "CFrame", to * inverse(get(i, r, "PivotOffset")))
		return
	end
	-- One that can't be straightened leaves none of its parts a place, and they go where such parts go.
	to = if frames.bent(to) > 1.05e-5 then frames.Orthonormalize(to) else to
	-- Each part keeps its place relative to the pivot, to the last digit of one move (`tests/standin/bent.luau`). First from
	-- the pivot, then to where it goes: far out the other way round loses thousandths.
	local back = inverse(methods.GetPivot(i))
	local primary = r.props.PrimaryPart
	S.pivots_go(i, function(at)
		return to * (back * at)
	end)
	S.go_below(i, function(d, dr)
		if d == primary and (dr.props.PivotOffset or CFrame.identity) == CFrame.identity then
			return to -- it is the pivot, also where it was bent a little
		end
		return to * (back * (dr.props.CFrame or CFrame.identity))
	end)
	set(i, r, "WorldPivot", to)
	if primary ~= nil and primary ~= NIL and rec[primary].named ~= nil then
		S.together.place(primary)
	end
end
function methods.BulkMoveTo(_, parts: { any }, places: { any }, mode: any)
	-- Counted as Luau counts them, so with a hole in a list that was written out.
	local many, count = #parts, #places
	if many ~= count then
		fail(`Length of part list ({many}) and length of CFrame list ({count}) do not match.`)
	end
	for k = 1, many do
		local p, at = parts[k], places[k]
		if p == nil then
			continue
		elseif not rec[p].class.is.BasePart then
			fail(`Can only call BulkMoveTo on BaseParts, partList[{k}] is a {rec[p].class.name}.`)
		elseif getmetatable(at) ~= CF and roblox_typeof(at) ~= "CFrame" then
			fail(`CFrame list must only contain CFrames, cframeList[{k}] is a {types.kind(at)}.`)
		end
	end
	for k = 1, many do
		if parts[k] ~= nil then
			local p = parts[k]
			if not S.placed(p, rec[p], "CFrame", places[k]) then
				S.with_others = mode == S.Enum.BulkMoveMode.FireCFrameChanged
				S.together.bulk = true
				set(p, rec[p], "CFrame", places[k])
				S.with_others, S.together.bulk = nil, nil
			end
		end
	end
end
-- Whether a property is otherwise than in one that was just made, and back to that (`tests/standin/reset.luau`).
local just_made = {}
-- Nothing in these is put back, the world itself among them. What may be read only is no matter then.
local NOT_PUT_BACK = " DataModel AnimationClipProvider AssetService BrowserService ClusterPacketCache CollectionService ConfigureServerService "
	.. "ContentProvider ContextActionService CookiesService Debris GuiService GuidRegistryService JointsService KeyboardService "
	.. "KeyframeSequenceProvider NotificationService PermissionsService PhysicsService Players RunService ScriptService Selection "
	.. "SpawnerService StarterGui StarterPack Stats TeleportService TextService TouchInputService TweenService Workspace "
local function as_made(i, key: string, put_back: boolean): any
	local c = rec[i].class
	local says = if put_back then "ResetPropertyToDefault" else "IsPropertyModified"
	local its_own = key == "Name" or key == "Parent"
	if not its_own and c.kind[key] ~= "p" then
		if c.others[key] then
			gap(`can't say what \`{c.name}.{key}\` is at first`)
		end
		fail(`Invalid argument to {says}(): Class {c.name} has no property named \`{key}\``)
	end
	local fixed = not its_own and S.values.rule(c, key).fixed
	local right = if fixed then S.values.lacks(c, key) else nil
	if put_back and right ~= nil then
		fail(`The current thread cannot call {says}() on {c.name}.{key} (lacking capability {right})`)
	elseif put_back and string.find(NOT_PUT_BACK, ` {c.name} `, 1, true) then
		fail(`{says}() cannot be used on {c.name} instances`)
	elseif fixed and right == nil then
		fail(`Invalid argument to {says}(): {c.name}.{key} is read-only`)
	end
	if just_made[c.name] == nil then
		if not S.can_make(c.name) then
			gap(`can't say what a {c.name} is like at first`)
		end
		just_made[c.name] = make(c.name)
	end
	return get(just_made[c.name], rec[just_made[c.name]], key)
end
function methods.IsPropertyModified(i, key: string): boolean
	return as_made(i, key, false) ~= get(i, rec[i], key)
end
function methods.ResetPropertyToDefault(i, key: string)
	set(i, rec[i], key, as_made(i, key, true))
end
-- A model made larger or smaller about its pivot: its parts, what hangs on them, and the joints between them
-- (Roblox 0.751, 2026-12-26: `tests/standin/calls.luau`).
function methods.GetScale(i): number
	return f32(rec[i].props.Scale or 1)
end
function methods.ScaleTo(i, to: number)
	if to ~= to or to == math.huge then
		return
	elseif to <= 0 then
		fail("Only positive non-zero scale values are allowed.")
	end
	local r = rec[i]
	local by, at = to / methods.GetScale(i), methods.GetPivot(i)
	S.pivots_go(i, function(pivot)
		return pivot.Rotation + at.Position + (pivot.Position - at.Position) * by
	end)
	local within = {}
	each_below(i, function(d)
		within[d] = rec[d].class.is.BasePart or nil
	end)
	if by ~= 1 then
		S.go_below(i, function(_, dr)
			local cf = dr.props.CFrame or CFrame.identity
			return cf.Rotation + at.Position + (cf.Position - at.Position) * by
		end, true)
	end
	S.scaling = true
	each_below(i, function(d)
		local dr = rec[d]
		local much: number? = by
		if dr.class.is.Model then
			dr.props.Scale = methods.GetScale(d) * by
		elseif dr.class.is.JointInstance or dr.class.is.WeldConstraint then
			much = S.together.grows(d, dr, within, i, to, by)
			if much == nil then
				return
			end
		end
		S.scale(d, dr, much)
	end)
	S.scaling = nil
	for d in if by == 1 or r.side ~= server then {} else within do
		if rec[d].named ~= nil then
			S.together.place(d)
		end
	end
	r.props.Scale = to
end
methods.SetPrimaryPartCFrame = methods.PivotTo
function methods.GetPrimaryPartCFrame(i)
	return methods.GetPivot(i)
end
-- Nothing, while a ForceField lies in the root part or in anything around it but the world itself.
function methods.TakeDamage(i, amount: number)
	local r = rec[i]
	local at = get(i, r, "RootPart")
	while at ~= nil and rec[at].class.name ~= "Workspace" do
		for _, k in rec[at].kids do
			if rec[k].class.name == "ForceField" then
				return
			end
		end
		at = rec[at].parent
	end
	set(i, r, "Health", get(i, r, "Health") - amount, true)
end
-- Who simulates a loose part's physics: the server (nil) unless a game
-- hands it to a player. Roblox refuses an anchored part, and one outside
-- the Workspace.
local function owned_part(i)
	local r = rec[i]
	if r.props.Anchored == true then
		fail("Network Ownership API cannot be called on Anchored parts or parts welded to Anchored parts.")
	end
	local p = i
	while p ~= nil and rec[p].class.name ~= "Workspace" do
		p = rec[p].parent
	end
	if p == nil then
		fail("Can only call Network Ownership API on a part that is descendent of Workspace")
	end
	return r
end
-- As `AssemblyLinearVelocity`, of an anchored part: what a game gives it.
function methods.GetVelocityAtPosition(i, at: vector): vector
	if rec[i].side == server then
		return S.together.speed_at(i, at)
	end
	return get(i, rec[i], "AssemblyLinearVelocity")
end
function methods.SetNetworkOwner(i, player)
	owned_part(i).owner = player
end
function methods.GetNetworkOwner(i)
	return owned_part(i).owner
end
-- A humanoid told to walk: only Roblox's physics walks it, and a Luau execution task runs none, so there it goes nowhere either;
-- it only takes the direction, made one long, or the point, and the direction only while it is in the game (0.753,
-- `tests/standin/move.luau`). A thumbstick held halfway walks a player slower, so on a player's side a shorter direction is a gap.
function methods.Move(i, direction, relative: boolean?)
	if rec[i].bare ~= nil and rec[i].side == server then
		gap("can't walk a test player's body: move it with `PivotTo`")
	end
	if rec[i].class.name == "Player" then
		local body = get(i, rec[i], "Character")
		i = body and methods.FindFirstChildOfClass(body, "Humanoid")
		if not i then
			return
		end
	end
	local r = rec[i]
	if not in_game(i) then
		return
	end
	if relative then
		local camera = rec[r.side.services.Workspace].props.CurrentCamera
		local look = if camera ~= nil and camera ~= NIL then get(camera, rec[camera], "CFrame").LookVector else vector.create(0, 0, -1)
		look = unit(vector.create(look.x, 0, look.z))
		direction = vector.create(-look.z * direction.x - look.x * direction.z, direction.y, look.x * direction.x - look.z * direction.z)
	end
	local long = vector.magnitude(direction)
	r.unsure_move = if r.side ~= server and long < 0.999 and long > 0 then true else nil
	if long > 1 then
		direction = unit(direction)
	end
	set(i, r, "MoveDirection", if long == 0 or long ~= long or long == math.huge then vector.zero else unit(direction))
end
function methods.MoveTo(i, at, part)
	local r = rec[i]
	if r.bare ~= nil then
		gap("can't walk a test player's body: move it with `PivotTo`")
	end
	-- Beside a part, the point is seen from it.
	set(i, r, "WalkToPoint", if part ~= nil then get(part, rec[part], "CFrame"):PointToObjectSpace(at) else at)
	set(i, r, "WalkToPart", part)
end
-- Which states a humanoid may enter: every one until a game turns it off.
-- The stand-in moves no humanoid between states, so only the asking shows it.
function methods.SetStateEnabled(i, state, enabled: boolean)
	state = types.cast("HumanoidStateType", state, 1)
	if state.Name == "None" then
		S.told_error("Invalid state passed to SetStateEnabled.")
		return
	end
	local r = rec[i]
	fire(i, "StateEnabledChanged", state, enabled) -- also when it was so already (0.753, `tests/standin/states.luau`)
	r.disabled = r.disabled or {}
	r.disabled[state] = if enabled then nil else true
end
function methods.GetStateEnabled(i, state)
	state = types.cast("HumanoidStateType", state, 1)
	if state.Name == "None" then
		S.told_error("Invalid state passed to GetStateEnabled.")
	end
	local d = rec[i].disabled
	return not (d and d[state])
end
-- A sound plays to its end, as on a running server (Roblox 0.751,
-- 2026-12-25): from where a script last set it, only while it is in the
-- world and has a file, faster by its `PlaybackSpeed`. At its end it is at 0
-- and fires `Ended`, which `Stop` doesn't; a looped one goes on. Setting
-- `Playing` fires nothing, nor does one without a parent. In a Luau execution task none moves.
class_methods.Sound = {
	Play = function(i)
		local r = rec[i]
		r.props.TimePosition = r.begins or 0
		if r.parent ~= nil and not get(i, r, "Playing") then
			fire(i, "Played", get(i, r, "SoundId"))
		end
		set(i, r, "Playing", true)
	end,
	Stop = function(i)
		local r = rec[i]
		if not get(i, r, "Playing") then
			return -- a paused one stays where it is
		elseif r.parent ~= nil then
			fire(i, "Stopped", get(i, r, "SoundId"))
		end
		set(i, r, "Playing", false)
		set(i, r, "TimePosition", 0)
		r.begins, r.loops = nil, nil
	end,
	Pause = function(i)
		local r = rec[i]
		if r.parent ~= nil and get(i, r, "Playing") then
			fire(i, "Paused", get(i, r, "SoundId"))
		end
		set(i, r, "Playing", false)
	end,
	Resume = function(i)
		local r = rec[i]
		if r.parent ~= nil and not get(i, r, "Playing") then
			fire(i, "Resumed", get(i, r, "SoundId"))
		end
		set(i, r, "Playing", true)
	end,
}
-- A file is there ten frames after the first sound that needs it came into the game, and for every later one at once
-- (0.753, `tests/standin/loads.luau`: one to eleven frames for Roblox's own files; an upload takes as long as it likes).
S.LOADS = 10
sounds.loading = {}
function S.has_file(r): boolean
	if r.class.name == "AudioPlayer" then
		return r.ready ~= nil and r.ready == r.props.Asset
	end
	local files = r.side.files
	return files ~= nil and files[r.props.SoundId] == true
end
function S.loads(side, id: any)
	if type(id) ~= "string" or id == "" then
		return nil
	end
	local files = side.files or {}
	side.files = files
	if files[id] == nil then
		files[id] = { side = side, id = id, at = frame + S.LOADS }
		table.insert(sounds.loading, files[id])
	end
	return files[id]
end
function S.wants_file(i, r)
	local player = r.class.name == "AudioPlayer"
	local file = S.loads(r.side, r.props[if player then "Asset" else "SoundId"])
	if file == true and player then
		-- An `AudioPlayer` takes a frame for a file that is there, too.
		file = { side = r.side, id = r.props.Asset, at = frame + 1 }
		table.insert(sounds.loading, file)
	end
	if file ~= nil and file ~= true and table.find(file, i) == nil then
		table.insert(file, i)
	end
end
function S.player_loads(i, r)
	r.ready = nil
	if not get(i, r, "AutoLoad") and not r.loaded or get(i, r, "Asset") == "" then
		return
	end
	S.wants_file(i, r)
end
function sounds.come()
	for _, file in table.clone(sounds.loading) do
		if file.at > frame then
			continue
		end
		table.remove(sounds.loading, table.find(sounds.loading, file))
		file.side.files[file.id] = true
		S.inside.on(file.side, function()
			if #file > 0 and string.find(file.id, "^rbxasset://sounds/.") ~= nil and S.sound_long({ class = { name = "Sound" }, props = { SoundId = file.id }, attrs = {} }) == nil then
				S.told_error(`Failed to load sound {file.id}: Temp read failed.`)
			end
			for _, i in ipairs(file) do
				local r = rec[i]
				if not in_game(i) then
					continue
				elseif r.class.name == "AudioPlayer" and r.props.Asset == file.id then
					r.ready = file.id
					changed(i, "IsReady")
					changed(i, "TimeLength")
				elseif r.class.name == "Sound" and r.props.SoundId == file.id then
					sounds.told(i, r, false, true)
					if S.hears_loading(r) and S.sound_long(r) == nil then
						changed(i, "TimeLength")
					end
				end
			end
		end)
	end
end
function S.hears_loading(r): any
	return r.signals.Loaded or r.signals.Changed or r.prop_signals.IsLoaded or r.prop_signals.TimeLength
end
-- Whom it tells that its file is there, or gone.
function sounds.told(i, r, was: boolean, now: boolean)
	if now then
		S.wants_file(i, r)
	end
	if not S.hears_loading(r) then
		return
	elseif was then
		changed(i, "IsLoaded")
	end
	if now and S.has_file(r) and S.sound_long(r) ~= nil then
		changed(i, "IsLoaded")
		changed(i, "TimeLength")
		fire(i, "Loaded", r.props.SoundId)
	end
end
function sounds.begin(i, r)
	if r.sounds == nil then
		r.sounds = true
		table.insert(sounds.playing, i)
	end
end
-- Every one a frame on. How long a file is only Roblox knows: here a second, or what the sound's attribute
-- `TimeLength` says.
function sounds.on()
	local was = current
	for n = #sounds.playing, 1, -1 do
		local r = rec[sounds.playing[n]]
		if not (r.props.Playing or r.props.IsPlaying) or r.locked or r.side.gone or r.side ~= server and r.side.gap ~= nil then
			r.sounds = nil
			table.remove(sounds.playing, n)
		end
	end
	for _, i in table.clone(sounds.playing) do
		local r = rec[i]
		if r.class.name ~= "Sound" then
			sounds.newer(i, r)
			continue
		end
		local id = r.props.SoundId
		if id == nil or id == "" or not in_game(i) then
			continue
		end
		current = r.side
		local long = S.sound_long(r)
		if long == nil or not S.has_file(r) then
			continue -- a file that isn't there plays for ever, and stands still
		elseif S.asking then
			continue -- and so does each one in a Luau execution task, of which a file of questions is one
		end
		local at = (r.props.TimePosition or 0) + FRAME * get(i, r, "PlaybackSpeed")
		if at < long then
			r.props.TimePosition = at
		elseif get(i, r, "Looped") then
			r.loops = (r.loops or 0) + 1
			r.props.TimePosition = at % long
			fire(i, "DidLoop", id, r.loops)
		else
			r.props.TimePosition, r.begins, r.loops = 0, nil, nil
			set(i, r, "Playing", false)
			fire(i, "Ended", id)
		end
	end
	current = was
end
-- The newer ones, an `AudioPlayer` and words read out: the same, in the game's tree wherever that is, and `Stop` leaves
-- them where they are. Words are made at once here, and as long
-- as a `Sound`'s. One that plays before it comes into the tree waits, and `AutoPlay` plays one only as it comes
-- (`tests/standin/heard.luau`).
function sounds.newer(i, r)
	local heard = in_game(i)
	if not r.props.IsPlaying or not heard or get(i, r, if r.class.name == "AudioPlayer" then "Asset" else "Text") == "" then
		return
	end
	if not r.loaded and r.class.name == "AudioPlayer" then
		r.loaded = true
		if not S.has_file(r) and not get(i, r, "AutoLoad") then
			S.player_loads(i, r)
		end
	end
	r.loaded = true
	local long = if r.class.name == "AudioPlayer" then S.sound_long(r) else r.attrs.TimeLength or 1
	if long == nil or r.class.name == "AudioPlayer" and not S.has_file(r) then
		return -- a file that isn't there: it says that it plays, and stands still
	end
	-- One told to begin at a time of the mixer's says that it plays from the call on, and its `TimePosition` moves, though
	-- it is heard only then (r-engine's `docs_audio_player_playback_conflict`, from Studio).
	local now = methods.GetMixerTime()
	if r.stops ~= nil and now >= r.stops then
		r.stops = nil
		S.plays(i, r, false)
		return
	end
	r.starts = nil
	current = r.side
	local first, last = 0, long
	local again = first
	if r.class.name == "AudioPlayer" then
		local part, round = get(i, r, "PlaybackRegion"), get(i, r, "LoopRegion")
		first, last = part.Min, math.min(last, part.Max)
		again = first
		if get(i, r, "Looping") then
			again, last = math.max(first, round.Min), math.min(last, round.Max)
		end
	end
	local at = math.max(get(i, r, "TimePosition"), first) + FRAME * get(i, r, "PlaybackSpeed")
	if at < last then
		r.props.TimePosition = at
	elseif get(i, r, "Looping") and last > again then
		r.props.TimePosition = again + (at - last) % (last - again)
		fire(i, "Looped")
	else
		r.props.TimePosition, r.props.IsPlaying = 0, false
		fire(i, "Changed", "IsPlaying") -- and the signal of `IsPlaying` alone tells nobody, unlike `Stop`'s
		fire(i, "Ended")
	end
end
function S.plays(i, r, now: boolean)
	if (r.props.IsPlaying == true) ~= now then
		r.props.IsPlaying = now
		changed(i, "IsPlaying")
	end
	if now then
		sounds.begin(i, r)
	end
end
S.heard = {}
S.noted = function(i, name: string, at: number?)
	local p = rec[i].props
	at = at or frame * FRAME - 4294967296
	table.insert(S.heard, if name == "Stop" then { i = i, side = current, at = at, stops = true } else {
		i = i, side = current, at = at, asset = tostring(p.Asset or ""),
		region = p.PlaybackRegion or S.NumberRange.new(0, 1), from = p.TimePosition or 0, back = p.LoopRegion and p.LoopRegion.Min or 0, speed = p.PlaybackSpeed or 1, volume = p.Volume or 1, loops = p.Looping == true,
	})
end
class_methods.AudioPlayer, class_methods.AudioTextToSpeech = {}, {
	LoadAsync = function()
		return S.Enum.AssetFetchStatus.Success
	end,
}
for class_name, stops in { AudioPlayer = "Stop", AudioTextToSpeech = "Pause" } do
	for _, name in { "Play", stops } do
		class_methods[class_name][name] = function(i, at: any)
			local r = rec[i]
			if at ~= nil and class_name == "AudioPlayer" then
				if r.side == server then
					fail(`AudioPlayer:{name}(atTime) cannot be used on the server`)
				end
				at = types.number(at)
			else
				at = nil
			end
			if class_name == "AudioPlayer" then
				S.noted(i, name, at)
			end
			if name == "Play" then
				r.starts, r.stops = at, nil
				S.plays(i, r, true)
			elseif at ~= nil then
				r.stops = at
			else
				S.plays(i, r, false)
			end
			if class_name == "AudioPlayer" then
				return at -- one value; the other class gives none. A number for a time, and nobody has asked which
			end
			return
		end
	end
end
-- How loud by the distance, and by the angle: up to 400 points. Anything but a table takes them away.
for _, name in { "AudioEmitter", "AudioListener" } do
	local own = {}
	class_methods[name] = own
	for by, most in { Distance = 3.4028234663852886e38, Angle = 180 } do
		own[`Set{by}Attenuation`] = function(i, curve: any)
			local points, count = {}, 0
			for at, loud in if type(curve) == "table" then curve else {} do
				local x, y = tonumber(at), tonumber(loud)
				if x == nil then
					fail(`{name}:Set{by}Attenuation: numeric key expected.`)
				elseif y == nil then
					fail(`{name}:Set{by}Attenuation: numeric value expected.`)
				end
				points[if x > 0 then math.min(f32(x), most) else 0] = if y > 0 then math.min(f32(y), 1) else 0
				count += 1
			end
			if count > 400 then
				fail(`{name}:Set{by}Attenuation called with too many points`)
			end
			rec[i][by] = points
		end
		own[`Get{by}Attenuation`] = function(i)
			return table.clone(rec[i][by] or {})
		end
	end
end
-- On Roblox it was 2^32 seconds below 0 as a place began (measured 2026-12-24), so a time that starts at 0 is wrong there.
-- It goes on by whole blocks of 1024 samples.
function methods.GetMixerTime(_)
	return frame * FRAME * 48000 // 1024 * 1024 / 48000 - 4294967296
end
-- An animation track a server plays: playing from `Play` until `Stop`,
-- which fires `Stopped` a frame later. Its priority, whether it loops and
-- its length come from the animation's asset, which the stand-in never
-- loads: a read before the game sets them is a gap.
class_methods.Animator = {
	LoadAnimation = function(i, animation)
		if animation ~= nil and rec[animation] == nil then
			fail("Unable to cast value to Object")
		end
		local id = if animation ~= nil and rec[animation].class.name == "Animation" then animation.AnimationId else nil
		if id == nil then
			fail("LoadAnimation requires an Animation object")
		elseif id == "" then
			fail("LoadAnimation requires the asset id to not be empty")
		elseif string.find(id, "^rbxassetid://%D") then
			fail("Invalid animation id '<error:  assetid does not start with a number>': ")
		elseif not string.find(id, "^%a+://") then
			fail("Invalid animation id '<error: unknown AssetId protocol>': ")
		end
		local track = make("AnimationTrack", nil, true)
		local r = rec[track]
		r.props.Name = rec[animation].props.Name
		r.props.Animation = animation
		return track
	end,
}
-- A track (`tests/standin/tracks.luau`). One of its numbers that is no number, or has no end, and nothing plays. `Changed`
-- tells of `IsPlaying` alone.
do
	local function keep(i, r, key: string, v: number)
		S.inside.keep(i, r, key, vector.create(v, 0, 0).x)
	end
	local function odd(...: number): boolean
		for k = 1, select("#", ...) do
			if select(k, ...) * 0 ~= 0 then
				return true
			end
		end
		return false
	end
	class_methods.AnimationTrack = {
		Play = function(i, fade: number?, weight: number?, speed: number?)
			local r = rec[i]
			local w, s = weight or 1, speed or 1
			if not odd(fade or 0, w, s) then
				keep(i, r, "WeightTarget", w)
				keep(i, r, "Speed", s)
				set(i, r, "IsPlaying", true)
			end
		end,
		Stop = function(i)
			local r = rec[i]
			if get(i, r, "IsPlaying") then
				keep(i, r, "WeightTarget", 0)
				fire(i, "Stopped")
				set(i, r, "IsPlaying", false)
			end
		end,
		AdjustSpeed = function(i, speed: number?)
			if not odd(speed or 1) then
				keep(i, rec[i], "Speed", speed or 1)
			end
		end,
		-- One that doesn't play keeps its weight of 0.
		AdjustWeight = function(i, weight: number?, fade: number?)
			local r = rec[i]
			if get(i, r, "IsPlaying") and not odd(weight or 1, fade or 0) then
				keep(i, r, "WeightTarget", weight or 1)
			end
		end,
	}
end
-- A ray: the nearest part it meets, as Roblox's `WorldRoot:Raycast` finds
-- it. A part counts when it collides or can be queried (Roblox lets
-- `CanQuery` be false only where `CanCollide` is: a part that collides is met
-- either way, checked on 0.751), passes the filter (`ExcludeInstances` first,
-- then `IncludeInstances`, then `FilterDescendantsInstances`) and, with
-- `RespectCanCollide`, collides. A ray meets a part only past its start and
-- short of its end: one that starts inside a part or on its face passes
-- through it, and one that ends on a face misses it, while one that starts the
-- least bit outside meets it at once (probe.luau, checked on 0.751). A Block is
-- its box, a Ball its sphere and a Cylinder a true one along its X, as thick as
-- the smaller of its Y and Z; a ray that meets the box of any other shape is a
-- gap, and so is one that comes near what a game laid of `Terrain`. A ball and a box let along a line, `Spherecast` and
-- `Blockcast`, go by the same rules.
local RaycastResult
do
	local m
	RaycastResult, m = record_type("RaycastResult", { "Instance", "Position", "Normal", "Distance", "Material" })
	m.__tostring = function(r)
		local function shown(v: vector): string
			return `{types.long(v.x)}, {types.long(v.y)}, {types.long(v.z)}`
		end
		return `RaycastResult\{{r.Instance.Name} @ {shown(r.Position)}; normal = {shown(r.Normal)}; material = {r.Material.Name}}`
	end
end
local ray = {}
function ray.box(o: vector, d: vector, half: vector): (number?, vector)
	local near, far, normal = -math.huge, math.huge, vector.zero
	for axis = 1, 3 do
		local oa = if axis == 1 then o.x elseif axis == 2 then o.y else o.z
		local da = if axis == 1 then d.x elseif axis == 2 then d.y else d.z
		local h = if axis == 1 then half.x elseif axis == 2 then half.y else half.z
		if math.abs(da) < 1e-12 then
			if oa < -h or oa > h then
				return nil, vector.zero
			end
		else
			local t1, t2 = (-h - oa) / da, (h - oa) / da
			local n = -math.sign(da)
			if t1 > t2 then
				t1, t2 = t2, t1
			end
			if t1 > near then
				near = t1
				normal = vector.create(if axis == 1 then n else 0, if axis == 2 then n else 0, if axis == 3 then n else 0)
			end
			far = math.min(far, t2)
			if near > far then
				return nil, vector.zero
			end
		end
	end
	if near <= 0 or near >= 1 then
		return nil, vector.zero
	end
	return near, normal
end
function ray.ball(o: vector, d: vector, r: number): (number?, vector)
	local a = vector.dot(d, d)
	local b = 2 * vector.dot(o, d)
	local c = vector.dot(o, o) - r * r
	local q = b * b - 4 * a * c
	if c <= 0 or q < 0 then
		return nil, vector.zero
	end
	local t = (-b - math.sqrt(q)) / (2 * a)
	if t <= 0 or t >= 1 then
		return nil, vector.zero
	end
	return t, vector.normalize(o + d * t)
end
-- A cylinder lies along X. Along its side a ray must come nearer than the side
-- itself, on an end's rim it is met, and where a ray meets end and side at
-- once, the way out lies between both (1,229 rays at 1,201 cylinders on 0.751).
function ray.cylinder(o: vector, d: vector, half: number, r: number): (number?, vector)
	local near, far, normal = -math.huge, math.huge, vector.zero
	if math.abs(d.x) < 1e-12 then
		if math.abs(o.x) > half then
			return nil, vector.zero
		end
	else
		local t1, t2 = (-half - o.x) / d.x, (half - o.x) / d.x
		near, far = math.min(t1, t2), math.max(t1, t2)
		normal = vector.create(-math.sign(d.x), 0, 0)
	end
	local a = d.y * d.y + d.z * d.z
	local c = o.y * o.y + o.z * o.z - r * r
	if a < 1e-12 then
		if c > 0 then
			return nil, vector.zero
		end
	else
		local b = o.y * d.y + o.z * d.z
		local q = b * b - a * c
		if q <= 0 then
			return nil, vector.zero
		end
		local root = math.sqrt(q)
		local t = (-b - root) / a
		local out = vector.create(0, (o.y + d.y * t) / r, (o.z + d.z * t) / r)
		if math.abs(t - near) < 1e-6 then
			normal = vector.normalize(normal + out)
		elseif t > near then
			near, normal = t, out
		end
		far = math.min(far, (-b + root) / a)
	end
	if near > far or near <= 0 or near >= 1 then
		return nil, vector.zero
	end
	return near, normal
end
-- The first part a cast meets: `test` gives how far along it is, from 0 to 1,
-- the way out of the part and where they touch, for a part's place, size and
-- shape. `reach` is how far from its line the cast can touch. Only a ray
-- (`reach` 0) knows a cylinder.
-- How big a part of this size is for what looks for it: no side counts as less than 0.05 (0.753, `tests/standin/thin.luau`).
function S.felt(size: vector): vector
	return vector.max(size, vector.one * 0.05)
end
local function first_met(world, origin: vector, direction: vector, reach: number, params, test, box)
	-- A world that isn't in the game has nothing in it for a cast.
	if not in_game(world) then
		return nil
	end
	local far = vector.max(vector.abs(origin), vector.abs(origin + direction))
	if math.max(far.x, far.y, far.z) > 1.6e7 then
		gap("can't say what a cast meets more than 16 million studs from the middle: Roblox finds some things there and others not")
	end
	params = if params ~= nil then rawget(params, "\0kept") else nil
	local filter = if params then params.FilterDescendantsInstances else {}
	local include = params ~= nil and params.FilterType == Enum.RaycastFilterType.Include
	local respect = params ~= nil and params.RespectCanCollide == true
	local group = if params then params.CollisionGroup else "Default"
	-- Each list as a set, so that one look at each thing above a part says whether it is in it.
	local function set_of(list)
		local out = {}
		for _, f in list do
			out[f] = true
		end
		return out
	end
	local listed = set_of(filter)
	local exclude = if params and params.ExcludeInstances ~= nil then set_of(params.ExcludeInstances) else nil
	local only = if params and params.IncludeInstances ~= nil then set_of(params.IncludeInstances) else nil
	local function skipped(i)
		-- Of the two lists, the one that names the nearest thing above counts.
		local out, there = nil, false
		local p = i
		while p ~= nil do
			if listed[p] then
				there = true
			end
			if out == nil then
				if exclude ~= nil and exclude[p] then
					out = true
				elseif only ~= nil and only[p] then
					out = false
				end
			end
			p = rec[p].parent
		end
		if out == nil then
			out = only ~= nil
		end
		return out or there ~= include
	end
	if params ~= nil and params.BruteForceAllSlow then
		gap("can't cast with `BruteForceAllSlow`, which meets parts that no other ray meets")
	elseif params ~= nil and params.Margin ~= 0 then
		gap("can't cast with a `Margin`, which makes what it casts thicker")
	end
	local best, best_t, best_n, best_p = nil, math.huge, vector.zero, nil
	local long = vector.dot(direction, direction)
	local function meet(i)
		local r = rec[i]
		-- An anchored part whose middle is further from the line than half
		-- its size corner to corner can't be met.
		local props = r.props
		local c, s = props.CFrame, props.Size
		if c ~= nil and s ~= nil and (props.Anchored == true or r.stands) then
			local to = c.Position - origin
			local off = to - direction * (if long > 0 then math.clamp(vector.dot(to, direction) / long, 0, 1) else 0)
			local near = vector.magnitude(s) * 0.5001 + 0.05 + reach
			if vector.dot(off, off) > near * near + 0.01 then
				return
			end
		end
		local collides = get(i, r, "CanCollide")
		if (not collides and not get(i, r, "CanQuery")) or (respect and not collides) or skipped(i) then
			return
		end
		if not S.groups_meet(group, get(i, r, "CollisionGroup")) then
			return
		end
		-- These are Parts too, with a Shape of their own.
		local named = r.class.name
		local part = named == "Part" or named == "SpawnLocation" or named == "Seat"
		local shape = if part then get(i, r, "Shape") else nil
		local t, n, p = test(where_part(i, r, "CFrame"), S.felt(get(i, r, "Size")), shape)
		if t ~= nil and S.random_fires == nil then
			-- Random play takes any other shape for its box.
			local round = shape == Enum.PartType.Ball or shape == Enum.PartType.Cylinder and reach == 0
			if shape ~= nil and shape ~= Enum.PartType.Block and not round then
				gap(`can't cast at a part of shape {shape.Name}`)
			elseif not part and named ~= "VehicleSeat" then
				gap(`can't cast at a {named}`)
			end
		end
		-- Of two met at once, the first in the tree.
		if t ~= nil and (t < best_t or t == best_t and S.near.before(i, best)) then
			best, best_t, best_n, best_p = i, t, n, p
		end
	end
	if S.grid.on then
		if current == server then
			S.together.take_up()
		end
		S.grid.flush(world)
	end
	for _, i in S.near.along(world, origin, direction, reach) do
		meet(i)
	end
	local material
	if rec[world].class.name == "Workspace" then
		-- The server's ground is every player's too, and a player's side may lay its own over it.
		local ground = rec[world].props.Terrain
		if S.groups_meet(group, get(ground, rec[ground], "CollisionGroup")) and not skipped(ground) then
			local grounds = { ground, if rec[world].side ~= server then rec[server.services.Workspace].props.Terrain else nil }
			local t, n, p, of = S.meets_ground(grounds, origin, direction, reach, best_t, params ~= nil and params.IgnoreWater == true, box)
			if t ~= nil then
				best, best_t, best_n, best_p, material = ground, t, n, p, of
			end
		end
	end
	if best == nil then
		return nil
	end
	local place = best_p or origin + direction * best_t
	return RaycastResult.new(
		best,
		place,
		best_n,
		-- A single, as everything that Roblox measures: for a ray how far the place is that it gives, for a shape its way.
		f32(if box == nil and best_p == nil then vector.magnitude(place - origin) else vector.magnitude(direction) * best_t),
		material or get(best, rec[best], "Material")
	)
end
-- A ball let along a line, against a box: goes on until what is between them, along the way out of the box, is nothing. One
-- that starts in the box passes through it. In 32-bit floats and in parts of the whole way, so that it ends where Roblox's
-- does, whose way out is that of the step before the last: a ball of 0.5 that brushes a face from the side meets it, with
-- the normal -0.000342, 1, 0.
local function sphere_box(o: vector, d: vector, r: number, half: vector): (number?, vector, vector)
	local gone, normal = 0, nil
	r = f32(r)
	for _ = 1, 200 do
		local at = o + d * gone
		local near = vector.clamp(at, -half, half)
		local off = at - near
		local long = f32(math.sqrt(vector.dot(off, off)))
		local out = if long > 0 then off / long else vector.zero
		local apart = f32(vector.dot(out, off) - r)
		if apart <= 0 then
			if normal == nil then
				break
			end
			return gone, normal, near
		end
		local comes = vector.dot(out, d)
		if comes >= 0 then
			break -- not coming nearer
		end
		local on = f32(gone - f32(apart / comes))
		if on >= 1 then
			break
		elseif on == gone then
			return gone, out, near -- as near as these numbers get
		end
		gone, normal = on, out
	end
	return nil, vector.zero, vector.zero
end
local function sides(at): { vector }
	return { turn(at, vector.create(1, 0, 0)), turn(at, vector.create(0, 1, 0)), turn(at, vector.create(0, 0, 1)) }
end
-- A way or a place by how far it goes along each of three sides.
local function onto(axes: { vector }, v: vector): vector
	return vector.create(vector.dot(axes[1], v), vector.dot(axes[2], v), vector.dot(axes[3], v))
end
local function reach_of(axes: { vector }, half: vector, way: vector): number
	return half.x * math.abs(vector.dot(axes[1], way)) + half.y * math.abs(vector.dot(axes[2], way)) + half.z * math.abs(vector.dot(axes[3], way))
end
-- A box let along a line, growing by `grows` of its size on the way, against
-- another: on each of 15 ways, from when to when they overlap. The way that
-- comes last says when they touch.
--
-- Where they touch is one place, also where two faces lie on each other, and Roblox finds it by looking for the place of
-- the two that lies nearest: `touching`. It goes from corner to corner of all differences between the two boxes (Gilbert,
-- Johnson and Keerthi's way), in the frame of the box that is met, and lets the moving one go on whenever a way is found
-- on which they are apart. The three corners that it ends with are mixed to the place. It begins with the way of the cast,
-- turned back for the moving box's corner, where the sign of a zero counts: at a cast straight down that alone says which
-- corner is first (`tests/standin/boxes.luau`, where all 54 places that Roblox gave come out the same).
local function corner_of(half: vector, way: vector): vector
	local function side(room: number, x: number): number
		return if x < 0 or x == 0 and 1 / x < 0 then -room else room
	end
	return vector.create(side(half.x, way.x), side(half.y, way.y), side(half.z, way.z))
end
-- How much of each corner makes the place nearest to the middle, over one, two or three of them. The first of equal ones.
local function nearest_mix(all: { { vector } }): ({ { vector } }, { number }, vector)
	local best, kept, parts, place = math.huge, {}, {}, vector.zero
	local function try(of: { { vector } }, much: { number })
		local x, y, z = 0, 0, 0
		for n, one in of do
			x += one[1].x * much[n]
			y += one[1].y * much[n]
			z += one[1].z * much[n]
		end
		local far = x * x + y * y + z * z
		if far < best - 1e-9 then
			best, kept, parts, place = far, of, much, vector.create(x, y, z)
		end
	end
	local function edge(p: { vector }, q: { vector })
		local e = q[1] - p[1]
		local t = -vector.dot(p[1], e) / vector.dot(e, e)
		if t > -1e-9 and t < 1 + 1e-9 then
			try({ p, q }, { 1 - t, t })
		end
	end
	-- Of equal ones the first counts, so the order does: a box let straight down on one of its own size meets it in a corner,
	-- or in the middle.
	local function face(p: { vector }, q: { vector }?, r: { vector }?)
		try({ p }, { 1 })
		if q ~= nil then
			try({ q }, { 1 })
			edge(p, q)
		end
		if q ~= nil and r ~= nil then
			try({ r }, { 1 })
			edge(p, r)
			edge(q, r)
			local e, g = q[1] - p[1], r[1] - p[1]
			local ee, eg, gg = vector.dot(e, e), vector.dot(e, g), vector.dot(g, g)
			local pe, pg = -vector.dot(p[1], e), -vector.dot(p[1], g)
			local whole = ee * gg - eg * eg
			if whole > 1e-9 * ee * gg then
				local s, t = (gg * pe - eg * pg) / whole, (ee * pg - eg * pe) / whole
				if s > -1e-9 and t > -1e-9 and s + t < 1 + 1e-9 then
					try({ p, q, r }, { 1 - s - t, s, t })
				end
			end
		end
	end
	face(all[1], all[2], all[3])
	if #all == 4 then
		face(all[1], all[3], all[4])
		face(all[1], all[4], all[2])
		face(all[2], all[4], all[3])
	end
	return kept, parts, place
end
local function touching(frame, half: vector, d: vector, at, other: vector, enter: number): vector
	local a, b = sides(frame), sides(at)
	-- The moving box as the other one sees it. Roblox turns both places and then takes one from the other, in 32 bits: far
	-- from the middle of the world that is worth a ten-thousandth of a stud, which it is here too.
	local own = { onto(b, a[1]), onto(b, a[2]), onto(b, a[3]) }
	local middle = onto(b, frame.Position) - onto(b, at.Position)
	local along = onto(b, d)
	local function mine(way: vector): vector
		local c = corner_of(half, onto(own, way))
		return own[1] * c.x + own[2] * c.y + own[3] * c.z + middle
	end
	local corners: { { vector } }, much: { number } = {}, {}
	local v = mine(along) - corner_of(other, vector.zero - along)
	local left = along * enter
	local function move(step: vector)
		middle += step
		left -= step
		for _, one in corners do
			one[1] += step
		end
	end
	local function nearer()
		for _ = 1, 32 do
			if vector.dot(v, v) <= 1e-8 then
				break
			end
			local theirs = corner_of(other, v)
			local w = mine(vector.zero - v) - theirs
			local apart, closes = vector.dot(v, w), vector.dot(v, along)
			if apart > 0 and closes < 0 then
				local step = along * (-apart / closes)
				w += step
				move(step)
			end
			local new = true
			for _, one in corners do
				local far = one[1] - w
				new = new and vector.dot(far, far) > 1e-4
			end
			if new then
				table.insert(corners, { w, theirs })
			end
			corners, much, v = nearest_mix(corners)
		end
	end
	nearer()
	-- One that grows may touch on a way along what it meets, which never brought it nearer.
	if vector.dot(left, left) > 1e-10 then
		move(left)
		v = mine(vector.zero - v) - corner_of(other, v)
		nearer()
	end
	local place = vector.zero
	for n, one in corners do
		place += one[2] * much[n]
	end
	return apply(at, place)
end
local function box_box(frame, half: vector, d: vector, grows: number, at, other: vector): (number?, vector, vector)
	local a, b = sides(frame), sides(at)
	local gap = turn(at, onto(b, frame.Position) - onto(b, at.Position))
	local ways = { a[1], a[2], a[3], b[1], b[2], b[3] }
	for _, p in a do
		for _, q in b do
			local cross = vector.cross(p, q)
			if vector.magnitude(cross) > 1e-4 then
				table.insert(ways, vector.normalize(cross))
			end
		end
	end
	local enter, leave, normal = -math.huge, math.huge, vector.zero
	for _, way in ways do
		local own, room = reach_of(a, half, way), reach_of(b, other, way)
		for _, out in { way, -way } do
			-- Apart while gap + d t > room + own (1 + grows t).
			local over = vector.dot(gap, out) - room - own
			local closes = own * grows - vector.dot(d, out)
			if math.abs(closes) < 1e-12 then
				if over > 0 then
					return nil, vector.zero, vector.zero
				end
			elseif closes > 0 then
				if over / closes > enter + 1e-6 then
					enter, normal = over / closes, out
				end
			else
				leave = math.min(leave, over / closes)
			end
		end
	end
	if enter <= 0 or enter >= 1 or enter > leave then
		return nil, vector.zero, vector.zero
	end
	normal += vector.zero -- no `-0`
	return enter, normal, touching(frame, half * (1 + grows * enter), d, at, other, enter)
end
local function endless(v: vector): boolean
	return math.max(math.abs(v.x), math.abs(v.y), math.abs(v.z)) == math.huge
end
local function finite(v: vector): boolean
	return v == v and not endless(v)
end
-- How far and how wide a cast may be: a longer ray is cut without a word, and anything else is refused.
function ray.within(direction: vector)
	local long = f32(vector.magnitude(direction))
	if endless(direction) then
		fail("Invalid direction. Must contain finite values.")
	end
	if long > 1024 then
		fail(string.format("Attempt to shapecast with distance %f. The maximum distance is 1024.", long))
	end
end
class_methods.WorldRoot = {
	Raycast = function(world, origin: vector, direction: vector, params)
		local long = vector.magnitude(direction)
		if long > 15000 then
			direction *= 15000 / long
		end
		return first_met(world, origin, direction, 0, params, function(at, size: vector, shape)
			local back = inverse(at)
			local o, d = apply(back, origin), turn(back, direction)
			local t, n
			if shape == Enum.PartType.Ball then
				t, n = ray.ball(o, d, math.min(size.x, size.y, size.z) / 2)
			elseif shape == Enum.PartType.Cylinder then
				t, n = ray.cylinder(o, d, size.x / 2, math.min(size.y, size.z) / 2)
			else
				t, n = ray.box(o, d, size / 2)
			end
			return t, if t ~= nil then turn(at, n) else n, nil
		end)
	end,
	Spherecast = function(world, origin: vector, radius: number, direction: vector, params)
		if radius ~= radius or math.abs(radius) == math.huge then
			fail("Invalid Radius. Must contain finite values.")
		elseif radius < 0 then
			fail(string.format("Invalid Radius. Must be greater than or equal to 0, got %f.", f32(radius)))
		elseif radius > 256 then
			fail(string.format("Attempt to spherecast with radius %f. The maximum radius is 256.000000.", f32(radius)))
		end
		ray.within(direction)
		if not finite(origin) then
			fail("Invalid position. Must contain finite values.")
		elseif params ~= nil and params.SizeGradient ~= 0 then
			gap("can't cast a ball with a `SizeGradient`")
		end
		return first_met(world, origin, direction, radius, params, function(at, size: vector, shape)
			local back = inverse(at)
			local o, d = apply(back, origin), turn(back, direction)
			local t, n, p
			if shape == Enum.PartType.Ball then
				local ball = math.min(size.x, size.y, size.z) / 2
				t, n = ray.ball(o, d, ball + radius)
				p = n * ball
			else
				t, n, p = sphere_box(o, d, radius, size / 2)
			end
			if t == nil then
				return nil
			end
			return t, turn(at, n), apply(at, p)
		end)
	end,
	Blockcast = function(world, frame, size: vector, direction: vector, params)
		local most = math.max(size.x, size.y, size.z)
		if not finite(size) then
			fail("Invalid size. Must contain finite values.")
		elseif most > 512 then
			fail(string.format("Attempt to shapecast with side length %f. The maximum side length is 512.000000.", most))
		end
		ray.within(direction)
		for _, n in { frames.GetComponents(frame) } do
			if n ~= n or math.abs(n) == math.huge then
				fail("Invalid CFrame. Must contain finite values.")
			end
		end
		-- A side below zero is no side: the box is flat there, and lies by half of it to the side.
		if math.min(size.x, size.y, size.z) < 0 then
			if params ~= nil and params.SizeGradient ~= 0 then
				gap("can't cast a box with a side below zero and a `SizeGradient`")
			end
			frame += turn(frame, vector.min(size, vector.zero) / 2)
			size = vector.max(size, vector.zero)
		end
		local grows = if params then params.SizeGradient or 0 else 0
		local reach = vector.magnitude(size) / 2 * math.max(1, 1 + grows)
		return first_met(world, frame.Position, direction, reach, params, function(at, other: vector, shape)
			local t, n, p = box_box(frame, size / 2, direction, grows, at, other / 2)
			if t ~= nil and shape == Enum.PartType.Ball and S.random_fires == nil then
				gap("can't cast a box at a ball")
			end
			return t, n, p
		end, { sides(frame), size / 2 * math.max(1, 1 + grows) })
	end,
}
local function nothing() end
-- What only a client sees or hears does nothing on a server.
S.fumes = {}
methods.Emit = function(i, count)
	table.insert(S.fumes, { i = i, side = current, at = frame * FRAME - 4294967296, count = count or 16 })
end
methods.Clear = nothing
methods.Play = nothing
methods.Stop = nothing
methods.Pause = nothing
methods.Resume = nothing

-- Services
-- A name that Roblox has for something else is no service, and no error either. Many services it keeps for itself, each in
-- its own way (`tests/standin/named.luau`, `compiler/roblox/services.txt`).
local function served(i, name: string): any
	local how = data.services[name]
	if name == "nil" then
		return nil
	elseif name == "" or tonumber(name) ~= nil then
		fail(`'{name}' is not a valid Service name`)
	end
	if how == nil and class(name) == nil and string.find(data.others, ` {name} `, 1, true) then
		gap(`doesn't know \`{name}\`, since no file of the game writes that name out`)
	elseif how == "none" or how == nil and class(name) == nil and not string.find(data.words, ` {name} `, 1, true) then
		fail(`'{name}' is not a valid Service name`)
	end
	return if how == nil then rec[i].side.services[name] else nil
end
function methods.GetService(i, name: string)
	name = string.match(name, "^[^%z]*") :: string
	local s = served(i, name)
	local how = data.services[name]
	if s ~= nil then
		return s
	elseif how == "alone" then
		fail(`Invalid parent for Service. {name} cannot be parented to {rec[i].props.Name} .`)
	elseif name == "Player" then
		fail("The current thread cannot create 'Player' (lacking capability WritePlayer)")
	elseif name == "NetworkClient" and rec[i].side == server then
		fail("The current thread cannot create 'NetworkClient' (lacking capability Plugin)")
	elseif name == "AuroraScript" then
		fail("This type can not be instantiated")
	end
	local c = class(name)
	return if how ~= nil or c == nil or not c.service then nil else new_instance_service(name)
end
function methods.FindService(i, name: string)
	name = string.match(name, "^[^%z]*") :: string
	local s = served(i, name)
	if s ~= nil or data.services[name] ~= nil then
		return s
	end
	S.whole_game(i)
	return rec[i].side.services[name]
end

new_instance_service = function(name: string)
	local i = newproxy(true)
	local meta = getmetatable(i)
	for k, v in instance_meta do
		meta[k] = v
	end
	rec[i] = rivet_native.record({
		class = class(name), props = { Name = NAMED[name] or name }, kids = {}, parent = nil, attrs = {},
		tags = {}, signals = {}, prop_signals = {}, attr_signals = {}, locked = true, side = current,
	})
	current.services[name] = i
	local game = current.game
	if game ~= nil then
		rec[i].parent = game
		table.insert(rec[game].kids, i)
	end
	if name == "TextChatService" then
		for _, kid in { "ChatWindowConfiguration", "ChatInputBarConfiguration", "BubbleChatConfiguration", "ChannelTabsConfiguration" } do
			rec[make(kid, i, true)].fixed = true
		end
	elseif name == "GuiService" and class("ScreenshotHud") ~= nil then
		rec[make("ScreenshotHud", i, true)].fixed = true
	elseif name == "Stats" then
		S.with_stats(i)
	end
	return i
end
-- What `Stats` holds on Roblox's server from the start (0.753, `tests/standin/stats.luau`). Which kinds of memory there are,
-- some 800 below `Memory`, changes with Roblox's version, and what a player's machine counts nobody has asked yet.
function S.with_stats(i)
	local function unsure(one)
		rec[one].lacks = setmetatable({}, {
			__index = function()
				return true
			end,
		})
	end
	if rec[i].side ~= server or class("StatsItem") == nil then
		return unsure(i)
	end
	for path, names in string.gmatch("\
		:PerformanceStats|RenderBreakdown|Workspace|Sound|Luau|ChangeHistory|Network;\
		PerformanceStats:Memory|MaxMemory|CPU|MaxCPU|GPU|MaxGPU|Ping|MaxPing|NetworkReceived|MaxNetworkReceived|NetworkSent|MaxNetworkSent;\
		PerformanceStats/Memory:CoreMemory|PlaceMemory|UntrackedMemory|PlaceScriptMemory|CoreScriptMemory;\
		RenderBreakdown:Undefined|Opaque|Transparent|Terrain|Grass|UI|Decal|Cloud|GenericPostProcess|SSAO|DOF|Particles|Sky;\
		Workspace:FPS|Heartbeat|Environment Speed %|World|Contacts|Kernel|File Operations;\
		Workspace/World:Primitives|Joints|Contacts|Non-Anchored Assemblies|Sleeping Assemblies|Sleep Checking Assemblies|Awake Assemblies;\
		Workspace/Contacts:CtctStageCtcts|SteppingCtcts;\
		Workspace/Kernel:Constraints;\
		Workspace/File Operations:Total Load Time|SyncHttpGet Time|XML Load Time|Join All Time;\
		Sound:CPU|ChannelsPlaying|Current|Max|# Sounds|# Unused;\
		Sound/CPU:Dsp|Stream|Geometry|Update;\
		Luau:disabled|threads|AverageGcTime;\
		ChangeHistory:Data Size|Constrained Data Size|Stack Size;\
		Network:Packets Thread;\
		Network/Packets Thread:Rate|Activity|Physics Senders|Send Buffer Health;", "%s*([^:;]*):([^;]+);") do
		local at = i
		for step in string.gmatch(path, "[^/]+") do
			at = methods.FindFirstChild(at, step)
		end
		for name in string.gmatch(names, "[^|]+") do
			local one = make("StatsItem", at, true)
			rec[one].props.Name = name
			if path == "PerformanceStats/Memory" and name ~= "UntrackedMemory" then
				unsure(one)
			end
		end
	end
end

-- The services that are there before anybody asks for one, in Roblox's order, in the place that Rivet makes (asked of
-- 0.753, 2026-12-30). A place that Studio saved has more: DataStoreService, HttpService, ServerStorage. Here one is
-- made when it is first needed, and all of them once somebody looks through `game`.
S.from_start = {}
for name in string.gmatch("Workspace RunService GuiService Stats TimerService SoundService VideoCaptureService LogService \
MicroProfilerService ContentProvider KeyframeSequenceProvider AnimationClipProvider Chat Players \
ScriptContext MarketplaceService PointsService NotificationService ReplicatedFirst HttpRbxApiService \
TweenService MaterialService TextChatService TextService SharedTableRegistry StarterPlayer StarterPack \
StarterGui LocalizationService PolicyService TeleportService JointsService CollectionService PhysicsService \
BadgeService FriendService InsertService GamePassService Debris CookiesService Selection UserInputService \
KeyboardService MouseService VRService ContextActionService ScriptService AssetService TouchInputService \
BrowserService CaptureService SlimContentProvider Packages GuidRegistryService AvatarCreationService \
GenerationService MatchmakingService ConfigureServerService ChangeHistoryService NetworkServer \
ClusterPacketCache ReplicatedStorage Lighting ServerScriptService VoiceChatService PlaceSettings Teams \
FeatureRestrictionManager CommerceService RecommendationService TestService AdService SocialService \
ProximityPromptService AvatarEditorService ScriptProfilerService HeapProfilerService ModerationService \
VideoService PermissionsService", "%w+") do
	table.insert(S.from_start, name)
end
function S.whole_game(i)
	local r = rec[i]
	if r.whole or r.class.name ~= "DataModel" then
		return
	elseif r.side ~= server then
		gap("can't say which services a player's `game` holds")
	end
	r.whole = true
	local first = {}
	for at, name in S.from_start do
		if class(name) ~= nil then
			first[r.side.services[name] or new_instance_service(name)] = at
		else
			r.lacks = r.lacks or {}
			r.lacks[name] = true -- this task was given no word of it (`data` in `standin.rs`)
		end
	end
	local was = table.clone(r.kids)
	table.sort(r.kids, function(a, b)
		return (first[a] or 1000 + table.find(was, a)) < (first[b] or 1000 + table.find(was, b))
	end)
end

local close_handlers = {}
function methods.BindToClose(_, f)
	table.insert(close_handlers, f)
end
function methods.IsLoaded()
	return true
end
function methods.GetMemoryUsageMbForTag()
	return 0
end

-- RunService
function methods.IsServer(i)
	return rec[i].side == server
end
function methods.IsClient(i)
	return rec[i].side ~= server
end
function methods.IsStudio()
	return false
end
function methods.IsRunning(i)
	return rec[i].side ~= server
end
function methods.IsEdit()
	return false
end

-- `TagAdded` and `TagRemoved`: a tag begins with the first in the game that has it and ends with the last. The numbers are kept
-- from when somebody first asks for one of the two.
function S.counts_tags(side)
	if side.tag_counts == nil then
		side.tag_counts = {}
		for tag, holders in side.tags do
			for i in holders do
				if in_game(i) then
					side.tag_counts[tag] = (side.tag_counts[tag] or 0) + 1
				end
			end
		end
	end
end
function S.count_tag(side, tag: string, by: number)
	local was = side.tag_counts[tag] or 0
	side.tag_counts[tag] = if was + by == 0 then nil else was + by
	if was == 0 or was + by == 0 then
		-- Told once the events before it are, behind those that came meanwhile (`tests/standin/tag_order.luau`).
		table.insert(deferred, { coroutine.create(function()
			fire(side.services.CollectionService, if by == 1 then "TagAdded" else "TagRemoved", tag)
		end), table.pack(), side, depth + 1 })
	end
end
-- `Lighting.LightingChanged` tells that the light changed, and with `true` that the sky did (0.753,
-- `tests/standin/light.luau`). Of two skies only the one that came last counts, and so of two atmospheres.
S.LIGHTS = {
	Lighting = {
		Ambient = "light", Brightness = "light", ClockTime = "light", ColorShift_Bottom = "light", ColorShift_Top = "light",
		EnvironmentDiffuseScale = "light", EnvironmentSpecularScale = "light", ExposureCompensation = "light",
		GeographicLatitude = "light", GlobalShadows = "light", OutdoorAmbient = "light",
	},
	Atmosphere = { Color = "light", Decay = "light", Glare = "light", Haze = "light", Parent = "sky" },
	Sky = {
		SkyboxOrientation = "light", Parent = "sky twice", SkyboxBk = "sky twice", SkyboxDn = "sky twice", SkyboxFt = "sky twice",
		SkyboxLf = "sky twice", SkyboxRt = "sky twice", SkyboxUp = "sky twice", SunTextureId = "sky twice", MoonTextureId = "sky twice",
	},
}
function S.lit(i, r, what: string, was: any)
	local name = r.class.name
	local of = S.LIGHTS[name]
	if of == nil then
		return
	end
	local lighting = r.side.services.Lighting
	local last = r.side.heard_light
	local how = of[what] or if name == "Sky" then "sky" else nil
	if name ~= "Lighting" then
		if what == "Parent" and r.parent == lighting then
			last[name] = i
		elseif last[name] ~= i then
			return
		elseif what == "Parent" then
			last[name] = nil
			for _, c in rec[lighting].kids do
				last[name] = if rec[c].class.name == name then c else last[name]
			end
			how = "sky"
		end
	end
	if how ~= nil then
		fire(lighting, "LightingChanged", how ~= "light")
		if how == "sky twice" then
			fire(lighting, "LightingChanged", true)
		end
	end
end
-- CollectionService. The tags of a side hold on to nothing: what was destroyed goes, tagged or not.
add_tag = function(i, tag: string)
	-- One without a letter isn't kept.
	if tag == "" then
		return
	end
	local r = rec[i]
	if r.tags[tag] then
		return
	end
	r.tags[tag] = true
	if touched ~= nil and r.side == server then
		touched(i, r, "#" .. tag)
	end
	local side = r.side
	side.tags[tag] = side.tags[tag] or S.by_instance()
	side.tags[tag][i] = true
	if in_game(i) and side.tag_added[tag] then
		side.tag_added[tag]["\0fire"](i)
	end
	if side.tag_counts ~= nil and in_game(i) then
		S.count_tag(side, tag, 1)
	end
	if side.heard_light ~= nil then
		S.lit(i, r, "a tag")
	end
end
remove_tag = function(i, tag: string)
	local r = rec[i]
	if not r.tags[tag] then
		return
	end
	r.tags[tag] = nil
	if touched ~= nil and r.side == server then
		touched(i, r, "#" .. tag)
	end
	local side = r.side
	side.tags[tag][i] = nil
	if in_game(i) and side.tag_removed[tag] then
		side.tag_removed[tag]["\0fire"](i)
	end
	if side.tag_counts ~= nil and in_game(i) then
		S.count_tag(side, tag, -1)
	end
	if side.heard_light ~= nil then
		S.lit(i, r, "a tag")
	end
	S.tag_left(side, tag)
end
-- A structured line, written with its values filled in, as Roblox's Output
-- and server logs show it: `{{` and `}}` are a brace, `{key}` its value, any
-- text as the key, and a key without a value stays as written.
local function fill_template(template: string, context: { [string]: any }?): string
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
			local v = context and context[string.sub(template, brace + 1, close - 1)]
			table.insert(out, if v == nil then string.sub(template, brace, close) else tostring(v))
			at = close + 1
		else
			table.insert(out, c)
			at = brace + 1
		end
	end
end
-- Base64 as Roblox writes it, and Zstandard without making anything smaller: its blocks hold the bytes as they are,
-- which any reader takes, and what is read here is only what was written here.
local LETTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local BLOCK = 65536
class_methods.EncodingService = {
	Base64Encode = function(_, from: buffer): buffer
		local size = buffer.len(from)
		local into = buffer.create((size + 2) // 3 * 4)
		for i = 0, (size + 2) // 3 - 1 do
			local all = 0
			for k = 0, 2 do
				all = all * 256 + if i * 3 + k < size then buffer.readu8(from, i * 3 + k) else 0
			end
			for k = 0, 3 do
				local letter = string.byte(LETTERS, all // 64 ^ (3 - k) % 64 + 1)
				buffer.writeu8(into, i * 4 + k, if i * 3 + k <= size then letter else 61)
			end
		end
		return into
	end,
	Base64Decode = function(_, from: buffer): buffer
		local text = buffer.tostring(from)
		if #text % 4 ~= 0 or string.find(text, "^[%w+/]*=?=?$") == nil then
			fail("Base64Decode: input is not a base64 string")
		end
		text = string.gsub(text, "=+$", "")
		local value = {}
		for i = 1, 64 do
			value[string.byte(LETTERS, i)] = i - 1
		end
		local into = buffer.create(#text * 3 // 4)
		local held, bits, at = 0, 0, 0
		for i = 1, #text do
			held = held * 64 + value[string.byte(text, i)]
			bits += 6
			if bits >= 8 then
				bits -= 8
				buffer.writeu8(into, at, held // 2 ^ bits)
				held %= 2 ^ bits
				at += 1
			end
		end
		return into
	end,
	CompressBuffer = function(_, from: buffer, _algorithm: any, level: number?): buffer
		if level ~= nil and level > 22 then
			fail("CompressBuffer: unsupported compression level for Zstd")
		end
		local size = buffer.len(from)
		local blocks = math.max(1, math.ceil(size / BLOCK))
		local into = buffer.create(9 + blocks * 3 + size)
		buffer.writeu32(into, 0, 0xFD2FB528)
		buffer.writeu8(into, 4, 0xA0)
		buffer.writeu32(into, 5, size)
		local at = 9
		for i = 0, blocks - 1 do
			local long = math.min(BLOCK, size - i * BLOCK)
			local head = long * 8 + if i == blocks - 1 then 1 else 0
			buffer.writeu16(into, at, head % 65536)
			buffer.writeu8(into, at + 2, head // 65536)
			buffer.copy(into, at + 3, from, i * BLOCK, long)
			at += 3 + long
		end
		return into
	end,
	DecompressBuffer = function(_, from: buffer): buffer
		local into = buffer.create(buffer.readu32(from, 5))
		local at, done = 9, 0
		while at < buffer.len(from) do
			local long = (buffer.readu16(from, at) + buffer.readu8(from, at + 2) * 65536) // 8
			buffer.copy(into, done, from, at + 3, long)
			done += long
			at += 3 + long
		end
		return into
	end,
}
-- Roblox's own things on the screen are a player's. Asked on the server it warns, and nothing is on (`tests/standin/shops.luau`).
class_methods.StarterGui = {
	GetCoreGuiEnabled = function(): boolean
		S.warn("StarterGui:GetCoreGuiEnabled must be called from a local script.")
		return false
	end,
	SetCoreGuiEnabled = function()
		S.warn("StarterGui:SetCoreGuiEnabled must be called from a local script.")
	end,
}
class_methods.LogService = {
	Output = function(_, template: string, context: { [string]: any }?)
		say(fill_template(template, context))
	end,
	Warn = function(_, template: string, context: { [string]: any }?)
		say_warning(fill_template(template, context))
	end,
}
-- What a game counts goes to Roblox's dashboard, which nothing in a game reads.
class_methods.AnalyticsService = {
	LogCustomEvent = function() end,
	LogEconomyEvent = function() end,
	LogFunnelStepEvent = function() end,
	LogOnboardingFunnelStepEvent = function() end,
	LogProgressionEvent = function() end,
}

-- What of a player follows from `StarterPlayer`, until a script sets it.
S.AS_ALL = {
	"AutoJumpEnabled", "CameraMaxZoomDistance", "CameraMinZoomDistance", "CameraMode", "DevCameraOcclusionMode",
	"DevComputerMovementMode", "DevTouchMovementMode", "HealthDisplayDistance", "NameDisplayDistance",
	"DevComputerCameraMode", "DevTouchCameraMode", "DevEnableMouseLock", "CanLoadCharacterAppearance",
}
-- What some are called there.
S.THERE = {
	DevComputerCameraMode = "DevComputerCameraMovementMode", DevTouchCameraMode = "DevTouchCameraMovementMode",
	DevEnableMouseLock = "EnableMouseLockOption", CanLoadCharacterAppearance = "LoadCharacterAppearance",
}
S.PAD_KEYS = " ButtonA ButtonB ButtonBack ButtonCenter ButtonDown ButtonL1 ButtonL2 ButtonL3 ButtonLeft ButtonR1 "
	.. "ButtonR2 ButtonR3 ButtonRight ButtonSelect ButtonStart ButtonUp ButtonX ButtonY DPadDown DPadLeft "
	.. "DPadRight DPadUp Thumbstick1 Thumbstick2 "
class_methods.UserInputService = {
	-- In a story nobody holds a key or writes.
	IsKeyDown = function()
		return false
	end,
	-- The space bar's name is a blank, as a player's Roblox showed it.
	-- The keys whose short name is another (0.753, 2026-12-30, `tests/standin/acted.luau`).
	GetStringForKeyCode = function(_, code, format)
		local short = "Backspace=Bksp Return=Enter Escape=Esc Delete=Del Insert=Ins PageUp=PgUp PageDown=PgDn CapsLock=Caps "
			.. "RightShift=RShift LeftShift=LShift RightControl=RCtrl LeftControl=LCtrl RightAlt=RAlt LeftAlt=LAlt RightMeta=RMeta "
			.. "LeftMeta=LMeta MouseLeftButton=LMB MouseRightButton=RMB MouseMiddleButton=MMB "
		return format ~= nil and format.Name == "Abbreviated" and string.match(short, `%f[%a]{code.Name}=(%a+)`) or code.Name
	end,
	GetImageForKeyCode = function(_, code)
		-- A gamepad's buttons and nothing else, a keyboard's keys neither (asked of 0.753's server, 2026-12-30).
		if string.find(S.PAD_KEYS, ` {code.Name} `, 1, true) == nil then
			return ""
		end
		return `rbxasset://textures/ui/Controls/DefaultController/{code.Name}@2x.png`
	end,
}

-- Where the thing made as the `made`th comes among others that have no order. Random play sets `S.salt` anew each time.
S.salt = 0
function S.mixed(made: number): number
	return made * (2654435761 + 2 * S.salt) % 4294967296
end
class_methods.CollectionService = {
	-- What is nil has no tags, and Roblox says nothing.
	AddTag = function(service, i, tag)
		if i ~= nil then
			add_tag(if i == S.OWN then service else i, tag)
		end
	end,
	RemoveTag = function(service, i, tag)
		if i ~= nil then
			remove_tag(if i == S.OWN then service else i, tag)
		end
	end,
	HasTag = function(service, i, tag)
		return i ~= nil and rec[if i == S.OWN then service else i].tags[tag] == true
	end,
	GetTags = function(service, i)
		return if i ~= nil then methods.GetTags(if i == S.OWN then service else i) else {}
	end,
	-- On Roblox they come in no order: twelve made one after the other were 7 10 5 8 9 6 1 2 3 4 11 12
	-- (`tests/standin/odd.luau`). Here they are mixed too, and in every run alike, so a game that counts on an order
	-- fails its tests.
	GetTagged = function(service, tag: string)
		local out = {}
		for i in rec[service].side.tags[tag] or {} do
			if in_game(i) then
				table.insert(out, i)
			end
		end
		table.sort(out, function(a, b)
			return S.mixed(rec[a].made) < S.mixed(rec[b].made)
		end)
		return out
	end,
	GetInstanceAddedSignal = function(service, tag: string)
		if tag == "" then
			fail("Empty tag string provided to GetInstanceAddedSignal")
		end
		S.asks_tag(rec[service].side, tag)
		return S.seen(tag_signal(rec[service].side.tag_added, tag, "InstanceAdded"))
	end,
	GetInstanceRemovedSignal = function(service, tag: string)
		if tag == "" then
			fail("Empty tag string provided to GetInstanceRemovedSignal")
		end
		S.asks_tag(rec[service].side, tag)
		return S.seen(tag_signal(rec[service].side.tag_removed, tag, "InstanceRemoved"))
	end,
	GetAllTags = function(service)
		local side = rec[service].side
		local out = {}
		-- What was only asked for is there too, but not on a player's side (r-engine's `docs_collection_service`, from Studio).
		local asked = if side == server then side.asked_tags or {} else {}
		for tag in asked do
			table.insert(out, tag)
		end
		for tag in side.tags do
			if S.has_holder(side, tag) and not asked[tag] then
				table.insert(out, tag)
			end
		end
		return out
	end,
}

-- Debris
function methods.AddItem(_, i, seconds: number?)
	if i == nil then
		return
	elseif roblox_typeof(i) ~= "Instance" then
		fail("Unable to cast value to Object")
	end
	-- What nobody can take away stays, without a word (`tests/standin/strays.luau`).
	local r = rec[i]
	if r.top or r.fixed or r.class.service or r.class.name == "Terrain" then
		return
	end
	local s = seconds or 10
	order += 1
	local list = current.thrown or {}
	current.thrown = list
	local due = if s <= 0 then frame elseif s < 1e9 then frame + frames_for(s) else math.huge -- and never after `0 / 0`
	-- `Debris` doesn't hold it: what nobody else holds may be gone by then.
	local named = setmetatable({ due, order, i, if due == math.huge then due else frame * FRAME + s }, { __mode = "v" })
	table.insert(list, rivet_native.own_weak(named))
	-- It holds 1,000: one more, and the oldest goes at once.
	if #list > 1000 then
		local oldest = 1
		for k, d in list do
			if d[2] < list[oldest][2] then
				oldest = k
			end
		end
		local gone = table.remove(list, oldest)[3]
		if gone ~= nil then
			methods.Destroy(gone)
		end
	end
end

-- Teams
function methods.GetTeams(i)
	local out = {}
	for _, k in rec[i].kids do
		if rec[k].class.name == "Team" then
			table.insert(out, k)
		end
	end
	return out
end

-- Workspace
-- Roblox's server time moves between two reads in one frame, by about a
-- microsecond (probe.luau), so each read is a microsecond past the last.
function methods.GetServerTimeNow(i)
	local side = rec[i].side
	side.server_time = math.max(side.server_time + 1e-6, epoch + S.clock())
	return side.server_time
end

-- Where the sun is (`tests/standin/ends.luau`): the axis leans 23.5 degrees at midnight of the year's shortest day, and a
-- day later a little less. Of a circle Roblox has one part in ten million too much.
function S.sun(i): (number, number, number)
	local light = rec[i].props
	local day = get(i, rec[i], "ClockTime") / 24
	local round = 2 * math.pi * (1 + 1.0372e-7) * day
	local lean = -math.rad(23.5) * math.cos(math.pi * (day - 182.6282) / 182.6282) - math.rad(light.GeographicLatitude or 0)
	return math.sin(round) * math.cos(lean), -math.cos(round) * math.cos(lean), -math.sin(lean)
end
function methods.GetSunDirection(i)
	return vector.create(S.sun(i))
end
function methods.GetMoonDirection(i)
	local x, y, z = S.sun(i)
	return vector.create(-x, -y, z)
end
function methods.GetMoonPhase(_)
	return 0.75
end

-- HttpService
local guids = 0
local json = require("./json")(fail, gap, function(v)
	return roblox_typeof(v)
end, function(key)
	return S.key_of(key)
end, own_sources)
function methods.JSONEncode(_, v: any): string
	return json.encode(v)
end
function methods.JSONDecode(_, s: string): any
	return json.decode(s)
end
function methods.GenerateGUID(_, braces: boolean?)
	guids += 1
	local hex = string.format("%032x", guids)
	local text = `{hex:sub(1, 8)}-{hex:sub(9, 12)}-4{hex:sub(14, 16)}-a{hex:sub(18, 20)}-{hex:sub(21, 32)}`
	return if braces == false then text else `\{{text}}`
end

-- DataStoreService: each data store in memory, copied in and out as Roblox
-- keeps them. Each call takes a frame, and there are as many as Roblox takes.
local stores = {}
S.limits = require("./limits")(S, methods, gap, function()
	return frame
end)
local function copy(v)
	if type(v) ~= "table" then
		return v
	end
	local out = table.create(#v)
	for k = 1, #v do
		out[k] = copy(v[k])
	end
	for k, x in v do
		if out[k] == nil then
			out[copy(k)] = copy(x)
		end
	end
	return out
end
-- A store, and what it knows of a key, are Instances to a script, though no `Instance.new` makes one.
function S.like_instance(class_name: string, name: (any) -> string, path: string, own: { [string]: (any, any) -> any })
	local m
	m = {
		__type = "Instance",
		rivet_own = true,
		__tostring = name,
		__newindex = function(i, k)
			if m.__index(i, k) ~= nil then
				fail(`Unable to assign property {k}. Property is read only`)
			end
		end,
		__index = function(i, k)
			if own[k] ~= nil then
				return own[k](i, k)
			elseif k == "Name" then
				return name(i)
			elseif k == "ClassName" then
				return class_name
			elseif k == "GetFullName" then
				return function()
					return path .. name(i)
				end
			elseif k == "IsA" then
				return function(_, other: string)
					return is_a(class(class_name), other)
				end
			end
			local c = class(class_name)
			if c.kind[k] ~= nil or c.others[k] then
				gap(`has no \`{class_name}.{k}\``)
			end
			fail(`{k} is not a valid member of {class_name} "{path}{name(i)}"`)
		end,
	}
	return m
end
local KI
do
	local function said(i, k)
		return rawget(i, "said")[k]
	end
	local function copied(k)
		local function give(i)
			return copy(rawget(i, "said")[k])
		end
		return function()
			return give
		end
	end
	KI = S.like_instance("DataStoreKeyInfo", function()
		return "Instance"
	end, "", {
		CreatedTime = said, UpdatedTime = said, Version = said, GetMetadata = copied("meta"), GetUserIds = copied("users"),
		Parent = function()
			return nil
		end,
	})
end
-- The name of one version of a value: when its key was first written, how many times since, and when now. The times are in
-- ten-millionths of a second since the year 1, whose 64 bits are more than a number here can hold.
local function version_of(e): string
	local function ticks(ms: number): string
		local low = 0xF7B58000 -- of 621355968000000000, where 1970 begins
		local since = ms * 10000
		local sum = low + since % 2 ^ 32
		return string.format("%08X%08X", 0x089F7FF5 + since // 2 ^ 32 + sum // 2 ^ 32, sum % 2 ^ 32)
	end
	return string.format("%s.%010X.%s.01", ticks(e.created), e.version, ticks(e.updated))
end
local function key_info(e): ...any
	-- A sorted store tells nothing of a key.
	if e.sorted then
		return
	end
	return setmetatable({
		said = {
			CreatedTime = e.created, UpdatedTime = e.updated, Version = version_of(e),
			meta = e.meta, users = e.users,
		},
	}, KI)
end
local store_methods = {}
-- What every kind of store has, and the kind's own.
function S.store_kind(class_name: string, own)
	local all = {
		Parent = function()
			return methods.GetService(S.game, "DataStoreService")
		end,
	}
	local meta
	for _, list in { store_methods, own } do
		for k, m in list do
			local given = S.takes_of(class(class_name), k)
			local function f(s, ...)
				-- One of the other kind has it too, unless it is this kind's own.
				if type(s) ~= "table" or getmetatable(s) ~= meta and (own[k] ~= nil or rawget(s, "\0ordered") == nil) then
					fail(`Expected ':' not '.' calling member function {k}`)
				end
				return m(s, given(...))
			end
			all[k] = function()
				return f
			end
		end
	end
	meta = S.like_instance(class_name, function(s)
		return rawget(s, "\0called")
	end, "DataStoreService.", all)
	return meta
end
local DS
local function now_ms()
	return epoch * 1000 + math.floor(S.clock() * 1000)
end
function store_methods.GetAsync(s, key: string, options: any?)
	-- What it may say only turns off the memory of a value that was just read, and nothing is remembered here.
	if options ~= nil and rec[options].class.name ~= "DataStoreGetOptions" then
		error("Argument 2 is invalid: expected 'DataStoreGetOptions' instance type", 0)
	end
	key = S.store_key(key)
	S.limits.take(s, "Read", key)
	task.wait()
	local e = s["\0keys"][key]
	if e == nil then
		return
	end
	return copy(e.value), key_info(e)
end
-- A key as Roblox takes it: a text of 1 to 50 letters, or what it makes of anything else (`types.text`): all tables are
-- the key `{}`, and all Instances the key `Instance`.
function S.store_key(key: string): string
	if key == "" then
		error("101: Key name can't be empty.", 0)
	elseif #key > 50 then
		error("102: Key name exceeds the 50 character limit.", 0)
	end
	return key
end
-- What a game's own function gives for a key. One that fails, or waits, changes nothing, and says so in the log alone:
-- whoever called goes on without a word (Roblox 0.751, `tests/standin/saves.luau`). All that it gives stands behind a `true`.
function S.transformed(f, ...): any
	local thread = coroutine.create(f)
	local got = table.pack(coroutine.resume(thread, ...))
	if not got[1] then
		if type(got[2]) == "table" and got[2].rivet_gap ~= nil then
			error(got[2], 0)
		end
		report(got[2])
		print(`[error] Transform function error {got[2]}`)
		return nil
	elseif coroutine.status(thread) ~= "dead" then
		coroutine.close(thread)
		print("[error] Transform function error Callbacks cannot yield")
		return nil
	end
	return got
end
do
	-- A sorted store takes whole numbers alone.
	local function given(s, v: any, called: string?): any
		if s["\0ordered"] then
			if type(v) ~= "number" or v % 1 ~= 0 then
				error(`103: {if roblox_typeof(v) == "EnumItem" then "token" else types.kind(v)} is not allowed in data stores.`, 0)
			elseif math.abs(v) >= 1e21 then -- written with an `e`
				error("502: API Services rejected request with error. Error code: 14 Reason: Sorted datastore values must be integer numbers", 0)
			end
		end
		return json.stored(v, called)
	end
	local function put(s, key: string, value: any, users: any, meta: any)
		local t = now_ms()
		-- One that was taken away goes on from where it was, and that counts too.
		local e = s["\0keys"][key] or s["\0gone"][key] or { created = t, version = 0, sorted = s["\0ordered"] }
		e.value, e.users, e.meta = value, copy(users or {}), copy(meta or {})
		e.updated, e.version = t, e.version + 1
		s["\0keys"][key] = e
		return e
	end
	function store_methods.UpdateAsync(s, key: string, f)
		key = S.store_key(key)
		while true do
			S.limits.take(s, "Read", key)
			task.wait()
			local e = s["\0keys"][key]
			local before = if e then e.version else 0
			local got = if e then S.transformed(f, copy(e.value), key_info(e)) else S.transformed(f)
			if got == nil then
				return
			end
			local value, users, meta = got[2], nil, nil
			if value == nil then
				return table.unpack(got, 2, got.n) -- all it gave back, or nothing at all
			end
			value = given(s, value, "")
			if not s["\0ordered"] then
				users, meta = got[3], got[4]
				S.store_more(users, meta)
			end
			S.limits.take(s, "Write", key)
			task.wait()
			-- Written by another while this one waited: it is asked again.
			e = s["\0keys"][key]
			if before == (if e then e.version else 0) then
				e = put(s, key, value, users, meta)
				return copy(e.value), key_info(e)
			end
		end
	end
	local function wants(options: any, place: number, class: string)
		if options == nil then
			return
		elseif S.typeof(options) ~= "Instance" then
			error("Unable to cast value to Object", 0)
		elseif rec[options].class.name ~= class then
			error(`Argument {place} is invalid: expected '{class}' instance type`, 0)
		end
		gap(`has no \`{class}\``)
	end
	S.store_wants = wants
	function store_methods.SetAsync(s, key: string, value: any, users: { number }?, options: any?)
		if options ~= nil then
			wants(options, 4, "DataStoreSetOptions")
		elseif value == nil then
			error("Argument 2 missing or nil", 0)
		end
		key = S.store_key(key)
		value = given(s, value)
		if users ~= nil then
			S.store_users(users)
		end
		S.limits.take(s, "Write", key)
		task.wait()
		local e = put(s, key, value, users, nil)
		if e.sorted then
			return
		end
		return version_of(e)
	end
	function store_methods.RemoveAsync(s, key: string)
		key = S.store_key(key)
		S.limits.take(s, "Remove", key)
		task.wait()
		local e = s["\0keys"][key]
		s["\0keys"][key] = nil
		if e == nil then
			return
		end
		s["\0gone"][key] = { created = e.created, version = e.version + 1, sorted = e.sorted }
		return copy(e.value), key_info(e)
	end
	function store_methods.IncrementAsync(s, key: string, by: number?, users: { number }?, options: any?)
		wants(options, 4, "DataStoreIncrementOptions")
		key, by = S.store_key(key), by or 1
		if users ~= nil then
			S.store_users(users)
		end
		S.limits.take(s, "Write", key)
		task.wait()
		local e = s["\0keys"][key]
		local was = if e then e.value else 0
		if type(was) ~= "number" or was % 1 ~= 0 then
			error("502: API Services rejected request with error. Error code: 24 Reason: Key value is not numeric.", 0)
		end
		e = put(s, key, was + by, users, nil)
		return e.value, key_info(e)
	end
end
-- Whose data it is, for a game that must delete it when they ask: up to four numbers.
function S.store_users(users: any)
	if #users > 4 then
		error("512: UserID size exceeds limit of 4", 0)
	end
	for k = 1, #users do
		local u = users[k]
		if u == nil or type(u) == "string" then
			error("513: Attribute userId format is invalid", 0)
		elseif type(u) ~= "number" or u % 1 ~= 0 or math.abs(u) > 2 ^ 63 then
			error("502: API Services rejected request with error. Error code: 15 Reason: The provided user ids have invalid format.", 0)
		end
	end
end
-- And what `UpdateAsync` is given for them, and for what more there is to know: under 300 letters as JSON.
function S.store_more(users: any, meta: any)
	if users ~= nil then
		if types.kind(users) ~= "Array" then
			error("513: Attribute userId format is invalid", 0)
		end
		S.store_users(users)
	end
	if meta == nil then
		return
	elseif roblox_typeof(meta) ~= "table" or #meta > 0 then
		error("513: Attribute metadata format is invalid", 0)
	elseif #json.encode(json.stored(meta)) >= 300 then
		error("511: Metadata attribute size exceeds 300 bytes limit.", 0)
	end
end
function S.store_name(name: string, scope: string?)
	for what, text in { name = name, scope = scope } do
		if text == "" then
			error(`DataStore {what} can't be empty string`, 0)
		elseif #text > 50 then
			error(`DataStore {what} is too long`, 0)
		end
	end
end
function methods.GetDataStore(_, name: string, scope: string?, options: any?)
	if options ~= nil and rec[options].class.name ~= "DataStoreOptions" then
		fail("510: Options instance not of type DataStoreOptions")
	elseif options ~= nil and get(options, rec[options], "AllScopes") then
		gap("has no store over all scopes")
	end
	S.store_name(name, scope)
	local full = `{scope or "global"}/{name}`
	DS = DS or S.store_kind("DataStore", {})
	stores[full] = stores[full] or setmetatable({ ["\0keys"] = {}, ["\0gone"] = {}, ["\0ordered"] = false, ["\0called"] = tostring(name) }, DS)
	return stores[full]
end

-- MessagingService: this is the one server there is, which hears what it says
-- itself, a frame later.
local topics = {}
do
	local PUBLISH = "MessagingService:PublishAsync(): Cannot publish"
	local function named(topic: string)
		if topic == "" then
			fail("MessagingService: Topic names cannot be empty.")
		elseif #topic > 80 then
			fail("MessagingService: Topic names cannot be more than 80 characters.")
		end
	end
	-- What a table can hold on its way, and none that holds itself (`tests/standin/posted.luau`).
	local function goes(v: any, inside: { [any]: true }): boolean
		local kind = type(v)
		if kind == "string" then
			return utf8.len(v) ~= nil
		elseif kind ~= "table" or roblox_typeof(v) ~= "table" then
			return kind == "number" or kind == "boolean" or kind == "nil" or kind == "thread"
		elseif inside[v] then
			fail("tables cannot be cyclic")
		end
		inside[v] = true
		for k, one in v do
			if not goes(k, inside) or not goes(one, inside) then
				return false
			end
		end
		inside[v] = nil
		return true
	end
	function methods.PublishAsync(_, topic: string, message: any)
		named(topic)
		if not goes(message, {}) then
			fail(`{PUBLISH} message, can only accept valid UTF-8 characters.`)
		end
		-- A text by its letters, a table by what it is as JSON.
		local text = if type(message) == "table" then methods.JSONEncode(nil, message) else message
		if type(text) == "string" and #text > 1024 then
			fail(`{PUBLISH}, data exceeded 1kb`)
		elseif type(message) == "string" then
			-- Roblox's web side counts it as it is sent, where a quote or a new line takes two.
			local long = #methods.JSONEncode(nil, message) - 2
			if long > 1080 then
				fail("The message is too long.")
			end
		end
		task.wait()
		if topics[topic] then
			topics[topic]["\0fire"]({ Data = copy(message), Sent = now_ms() / 1000 })
		end
	end
	function methods.SubscribeAsync(_, topic: string, f)
		named(topic)
		task.wait()
		topics[topic] = topics[topic] or signal(topic)
		return signal_methods.Connect(topics[topic], f)
	end
end

-- Who plays, first to last: a test's players on the server, and a side's on its own.
class_methods.Players = {
	GetPlayers = function(i)
		local out = {}
		for _, k in rec[i].kids do
			if rec[k].class.name == "Player" then
				table.insert(out, k)
			end
		end
		return out
	end,
	GetPlayerByUserId = function(i, id: any)
		id = if S.typeof(id) == "User" then id.Id else id
		for _, k in rec[i].kids do
			if rec[k].props.UserId == id then
				return k
			end
		end
		return nil
	end,
	GetPlayerFromCharacter = function(i, body)
		for _, k in rec[i].kids do
			if body ~= nil and rec[k].props.Character == body then
				return k
			end
		end
		return nil
	end,
}
-- The test's players and remotes, for whoever asks first (`runtime::PLAY`).
do
	local people = nil
	function S.people(source: string?, line: number?)
		people = people or require("./people")(S)
		if source ~= nil then
			S.play_in, S.play_from = source, line
		end
		return people
	end
end

---------------------------------------------------------------------------
-- The DataModel
---------------------------------------------------------------------------

-- A side's DataModel, with the services every one has.
local function new_game()
	local game = new_instance_service("DataModel")
	current.services.DataModel = nil
	current.game = game
	local r = rec[game]
	r.top = true
	r.props.Name = "Game"
	for _, name in {
		"Workspace", "Players", "Lighting", "ReplicatedFirst", "ReplicatedStorage", "ServerScriptService",
		"StarterGui", "StarterPack", "StarterPlayer", "Teams", "SoundService", "CollectionService", "RunService",
		"ScriptContext",
	} do
		methods.GetService(game, name)
	end
	-- The ground and a camera are there from the start. A player's camera is their own (`players.luau`).
	local world = current.services.Workspace
	local camera = make("Camera", world, true)
	rec[world].props.CurrentCamera = camera
	rec[camera].props.CameraType = Enum.CameraType.Fixed
	local ground = make("Terrain", world, true)
	local ground_props = rec[ground].props
	ground_props.Anchored, ground_props.Size = true, vector.create(2044, 252, 2044)
	rec[ground].fixed = true
	rec[world].props.Terrain = ground
	r.props.PlaceId = 1
	r.props.GameId = 1
	r.props.JobId = "rivet-stand-in"
	r.props.PlaceVersion = 1
	r.props.CreatorId = 999999999 -- never 0 on Roblox, and nobody who plays here
	r.props.CreatorType = Enum.CreatorType.User
	r.props.PrivateServerOwnerId = 0 -- as in `tests/standin/games`; its `PrivateServerId` was a name of its own there, so it stays unknown
	return game
end
local game = new_game()
local services = server.services
-- StarterPlayer's two folders stay where they are, as on Roblox (asked of a
-- Luau execution task on 0.751, 2026-12-15).
for _, name in { "StarterPlayerScripts", "StarterCharacterScripts" } do
	local r = rec[make(name, services.StarterPlayer, true)]
	r.fixed = true
	if name == "StarterPlayerScripts" then
		-- Roblox puts its own three there. What is in them changes with its version.
		r.lacks = { PlayerModule = true, PlayerScriptsLoader = true, RbxCharacterSounds = true }
	end
end
errored = event(services.ScriptContext, "Error")

-- The world is never without a camera for long. A frame after one is gone or
-- was taken out, Roblox takes another that is there, or makes one.
function S.with_camera(side)
	local world = side.services.Workspace
	local r = rec[world]
	local camera = r.props.CurrentCamera
	local at = camera ~= NIL and camera or nil
	local left = at ~= nil -- not set to nil, but gone or taken out
	while at ~= nil and at ~= world do
		at = rec[at].parent
	end
	if at == nil then
		camera = nil
		for _, k in r.kids do
			if rec[k].class.name == "Camera" then
				camera = k
				break
			end
		end
		if camera == nil then
			camera = make("Camera", world, true)
			rec[camera].props.CameraType = Enum.CameraType.Fixed
			if side ~= server or left then
				rec[camera].props.ViewportSize = if side.screen ~= nil then side.screen.size else Vector2.new(800, 600)
			end
		end
		set(world, r, "CurrentCamera", camera)
	end
end

local workspace = services.Workspace
rec[workspace].props.WorldPivot = CFrame.identity -- it stays there, whatever comes into the world (0.753, 2026-12-31)
if data.finds then
	S.grid.watch(workspace)
end

local Instance = {
	new = function(...)
		if select("#", ...) == 0 then
			fail("missing argument #1 to 'new' (string expected)")
		end
		return new_instance(...)
	end,
	-- Without what is in it, and also one that can't be cloned.
	fromExisting = function(i)
		return S.copied(i, true)
	end,
}

-- `typeof` as Roblox's: a vector is a Vector3, and each of these values says
-- its own type.
roblox_typeof = function(...: any): string
	local v = ...
	local t = type(v)
	if t == "vector" then
		return "Vector3"
	elseif t == "userdata" then
		return if rec[v] ~= nil then "Instance" elseif getmetatable(v) == CF then "CFrame" else t
	elseif t == "table" then
		local m = getmetatable(v)
		-- What a script calls its own in a metatable changes nothing.
		if type(m) == "table" and rawget(m, "rivet_own") then
			return m.__type
		end
	end
	if v == nil and select("#", ...) == 0 then
		fail("missing argument #1")
	end
	return t
end

-- `type` as Roblox's: what isn't Luau's own, a Color3 or a data store, is userdata there, and a table only here. A
-- `Result` that holds one is told from an `Err` by it.
local function roblox_type(...: any): string
	local v = ...
	local t = type(v)
	if t == "table" then
		local m = getmetatable(v)
		if type(m) == "table" and rawget(m, "rivet_own") then
			return "userdata"
		end
	elseif v == nil and select("#", ...) == 0 then
		fail("missing argument #1")
	end
	return t
end

-- What `tests/standin/outside-player.py` prints with, which isn't written in the log.
function S.aloud(...)
	local parts = table.pack(...)
	for k = 1, parts.n do
		parts[k] = tostring(parts[k])
	end
	print(if current == server then table.concat(parts, " ") else `{current.name}: {table.concat(parts, " ")}`)
end
local function roblox_print(...)
	local parts = table.pack(...)
	for k = 1, parts.n do
		parts[k] = tostring(parts[k])
	end
	say(table.concat(parts, " ", 1, parts.n))
end
local function roblox_warn(...)
	local parts = table.pack(...)
	for k = 1, parts.n do
		parts[k] = tostring(parts[k])
	end
	say_warning(table.concat(parts, " ", 1, parts.n))
end

local roblox_debug = table.clone(debug)
-- This server's own lines stand nowhere: on Roblox a method is a function of the engine.
local function name_of_ours(f: any): string?
	for name in string.gmatch(`{data.globals} pcall xpcall`, "%w+") do
		local v = S[name]
		if rawequal(v, f) then
			return name
		elseif type(v) == "table" then
			for key, one in next, v do
				if rawequal(one, f) and type(key) == "string" then
					return key
				end
			end
		end
	end
	for _, of in S.called do
		for word, one in of do
			if one == f then
				return string.match(word, "^%w+%.(%w+)")
			end
		end
	end
	return nil
end
roblox_debug.info = function(at: any, what: any, ...): ...any
	if at == 0 then
		at = roblox_debug.info
	end
	if type(at) == "function" and own_sources[debug.info(at, "s")] then
		local _ = debug.info(name_of_ours, what) -- stops where `what` is no list of what there is to know
		local out = {}
		for k = 1, #what do
			local c = string.sub(what, k, k)
			if c == "a" then
				table.insert(out, 0)
				table.insert(out, true)
			elseif c == "n" then
				table.insert(out, name_of_ours(at) or gap("can't say what `debug.info` calls this function of Roblox's"))
			else
				table.insert(out, (if c == "s" then "[C]" elseif c == "l" then -1 else at) :: any)
			end
		end
		return table.unpack(out)
	elseif type(at) == "number" and at >= 1 then
		local level, left = 2, at - 1
		while true do
			local source = debug.info(level, "s")
			if source ~= nil and own_sources[source] then
				level += 1
			elseif source == nil or left == 0 then
				break
			else
				level += 1
				left -= 1
			end
		end
		return debug.info(level, what, ...)
	end
	return debug.info(at, what, ...)
end
roblox_debug.traceback = function(first: any, second: any, ...): string
	local out = {}
	if type(first) ~= "thread" and second ~= nil then
		if tonumber(second) == nil then
			fail(`invalid argument #2 to 'traceback' (number expected, got {roblox_typeof(second)})`)
		elseif tonumber(second) < 0 then
			fail("invalid argument #2 to 'traceback' (level can't be negative)")
		end
	end
	-- Of a thread, or from so many calls up, which is one more from in here.
	local all = if type(first) == "thread" then debug.traceback(first, second, ...) else debug.traceback(first, (tonumber(second) or 1) + 1)
	for line in string.gmatch(all, "[^\n]*\n?") do
		local source = string.match(line, "^([^\n]-):%d+")
		if source == nil or not own_sources[source] then
			table.insert(out, line)
		end
	end
	return table.concat(out)
end
function S.lines_of(thread: thread): string
	return roblox_debug.traceback(thread)
end
roblox_debug.profilebegin = function(name: any)
	if name == nil then
		fail("debug.profilebegin(string) parameter must be string, got an unexpected type. Not opening profile block.")
	elseif type(name) ~= "string" and type(name) ~= "number" then
		fail(`invalid argument #1 to 'profilebegin' (string expected, got {roblox_typeof(name)})`)
	end
	S.profiles += 1
end
roblox_debug.profileend = function()
	if S.profiles > 0 then
		S.profiles -= 1
		return
	end
	local at = {}
	for line in string.gmatch(S.lines_of(coroutine.running()), "[^\n]+") do
		local source, number, name = string.match(line, "^(.-):(%d+)(.*)$")
		if source ~= nil then
			table.insert(at, `Script '{source}', Line {number}{if name ~= "" then ` -{name}` else ""}\n`)
		end
	end
	say_warning(`debug.profileEnd() - No active profile annotation. At: Stack Begin\n{table.concat(at)}Stack End`)
end
-- Each thread has one, which it takes from the one that began it, and at first it is the script. Set back, it is still what
-- it was set to for whoever sets it next (`tests/standin/small.luau`).
do
	local of, last, by = S.category, "=Script", nil :: any
	roblox_debug.setmemorycategory = function(...): string
		local name = ...
		if select("#", ...) == 0 then
			fail("missing argument #1 to 'setmemorycategory' (string expected)")
		elseif type(name) ~= "string" and type(name) ~= "number" then
			fail(`invalid argument #1 to 'setmemorycategory' (string expected, got {roblox_typeof(name)})`)
		end
		local me = coroutine.running()
		if of[me] == nil and by == "several" and rivet_native.is_used() then
			gap("can't say which memory category this thread was given")
		end
		local was = of[me] or last
		by = if by == nil or by == me then me else "several"
		of[me], last = tostring(name), tostring(name)
		return was
	end
	roblox_debug.resetmemorycategory = nothing
end
roblox_debug.loadmodule = function()
	fail("debug.loadmodule is not enabled.")
end
for _, name in { "dumpcodesize", "dumpheap", "dumprefs", "getmemorycategory", "tracerefs" } do
	roblox_debug[name] = function()
		gap(`has no \`debug.{name}\``)
	end
end

---------------------------------------------------------------------------
-- Running a task
---------------------------------------------------------------------------

local heartbeat = event(services.RunService, "Heartbeat")
local stepped = event(services.RunService, "Stepped")
local pre = event(services.RunService, "PreSimulation")
local post = event(services.RunService, "PostSimulation")

-- Those of a list that are due this frame, taken out of it: the first to end their time first.
function S.due_of(list, at: number): { any }
	local due = {}
	local late = S.worked() > 0
	for k = #list, 1, -1 do
		if list[k][1] <= frame or late and list[k][at] <= S.last_look then
			table.insert(due, table.remove(list, k))
		end
	end
	table.sort(due, function(a, b)
		return if a[at] == b[at] then a[2] < b[2] else a[at] < b[at]
	end)
	return due
end
-- Resumes a side's threads due this frame, then ends what `Debris` was given, and moves what tweens move. What those
-- threads deferred runs next, and what a tween fires only after `Heartbeat` (`tests/standin/wakes.luau`).
function S.run_due(side)
	S.early = false
	S.resuming = true
	for _, w in S.due_of(side.waiting, 5) do
		S.held[w[3]] = nil
		resume_on(side, w[3], S.all_of(w[4]))
	end
	S.resuming = false
	-- A `WaitForChild` is over here: a child that comes with what is deferred now, or later, comes too late, though the
	-- thread goes on only with the next frame (0.753, `tests/standin/beside.luau`).
	for _, w in side.old or {} do
		if w.name ~= nil and w.due > 0 and w.due - FRAME <= frame * FRAME + 1e-9 then
			w.over = true
		end
	end
	if side.thrown ~= nil then
		local was = current
		current = side
		for _, d in S.due_of(side.thrown, 4) do
			if d[3] ~= nil then
				methods.Destroy(d[3])
			end
		end
		current = was
	end
	if side == server then
		S.together.take_up()
	end
	run_deferred(true, function()
		S.inside.on(side, S.tween, side)
	end)
end

-- Where a test begins: with a luck of its own (`$RIVET_LUCK`), up to a second
-- into the game, since what a game does every so many frames falls elsewhere
-- in a test each time on Roblox.
function S.begin()
	for _ = 1, S.late or 0 do
		S.task.wait()
	end
end

-- Runs a task's body until it ends, frame by frame, then says whether it
-- reached a gap, after a line `--rivet-gap--`. The players' sides, when the
-- task has any, hear and run each frame after the server.
function S.run(main: () -> ())
	math.randomseed(S.luck or 1) -- random play's begin elsewhere in each play
	if S.device ~= nil then
		S.story_player()
	end
	local thread = coroutine.create(main)
	resume(thread)
	run_deferred(true)
	run_deferred()
	while coroutine.status(thread) ~= "dead" and server.gap == nil do
		frame += 1
		if S.grid.on then
			S.grid.flush(workspace)
		end
		-- Tests start once the game's top lines have ended.
		if S.starting and frame * FRAME > 600 then
			local at, level = "", 0
			while at == "" and debug.info(thread, level, "s") ~= nil do
				local source, line = debug.info(thread, level, "sl")
				if source == "[C]" or own_sources[source] or line <= 0 then
					level += 1
				else
					at = `{string.gsub(source, "^@", "")}:{line}`
				end
			end
			print(`--rivet--\nerror\n{at}: the game's top lines still run after ten minutes here, so no test started. What waits for something goes in an \`on\` or a \`spawn\``)
			break
		end
		-- A file of questions that waits for what never comes: Roblox stops a task after five minutes.
		if S.asking and frame * FRAME > 600 then
			print("[error] this file still ran after ten minutes of its own time, so it was stopped")
			break
		end
		S.early = true
		if S.on_frame ~= nil then
			S.on_frame()
		end
		if S.sides ~= nil then
			S.sides.arrive()
			run_deferred()
		end
		if #sounds.loading > 0 then
			sounds.come()
			run_deferred()
		end
		if #sounds.playing > 0 then
			sounds.on()
			run_deferred()
		end
		S.wake(server)
		S.both_now(stepped, pre, FRAME, frame * FRAME)
		S.together.step()
		post["\0now"](FRAME)
		S.with_camera(server)
		S.run_due(server)
		heartbeat["\0now"](FRAME)
		run_deferred()
		-- A story's screen is a player's, so its frames are drawn.
		if S.device ~= nil then
			local signals = rec[methods.GetService(game, "RunService")].signals
			for _, name in { "PreRender", "RenderStepped" } do
				if signals[name] ~= nil then
					signals[name]["\0fire"](FRAME)
				end
			end
			run_deferred()
			S.tell_moved(server)
			run_deferred()
		end
		if S.on_step ~= nil then
			S.on_step()
		end
		if S.sides ~= nil then
			if S.feel == nil then
				require("./watch-hands")(S, S.sides)
				S.feel, S.shows = require("./watch-live")(S, S.sides, S.hands_do)
			end
			S.feel()
			S.sides.frame()
			S.watch = S.watch or require("./seen")(S, S.sides)
			S.watch()
			S.shows()
		end
	end
	if server.gap ~= nil then
		print(`--rivet-gap--\n{server.gap[1]}\n{server.gap[2]}`)
	end
	return true
end

S.game = game
-- Which of the tests runs here (`picks` in standin.rs).
S.pick = 1
-- A test's data stores, as `runtime::OWN_STORES` is on Roblox.
S.stores = setmetatable({ empty = nothing, crowd = S.limits.crowd }, {
	-- Made when it is first asked for: until then `game` has none, as on Roblox.
	__index = function(_, k)
		return if k == "service" then methods.GetService(game, "DataStoreService") else nil
	end,
})
-- The player whose client a story shows (`rivet story`): Players.LocalPlayer,
-- named You, with a PlayerGui, at the device `S.device` names (`shown.luau`).
local shown = nil
S.story_player = function()
	shown = require("./shown")(S, function(i, name: string): boolean
		local s = rec[i].signals[name]
		return s ~= nil and #s["\0list"] > 0
	end)
	local device = shown.devices[S.device or "computer"]
	local size = Vector2.new(device.w, device.h)
	server.screen = { size = size, insets = device.insets, top = shown.top, buttons = shown.buttons }
	-- What a player does, or Roblox to their screen, never happens in a story: it is only heard.
	for _, name in {
		"MouseEnter", "MouseLeave", "MouseMoved", "MouseButton1Click", "MouseButton1Down", "MouseButton1Up", "MouseButton2Click",
		"InputBegan", "InputChanged", "InputEnded", "SelectionGained", "SelectionLost", "SelectionChanged", "Focused", "FocusLost", "DragStart",
		"DragContinue", "DragEnd", "TouchTap", "TouchSwipe", "TouchLongPress", "TouchPan", "MouseWheelForward", "MouseWheelBackward",
		"LastInputTypeChanged", "OnClientEvent", "PreRender", "RenderStepped", "ReturnPressedFromOnScreenKeyboard", "Pressed", "Released", "StateChanged",
	} do
		server.driven[name] = true
	end
	methods.FireServer = function() end
	local player = make("Player", nil, true)
	rec[player].props.Name = "You"
	rec[player].props.DisplayName = "You"
	rec[player].props.LocaleId = "en-us"
	rec[player].props.UserId = 1
	make("PlayerGui", player, true)
	set_parent(player, services.Players)
	rec[services.Players].props.LocalPlayer = player
	local seen = rec[rec[workspace].props.CurrentCamera].props
	seen.CFrame, seen.FieldOfView, seen.ViewportSize = CFrame.new(0, 20, 20), 70, size
	seen.CameraType = Enum.CameraType.Custom
	local input = rec[methods.GetService(game, "UserInputService")].props
	input.PreferredInput = Enum.PreferredInput[device.input]
	input.MouseBehavior, input.MouseIconEnabled = Enum.MouseBehavior.Default, true
	input.KeyboardEnabled, input.MouseEnabled = device.input == "KeyboardAndMouse", device.input == "KeyboardAndMouse"
	input.TouchEnabled, input.GamepadEnabled, input.VREnabled = device.input == "Touch", device.input == "Gamepad", false
	local gui = rec[methods.GetService(game, "GuiService")].props
	gui.ViewportDisplaySize = Enum.DisplaySize[device.display]
	gui.PreferredTextSize = Enum.PreferredTextSize.Medium
	gui.ReducedMotionEnabled, gui.PreferredTransparency = false, 1
	gui.TopbarInset = Rect.new(device.insets[1] + shown.buttons, device.insets[2], device.w - device.insets[3], device.insets[2] + shown.top)
	return player
end
-- Presses every button of a story's screen as its device's player would: the mouse goes over it first, and a gamepad
-- picks it. What stops says which button did it.
S.story_pressed = function(root)
	local device = shown.devices[S.device or "computer"]
	local gui = methods.GetService(game, "GuiService")
	for _, x in methods.GetDescendants(root) do
		local r = rec[x]
		if is_a(r.class, "GuiButton") and x.Visible and x.Active and x.Interactable and methods.IsDescendantOf(x, root) then
			print(`--rivet-press--\n{if is_a(r.class, "TextButton") and x.Text ~= "" then x.Text else x.Name}`)
			local at = x.AbsolutePosition + x.AbsoluteSize / 2
			if device.input == "Gamepad" then
				set(gui, rec[gui], "SelectedObject", x)
				fire(x, "SelectionGained")
			elseif device.input == "KeyboardAndMouse" then
				fire(x, "MouseEnter", at.X, at.Y)
			end
			S.task.wait()
			fire(x, "Activated", nil, 0)
			S.task.wait()
			if device.input == "Gamepad" then
				fire(x, "SelectionLost")
			elseif device.input == "KeyboardAndMouse" then
				fire(x, "MouseLeave", at.X, at.Y)
			end
			S.task.wait()
			-- Roblox leaves a destroyed button picked and tells nobody (measured in Studio, 2026-12-24), so a gamepad is
			-- stuck there until the game picks another.
			if device.input == "Gamepad" and gui.SelectedObject == x and not methods.IsDescendantOf(x, game) then
				for _, k in methods.GetDescendants(root) do
					if is_a(rec[k].class, "GuiButton") and k.Visible and k.Selectable then
						error("the button is gone and a gamepad is still on it: pick another as `GuiService.SelectedObject`, or open the screen as a `window`, which does", 0)
					end
				end
			end
		end
	end
end
-- What a story's screen looks like on its device and what is wrong with it, twice: as it is, and with Roblox's largest
-- text and words 40% longer.
S.story_shown = function(root)
	local device = shown.devices[S.device or "computer"]
	-- What was wrong already isn't said again.
	local before = {}
	for _, hard in { false, true } do
		if hard then
			server.screen.larger, server.screen.longer = layout.larger.Largest, 0.4
			set(methods.GetService(game, "GuiService"), rec[methods.GetService(game, "GuiService")], "PreferredTextSize", Enum.PreferredTextSize.Largest)
			for _ = 1, 3 do
				S.task.wait()
			end
		end
		local at = laid_out(root, server)
		-- The touch buttons of the game's own `input struct`s lie over it, unless it is above them.
		local others = {}
		for _, gui in rec[rec[root].parent].kids do
			if gui ~= root and is_a(rec[gui].class, "ScreenGui") and gui.Enabled and gui.DisplayOrder >= root.DisplayOrder then
				table.insert(others, laid_out(gui, server))
			end
		end
		local found = {}
		for _, f in shown.faults(at, device, others) do
			local x = f.node.object
			before[x] = before[x] or {}
			if not before[x][f.kind] and not (hard and f.soft) then
				table.insert(found, f)
			end
			before[x][f.kind] = true
		end
		print(`--rivet-screen--\n{if hard then "hard" else "plain"}`)
		for _, list in { at.unsure, at.doubts } do
			for _, what in list do
				print(`unsure\t{what}`)
			end
		end
		for _, line in shown.said(found) do
			print(`{if line.kind == "covered" then "covered" elseif line.soft then "soft" else "fault"}\t{line.text}{if line.more > 0 then ` ({line.more} more like it)` else ""}`)
		end
		if S.pictures then
			print(`picture\t{shown.draw(at, device, found, others)}`)
		end
	end
	S.story_pressed(root)
end
S.Instance = Instance
S.workspace = workspace
S.task = task
S.os = os
S.typeof = roblox_typeof
S.type = roblox_type
S.print = roblox_print
S.machine = { screen = require("./watch-size") }
S.warn = roblox_warn
S.debug = setmetatable(roblox_debug, {
	__index = function(_, k)
		return if k == "dumpheap" or k == "dumpcodesize" or k == "dumprefs" or k == "tracerefs" or k == "loadmodule" or k == "getmemorycategory" then gap(`has no \`debug.{k}\``) else nil
	end,
})
local function resumed(ok: boolean, ...): ...any
	if ok then
		return ok, ...
	end
	return ok, S.as_named((...))
end
S.coroutine = table.clone(coroutine)
S.coroutine.resume = function(...): ...any
	if type((...)) ~= "thread" then
		fail(if select("#", ...) == 0 then "missing argument #1 to 'resume' (thread expected)"
			else `invalid argument #1 to 'resume' (thread expected, got {S.typeof((...))})`)
	end
	local thread = ...
	local was = S.by_hand[thread]
	S.by_hand[thread] = true
	return S.off_hand(thread, was, coroutine.resume(...))
end
S.finals = setmetatable({}, { __mode = "k" }) -- threads with a last word of their own
S.coroutine.finally = function(...)
	local ok, why = pcall(coroutine.finally, ...)
	if not ok then
		fail(why)
	end
	S.finals[(...)] = true
end
-- Which threads run because a script resumed them itself.
S.by_hand = setmetatable({}, { __mode = "k" })
function S.off_hand(thread: thread, was: boolean?, ...): ...any
	S.by_hand[thread] = was
	return resumed(...)
end
S.utf8 = setmetatable(table.clone(utf8), {
	__index = function(_, k)
		return if k == "graphemes" or k == "nfcnormalize" or k == "nfdnormalize" then gap(`has no \`utf8.{k}\``) else nil
	end,
})
S.FRAME = FRAME
S.tick = function()
	-- So far from 0 a number has no room for the smallest steps of the clock.
	S.last_tick = math.max(epoch + S.clock(), (S.last_tick or 0) + 2.5e-7)
	return S.last_tick
end
S.time = function()
	return frame * FRAME
end
S.Vector3 = Vector3
S.vector_methods = vector_methods
S.Vector2 = Vector2
S.CFrame = CFrame
S.Color3 = Color3
S.BrickColor = BrickColor
S.UDim = UDim
S.UDim2 = UDim2
S.Enum = Enum
S.NumberRange = NumberRange
S.NumberSequence = NumberSequence
S.NumberSequenceKeypoint = NumberSequenceKeypoint
S.ColorSequence = ColorSequence
S.ColorSequenceKeypoint = ColorSequenceKeypoint
S.TweenInfo = TweenInfo
S.PhysicalProperties = PhysicalProperties
S.Rect = Rect
S.User, S.Content = User, Content
S.DateTime = DateTime
S.InstanceHandle = table.freeze({
	new = function(i)
		if i ~= nil and roblox_typeof(i) ~= "Instance" then
			fail("InstanceHandle.new expects an Instance argument")
		end
		return handle_of(i)
	end,
})
S.Random = Random
-- What a ray skips: none of it, unless a game says.
S.RaycastParams = types.params("RaycastParams", {
	FilterType = Enum.RaycastFilterType.Exclude, IgnoreWater = false, Margin = 0, SizeGradient = 0, BruteForceAllSlow = false,
	RespectCanCollide = false, CollisionGroup = "Default",
}, { "IgnoreWater", "Margin", "SizeGradient", "BruteForceAllSlow", "RespectCanCollide", "CollisionGroup" }, { Margin = { 0 }, SizeGradient = { -1 } })
S.OverlapParams = types.params("OverlapParams", {
	FilterType = Enum.RaycastFilterType.Exclude, MaxParts = 0, Tolerance = 0, BruteForceAllSlow = false, RespectCanCollide = false,
	CollisionGroup = "Default",
}, { "MaxParts", "Tolerance", "BruteForceAllSlow", "RespectCanCollide", "CollisionGroup" }, { Tolerance = { 0, 0.05 } })
S._G, S.shared = {}, {} -- empty at first, as on Roblox; a player's side has two of its own
S.Game, S.Workspace = S.game, S.workspace
S.require = function()
	gap("can't run a package's `require`")
end
S.getfenv = require("./env")(S, data.globals)
own_sources[debug.info(S.getfenv, "s")] = true
-- Roblox's own functions that this server hasn't got.
for name in string.gmatch("setfenv settings UserSettings stats elapsedTime version printidentity PluginManager ypcall ElapsedTime Stats Version Wait Delay Spawn", "%a+") do
	S[name] = function()
		gap(`has no \`{name}\``)
	end
end
for _, name in {
	"Region3int16", "Vector3int16", "Vector2int16",
	"Axes", "Faces", "SharedTable", "CatalogSearchParams", "Path2DControlPoint",
	"FloatCurveKey", "RotationCurveKey", "ValueCurveKey", "PathWaypoint", "DockWidgetPluginGuiInfo", "SecurityCapabilities", "PluginDrag", "CellId", "AdReward",
} do
	S[name] = gap_value(`\`{name}\``)
end
-- A font by its family: the one of Roblox's values that a script may change afterwards.
local Font, FM = {}, types.typed("Font")
do
	-- Each `Enum.Font` whose family isn't its own name, regular and upright (asked of Roblox 0.751, 2026-12-25).
	local FAMILIES = {
		Legacy = "LegacyArial", ArialBold = "Arial Bold", SourceSans = "SourceSansPro", SourceSansBold = "SourceSansPro Bold",
		SourceSansLight = "SourceSansPro Light", SourceSansItalic = "SourceSansPro Regular Italic", Bodoni = "AccanthisADFStd",
		Garamond = "Guru", Cartoon = "ComicNeueAngular", Code = "Inconsolata", Highway = "HighwayGothic", SciFi = "Zekton",
		Arcade = "PressStart2P", Fantasy = "Balthazar", Antique = "RomanAntique", SourceSansSemibold = "SourceSansPro SemiBold",
		Gotham = "GothamSSm", GothamMedium = "GothamSSm Medium", GothamBold = "GothamSSm Bold", GothamBlack = "GothamSSm Heavy",
		BuilderSansMedium = "BuilderSans Medium", BuilderSansBold = "BuilderSans Bold", BuilderSansExtraBold = "BuilderSans ExtraBold",
		ArimoBold = "Arimo Bold",
	}
	local function of_enum(item): { any }
		local parts = string.split(FAMILIES[item.Name] or item.Name, " ")
		return { `rbxasset://fonts/families/{parts[1]}.json`, Enum.FontWeight[parts[2] or "Regular"], Enum.FontStyle[parts[3] or "Normal"] }
	end
	-- The `Enum.Font` it is, or `Unknown`.
	local function which(family: string, weight, style)
		for _, item in Enum.Font:GetEnumItems() do
			if item.Name ~= "Unknown" then
				local of = of_enum(item)
				if of[1] == family and of[2] == weight and of[3] == style then
					return item
				end
			end
		end
		return Enum.Font.Unknown
	end
	local known = {}
	-- The `Enum.Font` that a font is.
	Font.kind = function(f)
		local called = `{f.Family} {f.Weight.Value} {f.Style.Value}`
		if known[called] == nil then
			known[called] = which(f.Family, f.Weight, f.Style)
		end
		return known[called]
	end
	Font.new = function(family: string, ...)
		local n, weight, style = select("#", ...), ...
		return setmetatable({
			["\0Family"] = family, ["\0Weight"] = if n >= 1 then types.item("FontWeight", weight) else Enum.FontWeight.Regular,
			["\0Style"] = if n >= 2 then types.item("FontStyle", style) else Enum.FontStyle.Normal,
		}, FM)
	end
	-- What it holds lies under names of its own, so that each change of it is looked at.
	FM.__index = function(f, k)
		if k == "Family" or k == "Weight" or k == "Style" then
			return rawget(f, `\0{k}`)
		end
		return if k == "Bold" then rawget(f, "\0Weight").Value >= Enum.FontWeight.SemiBold.Value else types.no_member("Font", k)
	end
	FM.__newindex = function(f, k, v)
		types.named(k)
		if k == "Family" or k == "Bold" then
			local kind = if k == "Bold" then "boolean" else "string"
			if type(v) ~= kind and not (kind == "string" and type(v) == "number") then
				fail(`invalid argument #3 ({kind} expected, got {roblox_typeof(v)})`)
			elseif k == "Bold" then
				rawset(f, "\0Weight", if v then Enum.FontWeight.Bold else Enum.FontWeight.Regular)
			else
				rawset(f, "\0Family", tostring(v))
			end
		elseif k == "Weight" or k == "Style" then
			rawset(f, `\0{k}`, types.item(`Font{k}`, v))
		else
			fail(`{k} is not a valid member of Font`)
		end
	end
	FM.__eq = function(a, b)
		return a.Family == b.Family and a.Weight == b.Weight and a.Style == b.Style
	end
	Font.fromEnum = function(font)
		font = types.item("Font", font)
		if font == Enum.Font.Unknown then
			error("Enum.Font.Unknown can't be passed to Font.fromEnum", 2)
		end
		local of = of_enum(font)
		return Font.new(of[1], of[2], of[3])
	end
	Font.fromName = function(name: string, ...)
		if name == "" or string.find(name, "[^%w_-]") then
			fail("Name passed to Font.fromName must only contain alphanumeric characters, underscores, and hyphens.")
		end
		return Font.new(`rbxasset://fonts/families/{name}.json`, ...)
	end
	Font.fromId = function(id: number, ...)
		return Font.new(`rbxassetid://{id}`, ...)
	end
	FM.__tostring = function(f)
		return `Font \{ Family = {f.Family}, Weight = {f.Weight.Name}, Style = {f.Style.Name} }`
	end
end
S.Font = Font
-- What a game keeps of its place, from the bytes Rivet writes
-- (`standin::kept_luau`): a Folder holding, for each kept instance, a Folder
-- named by its path with the instance in it, made as the place file has it.
-- Nothing listens yet, so each is made and parented without its events.
S.kept = function(bytes: string)
	local unpack = string.unpack
	local at = 1
	local count
	count, at = unpack("<I4", bytes, at)
	local strings = table.create(count)
	for k = 1, count do
		strings[k], at = unpack("<s4", bytes, at)
	end
	local function made(class_name: string, parent)
		local i = make(class_name, nil, true)
		if parent ~= nil then
			local r = rec[i]
			r.parent = parent
			table.insert(rec[parent].kids, i)
			rec[parent].has_body = rec[parent].has_body or r.class.is.Humanoid
		end
		return i
	end
	local function as_read(what: string)
		return setmetatable({ what = what }, KEPT_AS_READ)
	end
	-- One value of a kept property or attribute, after its kind's byte.
	local function value()
		local kind, n, a, b, c
		kind, at = unpack("B", bytes, at)
		if kind == 4 then
			n, at = unpack("<d", bytes, at)
			return n
		elseif kind == 1 then
			n, at = unpack("<I4", bytes, at)
			return strings[n]
		elseif kind == 2 then
			return true
		elseif kind == 3 then
			return false
		elseif kind == 10 then
			a, b, c, at = unpack("<fff", bytes, at)
			return vector.create(a, b, c)
		elseif kind == 11 then
			local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22
			x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22, at = unpack("<ffffffffffff", bytes, at)
			return CFrame.new(x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22)
		elseif kind == 18 then
			a, b, c, at = unpack("BBB", bytes, at)
			return Color3.fromRGB(a, b, c)
		elseif kind == 8 then
			a, b, c, at = unpack("<fff", bytes, at)
			return Color3.new(a, b, c)
		elseif kind == 13 then
			n, a, at = unpack("<I4I4", bytes, at)
			local items = data.enums[strings[n]]
			if items == nil then
				return as_read(`\`Enum.{strings[n]}\``)
			end
			local item = Enum[strings[n]]:FromValue(a)
			return item or as_read(`item {a} of \`Enum.{strings[n]}\``)
		elseif kind == 7 then
			n, at = unpack("<I4", bytes, at)
			return bricks[n] or as_read(`BrickColor \`{n}\``)
		elseif kind == 9 then
			a, b, at = unpack("<ff", bytes, at)
			return Vector2.new(a, b)
		elseif kind == 5 then
			a, b, at = unpack("<fd", bytes, at)
			return UDim.new(a, b)
		elseif kind == 6 then
			local xs, xo, ys, yo
			xs, xo, ys, yo, at = unpack("<fdfd", bytes, at)
			return UDim2.new(xs, xo, ys, yo)
		elseif kind == 12 then
			a, b, at = unpack("<ff", bytes, at)
			return NumberRange.new(a, b)
		elseif kind == 15 then
			local x0, y0, x1, y1
			x0, y0, x1, y1, at = unpack("<ffff", bytes, at)
			return Rect.new(x0, y0, x1, y1)
		elseif kind == 16 then
			n, at = unpack("<I4", bytes, at)
			local keys = table.create(n)
			for k = 1, n do
				a, b, c, at = unpack("<fff", bytes, at)
				keys[k] = NumberSequenceKeypoint.new(a, b, c)
			end
			return NumberSequence.new(keys)
		elseif kind == 17 then
			n, at = unpack("<I4", bytes, at)
			local keys = table.create(n)
			for k = 1, n do
				local t, r, g, bl
				t, r, g, bl, _, at = unpack("<fffff", bytes, at)
				keys[k] = ColorSequenceKeypoint.new(t, Color3.new(r, g, bl))
			end
			return ColorSequence.new(keys)
		end
		n, at = unpack("<I4", bytes, at)
		return as_read(strings[n])
	end
	-- Each property or attribute with its value, made once.
	local pairs_count
	pairs_count, at = unpack("<I4", bytes, at)
	local pair_names, pair_values = table.create(pairs_count), table.create(pairs_count)
	for k = 1, pairs_count do
		local p
		p, at = unpack("<I4", bytes, at)
		pair_names[k] = strings[p]
		pair_values[k] = value()
	end
	local kept = make("Folder", nil, true)
	rec[kept].props.Name = "Kept"
	local files
	files, at = unpack("<I4", bytes, at)
	for _ = 1, files do
		local key, total
		key, total, at = unpack("<I4I4", bytes, at)
		local holder = made("Folder", kept)
		rec[holder].props.Name = strings[key]
		local n = table.create(total)
		local refs = {}
		for k = 1, total do
			local class_name, parent, name, props
			class_name, parent, name, props, at = unpack("<I4I4I4I2", bytes, at)
			class_name = strings[class_name]
			local up = if parent == 0 then holder else n[parent]
			local c = class(class_name)
			local i
			if c ~= nil and up ~= nil then
				i = made(class_name, up)
				n[k] = i
			end
			local r = i and rec[i]
			if r then
				r.props.Name = strings[name]
			end
			for _ = 1, props do
				local p
				p, at = unpack("<I4", bytes, at)
				if r then
					local prop, v = pair_names[p], pair_values[p]
					if type(v) == "number" and c.ty[prop] == "n" and not doubles[class_name .. "." .. prop] then
						v = f32(v)
					elseif prop == "BrickColor" and is_a(c, "BasePart") then
						prop, v = "Color", if kept_as_read(v) then v else v.Color
					elseif prop == "AudioContent" and type(v) == "string" then
						prop = if class_name == "Sound" then "SoundId" else "Asset" -- so it plays
					end
					r.props[prop] = v
				end
			end
			local ref_count
			ref_count, at = unpack("<I2", bytes, at)
			for _ = 1, ref_count do
				local p, to
				p, to, at = unpack("<I4I4", bytes, at)
				if r then
					table.insert(refs, { r, strings[p], to })
				end
			end
			local tag_count
			tag_count, at = unpack("<I2", bytes, at)
			for _ = 1, tag_count do
				local t
				t, at = unpack("<I4", bytes, at)
				if r then
					local tag = strings[t]
					r.tags[tag] = true
					server.tags[tag] = server.tags[tag] or S.by_instance()
					server.tags[tag][i] = true
				end
			end
			local attr_count
			attr_count, at = unpack("<I2", bytes, at)
			for _ = 1, attr_count do
				local a
				a, at = unpack("<I4", bytes, at)
				if r then
					r.attrs[pair_names[a]] = pair_values[a]
				end
			end
		end
		for _, ref in refs do
			ref[1].props[ref[2]] = n[ref[3]]
		end
		-- A service's own file: its settings are the service's now, and what
		-- it holds is left in a Folder, for `tests::PUT_KEPT` to put in it.
		if n[1] ~= nil and string.find(strings[key], "/", 1, true) == nil then
			local own, r = rec[S.game:GetService(strings[key])], rec[n[1]]
			for prop, v in r.props do
				if prop ~= "Name" then
					own.props[prop] = v
				end
			end
			for name, v in r.attrs do
				own.attrs[name] = v
			end
			r.class, r.props = class("Folder"), { Name = r.props.Name }
			r.attrs = {}
		end
	end
	S.shapes_of_files = require("./seen-files")(rec, kept)
	return kept
end

-- What the players' sides are built on (`players.luau`).
S.inside = {
	FRAME = FRAME, NIL = NIL, server = server, rec = rec, own_sources = own_sources, methods = methods,
	class_methods = class_methods, doubles = doubles, typed = typed, say_warning = say_warning,
	where_part = where_part, driven = driven, physics_events = physics_events, sounds = sounds,
	types = types, class = class, is_a = is_a, make = make, get = get, set = set, set_parent = set_parent, changed = changed, as_it_was = as_it_was,
	event = event, fire = fire, signal = signal, in_game = in_game, new_game = new_game, gap = gap, fail = fail,
	handle_of = handle_of, handle_meta = handle_meta, add_tag = add_tag, remove_tag = remove_tag,
	run_due = S.run_due, run_deferred = run_deferred, resume_on = resume_on, record_type = record_type, Content = Content,
	print = roblox_print,
	frame = function()
		return frame
	end,
	where = where,
	running = function()
		return current
	end,
	-- A frame on, for the sides alone, once the test is over.
	next_frame = function()
		frame += 1
	end,
	on = function(side, f, ...)
		local was = current
		current = side
		local ok, e = pcall(f, ...)
		current = was
		if not ok then
			error(e, 0)
		end
	end,
	watch = function(f)
		touched = f
	end,
}

-- Keeps a property that changes with another, which tells of both.
function S.inside.keep(i, r, key: string, v: any)
		if S.stir ~= nil then
			S.stir(r)
		end
	if r.props[key] ~= v then
		r.props[key] = v
		if touched ~= nil and r.side == server then
			touched(i, r, key)
		end
	end
end
S.values = require("./values")(S, {
	own_sources = own_sources, doubles = doubles,
	data = data, fail = fail, gap = gap, f32 = f32, NIL = NIL, kept_as_read = kept_as_read,
	worked = require("./worked")(S, {
		own_sources = own_sources,
		server = server, rec = rec, fail = fail, gap = gap, f32 = f32, NIL = NIL, get = get, set = set, set_parent = set_parent, methods = methods, class_methods = class_methods,
		font = function(item)
			return S.Font.fromEnum(item)
		end,
		where_part = where_part, under = under, orientation = orientation, needs_physics = needs_physics, fire = fire, in_game = in_game, full_name = full_name,
		changed = changed,
		keep = S.inside.keep,
	}),
})
require("./calls")(S)
require("./hands")(S)
require("./together")(S, S.inside)
require("./body")(S)
require("./ground")(S)
-- All that the game names, so that nobody can write into the list of enums.
for name in data.enums do
	local _ = Enum[name]
end
table.freeze(Enum)

return S
