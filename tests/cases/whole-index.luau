--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from whole-index.av at -O1. Edit the Anvil file, not this one.
local function anvil_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local function anvil_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end

local function cell(x: number)
	return x // 10 + 1
end

local row: {any} = {10, 20, 30}
local _1 = cell(15)
print(row[_1] or anvil_past_end(row, _1))
local _2 = cell(5) + cell(15)
print(row[_2] or anvil_past_end(row, _2))
local none: number = 0 / 0
local _3 = cell(none) + 1
print(row[_3] or anvil_past_end(row, _3))
return nil
