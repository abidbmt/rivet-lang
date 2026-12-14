--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from defer.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end
local rivet_pending = setmetatable({}, { __mode = "k" })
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
end
local rivet_err = table.freeze({})
local function rivet_result_eq(a: any, b: any): boolean
	local err = type(a) == "table" and a[1] == rivet_err
	if err ~= (type(b) == "table" and b[1] == rivet_err) then
		return false
	end
	if err then
		return a[2] == b[2]
	end
	return a == b
end
local log = {}
local function note(text)
	table.insert(log, text)
	print(text)
end
local function open_shop(stock)
	note("open")
	local _1 = rivet_defer(function()
		note("close")
	end)
	if stock == 0 then
		rivet_done(_1)
		return 0
	end
	local _2 = rivet_defer(function()
		note("count the till")
	end)
	local _3 = stock * 2
	rivet_done(_1)
	return _3
end
local function first_free(seats)
	local _4 = rivet_defer(function()
		note("seats checked")
	end)
	for i = 1, #seats do
		local _5 = rivet_defer(function()
			note(`seat {i} looked at`)
		end)
		local _6 = seats[i]
		if _6 == nil then rivet_past_end(seats, i) end
		if _6 then
			rivet_done(_5)
			continue
		end
		if i > 2 then
			rivet_done(_5)
			break
		end
		local _7 = i
		rivet_done(_4)
		return _7
	end
	rivet_done(_4)
	return nil
end
local function price(name)
	if name == "" then
		return {rivet_err, "no name"}
	end
	return string.len(name)
end
local function total(names)
	local sum = 0
	local _8 = rivet_defer(function()
		note(`total so far {sum}`)
	end)
	for _, name in names do
		local _9 = sum
		local _10 = price(name)
		if type(_10) == "table" then
			rivet_done(_8)
			return _10
		end
		sum = _9 + _10
	end
	local _11 = sum
	rivet_done(_8)
	return _11
end
local function last(text)
	local shown = text
	local _12 = rivet_defer(function()
		shown = "changed after"
	end)
	local _13 = shown
	rivet_done(_12)
	return _13
end
local function round(players)
	local _14 = rivet_defer(function()
		note("round over")
	end)
	local leader = if players > 1 then "Ava" else nil
	if leader == nil then
		rivet_done(_14)
		return
	end
	local _15 = rivet_defer(function()
		note(`{leader} steps down`)
	end)
	note(`{leader} leads`)
	rivet_done(_14)
end
print(open_shop(0))
print(open_shop(3))
print(first_free({true, false}) or -1)
print(first_free({true, true, true, false}) or -1)
local _16 = total({"axe", "rope"})
if type(_16) == "table" then
	_16 = -1
end
print(_16)
local _17 = total({"axe", "", "rope"})
if type(_17) == "table" then
	_17 = -1
end
print(_17)
print(last("given back"))
round(1)
round(2)
print(#log)
return nil
