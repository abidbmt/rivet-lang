-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local function next_goal()
	return 0.9
end

local function lerped(range: {any}, start: number, goal: number, t: number)
	local range_low: number = range.low
	local range_high: number = range.high
	print(range_low + (range_high - range_low) * t)
	print(rivet_lerp(range_low, range_high, t))
	print(start + t * (goal - start))
	print(((goal - start) * t + start) * 10)
	print(rivet_lerp(start, goal, t))
end

lerped({low = 0.2, high = 0.9}, -0.1, 0.3, 1)
lerped({low = 0.1, high = 0.1}, 0.1, 0.1, 0.2)

local function grown(level: number, start: number, from: number, to: number)
	print(1 + (level - 1) * 0.12)
	print(from + (to - from) * level)
	print(start + (next_goal() - start) * 0.5)
end

grown(3, 0.2, 2, 6)

local function eased(goal: number, t: number)
	local x: number = 0.5
	x += (goal - x) * t
	local hand: {any} = {at = 0}
	local hand_at_: number = hand.at
	local hand_at: number = hand_at_ + t * (goal - hand_at_)
	hand.at = hand_at
	print(`{x} {hand_at}`)
end

eased(2, 0.5)
