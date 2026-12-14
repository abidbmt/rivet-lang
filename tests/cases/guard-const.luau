--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from guard-const.rivet at -O1. Edit the Rivet file, not this one.
local Fitting_Lantern = table.freeze({"Lantern"})

local function fits(fitting: {any})
	local _1 = fitting[1]

	if _1 == "Sail" and fitting[2] > 3 then
		return false
	else
		return true
	end
end

print(fits({"Sail", 2}))
print(fits({"Sail", 9}))
print(fits(Fitting_Lantern))
return nil
