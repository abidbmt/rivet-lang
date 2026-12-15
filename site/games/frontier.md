# Frontier: a strategy game

A real-time strategy game for up to eight sides: gather food, wood, gold and stone, build a town, train an army, and break every other side's buildings, against players or the computer. The server runs the match in whole numbers ten times a second, 1,600 units at most, and tells each player only what their side sees.

## beside: What each player is told of the units
rivet: wire.rivet "pub fn unit_news"

Each player hears of the units their side sees: whole the first time, then only what changed, then that one is gone. Rivet packs the three lists for the remote, each field in the bytes its bounds need. By hand, the packing is written out field by field, and the reading on the client must match it byte for byte:

```luau
local function unitNews(match, number, sent)
	local watching = number < 1
	local fresh, moved, gone = {}, {}, {}

	for _, unit in match.units do
		if unit.hp <= 0 then
			continue
		end

		if not watching and not allied(match, number, unit.side) and not sees(match, number, cellOf(unit.x, unit.z)) then
			continue
		end

		local key = unitKey(unit)
		local was = sent[unit.id]

		if was == key then
			continue
		end

		sent[unit.id] = key

		if was == nil then
			table.insert(fresh, unit)
		else
			table.insert(moved, unit)
		end
	end

	for id in sent do
		local unit = match.byId[id]

		if unit and unit.hp > 0 and (watching or allied(match, number, unit.side) or sees(match, number, cellOf(unit.x, unit.z))) then
			continue
		end

		table.insert(gone, id)
		sent[id] = nil
	end

	local out = buffer.create(6 + #gone * 2 + #fresh * 10 + #moved * 8)
	local at = 0
	buffer.writeu16(out, at, #gone)
	buffer.writeu16(out, at + 2, #fresh)
	buffer.writeu16(out, at + 4, #moved)
	at += 6

	for _, id in gone do
		buffer.writeu16(out, at, id % 65536)
		at += 2
	end

	local function write(unit)
		buffer.writeu16(out, at, unit.id % 65536)
		buffer.writeu16(out, at + 2, math.clamp(unit.x // 16, 0, 2047))
		buffer.writeu16(out, at + 4, math.clamp(unit.z // 16, 0, 2047))
		buffer.writeu8(out, at + 6, unit.face % 16 * 8 + unit.act % 8)
		buffer.writeu8(out, at + 7, healthOf(unit))
		at += 8
	end

	for _, unit in fresh do
		buffer.writeu8(out, at, kindIndex[unit.kind])
		buffer.writeu8(out, at + 1, unit.side)
		at += 2
		write(unit)
	end

	for _, unit in moved do
		write(unit)
	end

	return out
end
```

## beside: The number that says two matches are the same
rivet: step.rivet "pub fn check_number"

The match is in ints, and Rivet's ints are exact at every optimization level, so a match played again from its seed and its commands gives the same number off Roblox, on a real server, interpreted and native. A test holds it to that. In Luau the same function is easy to write; what is hard is knowing that nothing in the simulation used a float, `math.random` or a map's order of keys.

```luau
local function checkNumber(match)
	local sum = match.tick

	local function mix(value)
		sum = (sum * 31 + value % 1000003 + 1000003) % 2147483647
	end

	for _, unit in match.units do
		mix(unit.id)
		mix(unit.x)
		mix(unit.z)
		mix(unit.hp)
		mix(unit.carry)
	end

	for _, building in match.buildings do
		mix(building.number)
		mix(building.hp)
		mix(building.built)
		mix(#building.queue)
	end

	for _, side in match.sides do
		mix(side.stock.food)
		mix(side.stock.wood)
		mix(side.stock.gold)
		mix(side.stock.stone)
		mix(side.pop)
		mix(side.score.kills)
	end

	return sum
end
```

## slip: A task no unit carries out
units.rivet: `        Haul(number) => haul(m, unit, number)` → ``

In Luau, a worker told to haul food from a mill does nothing, and stands there until someone sees it. Rivet says the `match` misses `Haul`.

## slip: The unit kept instead of what was sent
wire.rivet: `        sent[unit.id] = key` → `        sent[unit.id] = unit`

In Luau this runs, and every unit compares unequal to the number it was sent as, so each player is sent every unit they see, every step: the bytes grow tenfold and nothing breaks to say so. Rivet says the map holds ints.
