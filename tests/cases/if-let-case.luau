-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local Doing_Walking = table.freeze({"Walking"})
local Doing2_Rock = table.freeze({"Rock"})

local function told(man: {any})
	if man[1] == "Down" then
		local ends = man[2]
		return `down {ends}`
	else
		if man[1] == "Hitting" then
			local what, next_ = man[2], man[3]
			return `hits {what[1] == "Tree"} {next_}`
		end
	end

	return "else"
end

local function mate(man: {any})
	local out: number = 0
	local man_mate: {any}? = man[5]
	local it: {any}? = man_mate

	if it ~= nil then
		if it[1] == "Down" then
			local ends = it[2]
			out += ends
		end
	end

	local _1 = if man_mate ~= nil then if man_mate[1] == "Walking" then Doing_Walking else {man_mate[1], man_mate[2], man_mate[3]} else nil

	if _1 ~= nil and _1[1] == "Down" then
		local ends = _1[2]
		out += ends
	else
		out -= 1
	end

	return out
end

local function value(man: {any})
	local _2

	if man[1] == "Down" then
		local ends = man[2]
		_2 = ends
	else
		_2 = 0
	end

	return _2
end

local function tuple(doing: {any}?)
	if doing ~= nil and doing[1] == "Goes" then
		local x_y = doing[2]
		local x: number = x_y[1]
		local y: number = x_y[2]
		return x + y
	end

	if doing ~= nil and doing[1] == "Hitting" and doing[2] == Doing2_Rock then
		return 100
	end

	if doing ~= nil and doing[1] == "Hitting" then
		local next_ = doing[3]
		return next_
	end

	return -1
end

local function may(n: number)
	if n > 3 then
		return {rivet_err, `big {n}`}
	end

	return n
end

local function sure(man: {any})
	local man_mate_: {any}? = man[5]
	local mate_: {any}? = man_mate_
	local it__: {any}? = mate_

	if it__ ~= nil then
		if it__[1] == "Down" then
			local ends = it__[2]
			return `{ends}`
		end
	end

	local doing: {any}? = if man_mate_ ~= nil then if man_mate_[1] == "Walking" then Doing_Walking else {man_mate_[1], man_mate_[2], man_mate_[3]} else nil

	if doing ~= nil and doing[1] == "Down" then
		local ends = doing[2]
		return `{doing == Doing_Walking} {ends}`
	end

	return "no"
end

local a: {any} = {"Down", 2, false, 1, nil}
local b: {any} = {"Hitting", {"Tree", 2}, 4, 0, a}
print(told(a))
print(told(b))
print(mate(a))
print(mate(b))
print(value(a))
print(value(b))
print(tuple({"Goes", {1, 2}}))
print(tuple({"Hitting", Doing2_Rock, 2}))
print(tuple({"Hitting", {"Tree", 1}, 2}))
print(tuple(nil))
print(sure(a))
print(sure(b))
local _3 = may(4)

if type(_3) == "table" then
	local why = _3[2]
	print(why)
end

local _4 = may(3)

if type(_4) ~= "table" then
	local n = _4
	print(n)
else
	print("no")
end

local left: number = 3

local function next()
	left -= 1
	return if left > 0 then {"Down", left} else Doing_Walking
end

while true do
	local _5 = next()

	if _5[1] == "Down" then
		local ends = _5[2]

		if ends == 1 then
			continue
		end

		print(`loop {ends}`)
	else
		break
	end
end
