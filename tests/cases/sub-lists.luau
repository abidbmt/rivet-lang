--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from sub-lists.av at -O1. Edit the Anvil file, not this one.
local function anvil_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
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

local function anvil_sub_list(list: { any }, a: number, b: number): { any }
	if b < a then
		return {}
	end

	if a < 1 or b > #list then
		error(`no place {if a < 1 then a else b} in a list of {#list}`, 2)
	end

	return table.move(list, a, b, 1, table.create(b - a + 1))
end

@native local function anvil_show_list_int(value: {any})
	local parts: {any} = {}

	for _, item: number in value do
		table.insert(parts, `{item}`)
	end

	return "[" .. table.concat(parts, ", ") .. "]"
end

@native local function anvil_show_list_string(value: {any})
	local parts: {any} = {}

	for _, item: string in value do
		table.insert(parts, anvil_quote(item))
	end

	return "[" .. table.concat(parts, ", ") .. "]"
end

local primes: {any} = {2, 3, 5, 7, 11}
print(anvil_show_list_int(anvil_sub_list(primes, 2, 4)))
print(anvil_show_list_int(anvil_sub_list(primes, 1, #primes)))
print(anvil_show_list_int(anvil_sub_list(primes, 3, 2)))
print(anvil_show_list_int(anvil_sub_list(primes, 5, 5)))
local _1 = anvil_sub_list(primes, 2, 3)
local _2 = table.create(#_1)

for _3, p: number in _1 do
	_2[_3] = p * 10
end

print(anvil_show_list_int(_2))

local function without_last(list: {any})
	return anvil_sub_list(list, 1, #list - 1)
end

local function nobody()
	return {}
end

print(anvil_show_list_string(without_last({"Ana", "Bo", "Cy"})))
print(anvil_show_list_string(without_last({"Ana"})))
print(anvil_show_list_string(without_last(nobody())))
local feed: {any} = {}

for i = 1, 7 do
	table.insert(feed, {text = `line {i}`, ends = i * 2})
	local feed_len: number = #feed

	if feed_len > 5 then
		feed = anvil_sub_list(feed, feed_len - 4, feed_len)
	end
end

local _4 = feed
local _5 = table.create(#_4)

for _6, line: {any} in _4 do
	_5[_6] = line.text
end

print(anvil_show_list_string(_5))
local first: {any} = anvil_sub_list(feed, 1, 2)
;(first[1] or anvil_past_end(first, 1)).text = "changed"
table.insert(first, {text = "new", ends = 0})
print((feed[1] or anvil_past_end(feed, 1)).text)
print(#feed)
local top: {any} = anvil_sub_list(feed, 1, math.min(3, #feed))
print(#top)
print(anvil_show_list_int(anvil_sub_list(primes, 4, 6)))
return nil
