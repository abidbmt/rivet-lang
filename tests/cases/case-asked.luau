-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local Doing_Walking = table.freeze({"Walking"})

local function state(man: {any})
	if man[1] == "Down" then
		return "down"
	end

	if man[1] == "Walking" and man[4] == 1 then
		return "walking south"
	end

	if man[1] ~= "Hitting" then
		return "not hitting"
	end

	return "hitting"
end

local function free(doing: {any}?)
	if doing ~= nil and doing[1] == "Hitting" then
		return "hits"
	end

	if doing == nil or doing[1] ~= "Down" then
		return "not down"
	end

	return "down"
end

local function whole(doing: {any}, next: number)
	return doing[1] == "Hitting" and doing[2] == "tree" and doing[3] == next
end

local man: {any} = {"Walking", false, false, 1}
print(state(man))
man[1], man[2], man[3] = "Down", 5, false
print(state(man))
print(man[1] == "Down")
print(man[1] ~= "Down")
print(man[1] == "Down" and man[2] == 5)
print(man[1] == "Down" and man[2] == 6)
man[1], man[2], man[3] = "Hitting", "tree", 3
print(state(man))
print(man[1] == "Hitting" and man[2] == "tree" and man[3] == 3)
print(man[1] ~= "Hitting" or man[2] ~= "tree" or man[3] ~= 3)
print(man[1] ~= "Hitting" or man[2] ~= "tree" or man[3] ~= 4)
print(free(nil))
print(free(Doing_Walking))
print(free({"Down", 1}))
print(free({"Hitting", "a", 1}))
print(whole({"Hitting", "tree", 2}, 2))
print(whole({"Hitting", "tree", 2}, 3))
print(whole(Doing_Walking, 1))

local function stir(man: {any})
	man[1], man[2], man[3] = "Walking", false, false
	return 3
end

local _1 = man[1]
local _2 = man[2]
local _3 = man[3]
local _4 = stir(man)
print(_1 == "Hitting" and _2 == "tree" and _3 == _4)
print(man[1] == "Walking")
local mates: {any} = {man}
print((mates[1] or rivet_past_end(mates, 1))[1] == "Walking")
local _5 = nil

for _, m: {any} in mates do
	if m[1] == "Walking" then
		_5 = m
		break
	end
end

local found: {any}? = _5

if found ~= nil and found[1] == "Walking" then
	print("found")
end

local pair: {any} = {man, nil}
local _6 = pair[1]
print(_6 ~= nil and _6[1] == "Walking")
local _7 = pair[2]
print(_7 ~= nil and _7[1] == "Walking")
local _8 = pair[2]
print(_8 == nil or _8[1] ~= "Walking")
local _9 = pair[1]
print(_9 ~= nil and _9[1] == "Down" and _9[2] == 3)
