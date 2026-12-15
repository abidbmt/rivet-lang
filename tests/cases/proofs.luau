--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from proofs.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local function needs(fruit: number)
	if fruit == 0 then
		return 3
	elseif fruit == 1 then
		return 2
	else
		return 1
	end
end

local function share(chest: number, people: number)
	if people == 0 then
		return 0, chest
	end

	return chest // people, chest % people
end

@native local function names_of(names: {any})
	local names_len: number = #names

	if names_len == 0 then
		return "nobody"
	end

	if names_len == 1 then
		return names[1]
	end

	local text: string = names[1]

	for i = 2, names_len - 1 do
		text = text .. ", " .. names[i]
	end

	return text .. " and " .. names[names_len]
end

@native local function pairs(xs: {any})
	local sum: number = 0

	for i = 1, #xs - 1 do
		sum = sum + xs[i] * xs[i + 1]
	end

	return sum
end

local function last_or(xs: {any}, none: number)
	local xs_len: number = #xs
	return if xs_len > 0 then xs[xs_len] else none
end

local function per_head(total: number, xs: {any})
	local n: number = #xs

	if n == 0 then
		n = 1
	end

	return total // n
end

@native local function top_three(xs: {any})
	local sum: number = 0

	for i = 1, math.min(#xs, 3) do
		sum = sum + xs[i]
	end

	return sum
end

local function wrap(i: number, xs: {any})
	local xs_len_: number = #xs

	if xs_len_ == 0 then
		return 0
	end

	local _1 = i % xs_len_ + 1
	return xs[_1] or rivet_past_end(xs, _1)
end

local function pies(apples: number, pears: number)
	return math.min(apples // needs(0), pears // needs(1))
end

local each: number, left: number = share(100, 3)
print(`{each} {left}`)
local none: number, all: number = share(7, 0)
print(`{none} {all}`)
print(names_of({}) .. "; " .. names_of({"Ana"}) .. "; " .. names_of({"Ana", "Bo", "Cy"}))
print(pairs({1, 2, 3, 4}))
print(`{last_or({4, 5}, 0)} {last_or({}, 9)}`)
print(`{per_head(12, {})} {per_head(12, {1, 2, 3})}`)
print(`{top_three({5, 6})} {top_three({1, 2, 3, 4})}`)
print(`{wrap(7, {10, 20, 30})} {wrap(-1, {10, 20, 30})}`)
print(pies(9, 9))
local short: {any} = {1, 2, 3}
local seen: number = 0

for i = 1, #short do
	seen = seen + (short[i] or rivet_past_end(short, i))

	do
		local _2 = 0

		for _3 = 1, #short do
			local v = short[_3]

			if v > 1 then
				_2 += 1
				short[_2] = v
			end
		end

		for _3 = #short, _2 + 1, -1 do
			short[_3] = nil
		end
	end

	print(seen)
end

return nil
