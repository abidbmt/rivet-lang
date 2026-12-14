--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from lists.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local primes: {any} = {2, 3, 5, 7}
print(#primes)
print(primes[1] + primes[4])
local speeds: {any} = {1, 2.5}
print(speeds[2])
local total: number = 0

for _, p: number in primes do
	total += p
end

print(total)
local names: {any} = {}
table.insert(names, "Ana")
table.insert(names, "Bo")
table.insert(names, "Cy")
if names[2] == nil then rivet_past_end(names, 2) end
names[2] = "Bea"

for _, name: string in names do
	print(name)
end

do
	local _1 = 0

	for _2 = 1, #names do
		local name = names[_2]

		if name ~= "Ana" then
			_1 += 1
			names[_1] = name
		end
	end

	for _2 = #names, _1 + 1, -1 do
		names[_2] = nil
	end
end

print(#names)
print(names[1] or rivet_past_end(names, 1))
local flags: {any} = {true, false}
print(flags[2])
local i: number = 0
local squares: {any} = {}

while i < 5 do
	i += 1
	table.insert(squares, i * i)
end

do
	local _3 = 0

	for _4 = 1, #squares do
		local n = squares[_4]

		if n % 2 == 1 then
			_3 += 1
			squares[_3] = n
		end
	end

	for _4 = #squares, _3 + 1, -1 do
		squares[_4] = nil
	end
end

for _, n: number in squares do
	print(n)
end

local function keep_big(n: number)
	return n > 4
end

do
	local _5 = 0

	for _6 = 1, #squares do
		local _7 = squares[_6]

		if keep_big(_7) then
			_5 += 1
			squares[_5] = _7
		end
	end

	for _6 = #squares, _5 + 1, -1 do
		squares[_6] = nil
	end
end

print(#squares)
table.clear(squares)
print(#squares)
print(primes[5] or rivet_past_end(primes, 5))
return nil
