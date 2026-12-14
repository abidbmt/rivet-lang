--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from loops.rivet at -O1. Edit the Rivet file, not this one.
local total: number = 0

for i = 1, 10 do
	total += i
end

print(total)
local n: number = 27
local steps: number = 0

while n ~= 1 do
	if n % 2 == 0 then
		n //= 2
	else
		n = 3 * n + 1
	end

	steps += 1
end

print(steps)
local found: number = 0

while true do
	found += 7

	if found % 5 == 0 then
		break
	end
end

print(found)
local odd: number = 0

for i = 1, 10 do
	if i % 2 == 0 then
		continue
	end

	odd += i
end

print(odd)

for _ = 1, 0 do
	print("never")
end

local x: number = 2
x *= 3
x /= 4
x ^= 2
print(x)
return nil
