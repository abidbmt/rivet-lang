--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from labels.rivet at -O1. Edit the Rivet file, not this one.
local rivet_quote

do
	local escapes = {["\n"] = "\\n", ["\r"] = "\\r", ["\t"] = "\\t", ['"'] = '\\"', ["\\"] = "\\\\", ["{"] = "\\{"}

	function rivet_quote(text: string): string
		local escaped = string.gsub(text, '[%c"\\{]', function(c: string): string
			return escapes[c] or string.format("\\%03d", string.byte(c))
		end)

		return `"{escaped}"`
	end
end

local function rivet_tuple(n: number, ...): { any }?
	if select("#", ...) < n then
		return nil
	end

	return { ... }
end

local rivet_show_int_int_

local function rivet_show_int_int(value)
	return if value ~= nil then rivet_show_int_int_(value) else "nil"
end

function rivet_show_int_int_(value)
	return `({value[1]}, {value[2]})`
end

@native local function rivet_show_list_int(value: {any})
	local parts: {any} = {}

	for _, item: number in value do
		table.insert(parts, `{item}`)
	end

	return "[" .. table.concat(parts, ", ") .. "]"
end

@native local function rivet_show_list_string(value: {any})
	local parts: {any} = {}

	for _, item: string in value do
		table.insert(parts, rivet_quote(item))
	end

	return "[" .. table.concat(parts, ", ") .. "]"
end

local grid: {any} = {{1, 2, 3}, {4, 0, 6}, {7, 8, 9}}

@native local function first_zero(rows: {any})
	local found = nil

	for y: number, row: {any} in rows do
		local rows_done: boolean = false

		for x: number, cell: number in row do
			if cell == 0 then
				found = {x, y}
				rows_done = true
				break
			end
		end

		if rows_done then
			break
		end
	end

	if found == nil then return nil end
	return found[1], found[2]
end

print(rivet_show_int_int(rivet_tuple(2, first_zero(grid))))
local sums: {any} = {}

for _, row: {any} in grid do
	local rows_next: boolean = false
	local sum: number = 0

	for _, cell: number in row do
		if cell == 0 then
			rows_next = true
			break
		end

		sum += cell
	end

	if rows_next then
		continue
	end

	table.insert(sums, sum)
end

print(rivet_show_list_int(sums))
local turns: number = 0

while true do
	local outer_done: boolean = false
	local outer_next: boolean = false
	turns += 1

	while true do
		if turns > 3 then
			outer_done = true
			break
		end

		outer_next = true
		break
	end

	if outer_done then
		break
	end

	if outer_next then
		continue
	end
end

print(turns)
local seen: number = 0

for i = 1, 3 do
	local outer_done_: boolean = false

	for j = 1, 3 do
		local middle_done: boolean = false
		local middle_next: boolean = false

		for k = 1, 3 do
			seen += 1

			if k == 2 then
				middle_next = true
				break
			end

			if j == 2 then
				middle_done = true
				break
			end

			if i == 3 then
				outer_done_ = true
				break
			end
		end

		if middle_next then
			continue
		end

		if middle_done then
			break
		end

		if outer_done_ then
			break
		end
	end

	if outer_done_ then
		break
	end
end

print(seen)

@native local function first_even(lists: {any})
	for _, list: {any} in lists do
		for _, n: number in list do
			if n % 2 == 1 then
				continue
			end

			return n
		end
	end

	return -1
end

print(first_even({{1, 3}, {5, 6}}))
local ages: {any} = {["Ana"] = 9, ["Bo"] = 12, ["Cy"] = 11, ["Ed"] = 10}
local names: {any} = {{"Ana", "Bo"}, {"Cy", "Zed", "Di"}, {"Ed"}}
local met: {any} = {}

for _, row: {any} in names do
	local rows_done_: boolean = false
	local rows_next_: boolean = false

	for _, name: string in row do
		local age: number = ages[name]

		if age == nil then
			rows_next_ = true
			break
		end

		local n: string = `{name} {age}`
		table.insert(met, n)

		if name == "Ed" then
			rows_done_ = true
			break
		end
	end

	if rows_next_ then
		continue
	end

	if rows_done_ then
		break
	end
end

print(rivet_show_list_string(met))
local tries: number = 0

while tries < 10 do
	tries += 1

	if tries == 2 then
		break
	end
end

print(tries)
local queue: {any} = {3, 1, 2}

while true do
	local drain_next: boolean = false
	local n: number? = table.remove(queue)

	if n ~= nil then
		for _ = 1, n do
			if n == 1 then
				drain_next = true
				break
			end
		end

		if drain_next then
			continue
		end

		print(n)
	else
		break
	end
end

return nil
