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

local function rivet_entity(name: string, keys: { string }): any
	local e: any = { 0, 0, {}, {}, {}, name, keys }

	for _, k in keys do
		e[k] = {}
	end

	return e
end

local function rivet_remove(e: any, h: number)
	local s = h % 16777216
	local ids = e[5]

	if ids[s] ~= h then
		return
	end

	ids[s] = false
	e[2] -= 1
	local free = e[3]
	free[#free + 1] = s

	for _, k in e[7] do
		e[k][s] = nil
	end
end

local function rivet_has(e: any, h: number): boolean
	return e[5][h % 16777216] == h
end

local function rivet_slot(e: any, h: number, ...): number
	local s = h % 16777216

	if e[5][s] == h then
		return s
	end

	error(`this {e[6]} was removed`, 2)
end

local Mote = rivet_entity("Mote", {"age"})
local Mote_age = Mote.age

local function rivet_add_Mote(v1)
	local free = Mote[3]
	local s = #free

	if s > 0 then
		local f = free[s]
		free[s] = nil
		s = f
	else
		s = Mote[1] + 1
		Mote[1] = s
	end

	Mote[2] += 1
	local n = (Mote[4][s] or 0) + 1
	Mote[4][s] = n
	local h = s + n * 16777216
	Mote[5][s] = h
	Mote_age[s] = v1
	return h
end

local log: {any} = {}

@native local function note(text: string)
	table.insert(log, text)
	print(text)
end

local function open_shop(stock: number)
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

@native local function first_free(seats: {any})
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

@native local function price(name: string)
	if name == "" then
		return {rivet_err, "no name"}
	end

	return string.len(name)
end

@native local function total(names: {any})
	local sum: number = 0

	local _8 = rivet_defer(function()
		note(`total so far {sum}`)
	end)

	for _, name: string in names do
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

local function last(text: string)
	local shown: string = text

	local _12 = rivet_defer(function()
		shown = "changed after"
	end)

	local _13 = shown
	rivet_done(_12)
	return _13
end

local function round(players: number)
	local _14 = rivet_defer(function()
		note("round over")
	end)

	local leader: string = if players > 1 then "Ava" else nil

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

@native local function sweep()
	local seen: number = 0

	do
		local _16 = Mote[5]

		for _17 = 1, Mote[1] do
			local mote = _16[_17]

			if mote then
				local _18 = rivet_defer(function()
					if Mote_age[rivet_slot(Mote, mote)] > 2 then
						rivet_remove(Mote, mote)
					end
				end)

				if Mote_age[rivet_slot(Mote, mote)] == 1 then
					rivet_done(_18)
					continue
				end

				if true then
					local _19 = rivet_defer(function()
						Mote_age[rivet_slot(Mote, mote)] += 1
					end)

					seen += 1
					rivet_done(_19)
				end

				if Mote_age[rivet_slot(Mote, mote)] > 4 then
					rivet_done(_18)
					break
				end

				Mote_age[rivet_slot(Mote, mote)] += 1
				rivet_done(_18)
			end
		end
	end

	return seen
end

print(open_shop(0))
print(open_shop(3))
print(first_free({true, false}) or -1)
print(first_free({true, true, true, false}) or -1)
local _20 = total({"axe", "rope"})

if type(_20) == "table" then
	_20 = -1
end

print(_20)
local _21 = total({"axe", "", "rope"})

if type(_21) == "table" then
	_21 = -1
end

print(_21)
print(last("given back"))
round(1)
round(2)
print(#log)

for age = 0, 5 do
	rivet_add_Mote(age)
end

print(`seen {sweep()}, {Mote[2]} left`)
print(`seen {sweep()}, {Mote[2]} left`)
return nil
