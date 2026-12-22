--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from show.av at -O1. Edit the Anvil file, not this one.
local function anvil_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local function anvil_sort(list: { any }, before: (any, any) -> boolean)
	local n = #list

	for lo = 1, n, 16 do
		local hi = math.min(lo + 15, n)

		for i = lo + 1, hi do
			local x = list[i]
			local j = i - 1

			while j >= lo and before(x, list[j]) do
				list[j + 1] = list[j]
				j -= 1
			end

			list[j + 1] = x
		end
	end

	if n <= 16 then
		return
	end

	local from, to = list, table.create(n)
	local width = 16

	while width < n do
		for lo = 1, n, 2 * width do
			local mid = math.min(lo + width, n + 1)
			local hi = math.min(lo + 2 * width, n + 1)
			local i, j = lo, mid

			for k = lo, hi - 1 do
				if j < hi and (i >= mid or before(from[j], from[i])) then
					to[k] = from[j]
					j += 1
				else
					to[k] = from[i]
					i += 1
				end
			end
		end

		from, to = to, from
		width *= 2
	end

	if from ~= list then
		table.move(from, 1, n, 1, list)
	end
end

local function anvil_map_len(map: { [any]: any }): number
	local n = 0

	for _ in map do
		n += 1
	end

	return n
end

local anvil_quote

do
	local escapes = {["\n"] = "\\n", ["\r"] = "\\r", ["\t"] = "\\t", ['"'] = '\\"', ["\\"] = "\\\\", ["{"] = "\\{"}

	function anvil_quote(text: string): string
		local escaped = string.gsub(text, '[%c"\\{]', function(c: string): string
			return escapes[c] or string.format("\\%03d", string.byte(c))
		end)

		return `"{escaped}"`
	end
end

local anvil_err = table.freeze({})

local function anvil_result_eq(a: any, b: any): boolean
	local err = type(a) == "table" and a[1] == anvil_err

	if err ~= (type(b) == "table" and b[1] == anvil_err) then
		return false
	end

	if err then
		return a[2] == b[2]
	end

	return a == b
end

local Goal_Walking = table.freeze({"Walking"})
local anvil_show_Row, anvil_show_Goal, anvil_show_Wall, anvil_show_list_string, anvil_show_list_int_, anvil_show_string_int

@native local function anvil_show_list_Row(value: {any})
	local parts: {any} = {}

	for _, item: {any} in value do
		table.insert(parts, anvil_show_Row(item))
	end

	return "[" .. table.concat(parts, ", ") .. "]"
end

@native function anvil_show_Row(value: {any})
	return `Row(name: {anvil_quote(value.name)}, points: {value.points}, goal: {anvil_show_Goal(if value.goal == "Walking" then Goal_Walking else {value.goal, value.goal_1, value.goal_2})}, tags: {anvil_show_list_string(value.tags)})`
end

function anvil_show_Goal(value: {any})
	local _1 = value[1]

	if _1 == "Walking" then
		return "Walking"
	elseif _1 == "Hitting" then
		local wall, next_swing = value[2], value[3]
		return `Hitting(wall: {anvil_show_Wall(wall)}, next_swing: {next_swing})`
	else
		local ends = value[2]
		return `Stunned(ends: {ends})`
	end
end

function anvil_show_Wall(value: {any})
	return `Wall(health: {value.health})`
end

@native function anvil_show_list_string(value: {any})
	local parts: {any} = {}

	for _, item: string in value do
		table.insert(parts, anvil_quote(item))
	end

	return "[" .. table.concat(parts, ", ") .. "]"
end

@native local function anvil_show_list_string_int(value: {any})
	local parts: {any} = {}

	for item: string, held: number in value do
		table.insert(parts, `{anvil_quote(item)}: {held}`)
	end

	local function _2(a: string, b: string)
		return a < b
	end

	anvil_sort(parts, _2)
	return if anvil_map_len(value) == 0 then "[:]" else "[" .. table.concat(parts, ", ") .. "]"
end

@native local function anvil_show_list_int_string(value: {any})
	local parts: {any} = {}
	local keys: {any} = {}

	for key: number, _ in value do
		table.insert(keys, key)
	end

	local function _3(a: number, b: number)
		return a < b
	end

	anvil_sort(keys, _3)

	for _, key: number in keys do
		local held: string? = value[key]

		if held ~= nil then
			table.insert(parts, `{key}: {anvil_quote(held)}`)
		end
	end

	return if anvil_map_len(value) == 0 then "[:]" else "[" .. table.concat(parts, ", ") .. "]"
end

@native local function anvil_show_Set_string(value: {any})
	local parts: {any} = {}

	for item: string, _ in value do
		table.insert(parts, anvil_quote(item))
	end

	local function _4(a: string, b: string)
		return a < b
	end

	anvil_sort(parts, _4)
	return "Set([" .. table.concat(parts, ", ") .. "])"
end

local function anvil_show_int_string_bool(value)
	return `({value[1]}, {anvil_quote(value[2])}, {value[3]})`
end

local function anvil_show_int(value: number?)
	return if value ~= nil then `{value}` else "nil"
end

local function anvil_show_Outcome_int(value: {any})
	local _5 = value[1]

	if _5 == "Done" then
		local part = value[2]
		return `Done({part})`
	else
		local error_ = value[2]
		return "Failed(error: " .. anvil_quote(error_) .. ")"
	end
end

local function anvil_show_Outcome_string(value: {any})
	local _6 = value[1]

	if _6 == "Done" then
		local part = value[2]
		return "Done(" .. anvil_quote(part) .. ")"
	else
		local error_ = value[2]
		return "Failed(error: " .. anvil_quote(error_) .. ")"
	end
end

@native local function anvil_show_list_int(value: {any})
	local parts: {any} = {}

	for _, item: {any} in value do
		table.insert(parts, anvil_show_list_int_(item))
	end

	return "[" .. table.concat(parts, ", ") .. "]"
end

@native function anvil_show_list_int_(value: {any})
	local parts: {any} = {}

	for _, item: number in value do
		table.insert(parts, `{item}`)
	end

	return "[" .. table.concat(parts, ", ") .. "]"
end

@native local function anvil_show_list_number(value: {any})
	local parts: {any} = {}

	for _, item: number in value do
		table.insert(parts, `{item}`)
	end

	return "[" .. table.concat(parts, ", ") .. "]"
end

local function anvil_show_Box_string(value: {any})
	return "Box(held: " .. anvil_quote(value.held) .. ")"
end

local function anvil_show_Box_int(value: {any})
	return "Box(held: " .. anvil_show_list_int_(value.held) .. ")"
end

@native local function anvil_show_Set_int(value: {any})
	local parts: {any} = {}
	local keys: {any} = {}

	for key: number, _ in value do
		table.insert(keys, key)
	end

	local function _7(a: number, b: number)
		return a < b
	end

	anvil_sort(keys, _7)

	for _, key: number in keys do
		table.insert(parts, `{key}`)
	end

	return "Set([" .. table.concat(parts, ", ") .. "])"
end

@native local function anvil_show_list_string_int_(value: {any})
	local parts: {any} = {}

	for _, item in value do
		table.insert(parts, anvil_show_string_int(item))
	end

	return "[" .. table.concat(parts, ", ") .. "]"
end

@native function anvil_show_string_int(value)
	return `({anvil_quote(value[1])}, {value[2]})`
end

local function anvil_show_Result_int_string(value)
	if type(value) ~= "table" then
		local held = value
		return `Ok({held})`
	else
		local held = value[2]
		return "Err(" .. anvil_quote(held) .. ")"
	end
end

local function anvil_show_Result_string(value)
	if type(value) ~= "table" then
		return "Ok()"
	else
		local held = value[2]
		return "Err(" .. anvil_quote(held) .. ")"
	end
end

@native local function anvil_show_list_string_int__(value: {any})
	local parts: {any} = {}

	for item: string, held: {any} in value do
		table.insert(parts, anvil_quote(item) .. ": " .. anvil_show_list_int_(held))
	end

	local function _8(a: string, b: string)
		return a < b
	end

	anvil_sort(parts, _8)
	return if anvil_map_len(value) == 0 then "[:]" else "[" .. table.concat(parts, ", ") .. "]"
end

local function anvil_show_fn_int_bool(value)
	return "fn(int) -> bool"
end

local rows: {any} = {{name = "Ana", points = 3, goal = "Walking", goal_1 = false, goal_2 = false, tags = {}}, {name = "Bo \"the\" {best}\n", points = 9, goal = "Hitting", goal_1 = {health = 40}, goal_2 = 2.5, tags = {}}}
print(anvil_show_list_Row(rows))
print(anvil_show_Row(rows[1] or anvil_past_end(rows, 1)))
print("rows: " .. anvil_show_list_Row(rows))
local ages: {any} = {["Cy"] = 4, ["Ana"] = 9, ["Bo"] = 1}
print(anvil_show_list_string_int(ages))
local ids: {any} = {[10] = "ten", [2] = "two", [33] = "x"}
print(anvil_show_list_int_string(ids))
local none: {any} = {}
print(anvil_show_list_int_string(none))
local seen: {any} = {["b"] = true, ["a"] = true}
print(anvil_show_Set_string(seen))
print(anvil_show_int_string_bool({1, "one", true}))
local maybe: number? = nil
print(anvil_show_int(maybe))
print(anvil_show_int(5))
print(anvil_show_Outcome_int({"Done", 5}))
local lost: {any} = {"Failed", "busy"}
print(anvil_show_Outcome_string(lost))
print(anvil_show_Goal({"Stunned", 2}))
print(anvil_show_list_int({{1, 2}, {3}}))
local nums: {any} = {1.5, 2, 0.1}
print(anvil_show_list_number(nums))
print(anvil_show_Box_string({held = "gift"}))
print(anvil_show_Box_int({held = {1, 2}}))
local empty: {any} = {}
print(anvil_show_list_string(empty))
print(anvil_show_Set_int({[3] = true, [1] = true, [2] = true}))
local marks: {any} = {}
print("marks: " .. anvil_show_Set_string(marks))
local pairs: {any} = {{"Ana", 3}}
print(anvil_show_list_string_int_(pairs))
local fine = 3
print(anvil_show_Result_int_string(fine))
local wrong = {anvil_err, "no"}
print(anvil_show_Result_int_string(wrong))
local done = nil
print(anvil_show_Result_string(done))
local nested: {any} = {["a"] = {1}, ["b"] = {}}
print(anvil_show_list_string_int__(nested))
local _9 = rows[1] or anvil_past_end(rows, 1)
warn(anvil_show_Goal(if _9.goal == "Walking" then Goal_Walking else {_9.goal, _9.goal_1, _9.goal_2}))

local function pick(n: number)
	return n > 1
end

print(anvil_show_fn_int_bool(pick))
return nil
