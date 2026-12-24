-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local Fitting_Lantern = table.freeze({"Lantern"})

local function fits(fitting: {any})
	if fitting[1] == "Sail" and fitting[2] > 3 then
		return false
	else
		return true
	end
end

print(fits({"Sail", 2}))
print(fits({"Sail", 9}))
print(fits(Fitting_Lantern))
