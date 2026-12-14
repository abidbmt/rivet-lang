--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from luau-soft-words.rivet at -O1. Edit the Rivet file, not this one.
local function import(const, goto)
	return const * 10 + goto
end
local class = 1
local export = 2
local implements = 3
local typeof_ = 4
local extends = 5
local public = 6
local private = 7
local open = 8
local declare = 9
local extern = 10
local override = 11
class += implements
export += typeof_
local shape = {class = class, export = export}
print(import(shape.class, shape.export))
print(extends + public + private + open + declare + extern + override)
return nil
