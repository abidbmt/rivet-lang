-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local MOVES: {any} = {{"slash", 22}, {"thrust", 18}}
local HEAVY: {any} = {"overhead", 45}

local function told(move: {any})
	return `{move[1]} for {move[2]}`
end

do
	for _, move: {any} in MOVES do
		print(told(move))
	end

	print(told(HEAVY))
end
