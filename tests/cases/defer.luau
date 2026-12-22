--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from defer.av at -O1. Edit the Anvil file, not this one.
local anvil_pending = setmetatable({}, { __mode = "k" })

local function anvil_defer(f: () -> ()): () -> ()
	local co = coroutine.running()
	local list = anvil_pending[co]

	if list == nil then
		anvil_pending[co] = { f }
	else
		table.insert(list, f)
	end

	return f
end

local function anvil_done(f: () -> ())
	local list = anvil_pending[coroutine.running()]

	while true do
		local g = table.remove(list)
		g()

		if g == f then
			return
		end
	end
end

local anvil_err = table.freeze({})

local function anvil_result_eq(a: any, b: any): boolean
	local err = type(a) == "table" and a[1] == anvil_err

	if err ~= (type(b) == "table" and b[1] == anvil_err) then
		return false
	end

	if err then
		return a[2] == b[2]
	end

	return a == b
end

local function anvil_entity(name: string, keys: { string }): any
	local e: any = { 0, 0, {}, {}, {}, name, keys }

	for _, k in keys do
		e[k] = {}
	end

	return e
end

local function anvil_remove(e: any, h: number)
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

local function anvil_has(e: any, h: number): boolean
	return e[5][h % 16777216] == h
end

local function anvil_slot(e: any, h: number, ...): number
	local s = h % 16777216

	if e[5][s] == h then
		return s
	end

	error(`this {e[6]} was removed`, 2)
end

local Mote = anvil_entity("Mote", {"age"})
local Mote_age = Mote.age

local function anvil_add_Mote(v1)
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

	local _1 = anvil_defer(function()
		note("close")
	end)

	if stock == 0 then
		anvil_done(_1)
		return 0
	end

	local _2 = anvil_defer(function()
		note("count the till")
	end)

	local _3 = stock * 2
	anvil_done(_1)
	return _3
end

@native local function first_free(seats: {any})
	local _4 = anvil_defer(function()
		note("seats checked")
	end)

	for i: number, taken: boolean in seats do
		local _5 = anvil_defer(function()
			note(`seat {i} looked at`)
		end)

		if taken then
			anvil_done(_5)
			continue
		end

		if i > 2 then
			anvil_done(_5)
			break
		end

		local _6 = i
		anvil_done(_4)
		return _6
	end

	anvil_done(_4)
	return nil
end

@native local function price(name: string)
	if name == "" then
		return {anvil_err, "no name"}
	end

	return string.len(name)
end

@native local function total(names: {any})
	local sum: number = 0

	local _7 = anvil_defer(function()
		note(`total so far {sum}`)
	end)

	for _, name: string in names do
		local _8 = sum
		local _9 = price(name)

		if type(_9) == "table" then
			anvil_done(_7)
			return _9
		end

		sum = _8 + _9
	end

	local _10 = sum
	anvil_done(_7)
	return _10
end

local function last(text: string)
	local shown: string = text

	local _11 = anvil_defer(function()
		shown = "changed after"
	end)

	local _12 = shown
	anvil_done(_11)
	return _12
end

local function round(players: number)
	local _13 = anvil_defer(function()
		note("round over")
	end)

	local leader: string = if players > 1 then "Ava" else nil

	if leader == nil then
		anvil_done(_13)
		return
	end

	local _14 = anvil_defer(function()
		note(leader .. " steps down")
	end)

	note(leader .. " leads")
	anvil_done(_13)
end

@native local function sweep()
	local seen: number = 0

	do
		local _15 = Mote[5]

		for _16 = 1, Mote[1] do
			local mote = _15[_16]

			if mote then
				local _17 = anvil_defer(function()
					if Mote_age[anvil_slot(Mote, mote)] > 2 then
						anvil_remove(Mote, mote)
					end
				end)

				if Mote_age[anvil_slot(Mote, mote)] == 1 then
					anvil_done(_17)
					continue
				end

				if true then
					local _18 = anvil_defer(function()
						Mote_age[anvil_slot(Mote, mote)] += 1
					end)

					seen += 1
					anvil_done(_18)
				end

				if Mote_age[anvil_slot(Mote, mote)] > 4 then
					anvil_done(_17)
					break
				end

				Mote_age[anvil_slot(Mote, mote)] += 1
				anvil_done(_17)
			end
		end
	end

	return seen
end

print(open_shop(0))
print(open_shop(3))
print(first_free({true, false}) or -1)
print(first_free({true, true, true, false}) or -1)
local _19 = total({"axe", "rope"})

if type(_19) == "table" then
	_19 = -1
end

print(_19)
local _20 = total({"axe", "", "rope"})

if type(_20) == "table" then
	_20 = -1
end

print(_20)
print(last("given back"))
round(1)
round(2)
print(#log)

for age = 0, 5 do
	anvil_add_Mote(age)
end

print(`seen {sweep()}, {Mote[2]} left`)
print(`seen {sweep()}, {Mote[2]} left`)
return nil
