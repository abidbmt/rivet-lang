--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from if-let.rivet at -O1. Edit the Rivet file, not this one.
local ages = {}
ages["Ana"] = 9
local function next_year(name)
	local age = ages[name]
	if age ~= nil then
		return age + 1
	else
		return -1
	end
end
print(next_year("Ana"))
print(next_year("Bo"))
local age = ages["Ana"]
if age ~= nil then
	print(`Ana is {age}`)
end
local quote = `a \{brace}, a \`tick\`, and {true}`
print(quote)
print(`{3} and {3.5}`)
return nil
