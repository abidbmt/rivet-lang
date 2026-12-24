-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local Doing_Walking = table.freeze({"Walking"})

local function state(man: {any})
	if man.doing == "Down" then
		return "down"
	end

	if man.doing == "Walking" and man.side == 1 then
		return "walking south"
	end

	if man.doing ~= "Hitting" then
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

local man: {any} = {doing = "Walking", doing_1 = false, doing_2 = false, side = 1}
print(state(man))
man.doing, man.doing_1, man.doing_2 = "Down", 5, false
print(state(man))
print(man.doing == "Down")
print(man.doing ~= "Down")
print(man.doing == "Down" and man.doing_1 == 5)
print(man.doing == "Down" and man.doing_1 == 6)
man.doing, man.doing_1, man.doing_2 = "Hitting", "tree", 3
print(state(man))
print(man.doing == "Hitting" and man.doing_1 == "tree" and man.doing_2 == 3)
print(man.doing ~= "Hitting" or man.doing_1 ~= "tree" or man.doing_2 ~= 3)
print(man.doing ~= "Hitting" or man.doing_1 ~= "tree" or man.doing_2 ~= 4)
print(free(nil))
print(free(Doing_Walking))
print(free({"Down", 1}))
print(free({"Hitting", "a", 1}))
print(whole({"Hitting", "tree", 2}, 2))
print(whole({"Hitting", "tree", 2}, 3))
print(whole(Doing_Walking, 1))

local function stir(man: {any})
	man.doing, man.doing_1, man.doing_2 = "Walking", false, false
	return 3
end

local _1 = man.doing
local _2 = man.doing_1
local _3 = man.doing_2
local _4 = stir(man)
print(_1 == "Hitting" and _2 == "tree" and _3 == _4)
print(man.doing == "Walking")
local mates: {any} = {man}
print((mates[1] or rivet_past_end(mates, 1)).doing == "Walking")
local _5 = nil

for _, m: {any} in mates do
	if m.doing == "Walking" then
		_5 = m
		break
	end
end

local found: {any}? = _5

if found ~= nil and found.doing == "Walking" then
	print("found")
end

local pair: {any} = {one = man, other = nil}
local _6 = pair.one
print(_6 ~= nil and _6.doing == "Walking")
local _7 = pair.other
print(_7 ~= nil and _7.doing == "Walking")
local _8 = pair.other
print(_8 == nil or _8.doing ~= "Walking")
local _9 = pair.one
print(_9 ~= nil and _9.doing == "Down" and _9.doing_1 == 3)
