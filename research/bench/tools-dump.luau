-- Prints a place file's tree, one Instance a line: its path, class (a Script with its RunContext), and for
-- scripts and StringValues a hash of the text; sorted, so two builds of the same files print the same.
-- Run by research/bench/tools.py with Lune.
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
local process = require("@lune/process")

local path = process.args[1]
local roots
if string.sub(path, -5) == ".rbxm" then
	roots = roblox.deserializeModel(fs.readFile(path))
else
	roots = roblox.deserializePlace(fs.readFile(path)):GetChildren()
end
local out = {}
local function walk(inst, at)
	local line = `{at}\t{inst.ClassName}`
	if inst:IsA("LuaSourceContainer") then
		if inst.ClassName == "Script" then line ..= `({inst.RunContext.Name})` end
		line ..= "\t" .. serde.hash("sha1", inst.Source)
	elseif inst:IsA("StringValue") then
		line ..= "\t" .. serde.hash("sha1", inst.Value)
	end
	table.insert(out, line)
	for _, child in inst:GetChildren() do
		walk(child, `{at}/{child.Name}`)
	end
end
for _, top in roots do
	if top:IsA("ServiceProvider") or #top:GetChildren() > 0 or top:IsA("LuaSourceContainer") then walk(top, top.Name) end
end
table.sort(out)
print(table.concat(out, "\n"))
