-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local BASE_AT: vector = Vector3.new(1, 2, 3)
local LIFT: vector = Vector3.new(0, 9, -9)
local DIAL_AT: vector = BASE_AT + LIFT
local MARKS: {any} = {{1.5, "near"}, {4, "far"}}

do
	print(DIAL_AT)
	print(80)

	for _, at_name in MARKS do
		local at: number = at_name[1]
		local name: string = at_name[2]
		rivet_logs:Output("{name} at {at}", { name = name, at = at })
	end
end
