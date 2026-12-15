-- A `print` or `warn` of a string with values is a structured line on a
-- real server: the text it always was, and beside it, in MessageOut's
-- context, each value under its text as written. Each handler's memory goes
-- under the name the MicroProfiler shows, set as it starts and reset as it
-- ends. tests/roblox/run.py builds tests/cases/logs.rivet and runs it.
local real = game
local seen = {}
local listening = real:GetService("LogService").MessageOut:Connect(function(message, kind, context)
	table.insert(seen, { message = message, kind = kind, context = context })
end)

-- The program's `debug` names each category it is given, and what was set
-- when it resets: setting it again gives back the one before.
local real_debug = debug
local categories = {}
local debug = setmetatable({
	setmemorycategory = function(name)
		table.insert(categories, "set " .. name)
		return real_debug.setmemorycategory(name)
	end,
	resetmemorycategory = function()
		table.insert(categories, "reset from " .. tostring(real_debug.setmemorycategory("rivet-check")))
		real_debug.resetmemorycategory()
	end,
}, { __index = real_debug })

{{SERVERS}}

local function program(game, Instance, expose)
{{PROGRAM}}
end

local A = server()
program(A.game, A.Instance, function() end)
local ava = A.player(9921, "Ava")
A.join(ava)
task.wait()
A.fire("buy", ava, "sword", 5)
A.fire("buy", ava, "shield", 7)
task.wait()
listening:Disconnect()

local failed = 0
local function check(what, ok)
	if not ok then
		failed += 1
	end
	print((if ok then "ok    " else "FAIL  ") .. what)
end
-- The last line of this text.
local function line(text)
	for i = #seen, 1, -1 do
		if seen[i].message == text then
			return seen[i]
		end
	end
	return nil
end
local function shown(context)
	if type(context) ~= "table" then
		return tostring(context)
	end
	local parts = {}
	for k, v in context do
		table.insert(parts, `{k} = {if type(v) == "string" then `"{v}"` else tostring(v)}`)
	end
	table.sort(parts)
	return table.concat(parts, ", ")
end

local refused = line("could not buy sword: 5 coins, needs 9")
check("a warning with values writes its text, in the remote and at the top", refused ~= nil and #seen > 0)
print(refused and shown(refused.context))
check("as a warning", refused ~= nil and refused.kind == Enum.MessageType.MessageWarning)
check("with each value under its name", refused ~= nil and shown(refused.context) == 'coins = 5, item = "sword", price = 9')
local bought = line("Ava bought shield for 4, 3 left")
print(bought and shown(bought.context))
check("a print with values writes its text, as output", bought ~= nil and bought.kind == Enum.MessageType.MessageOutput)
check("a value's key is its text as written", bought ~= nil and shown(bought.context) == 'coins - price = 3, item = "shield", player.Name = "Ava", price = 4')
local braces = line("braces {as written}, a } alone, and 3 3")
print(braces and shown(braces.context))
check("a brace of the string's own is written as it is", braces ~= nil and shown(braces.context) == "1 + 2 = 3")
local listed = line('2 things on sale: ["shield": 4, "sword": 9], open true')
print(listed and shown(listed.context))
check(
	"a value that isn't a string or a number goes in as Rivet shows it",
	listed ~= nil
		and listed.context["prices.len()"] == 2
		and listed.context.prices == '["shield": 4, "sword": 9]'
		and listed.context["true"] == "true"
)
local plain = line("no values")
check("a string without values is a plain line", plain ~= nil and (plain.context == nil or next(plain.context) == nil))

for _, c in categories do
	print(c)
end
local function has(c)
	return table.find(categories, c) ~= nil
end
check("a remote's run goes under its name", has("set remote `buy`") and has("reset from remote `buy`"))
check("and an `on` block's under its place", has("set `on` at logs.rivet:14") and has("reset from `on` at logs.rivet:14"))
check("each run is set and reset", #categories == 6)
print(if failed == 0 then "all passed" else `{failed} failed`)
