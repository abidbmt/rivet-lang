--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from list-tested.av at -O1. Edit the Anvil file, not this one.
local function anvil_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local xs: {any} = {}
local ys: {any} = {}
local names: {any} = {}

for i = 1, 5 do
	table.insert(xs, i * 10)
	table.insert(ys, i * 100)
	table.insert(names, `n{i}`)
end

local function sum_at(i: number)
	local x: number = xs[i] or anvil_past_end(xs, i)
	local y: number = ys[i]
	local _1 = names[i] .. "!"
	names[i] = _1
	return x + y
end

print(sum_at(2))
print(names[2] or anvil_past_end(names, 2))
local short: {any} = {1, 2, 3}

@native local function twice(i: number)
	local a: number = short[i] or anvil_past_end(short, i)

	do
		local _2 = 0

		for _3 = 1, #short do
			local v = short[_3]

			if v < 2 then
				_2 += 1
				short[_2] = v
			end
		end

		for _3 = #short, _2 + 1, -1 do
			short[_3] = nil
		end
	end

	return a + (short[i] or anvil_past_end(short, i))
end

local j: number = 1
local a: number = xs[j] or anvil_past_end(xs, j)
j = 9
print(a)
print(twice(1))
print(twice(2))
return nil
