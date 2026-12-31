-- What goes from server to server: which topics and messages are refused, with which words, and what arrives.
local M = game:GetService("MessagingService")
local function tell(v: any): string
	if typeof(v) == "table" then
		local out = {}
		for k, one in v do
			table.insert(out, `{k}={if k == "Sent" then typeof(one) else tell(one)}`)
		end
		table.sort(out)
		return `\{{table.concat(out, ", ")}\}`
	end
	return if typeof(v) == "string" and #v > 200 then `{#v} letters` else tostring(v)
end
local function try(name: string, f, ...: any)
	local r = table.pack(pcall(f, ...))
	for n = 2, r.n do
		r[n] = tell(r[n]) :: any
	end
	print(`{name} = {table.concat({ tostring(r[1]), table.unpack(r :: any, 2, r.n) }, " ")}`)
end
local function publish(topic: any, message: any)
	return M:PublishAsync(topic, message)
end
local key = tostring(math.random(1, 1e9))
local long = string.rep("t", 81)
local got = {}
local heard = M:SubscribeAsync(key, function(message)
	table.insert(got, tell(message))
end)
print("subscribes =", typeof(heard), (heard :: any).Connected)
try("an empty topic", publish, "", 1)
try("a topic of 80 letters", publish, string.sub(long, 1, 80), 1)
try("a topic of 81 letters", publish, long, 1)
try("a topic of 81 letters, too long a message", publish, long, string.rep("x", 1025))
try("a topic that is no text", publish, 5, 1)
try("no topic", publish, nil, 1)
try("a table as topic", publish, {}, 1)
try("hears an empty topic", function()
	return M:SubscribeAsync("", function() end)
end)
try("hears a topic of 81 letters", function()
	return M:SubscribeAsync(long, function() end)
end)
try("hears without a function", function()
	return (M :: any):SubscribeAsync(key)
end)
try("hears with a text", function()
	return (M :: any):SubscribeAsync(key, "x")
end)
for _, many in { 1000, 1021, 1022, 1023, 1024, 1025 } do
	try(`{many} letters`, publish, key, string.rep("x", many))
end
-- The most that is taken of a kind.
local function most(name: string, from: number, to: number, make: (number) -> any)
	local why
	while from < to do
		local n = (from + to + 1) // 2
		local ok, said = pcall(publish, key, make(n))
		if ok then
			from = n
		else
			to, why = n - 1, said
		end
	end
	print(`the most: {name} = {from}, then {why}`)
end
most("a text in a list", 1000, 1040, function(n)
	return { string.rep("x", n) }
end)
most("a text in a map", 1000, 1040, function(n)
	return { ab = string.rep("x", n) }
end)
most("quotes in a list", 480, 1040, function(n)
	return { string.rep('"', n) }
end)
-- Of 539 and 540 new lines Roblox takes one message and not the next, the same one (31 December 2026).
for _, kind in { { "new lines", "\n" }, { "quotes", '"' } } do
	local name, one = kind[1], kind[2]
	try(`530 {name}`, publish, key, string.rep(one, 530))
	try(`550 {name}`, publish, key, string.rep(one, 550))
end
most("letters of two bytes in a list", 160, 520, function(n)
	return { string.rep("é", n) }
end)
try("quotes count twice", publish, key, string.rep('"', 600))
try("letters of two bytes", publish, key, string.rep("é", 505))
try("letters of two bytes, more", publish, key, string.rep("é", 520))
local list = {}
for n = 1, 300 do
	list[n] = 100 + n
end
try("a long list", publish, key, list)
try("nothing", publish, key, nil)
try("no message", function()
	return (M :: any):PublishAsync(key)
end)
try("a number", publish, key, 5.5)
try("nan", publish, key, 0 / 0)
try("a switch", publish, key, true)
try("a list", publish, key, { 1, "two", false })
try("a map", publish, key, { a = 1, b = { c = 2 } })
try("a map and a list", publish, key, { 1, a = 1 })
try("a list with a hole", publish, key, { 1, nil, 3 })
try("numbers as keys", publish, key, { [5] = 1, [9] = 2 })
try("an empty table", publish, key, {})
try("a function", publish, key, function() end)
try("a thread", publish, key, coroutine.create(function() end))
try("an Instance", publish, key, workspace)
try("a vector", publish, key, Vector3.new(1, 2, 3))
try("a color in a table", publish, key, { b = Color3.new(1, 1, 1) })
try("a function in a table", publish, key, { b = function() end })
try("an Instance in a table", publish, key, { b = workspace })
try("an enum", publish, key, Enum.KeyCode.A)
try("letters that are none", publish, key, "\255")
try("letters that are none in a table", publish, key, { a = "\255" })
try("a key that is none", publish, key, { ["\255"] = 1 })
local round: any = {}
round.round = round
try("a table in itself", publish, key, round)
try("many", function()
	return (M :: any):PublishAsync(key, "a", "b")
end)
