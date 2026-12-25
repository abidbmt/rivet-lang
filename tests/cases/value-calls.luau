-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
@native local function each(items: {any}, run)
	for _, item in items do
		run(item)
	end
end

@native local function hurt(unit: {any})
	unit.hp -= 1
end

local function price(unit: {any}, rules: {any})
	local rules_worth = rules[1]
	local unit_hp: number = unit.hp
	local first: number = rules_worth(unit_hp)
	return first + unit_hp + rules_worth(unit_hp) + unit_hp
end

local function strike(unit: {any}, rules: {any})
	local unit_id: number = unit.id
	print(`{unit_id} has {unit.hp}`)
	rules[2](unit)
	print(`{unit_id} is struck: {unit.hp}`)
end

local function burn(unit: {any}, all: {any})
	local unit_id_: number = unit.id
	print(`{unit_id_} has {unit.hp}`)

	@native local function _1(one: {any})
		hurt(one)
	end

	each(all, _1)
	print(`{unit_id_} is burnt: {unit.hp}`)
end

local function rest(unit: {any}, rules: {any})
	local unit_id__: number = unit.id
	print(`{unit_id__} has {unit.hp}`)
	rules[3]()
	print(`{unit_id__} is awake: {unit.hp}`)
end

local function count(unit: {any}, by)
	local unit_id___: number = unit.id
	local unit_hp_: number = unit.hp
	print(`{unit_id___} has {unit_hp_}`)
	by(unit_hp_)
	print(`{unit_id___} has counted: {unit.hp}`)
end

local function _2(n: number)
	return n * 2
end

local function _3()
end

local rules: {any} = {_2, hurt, _3}
local _4 = {1, 2, 3, 4, 5}
local _5 = table.create(#_4)

for _6, i: number in _4 do
	_5[_6] = {id = i, hp = 3}
end

local units: {any} = _5
print(price(units[1] or rivet_past_end(units, 1), rules))
strike(units[1] or rivet_past_end(units, 1), rules)
burn(units[2] or rivet_past_end(units, 2), {units[2] or rivet_past_end(units, 2)})

local function ended()
	hurt(units[3] or rivet_past_end(units, 3))
	return 3
end

rules[3] = ended
rest(units[3] or rivet_past_end(units, 3), rules)

local function any_number(n: number)
	if n > 2.5 then
		hurt(units[4] or rivet_past_end(units, 4))
	end
end

count(units[4] or rivet_past_end(units, 4), any_number)

@native local function hidden(unit: {any}, n: number)
	for _ = 1, n do
		hurt(unit)
	end
end

local function told(unit: {any}, run)
	print(`{unit.id} has {unit.hp}`)
	run(unit, 1)
	print(`{unit.id} heard: {unit.hp}`)
end

told(units[5] or rivet_past_end(units, 5), hidden)
