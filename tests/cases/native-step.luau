-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local RunService = game:GetService("RunService")
@native local function half(x: number)
	local part: number = x / 2
	return part + 1
end

local function twice(x: number)
	local both: number = x * 2
	return both + 1
end

local function far(x: number)
	return x + twice(1)
end

@native local function least(x: number)
	if x < 0.5 then
		return 0.5
	end

	return x
end

@native local function slower(x: number)
	return least(x - 1)
end

@native local function sum_of(all: {any})
	local sum: number = 0

	for _, x: number in all do
		sum += x
	end

	return sum
end

@native local function step(runner: {any}, dt: number)
	local way = runner.way.go
	runner.at += way(dt)

	for _, after in runner.after do
		runner.at = after(runner.at)
	end
end

@native local function _1(x: number)
	return half(x)
end

local runner: {any} = {way = {go = _1}, after = {slower}, at = 0}
runner.at = far(sum_of({1, 2, 3}))

RunService.Heartbeat:Connect(rivet_thread("`on` at native-step.rivet:61", @native function(dt: number)
	step(runner, dt)
end, true))
