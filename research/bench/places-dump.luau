-- Prints every scriptable property of every Instance in a place, one `path<TAB>Name=value` a line,
-- sorted, so two places that hold the same print the same. Lune reads the place; a value Lune
-- cannot read is left out. Run by research/bench/places.sh.
local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local db = roblox.getReflectionDatabase()
local names = {}
local function propsOf(class: string): { string }
	if names[class] then
		return names[class]
	end
	local list = {}
	local c = db:GetClass(class)
	while c do
		for name, p in c.Properties do
			if not table.find(p.Tags, "NotScriptable") and not table.find(p.Tags, "Deprecated") then
				table.insert(list, name)
			end
		end
		c = c.Superclass and db:GetClass(c.Superclass)
	end
	table.sort(list)
	names[class] = list
	return list
end

local out = {}
local function walk(inst, at: string)
	for _, name in propsOf(inst.ClassName) do
		local ok, v = pcall(function()
			return inst[name]
		end)
		if ok and typeof(v) ~= "Instance" then
			table.insert(out, `{at}\t{name}={v}`)
		end
	end
	for _, child in inst:GetChildren() do
		walk(child, `{at}/{child.Name}`)
	end
end

local game = roblox.deserializePlace(fs.readFile(process.args[1]))
for _, top in game:GetChildren() do
	walk(top, top.Name)
end
table.sort(out)
print(table.concat(out, "\n"))
