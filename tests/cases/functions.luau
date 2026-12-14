--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from functions.rivet at -O1. Edit the Rivet file, not this one.
local twice

local function fib(n: number)
	return if n < 2 then n else fib(n - 1) + fib(n - 2)
end

local function sign(x: number)
	if x < 0 then
		return -1
	end

	return if x == 0 then 0 else 1
end

@native local function first_even(from: number, to: number)
	for i = from, to do
		if i % 2 == 0 then
			return i
		end
	end

	return -1
end

local function describe(n: number)
	local size: string

	if n > 100 then
		size = "big"
	elseif n > 10 then
		size = "medium"
	else
		print("small one")
		size = "small"
	end

	return size .. "!"
end

local function ten()
	return twice(5)
end

function twice(x: number)
	return x * 2
end

print(fib(10))
print(sign(-3) + sign(0) + sign(8))
print(ten())
print(first_even(3, 9))
print(first_even(7, 7))
print(describe(500))
print(describe(50))
print(describe(5))
return nil
