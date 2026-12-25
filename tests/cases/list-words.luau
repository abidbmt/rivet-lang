-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local function rivet_text_string(value: string?)
	return if value ~= nil then rivet_quote(value) else "nil"
end

local men: {any} = {{"a", 5, true}, {"b", 2, true}, {"c", 1, false}, {"d", 2, true}}
local none: {any} = {}

@native local function near(men: {any}, at: number)
	local _1 = nil
	local _2 = math.huge

	for _, man: {any} in men do
		if not man[3] then
			continue
		end

		local away: number = math.abs(man[2] - at)

		if away > 4 then
			continue
		end

		if away < _2 then
			_1, _2 = man, away
		end
	end

	return _1
end

local function far(man: {any})
	return -man[2]
end

local function odd(man: {any})
	return man[2] % 2 == 1
end

local _3 = false

for _, man: {any} in men do
	if man[2] > 4 then
		_3 = true
		break
	end
end

print(_3)
local _4 = false

for _, man: {any} in men do
	if man[2] > 9 then
		_4 = true
		break
	end
end

print(_4)
local _5 = false

for _, man: {any} in none do
	if man[2] > 9 then
		_5 = true
		break
	end
end

print(_5)
local _6 = true

for _, man: {any} in men do
	if not (man[2] > 0) then
		_6 = false
		break
	end
end

print(_6)
local _7 = true

for _, man: {any} in men do
	if not man[3] then
		_7 = false
		break
	end
end

print(_7)
local _8 = true

for _, man: {any} in none do
	if not man[3] then
		_8 = false
		break
	end
end

print(_8)
local _9 = 0

for _, man: {any} in men do
	if man[2] == 2 then
		_9 += 1
	end
end

print(_9)
local _10 = 0

for _, _11 in none do
	if odd(_11) then
		_10 += 1
	end
end

print(_10)
local _12 = 0

for _, _13 in men do
	if odd(_13) then
		_12 += 1
	end
end

print(_12)
local _14 = false

for _, _15 in men do
	if odd(_15) then
		_14 = true
		break
	end
end

print(_14)
local _16 = true

for _, _17 in men do
	if not odd(_17) then
		_16 = false
		break
	end
end

print(_16)
local _18
local it: {any}? = men[1]

if it ~= nil then
	_18 = it[1]
else
	_18 = nil
end

print(rivet_text_string(_18))
local _19
local it_: {any}? = none[1]

if it_ ~= nil then
	_19 = it_[1]
else
	_19 = nil
end

print(rivet_text_string(_19))
local _20
local it__: {any}? = men[#men]

if it__ ~= nil then
	_20 = it__[1]
else
	_20 = nil
end

print(rivet_text_string(_20))
local _21
local it___: {any}? = none[#none]

if it___ ~= nil then
	_21 = it___[1]
else
	_21 = nil
end

print(rivet_text_string(_21))
local _22
local it___4: {any}? = near(men, 1)

if it___4 ~= nil then
	_22 = it___4[1]
else
	_22 = nil
end

print(rivet_text_string(_22))
local _23
local it___5: {any}? = near(men, 9)

if it___5 ~= nil then
	_23 = it___5[1]
else
	_23 = nil
end

print(rivet_text_string(_23))
local _24
local it___6: {any}? = near(none, 9)

if it___6 ~= nil then
	_24 = it___6[1]
else
	_24 = nil
end

print(rivet_text_string(_24))
local _25
local _26 = nil
local _27 = math.huge

for _, _28 in men do
	local _29 = far(_28)

	if _29 < _27 then
		_26, _27 = _28, _29
	end
end

local it___7: {any}? = _26

if it___7 ~= nil then
	_25 = it___7[1]
else
	_25 = nil
end

print(rivet_text_string(_25))
local _30
local _31 = nil
local _32 = math.huge

for _, man: {any} in men do
	local _33 = man[2]

	if _33 < _32 then
		_31, _32 = man, _33
	end
end

local it___8: {any}? = _31

if it___8 ~= nil then
	_30 = it___8[1]
else
	_30 = nil
end

print(rivet_text_string(_30))
local _34
local _35 = nil
local _36 = math.huge

for _, man: {any} in men do
	if man[3] then
		local _37 = man[2]

		if _37 < _36 then
			_35, _36 = man, _37
		end
	end
end

local it___9: {any}? = _35

if it___9 ~= nil then
	_34 = it___9[1]
else
	_34 = nil
end

print(rivet_text_string(_34))
local _38
local _39 = nil
local _40 = nil

for _, man: {any} in men do
	local _41 = man[1]

	if _40 == nil or _41 < _40 then
		_39, _40 = man, _41
	end
end

local it___10: {any}? = _39

if it___10 ~= nil then
	_38 = it___10[1]
else
	_38 = nil
end

print(rivet_text_string(_38))
local _42 = {}
local _43 = 0

for _, man: {any} in men do
	local twice: number = man[2] * 2

	if twice > 5 then
		continue
	end

	if man[3] then
		_43 += 1
		_42[_43] = man
	end
end

local some: {any} = _42
local _44 = table.create(#some)

for _45, man: {any} in some do
	if man[2] == 2 then
		_44[_45] = "two " .. man[1]
		continue
	end

	_44[_45] = man[1]
end

print(table.concat(_44, ", "))

@native local function _46(man: {any})
	local man_x: number = man[2]

	for i = 1, 3 do
		if man_x == i then
			return true
		end
	end

	return false
end

local _47 = false

for _, _48 in men do
	if _46(_48) then
		_47 = true
		break
	end
end

print(_47)
local _49 = 0

for _, man: {any} in men do
	local _50 = 0

	for _, other: {any} in men do
		if other[2] == man[2] then
			_50 += 1
		end
	end

	local mates: number = _50

	if mates > 1 then
		_49 += 1
	end
end

print(_49)
local _51 = nil

for _, man: {any} in men do
	local man_name: string = man[1]

	if man_name == "b" then
		_51 = man
		break
	end

	if man_name == "c" then
		_51 = man
		break
	end
end

local found: {any}? = _51
print(rivet_text_string(if found ~= nil then found[1] else nil))
local _53 = false

for _, man: {any} in men do
	if man[1] == "d" then
		_53 = true
		break
	end
end

local _52 = _53

if _52 then
	local _54 = false

	for _, _: {any} in none do
		_54 = true
		break
	end

	_52 = not _54
end

if _52 then
	print("both")
end

local function over(n: number)
	return if n > 1 then math.huge else 0 / 0
end

local _55 = nil
local _56 = math.huge

for _, man: {any} in men do
	local _57 = if man[2] > 1 then math.huge else 0 / 0

	if _57 < _56 then
		_55, _56 = man, _57
	end
end

print(_55 == nil)
local _58
local _59 = nil
local _60 = math.huge

for _, man: {any} in men do
	local man_x_: number = man[2]

	if not (man_x_ > 4) then
		local _61 = -man_x_

		if _61 < _60 then
			_59, _60 = man, _61
		end
	end
end

local it___12: {any}? = _59

if it___12 ~= nil then
	_58 = it___12[1]
else
	_58 = nil
end

print(rivet_text_string(_58))
local _62
local _63 = nil
local _64 = nil

for _, man: {any} in men do
	if man[2] > 4 then
		local _65 = man[1]

		if _64 == nil or _65 < _64 then
			_63, _64 = man, _65
		end
	end
end

local it___13: {any}? = _63

if it___13 ~= nil then
	_62 = it___13[1]
else
	_62 = nil
end

print(rivet_text_string(_62))
local _66
local _67 = nil
local _68 = nil

for _, man: {any} in men do
	local _69 = man[1]

	if _68 == nil or _69 < _68 then
		_67, _68 = man, _69
	end
end

local it___14: {any}? = _67

if it___14 ~= nil then
	_66 = it___14[1]
else
	_66 = nil
end

print(rivet_text_string(_66))

@native local function plain(men: {any}, from: number)
	local _70 = nil
	local _71 = math.huge

	for _, man: {any} in men do
		if man[3] then
			local man_x__: number = man[2]

			if man_x__ > from then
				if man_x__ < _71 then
					_70, _71 = man, man_x__
				end
			end
		end
	end

	return _70
end

local _72
local it___15: {any}? = plain(men, 2)

if it___15 ~= nil then
	_72 = it___15[1]
else
	_72 = nil
end

print(rivet_text_string(_72))
local _73
local it___16: {any}? = plain(men, 9)

if it___16 ~= nil then
	_73 = it___16[1]
else
	_73 = nil
end

print(rivet_text_string(_73))
