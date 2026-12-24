-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local Man = rivet_entity("Man", {"at", "side", "out"})
local Man_at, Man_side, Man_out = Man.at, Man.side, Man.out

local function rivet_add_Man(v1, v2, v3)
	local free = Man[3]
	local s = #free

	if s > 0 then
		local f = free[s]
		free[s] = nil
		s = f
	else
		s = Man[1] + 1
		Man[1] = s
	end

	Man[2] += 1
	local n = (Man[4][s] or 0) + 1
	Man[4][s] = n
	local h = s + n * 16777216
	Man[5][s] = h
	Man_at[s] = v1
	Man_side[s] = v2
	Man_out[s] = v3
	return h
end

local function rivet_text_number(value: number?)
	return if value ~= nil then `{value}` else "nil"
end

@native local function rivet_text_list_number(value: {any})
	local parts: {any} = {}

	for _, item: number in value do
		table.insert(parts, `{item}`)
	end

	return "[" .. table.concat(parts, ", ") .. "]"
end

local function stand()
	return {rivet_add_Man(4, 1, false), rivet_add_Man(1, 2, false), rivet_add_Man(7, 1, false), rivet_add_Man(2, 1, true)}
end

@native local function nearest(men: {any}, me, me_slot)
	if not me_slot then
		me_slot = me % 16777216

		if Man[5][me_slot] ~= me then
			me_slot = nil
		end
	end

	local _1 = nil
	local _2 = math.huge

	for _, man in men do
		local man_slot = man % 16777216

		if Man[5][man_slot] ~= man then
			man_slot = nil
		end

		local far: number = math.abs(Man_at[man_slot or rivet_slot(Man, man)] - Man_at[me_slot or rivet_slot(Man, me)])

		if not (man == me or Man_out[man_slot] or Man_side[man_slot] ~= Man_side[me_slot]) then
			if far < _2 then
				_1, _2 = man, far
			end
		end
	end

	return _1
end

@native local function beside(men: {any}, me, me_slot)
	if not me_slot then
		me_slot = me % 16777216

		if Man[5][me_slot] ~= me then
			me_slot = nil
		end
	end

	local _3 = {}
	local _4 = 0

	for _, man in men do
		local man_slot = man % 16777216

		if Man[5][man_slot] ~= man then
			man_slot = nil
		end

		if rivet_has(Man, man) and Man_side[man_slot or rivet_slot(Man, man)] == Man_side[me_slot or rivet_slot(Man, me)] and not Man_out[man_slot or rivet_slot(Man, man)] and Man_at[man_slot or rivet_slot(Man, man)] ~= Man_at[me_slot or rivet_slot(Man, me)] then
			_4 += 1
			_3[_4] = man
		end
	end

	return _3
end

local men: {any} = stand()
local _5
local it = nearest(men, men[1] or rivet_past_end(men, 1))

if it ~= nil then
	_5 = Man_at[rivet_slot(Man, it)]
else
	_5 = nil
end

print(rivet_text_number(_5))
print(#beside(men, men[1] or rivet_past_end(men, 1)))
local _6 = false

for _, man in men do
	local man_slot = man % 16777216

	if Man[5][man_slot] ~= man then
		man_slot = nil
	end

	if Man_at[man_slot or rivet_slot(Man, man)] > 6 and Man_side[man_slot] == 1 then
		_6 = true
		break
	end
end

print(_6)
local _7 = true

for _, man in men do
	local man_slot = man % 16777216

	if Man[5][man_slot] ~= man then
		man_slot = nil
	end

	if not (Man_at[man_slot or rivet_slot(Man, man)] > 0 and Man_side[man_slot] < 3) then
		_7 = false
		break
	end
end

print(_7)
local _8 = 0

for _, man in men do
	local man_slot = man % 16777216

	if Man[5][man_slot] ~= man then
		man_slot = nil
	end

	if Man_at[man_slot or rivet_slot(Man, man)] < 5 and not Man_out[man_slot] then
		_8 += 1
	end
end

print(_8)

@native local function fall(men: {any}, me)
	local _9 = 0

	for _, man in men do
		local man_slot = man % 16777216

		if Man[5][man_slot] ~= man then
			man_slot = nil
		end

		if rivet_has(Man, me) and Man_at[man_slot or rivet_slot(Man, man)] > Man_at[rivet_slot(Man, me)] then
			rivet_remove(Man, me)
			_9 += 1
			continue
		end

		if rivet_has(Man, me) and Man_at[man_slot or rivet_slot(Man, man)] < Man_at[rivet_slot(Man, me)] then
			_9 += 1
		end
	end

	return _9
end

print(fall(men, men[1] or rivet_past_end(men, 1)))
print(`{Man[2]} {rivet_has(Man, men[1] or rivet_past_end(men, 1))}`)
rivet_add_Man(50, 9, false)

do
	local _10 = 0

	for _11 = 1, #men do
		local man = men[_11]
		local man_slot = man % 16777216

		if Man[5][man_slot] ~= man then
			man_slot = nil
		end

		if rivet_has(Man, man) and Man_at[man_slot or rivet_slot(Man, man)] < 5 and Man_side[man_slot or rivet_slot(Man, man)] < 3 then
			_10 += 1
			men[_10] = man
		end
	end

	for _11 = #men, _10 + 1, -1 do
		men[_11] = nil
	end
end

print(#men)
local all: {any} = stand()
rivet_remove(Man, all[2] or rivet_past_end(all, 2))
rivet_add_Man(60, 1, false)
local _12 = table.create(#all)

for _13, man in all do
	local man_slot = man % 16777216

	if Man[5][man_slot] ~= man then
		man_slot = nil
	end

	_12[_13] = if rivet_has(Man, man) then Man_at[man_slot or rivet_slot(Man, man)] + Man_side[man_slot] else -1
end

print(rivet_text_list_number(_12))
print(#beside(all, all[1] or rivet_past_end(all, 1)))
local _14 = false

for _, man in all do
	local man_slot = man % 16777216

	if Man[5][man_slot] ~= man then
		man_slot = nil
	end

	if Man_at[man_slot or rivet_slot(Man, man)] == 60 and Man_side[man_slot] == 1 then
		_14 = true
		break
	end
end

print(not _14)
