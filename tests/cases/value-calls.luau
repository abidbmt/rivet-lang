-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local Unit = rivet_entity("Unit", {"id", "hp"})
local Unit_id, Unit_hp = Unit.id, Unit.hp

local function rivet_add_Unit(v1, v2)
	local free = Unit[3]
	local s = #free

	if s > 0 then
		local f = free[s]
		free[s] = nil
		s = f
	else
		s = Unit[1] + 1
		Unit[1] = s
	end

	Unit[2] += 1
	local n = (Unit[4][s] or 0) + 1
	Unit[4][s] = n
	local h = s + n * 16777216
	Unit[5][s] = h
	Unit_id[s] = v1
	Unit_hp[s] = v2
	return h
end

@native local function each(items: {any}, run)
	for _, item in items do
		run(item)
	end
end

local function fall(unit)
	rivet_remove(Unit, unit)
end

local function price(unit, rules: {any}, unit_slot)
	if not unit_slot then
		unit_slot = unit % 16777216

		if Unit[5][unit_slot] ~= unit then
			unit_slot = nil
		end
	end

	local rules_worth = rules.worth
	local first: number = rules_worth(Unit_hp[unit_slot or rivet_slot(Unit, unit)])
	Unit_hp[unit_slot] += 1
	return first + rules_worth(Unit_hp[unit_slot]) + Unit_id[unit_slot]
end

local function strike(unit, rules: {any}, unit_slot)
	if not unit_slot then
		unit_slot = unit % 16777216

		if Unit[5][unit_slot] ~= unit then
			unit_slot = nil
		end
	end

	rivet_logs:Output("{unit.id} is struck", { ["unit.id"] = Unit_id[unit_slot or rivet_slot(Unit, unit)] })
	rules.struck(unit)
	rivet_logs:Output("{unit.id} stands", { ["unit.id"] = Unit_id[rivet_slot(Unit, unit)] })
end

local function clear(unit, all: {any}, unit_slot)
	if not unit_slot then
		unit_slot = unit % 16777216

		if Unit[5][unit_slot] ~= unit then
			unit_slot = nil
		end
	end

	rivet_logs:Output("{unit.id} is cleared", { ["unit.id"] = Unit_id[unit_slot or rivet_slot(Unit, unit)] })

	@native local function _1(one)
		rivet_remove(Unit, one)
	end

	each(all, _1)
	rivet_logs:Output("{unit.id} is left", { ["unit.id"] = Unit_id[rivet_slot(Unit, unit)] })
end

local function rest(unit, rules: {any}, unit_slot)
	if not unit_slot then
		unit_slot = unit % 16777216

		if Unit[5][unit_slot] ~= unit then
			unit_slot = nil
		end
	end

	rivet_logs:Output("{unit.id} rests", { ["unit.id"] = Unit_id[unit_slot or rivet_slot(Unit, unit)] })
	rules.after()
	rivet_logs:Output("{unit.id} is awake", { ["unit.id"] = Unit_id[rivet_slot(Unit, unit)] })
end

local function count(unit, by, unit_slot)
	if not unit_slot then
		unit_slot = unit % 16777216

		if Unit[5][unit_slot] ~= unit then
			unit_slot = nil
		end
	end

	rivet_logs:Output("{unit.id} counts", { ["unit.id"] = Unit_id[unit_slot or rivet_slot(Unit, unit)] })
	by(Unit_hp[rivet_slot(Unit, unit)])
	rivet_logs:Output("{unit.id} has counted", { ["unit.id"] = Unit_id[rivet_slot(Unit, unit)] })
end

local function _2(n: number)
	return n * 2
end

local function _3()
end

local rules: {any} = {worth = _2, struck = fall, after = _3}
local _4 = {1, 2, 3, 4, 5, 6}
local _5 = table.create(#_4)

for _6, i: number in _4 do
	_5[_6] = rivet_add_Unit(i, 3)
end

local units: {any} = _5
print(price(units[1] or rivet_past_end(units, 1), rules))

task.spawn(rivet_thread("`spawn` at value-calls.rivet:63", function()
	strike(units[1] or rivet_past_end(units, 1), rules)
end, true))

task.spawn(rivet_thread("`spawn` at value-calls.rivet:67", function()
	local units_item = units[2] or rivet_past_end(units, 2)
	clear(units_item, {units_item})
end, true))

local function ended()
	rivet_remove(Unit, units[3] or rivet_past_end(units, 3))
	return 3
end

rules.after = ended

task.spawn(rivet_thread("`spawn` at value-calls.rivet:78", function()
	rest(units[3] or rivet_past_end(units, 3), rules)
end, true))

local function any_number(n: number)
	if n > 2.5 then
		rivet_remove(Unit, units[4] or rivet_past_end(units, 4))
	end
end

task.spawn(rivet_thread("`spawn` at value-calls.rivet:88", function()
	count(units[4] or rivet_past_end(units, 4), any_number)
end, true))

@native local function hidden(unit, n: number)
	for _ = 1, n do
		rivet_remove(Unit, unit)
	end
end

local function told(unit, run, unit_slot)
	if not unit_slot then
		unit_slot = unit % 16777216

		if Unit[5][unit_slot] ~= unit then
			unit_slot = nil
		end
	end

	rivet_logs:Output("{unit.id} is told", { ["unit.id"] = Unit_id[unit_slot or rivet_slot(Unit, unit)] })
	run(unit, 1)
	rivet_logs:Output("{unit.id} heard", { ["unit.id"] = Unit_id[rivet_slot(Unit, unit)] })
end

task.spawn(rivet_thread("`spawn` at value-calls.rivet:105", function()
	told(units[5] or rivet_past_end(units, 5), hidden)
end, true))

print(Unit[2])
