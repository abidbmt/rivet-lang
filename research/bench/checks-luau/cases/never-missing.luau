--!strict
-- The same, ending in a function that takes `never`: what is left must be nothing.
type Shape = { kind: "Circle", r: number } | { kind: "Rect", w: number, h: number } | { kind: "Empty" } | { kind: "Tri", b: number, h: number }

local function absurd(s: never): never
	error(`no case for {s}`)
end

local function area(s: Shape): number
	if s.kind == "Circle" then
		return 3.14159 * s.r * s.r
	elseif s.kind == "Rect" then
		return s.w * s.h
	elseif s.kind == "Empty" then
		return 0
	end
	return absurd(s)
end

return area
