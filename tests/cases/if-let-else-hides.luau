--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from if-let-else-hides.rivet at -O1. Edit the Rivet file, not this one.
local rivet_logs = nil

pcall(function()
	local service = game:GetService("LogService")

	if service.Output ~= nil and service.Warn ~= nil then
		rivet_logs = service
	end
end)

if rivet_logs == nil then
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

	rivet_logs = {
		Output = function(_, template: string, values: { [string]: any })
			print(fill(template, values))
		end,
		Warn = function(_, template: string, values: { [string]: any })
			warn(fill(template, values))
		end,
	}
end

local function show(saved)
	local saved = saved

	if saved ~= nil then
		local _1: number? = if type(saved) == "number" and saved % 1 == 0 then saved else nil

		if _1 ~= nil then
			local saved: number? = _1
			rivet_logs:Output("a number, {saved}", { saved = saved })
		else
			local saved: {any}? = if type(saved) == "table" then saved else nil

			if saved ~= nil then
				local _3 = saved["coins"]
				if not (type(_3) == "number" and _3 % 1 == 0) then _3 = nil end
				local _2 = _3

				if _2 == nil then
					_2 = 0
				end

				rivet_logs:Output("a table, {saved[\"coins\"] as? int ?? 0} coins", { ["saved[\"coins\"] as? int ?? 0"] = _2 })
			else
				print("something else")
			end
		end
	else
		print("nothing")
	end
end

show(5)
local table_: {any} = {["coins"] = 12}
show(table_)
show("old")
show(nil)
return nil
