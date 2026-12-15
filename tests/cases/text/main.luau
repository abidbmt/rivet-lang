--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end

local function rivet_sub_list(list: { any }, a: number, b: number): { any }
	if b < a then
		return {}
	end

	if a < 1 or b > #list then
		error(`no place {if a < 1 then a else b} in a list of {#list}`, 2)
	end

	return table.move(list, a, b, 1, table.create(b - a + 1))
end

local function rivet_tuple(n: number, ...): { any }?
	if select("#", ...) < n then
		return nil
	end

	return { ... }
end

local function suffix(step: number)
	if step == 1 then
		return "K"
	elseif step == 2 then
		return "M"
	elseif step == 3 then
		return "B"
	elseif step == 4 then
		return "T"
	elseif step == 5 then
		return "Qd"
	elseif step == 6 then
		return "Qn"
	elseif step == 7 then
		return "Sx"
	elseif step == 8 then
		return "Sp"
	elseif step == 9 then
		return "Oc"
	elseif step == 10 then
		return "No"
	else
		return "Dc"
	end
end

@native local function commas(digits: string)
	local size: number = string.len(digits)
	local head: number = (size - 1) % 3 + 1
	local text: string = string.sub(digits, 1, head)
	local at: number = head + 1

	while at <= size do
		text = text .. "," .. string.sub(digits, at, at + 2)
		at += 3
	end

	return text
end

local function grouped(n: number, places: number)
	if n ~= n or math.abs(n) == math.huge then
		return `{n}`
	end

	local text: string = string.format(`%.{places}f`, math.abs(n))
	local _1 = rivet_tuple(2, string.match(text, "^(%d+)(.*)$")) or {text, ""}
	local whole: string, part: string = _1[1], _1[2]
	local sign: string = if n < 0 and string.match(text, "[1-9]") ~= nil then "-" else ""
	return sign .. commas(whole) .. part
end

@native local function short(n: number)
	if n ~= n or math.abs(n) == math.huge then
		return `{n}`
	end

	local _2 = math.floor(math.abs(n))
	if _2 * 0 ~= 0 then rivet_whole("math.floor") end
	local digits: string = string.format("%.0f", _2)
	local sign: string = if n <= -1 then "-" else ""
	local size: number = string.len(digits)

	if size <= 3 then
		return sign .. digits
	end

	local step: number = math.min((size - 1) // 3, 11)
	local head: number = size - step * 3
	local shown: string = string.sub(digits, 1, math.max(head, 3))
	local after: string = string.sub(shown, head + 1)

	while string.sub(after, -1) == "0" do
		after = string.sub(after, 1, -2)
	end

	local point: string = if after == "" then "" else "." .. after
	return sign .. string.sub(shown, 1, head) .. point .. suffix(step)
end

local function count(n: number, one: string, many: string?)
	if n == 1 then
		return "1 " .. one
	end

	return grouped(n, 0) .. " " .. (many or one .. "s")
end

local function ordinal(n: number)
	local last_two: number = math.abs(n) % 100
	local suffix_: string

	if last_two >= 11 and last_two <= 13 then
		suffix_ = "th"
	else
		local _3 = math.abs(n) % 10

		if _3 == 1 then
			suffix_ = "st"
		elseif _3 == 2 then
			suffix_ = "nd"
		elseif _3 == 3 then
			suffix_ = "rd"
		else
			suffix_ = "th"
		end
	end

	return grouped(n, 0) .. suffix_
end

local function listed(names: {any})
	local names_len: number = #names

	if names_len == 0 then
		return ""
	end

	if names_len == 1 then
		return names[1]
	end

	return table.concat(rivet_sub_list(names, 1, names_len - 1), ", ") .. " and " .. names[names_len]
end

for _, n: number in {0, 999, 1000, 1234, 12500, 999999, 1234567, 45600000, 789000000000, -1500} do
	print(grouped(n, 0) .. " is " .. short(n))
end

print(short(1e40))
print(grouped(1234.5, 2))
print(grouped(-0.001, 2))
print(grouped(-1234567.891, 1))

for _, n: number in {0, 1, 2, 1200} do
	print(count(n, "egg", nil))
end

print(count(3, "goose", "geese"))

for _, n: number in {1, 2, 3, 4, 11, 12, 13, 21, 22, 23, 101, 111, 112, 1000} do
	print(ordinal(n))
end

print(listed({}))
print(listed({"Ana"}))
print(listed({"Ana", "Bo"}))
print(listed({"Ana", "Bo", "Cy"}))
return nil
