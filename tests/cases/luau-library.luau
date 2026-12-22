--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from luau-library.av at -O1. Edit the Anvil file, not this one.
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

@native local function anvil_show_list_string(value: {any})
	local parts: {any} = {}

	for _, item: string in value do
		table.insert(parts, anvil_quote(item))
	end

	return "[" .. table.concat(parts, ", ") .. "]"
end

local wares: {any} = string.split("sword,shield,rope", ",")
print(#wares)
print(anvil_show_list_string(wares))
local at: number = table.find(wares, "shield") or 0
print(at)
print(table.find(wares, "lamp") or 0)
table.insert(wares, "lamp")
table.insert(wares, 1, "map")
print(table.concat(wares, ", "))
local last: string = table.remove(wares) or "none"
local first: string = table.remove(wares, 1) or "none"
print(first .. " " .. last)
print(anvil_show_list_string(wares))
table.sort(wares)
print(anvil_show_list_string(wares))

local function _1(a: string, b: string)
	return string.len(a) > string.len(b)
end

table.sort(wares, _1)
print(anvil_show_list_string(wares))
local shelf: {any} = table.create(3, "empty")
print(anvil_show_list_string(shelf))
local copied: {any} = table.move(wares, 1, 2, 1, {"", "", ""})
print(anvil_show_list_string(copied))
local parts: {any} = string.split("left,right", ",")
print(anvil_show_list_string(parts))
local prices: {any} = {40, 15, 25}
table.sort(prices)
local cheapest: number = table.remove(prices, 1) or 0
print(cheapest + 1)
print(table.find(prices, 40) or 0)
return nil
