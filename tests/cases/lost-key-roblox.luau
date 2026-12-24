-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local colors: {any} = {[Color3.new(1, 0, 0)] = "red"}
print(colors[Color3.new(1, 0, 0)] or "no name")
local lit: {any} = {[Vector2.new(1, 2)] = true}
print(lit[Vector2.new(1, 2)] ~= nil)
local places: {any} = {}
local _1 = Vector3.new(1, 2, 3)
places[_1] = (places[_1] or 0) + 1
local _2 = Vector3.new(1, 2, 3)
places[_2] = (places[_2] or 0) + 1
print(rivet_map_len(places))
