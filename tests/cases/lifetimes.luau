-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local RunService = game:GetService("RunService")
local function every(seconds: number, turn, life)
	if not (seconds > 0) then
		error(`\`every\` waits more than 0 seconds from one turn to the next, and this is {seconds}`)
	end

	task.spawn(rivet_tie(coroutine.create(rivet_thread("`spawn` at rivet/prelude.rivet:16", @native function()
		local start: number = os.clock()
		local n: number = 1

		while true do
			task.wait(start + n * seconds - os.clock())
			rivet_run(turn)
			n = math.max(n + 1, (os.clock() - start) // seconds + 1)
		end
	end)), life))
end

@native local function countdown(from: number)
	for i = 0, from - 1 do
		rivet_logs:Output("{from - i}", { ["from - i"] = from - i })
		task.wait(1)
	end
end

local function round(number: number)
	local arena = Instance.new("Folder")
	arena.Name = `Round {number}`
	arena.Parent = workspace
	local frames: number = 0

	rivet_until(RunService.Heartbeat:Connect(rivet_thread("`on` at lifetimes.rivet:13", @native function(dt: number)
		frames += 1
	end, true)), arena)

	rivet_until(task.delay(30, rivet_thread("`after` at lifetimes.rivet:17", function()
		print("too late")
	end, true)), arena)

	local _1 = rivet_thread("`every` at lifetimes.rivet:21", function()
		print("ticking")
	end, true)

	every(0.5, _1, rivet_life(arena))
	countdown(3)
	arena:Destroy()
	rivet_logs:Output("round {number} took {frames} frames", { number = number, frames = frames })
end

task.spawn(rivet_thread("`spawn` at lifetimes.rivet:30", @native function()
	for n = 1, 2 do
		round(n)
	end
end))

print("started")
