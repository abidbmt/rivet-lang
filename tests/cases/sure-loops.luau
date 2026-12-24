-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
@native local function rivet_text_list_int(value: {any})
	local parts: {any} = {}

	for _, item: number in value do
		table.insert(parts, `{item}`)
	end

	return "[" .. table.concat(parts, ", ") .. "]"
end

@native local function rivet_text_list_number(value: {any})
	local parts: {any} = {}

	for _, item: number in value do
		table.insert(parts, `{item}`)
	end

	return "[" .. table.concat(parts, ", ") .. "]"
end

@native local function sample(presses: {any}, last: {any}?, tick: number)
	local pressed: {any} = {}

	for i: number, count: number in presses do
		table.insert(pressed, if last == nil or (last.presses[i] or rivet_past_end(last.presses, i)) ~= count then tick else last.pressed[i] or rivet_past_end(last.pressed, i))
	end

	return {presses = presses, pressed = pressed}
end

local one: {any} = sample({1, 2}, nil, 5)
local two: {any} = sample({1, 3}, one, 6)
print(rivet_text_list_int(one.pressed))
print(rivet_text_list_int(two.pressed))

@native local function tested_first(man: {any}?, times: number)
	if man == nil then
		return -1
	end

	local sum: number = 0
	local man_at: number = man.at

	for _ = 1, times do
		sum += man_at * man_at
	end

	return sum
end

@native local function tested_inside(man: {any}?, times: number)
	local sum: number = 0

	for i = 1, times do
		if man ~= nil and i % 2 == 0 then
			local man_at_: number = man.at
			sum += man_at_ + man_at_
		end
	end

	return sum
end

@native local function tested_by_the_loop(man: {any}?, most: number)
	local n: number = 0

	if man ~= nil and n < man.at then
		local man_at__: number = man.at

		while man ~= nil and n < man_at__ do
			local _1 = n + (1 + man_at__ // most)
			if _1 * 0 ~= 0 then rivet_whole("math.floor") end
			n = _1
		end
	end

	return n
end

@native local function tested_in_a_list(men: {any}, man: {any}?)
	local _2 = 0

	for _, other: {any} in men do
		if man ~= nil and other.at < man.at then
			_2 += 1
		end
	end

	return _2
end

local ana: {any} = {name = "Ana", at = 6, foe = nil}
local men: {any} = {ana, {name = "Bo", at = 2, foe = nil}, {name = "Cy", at = 9, foe = nil}}
print(rivet_text_list_number({tested_first(nil, 3), tested_first(ana, 3)}))
print(rivet_text_list_number({tested_inside(nil, 4), tested_inside(ana, 4)}))
print(rivet_text_list_int({tested_by_the_loop(nil, 5), tested_by_the_loop(ana, 5)}))
print(rivet_text_list_int({tested_in_a_list(men, nil), tested_in_a_list(men, ana)}))
