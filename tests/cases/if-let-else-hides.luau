--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from if-let-else-hides.rivet at -O1. Edit the Rivet file, not this one.
local function show(saved)
	local saved = saved

	if saved ~= nil then
		local _1: number? = if type(saved) == "number" and saved % 1 == 0 then saved else nil

		if _1 ~= nil then
			local saved: number? = _1
			print(`a number, {saved}`)
		else
			local saved: {any}? = if type(saved) == "table" then saved else nil

			if saved ~= nil then
				local _3 = saved["coins"]
				if not (type(_3) == "number" and _3 % 1 == 0) then _3 = nil end
				local _2 = _3

				if _2 == nil then
					_2 = 0
				end

				print(`a table, {_2} coins`)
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
