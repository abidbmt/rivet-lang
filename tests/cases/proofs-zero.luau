-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local function split(coins: number, people: number)
	local left: number = people

	if left == 0 then
		return coins
	end

	left -= 1
	return coins // rivet_nonzero(left, "//")
end

print(split(10, 3))
print(split(10, 1))
