-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
@native local function rivet_text_list_string(value: {any})
	local parts: {any} = {}

	for _, item: string in value do
		table.insert(parts, rivet_quote(item))
	end

	return "[" .. table.concat(parts, ", ") .. "]"
end

local function rivet_text_string(value: string?)
	return if value ~= nil then rivet_quote(value) else "nil"
end

@native local function rivet_text_list_int(value: {any})
	local parts: {any} = {}

	for _, item: number in value do
		table.insert(parts, `{item}`)
	end

	return "[" .. table.concat(parts, ", ") .. "]"
end

@native local function before_b(men: {any})
	local _1 = {}
	local _2 = 0

	for _, _3 in men do
		local man: {any} = _3
		local _4 = man[2]

		if _4 == nil then
			_2 += 1
			_1[_2] = _3
			continue
		end

		local man: {any} = _4

		if man[1] == "b" then
			_2 += 1
			_1[_2] = _3
		end
	end

	return _1
end

@native local function first_before_b(men: {any})
	local _5 = nil

	for _, _6 in men do
		local man: {any} = _6
		local _7 = man[2]

		if _7 == nil then
			continue
		end

		local man: {any} = _7

		if man[1] == "b" then
			_5 = _6
			break
		end
	end

	return _5
end

@native local function longest(men: {any})
	local _8 = nil
	local _9 = math.huge

	for _, _10 in men do
		local man: {any} = _10
		local _11 = man[2]

		if _11 == nil then
			if 0 < _9 then
				_8, _9 = _10, 0
			end

			continue
		end

		local man: {any} = _11
		local _12 = 0 - string.len(man[1])

		if _12 < _9 then
			_8, _9 = _10, _12
		end
	end

	return _8
end

@native local function keep_before_b(men: {any})
	do
		local _13 = men
		local _14 = 0

		for _15 = 1, #_13 do
			local _16 = _13[_15]
			local man: {any} = _16
			local _17 = man[2]

			if _17 == nil then
				_14 += 1
				_13[_14] = _16
				continue
			end

			local man: {any} = _17
			local man_name: string = man[1]

			for _, men: string in {"a", "b"} do
				if men == man_name then
					print("before " .. men)
				end
			end

			local men: string = man_name

			if men == "b" then
				_14 += 1
				_13[_14] = _16
			end
		end

		for _15 = #_13, _14 + 1, -1 do
			_13[_15] = nil
		end
	end
end

@native local function names(men: {any})
	local _18 = table.create(#men)

	for _19, man: {any} in men do
		_18[_19] = man[1]
	end

	return _18
end

local b: {any} = {"b", nil}
local a: {any} = {"a", b}
local c: {any} = {"ccc", a}
local d: {any} = {"d", c}
local all: {any} = {d, a, b, c}
print(rivet_text_list_string(names(before_b(all))))
local _20
local it: {any}? = first_before_b(all)

if it ~= nil then
	_20 = it[1]
else
	_20 = nil
end

print(rivet_text_string(_20))
local _21
local it_: {any}? = longest(all)

if it_ ~= nil then
	_21 = it_[1]
else
	_21 = nil
end

print(rivet_text_string(_21))
keep_before_b(all)
print(rivet_text_list_string(names(all)))
local mobs = {z = {}, left = {}, speed = {}}

@native local function step(dt: number)
	do
		local mobs_z: {number}, mobs_left: {number}, mobs_speed: {number} = mobs.z, mobs.left, mobs.speed
		local _22 = 0
		local _23 = #mobs_z

		for mob = 1, _23 do
			local mob_speed: number = mobs_speed[mob]
			local mob_z: number = mobs_z[mob] + mob_speed * dt
			mobs_z[mob] = mob_z
			local mob_left: number = mobs_left[mob] - dt
			mobs_left[mob] = mob_left

			if mob_left <= 0 then
				continue
			end

			if mob_speed > 9 then
				continue
			end

			for i = 1, 2 do
				if mob_left > i then
					print(`{mob_speed} has {i}`)
				end
			end

			if mob_z < 14 then
				_22 += 1

				if _22 ~= mob then
					mobs_z[_22] = mobs_z[mob]
					mobs_left[_22] = mobs_left[mob]
					mobs_speed[_22] = mobs_speed[mob]
				end
			end
		end

		for _24 = _23, _22 + 1, -1 do
			mobs_z[_24] = nil
			mobs_left[_24] = nil
			mobs_speed[_24] = nil
		end
	end
end

@native local function slow()
	do
		local mobs_z: {number}, mobs_left: {number}, mobs_speed: {number} = mobs.z, mobs.left, mobs.speed
		local _25 = 0
		local _26 = #mobs_z

		for _27 = 1, _26 do
			local mob = _27
			local mob: number = mobs_speed[mob]

			if mob < 5 then
				_25 += 1

				if _25 ~= _27 then
					mobs_z[_25] = mobs_z[_27]
					mobs_left[_25] = mobs_left[_27]
					mobs_speed[_25] = mobs_speed[_27]
				end
			end
		end

		for _28 = _26, _25 + 1, -1 do
			mobs_z[_28] = nil
			mobs_left[_28] = nil
			mobs_speed[_28] = nil
		end
	end
end

@native local function told()
	local out: {any} = {}

	do
		local mobs_z: {number}, mobs_left: {number}, mobs_speed: {number} = mobs.z, mobs.left, mobs.speed

		for mob = 1, #mobs_z do
			table.insert(out, `{mobs_speed[mob]} {mobs_z[mob]} {mobs_left[mob]}`)
		end
	end

	return out
end

for i = 1, 10 do
	do
		local _29 = i % 4
		local _30 = #mobs.z + 1
		mobs.z[_30] = 0
		mobs.left[_30] = _29
		mobs.speed[_30] = i
	end
end

for _ = 1, 3 do
	step(0.75)
	print(rivet_text_list_string(told()))
end

slow()
print(rivet_text_list_string(told()))

@native local function grow(list: {any}, by: number)
	if #list < 6 then
		table.insert(list, by)
	end

	return by % 2 == 1
end

@native local function odd(list: {any}, tags: {any})
	do
		local function _31(n: number)
			local _32 = (tags[n] or rivet_past_end(tags, n))[1]

			if _32 == nil then
				return n == 2
			end

			return grow(list, _32)
		end

		local _33 = 0
		local _35 = #list

		for _34 = 1, _35 do
			local _36 = list[_34]
			local _37 = _31(_36)
			if #list < _35 then rivet_taken("retain") end

			if _37 then
				_33 += 1
				list[_33] = _36
			end
		end

		for _34 = _35 + 1, #list do
			_33 += 1
			list[_33] = list[_34]
		end

		for _34 = #list, _33 + 1, -1 do
			list[_34] = nil
		end
	end

	return #list
end

local list: {any} = {1, 2, 3}
print(`{odd(list, {{5}, {nil}, {4}})} {rivet_text_list_int(list)}`)
