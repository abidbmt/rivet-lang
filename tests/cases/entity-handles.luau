--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from entity-handles.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local function rivet_nonzero(n: number, op: string, ...): number
	if n == 0 then
		error(`an int {op} by 0`, 2)
	end

	return n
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

local Unit = rivet_entity("Unit", {"id", "x", "hp"})
local Unit_id, Unit_x, Unit_hp = Unit.id, Unit.x, Unit.hp

local function rivet_add_Unit(v1, v2, v3)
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
	Unit_x[s] = v2
	Unit_hp[s] = v3
	return h
end

local units: {any} = {rivet_add_Unit(1, 0, 3), rivet_add_Unit(2, 4, 1), rivet_add_Unit(3, 9, 2)}

@native local function spread(list: {any})
	local moved: number = 0

	for _, unit in list do
		local unit_slot = unit % 16777216

		if Unit[5][unit_slot] ~= unit then
			unit_slot = nil
		end

		for _, other in list do
			local other_slot = other % 16777216

			if Unit[5][other_slot] ~= other then
				other_slot = nil
			end

			if Unit_id[other_slot or rivet_slot(Unit, other)] == Unit_id[unit_slot or rivet_slot(Unit, unit)] then
				continue
			end

			local _1: number = Unit_x[unit_slot] - Unit_x[other_slot]

			if -5 < _1 and _1 < 5 then
				Unit_x[unit_slot] += if Unit_id[unit_slot] < Unit_id[other_slot] then -1 else 1
				moved += 1
			end
		end
	end

	return moved
end

print(spread(units))

for _, unit in units do
	local unit_slot = unit % 16777216

	if Unit[5][unit_slot] ~= unit then
		unit_slot = nil
	end

	print(`{Unit_id[unit_slot or rivet_slot(Unit, unit)]} at {Unit_x[unit_slot]}, {Unit_hp[unit_slot]} hp`)
end

@native local function find(id: number)
	for _, unit in units do
		if Unit_id[rivet_slot(Unit, unit)] == id then
			return unit
		end
	end

	return nil
end

local function heal(id: number)
	local unit = find(id)

	if unit == nil then
		return
	end

	local unit_slot = unit % 16777216

	if Unit[5][unit_slot] ~= unit then
		unit_slot = nil
	end

	Unit_hp[unit_slot or rivet_slot(Unit, unit)] += 1
	print(`{Unit_id[unit_slot]}: {Unit_hp[unit_slot]} hp`)
end

heal(2)

local function recruit(id: number)
	local unit = rivet_add_Unit(id, 0, 1)
	local unit_slot = unit % 16777216
	Unit_x[unit_slot] = id * 2
	Unit_hp[unit_slot] += id
	return unit
end

local fourth = recruit(4)
print(`{Unit_id[rivet_slot(Unit, fourth)]} at {Unit_x[rivet_slot(Unit, fourth)]}, {Unit_hp[rivet_slot(Unit, fourth)]} hp`)

local function hurt(target, target_slot)
	if not target_slot then
		target_slot = target % 16777216

		if Unit[5][target_slot] ~= target then
			target_slot = nil
		end
	end

	Unit_hp[target_slot or rivet_slot(Unit, target)] -= 1

	if Unit_hp[target_slot] <= 0 then
		rivet_remove(Unit, target)
	end
end

@native local function strike(unit, target, unit_slot, target_slot)
	if not unit_slot then
		unit_slot = unit % 16777216

		if Unit[5][unit_slot] ~= unit then
			unit_slot = nil
		end
	end

	if not target_slot then
		target_slot = target % 16777216

		if Unit[5][target_slot] ~= target then
			target_slot = nil
		end
	end

	if Unit_hp[unit_slot or rivet_slot(Unit, unit)] > 0 then
		hurt(target, target_slot)
	end
end

@native local function fight(list: {any})
	local list_len: number = #list

	for _, unit in list do
		local unit_slot = unit % 16777216

		if Unit[5][unit_slot] ~= unit then
			unit_slot = nil
		end

		print("turn")
		local _2 = Unit_id[unit_slot or rivet_slot(Unit, unit)] % (if list_len == 0 then rivet_nonzero(0, "%") else list_len) + 1
		local target = list[_2] or rivet_past_end(list, _2)
		strike(unit, target, unit_slot)
		strike(unit, target)
		print(`{Unit_id[rivet_slot(Unit, unit)]}: {Unit_hp[rivet_slot(Unit, unit)]} hp, target there: {rivet_has(Unit, target)}`)
	end
end

print(Unit[2])
fight(units)
return nil
