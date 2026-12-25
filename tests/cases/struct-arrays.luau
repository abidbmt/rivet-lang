-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_text_Mob, rivet_text_Mob_, rivet_text_string

@native local function rivet_text_list_int(value: {any})
	local parts: {any} = {}

	for _, item: number in value do
		table.insert(parts, `{item}`)
	end

	return "[" .. table.concat(parts, ", ") .. "]"
end

local function rivet_text_Pair(value: {any})
	return `Pair(a: {value[1]}, b: {rivet_text_Mob(value[2])})`
end

function rivet_text_Mob(value: {any}?)
	return if value ~= nil then rivet_text_Mob_(value) else "nil"
end

function rivet_text_Mob_(value: {any})
	return `Mob(name: {rivet_quote(value[1])}, at: {value[2]}, speed: {value[3]}, owner: {rivet_text_Mob(value[4])}, left: {value[5]}, tag: {rivet_text_string(value[6])})`
end

function rivet_text_string(value: string?)
	return if value ~= nil then rivet_quote(value) else "nil"
end

local function Mob_hurt(self: {any}, by: number)
	local self_left: number = self[5] - by
	self[5] = self_left
	return self_left <= 0
end

local asked: number = 0

local function ask(what: string)
	asked += 1
	print(`{asked} {what}`)
	return asked
end

local function mob(name: string)
	if name == "" then
		return nil
	end

	return {name, 0, 1, nil, 10, nil}
end

local _1 = ask("left")
local _2 = `a{ask("name")}`
local _3 = ask("speed")
local first: {any} = {_2, 0, _3, nil, _1, nil}
print(`{first[1]} {first[5]} {first[3]} {first[6] or "no tag"}`)
local second: {any} = {"b", 0, 1, first, 10, nil}
local owner: {any}? = second[4]

if owner ~= nil then
	owner[6] = "seen"
end

local _4 = second[1]
local _6
local it: {any}? = second[4]

if it ~= nil then
	_6 = it[1]
else
	_6 = nil
end

local _5 = _6

if _5 == nil then
	_5 = "none"
end

print(_4 .. " " .. _5 .. " " .. (second[6] or "none") .. " " .. (first[6] or "none"))
second[6] = "late"
second[4] = nil
local _7 = second[1]
local _9
local it_: {any}? = second[4]

if it_ ~= nil then
	_9 = it_[1]
else
	_9 = nil
end

local _8 = _9

if _8 == nil then
	_8 = "none"
end

print(_7 .. " " .. _8 .. " " .. (second[6] or "none"))
print(`{Mob_hurt(first, 1)} {Mob_hurt(second, 10)}`)
local pair: {any} = {1, (mob("c"))}
local _10 = pair[1]
local _12
local it__: {any}? = pair[2]

if it__ ~= nil then
	_12 = it__[1]
else
	_12 = nil
end

local _11 = _12

if _11 == nil then
	_11 = "none"
end

print(`{_10} {_11} {({2, (mob(""))})[2] == nil}`)
local copy: {any} = table.clone(second)
copy[5] = 3
print(`{second[5]} {copy[5]} {copy[1]}`)
local by_name: {any} = {}

for _, one: {any} in {first, second, copy} do
	by_name[one[1]] = one
end

local _14
local it___: {any}? = by_name["b"]

if it___ ~= nil then
	_14 = it___[5]
else
	_14 = nil
end

local _13 = _14

if _13 == nil then
	_13 = 0
end

local _16
local it___4: {any}? = by_name[first[1]]

if it___4 ~= nil then
	_16 = it___4[3]
else
	_16 = nil
end

local _15 = _16

if _15 == nil then
	_15 = 0
end

print(`{_13} {_15} {by_name["z"] == nil}`)
local all: {any} = {first, second, copy}

local function _17(a: {any}, b: {any})
	return a[5] < b[5]
end

rivet_sort(all, _17)
local _18 = table.create(#all)

for _19, one: {any} in all do
	_18[_19] = one[5]
end

print(rivet_text_list_int(_18))
local _21
local _22 = nil

for _, one: {any} in all do
	if one[5] == 3 then
		_22 = one
		break
	end
end

local it___5: {any}? = _22

if it___5 ~= nil then
	_21 = it___5[1]
else
	_21 = nil
end

local _20 = _21

if _20 == nil then
	_20 = "none"
end

local _24
local _25 = nil
local _26 = math.huge

for _, one: {any} in all do
	local _27 = one[3]

	if _27 < _26 then
		_25, _26 = one, _27
	end
end

local it___6: {any}? = _25

if it___6 ~= nil then
	_24 = it___6[1]
else
	_24 = nil
end

local _23 = _24

if _23 == nil then
	_23 = "none"
end

print(_20 .. " " .. _23)

local function said(order: {any})
	local _28 = order[1]

	if _28 == "Follow" then
		local who = order[2]
		return "follow " .. who[1]
	else
		local at, who = order[2], order[3]
		return `stay {at} {(if who ~= nil then who[1] else nil) or "alone"}`
	end
end

print(said({"Follow", first}))
print(said({"Stay", 4, nil}))

@native local function held_by(boxes: {any}, label: string)
	local _29 = nil

	for _, box: {any} in boxes do
		if box[1] == label then
			_29 = box
			break
		end
	end

	local it___8: {any}? = _29

	if it___8 ~= nil then
		return it___8[2]
	else
		return nil
	end
end

local boxes: {any} = {{"x", first}, {"y", second}}
local _31
local it___9: {any}? = held_by(boxes, "y")

if it___9 ~= nil then
	_31 = it___9[1]
else
	_31 = nil
end

local _30 = _31

if _30 == nil then
	_30 = "none"
end

print(`{_30} {held_by(boxes, "z") == nil}`)
print(rivet_text_Pair({5, nil}))
print(rivet_text_Pair({6, nil}))
