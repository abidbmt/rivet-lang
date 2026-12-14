--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from inner-functions.rivet at -O1. Edit the Rivet file, not this one.
local function outer(n: number)
	local total: number = 0

	local function add(k: number)
		total += k
	end

	local before: number = total
	add(n)
	add(2)
	print(before)
	return total
end

print(outer(5))

local function count_down(from: number)
	local seen: {any} = {}

	local function step(n: number)
		if n <= 0 then
			return
		end

		table.insert(seen, n)
		step(n - 1)
	end

	step(from)
	return seen
end

print(#count_down(3))

local function window(size: number)
	local first: number = 1
	local last: number = 0

	local function update(top: number)
		if top == first then
			return false
		end

		first = top
		last = top + size
		return true
	end

	local a: number = first
	local changed: boolean = update(4)
	local b: number = first
	return `{a} {b} {last} {changed}`
end

print(window(3))

local function once()
	local function seven()
		return 7
	end

	return seven()
end

print(once())
return nil
