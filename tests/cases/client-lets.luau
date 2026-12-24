-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local BASE_AT: vector = Vector3.new(1, 2, 3)
local LIFT: vector = Vector3.new(0, 9, -9)
local DIAL_AT: vector = BASE_AT + LIFT
local MARKS: {any} = {{1.5, "near"}, {4, "far"}}
print(120)
print(#MARKS)
