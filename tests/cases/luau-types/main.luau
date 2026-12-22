--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from main.av at -O1. Edit the Anvil file, not this one.
local function anvil_luau_module(module: any, path: string, ...: string): any
	for i = 1, select("#", ...) do
		local name = select(i, ...)

		if type(module) ~= "table" or type(module[name]) ~= "function" then
			error(`{path} has no function {name}`, 0)
		end
	end

	return module
end

local kennel = anvil_luau_module(require("@game/ServerScriptService/Kennel"), "@game/ServerScriptService/Kennel", "adopt", "count", "find")
local pets = anvil_luau_module(require("@game/ReplicatedStorage/Pets"), "@game/ReplicatedStorage/Pets", "new")
local tame = anvil_luau_module(require("@game/ReplicatedStorage/Tame"), "@game/ReplicatedStorage/Tame")
local anvil_logs = nil

pcall(function()
	local service = game:GetService("LogService")

	if service.Output ~= nil and service.Warn ~= nil then
		anvil_logs = service
	end
end)

if anvil_logs == nil then
	local function fill(template: string, values: { [string]: any }): string
		local out, at = {}, 1

		while true do
			local brace = string.find(template, "[{}]", at)

			if brace == nil then
				table.insert(out, string.sub(template, at))
				return table.concat(out)
			end

			table.insert(out, string.sub(template, at, brace - 1))
			local c = string.sub(template, brace, brace)
			local close = string.find(template, "}", brace + 1, true)

			if string.sub(template, brace + 1, brace + 1) == c then
				table.insert(out, c)
				at = brace + 2
			elseif c == "{" and close ~= nil then
				local v = values[string.sub(template, brace + 1, close - 1)]
				table.insert(out, if v == nil then string.sub(template, brace, close) else tostring(v))
				at = close + 1
			else
				table.insert(out, c)
				at = brace + 1
			end
		end
	end

	anvil_logs = {
		Output = function(_, template: string, values: { [string]: any })
			print(fill(template, values))
		end,
		Warn = function(_, template: string, values: { [string]: any })
			warn(fill(template, values))
		end,
	}
end

local function describe(pet: {any})
	local mood: string = pet:GetMood()
	return `{pet.Name} is {mood} after {pet.Bites} bites`
end

local rex: {any} = kennel.adopt("Rex")
local fido: {any} = pets.new("Fido")
print(describe(rex))
rex:Feed({["Name"] = "bone", ["Bites"] = 2})
rex:Feed({["Name"] = "biscuit", ["Bites"] = 1, ["Treat"] = true})
print(describe(rex))
print(tame(rex))
rex:Befriend(fido)
anvil_logs:Output("{tame(rex)}, {rex.Friends.len()} friend", { ["tame(rex)"] = tostring(tame(rex)), ["rex.Friends.len()"] = #rex.Friends })
local _1 = workspace:FindFirstChild("Kennel")
if _1 ~= nil and not _1:IsA("Model") then _1 = nil end
rex.Home = _1
local kept: number, called: string = kennel.count()
anvil_logs:Output("{called} keeps {kept}", { called = called, kept = kept })
print(kennel.find("Fido") == nil)
print(kennel.Name)
return nil
