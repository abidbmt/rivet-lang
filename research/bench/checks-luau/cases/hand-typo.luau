--!strict
type Shape = { kind: "Circle", r: number } | { kind: "Rect", w: number, h: number } | { kind: "Empty" }

local function area(s: Shape): number
	if s.kind == "Circel" then
		return 1
	elseif s.kind == "Rect" then
		return s.w * s.h
	elseif s.kind == "Empty" then
		return 0
	end
	error(`no case for {s.kind}`)
end

return area
