--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from parse.av at -O1. Edit the Anvil file, not this one.
local function anvil_int_parse(text: string): number?
	local n = tonumber(text)

	if n ~= nil and n % 1 == 0 and math.abs(n) <= 9007199254740991 then
		return n
	end

	return nil
end

local function anvil_number_parse(text: string): number?
	local n = tonumber(text)

	if n ~= nil and n - n == 0 then
		return n
	end

	return nil
end

for _, text: string in {"42", " 42 ", "2.5", "nan", "inf", "-7", "0x1F", "1e3", "9007199254740991", "9007199254740992", "abc", ""} do
	local n: number = anvil_int_parse(text) or -1
	local x: number = anvil_number_parse(text) or -1
	print(`{text}: {n} {x}`)
end

local id: number = anvil_int_parse("123") or 0
print(id + 1)
return nil
