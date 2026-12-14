--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from abs-compare.rivet at -O1. Edit the Rivet file, not this one.
local function sides(x: number)
	local out: string = ""
	if x > 2 or x < -2 then
		out ..= "a"
	end
	if x >= 2 or x <= -2 then
		out ..= "b"
	end
	if x < 2 and x > -2 then
		out ..= "c"
	end
	if x <= 2 and x >= -2 then
		out ..= "d"
	end
	if x > 2 or x < -2 then
		out ..= "e"
	end
	if x <= 0 and x >= -0 then
		out ..= "f"
	end
	return out
end
for _, x: number in {-3, -2, -1.5, -0, 0, 1.5, 2, 3, 1 / 0, -1 / 0, 0 / 0} do
	print(`{x}: {sides(x)}`)
end
local spots: {any} = {{x = -600}, {x = 10}, {x = 1}}
for _, spot: {any} in spots do
	local spot_x: number = spot.x
	if spot_x > 500 or spot_x < -500 then
		print("out")
	elseif math.abs(spot_x) > 5 then
		print("in")
	end
end
if -7 > 6 or -7 < -6 then
	print("whole")
end
return nil
