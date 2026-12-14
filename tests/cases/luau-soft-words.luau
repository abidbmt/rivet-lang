--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from luau-soft-words.rivet at -O1. Edit the Rivet file, not this one.
local function import(const: number, goto: number)
	return const * 10 + goto
end

local class: number = 1
local export: number = 2
local implements: number = 3
local typeof_: number = 4
local extends: number = 5
local public: number = 6
local private: number = 7
local open: number = 8
local declare: number = 9
local extern: number = 10
local override: number = 11
class += implements
export += typeof_
local shape: {any} = {class = class, export = export}
print(import(shape.class, shape.export))
print(extends + public + private + open + declare + extern + override)
return nil
