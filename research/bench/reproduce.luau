-- Pain 29: every library in the collection that helps play a multiplayer bug again. Randomness:
-- 100,000 draws of three kinds through math.random, Roblox's Random and DebugRandom; whether
-- DebugRandom's saved state gives the same draws after each kind of call; and what bringing a state
-- back costs after many draws. Recording: 1,000 inputs or remote calls kept by hand, by
-- input-capturer and by Rivet's runtime, and input-capturer's replay of what it kept.
-- Built and run by research/bench/reproduce.sh.

local roblox = not __standin
local TS = require(Packages.rbxts_include.RuntimeLib)

local RUNS = 9

local function median(xs)
	table.sort(xs)
	return xs[(#xs + 1) // 2]
end

-- The middle of RUNS runs, in µs a call; a wait between runs on Roblox, untimed.
local function timed(reps, fn)
	local times = {}
	for r = 1, RUNS do
		local t = os.clock()
		for _ = 1, reps do
			fn()
		end
		times[r] = (os.clock() - t) / reps * 1e6
		if roblox then
			task.wait()
		end
	end
	return median(times)
end

---------------------------------------------------------------- randomness

local DebugRandom = require(Packages.DebugRandom)
local DRAWS = 100000

local function drawsWith(name, make, note)
	local ok, err = pcall(function()
		local sum = 0
		local us = timed(1, function()
			local rng = make()
			sum = 0
			for i = 1, DRAWS // 3 do
				sum += rng.number() + rng.die() + rng.span()
			end
		end)
		print(`random | {name} | {string.format("%.1f", us / (DRAWS // 3 * 3) * 1000)} µs per 1,000 draws{if note then ` | {note}` else ""}`)
	end)
	if not ok then
		print(`random | {name} | stops: {err}`)
	end
end

if not roblox then
	print("random | needs Roblox's Random: the stand-in's ignores its seed")
else
	drawsWith("by hand: math.random, Luau's own generator", function()
		return {
			number = math.random,
			die = function()
				return math.random(1, 6)
			end,
			span = function()
				return -5 + math.random() * 10
			end,
		}
	end, "what Rivet games call; it can't be saved")
	drawsWith("by hand: Random.new(seed)", function()
		local r = Random.new(42)
		return {
			number = function()
				return r:NextNumber()
			end,
			die = function()
				return r:NextInteger(1, 6)
			end,
			span = function()
				return r:NextNumber(-5, 5)
			end,
		}
	end, "the seed saves where it began, not where it is")
	drawsWith("DebugRandom 1.0.3: new(seed), the same calls", function()
		local r = DebugRandom.new(42)
		return {
			number = function()
				return r:NextNumber()
			end,
			die = function()
				return r:NextInteger(1, 6)
			end,
			span = function()
				return r:NextNumber(-5, 5)
			end,
		}
	end)

	-- Does a saved state give the same draws? Each case makes `calls` draws of one kind, saves,
	-- brings the state back in a new object, and compares the next 1,000 NextNumber draws.
	local cases = {
		{ "NextNumber()", function(r)
			r:NextNumber()
		end },
		{ "NextInteger(1, 6)", function(r)
			r:NextInteger(1, 6)
		end },
		{ "NextInteger(1, 1000000)", function(r)
			r:NextInteger(1, 1000000)
		end },
		{ "NextInteger(0, 2^32 - 1)", function(r)
			r:NextInteger(0, 2 ^ 32 - 1)
		end },
		{ "NextInteger(0, 2^32)", function(r)
			r:NextInteger(0, 2 ^ 32)
		end },
		{ "NextInteger(0, 2^40)", function(r)
			r:NextInteger(0, 2 ^ 40)
		end },
		{ "NextNumber(-5, 5)", function(r)
			r:NextNumber(-5, 5)
		end },
		{ "NextNumber and NextInteger(1, 6) in turn", function(r, i)
			if i % 2 == 0 then
				r:NextNumber()
			else
				r:NextInteger(1, 6)
			end
		end },
		{ "NextUnitVector()", function(r)
			r:NextUnitVector()
		end },
		{ "Shuffle of 10", function(r)
			r:Shuffle({ 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 })
		end },
	}
	for _, case in cases do
		local name, call = case[1], case[2]
		local ok, result = pcall(function()
			local r = DebugRandom.new(42)
			for i = 1, 1000 do
				call(r, i)
			end
			local copy = DebugRandom.deserialize(r:Serialize())
			local text = DebugRandom.fromString(tostring(r))
			for k = 1, 1000 do
				local a, b, c = r:NextNumber(), copy:NextNumber(), text:NextNumber()
				if a ~= b or a ~= c then
					return `differs from draw {k}`
				end
			end
			return "the same 1,000 draws"
		end)
		print(`restore | 1,000 × {name} | {if ok then result else "stops: " .. tostring(result)}`)
	end
	do
		local r = Random.new(42)
		for i = 1, 1000 do
			r:NextInteger(1, 6)
			r:NextUnitVector()
		end
		local copy = r:Clone()
		local same = true
		for _ = 1, 1000 do
			if r:NextNumber() ~= copy:NextNumber() then
				same = false
			end
		end
		print(`restore | Random:Clone() by hand, after 2,000 mixed draws | {if same then "the same 1,000 draws" else "differs"} | in memory only: it can't be printed or saved`)
	end

	-- What bringing a state back costs after many draws.
	for _, n in { 10000, 100000, 1000000 } do
		local named = string.reverse((string.gsub(string.reverse(tostring(n)), "(%d%d%d)", "%1,")))
		named = string.gsub(named, "^,", "")
		local r = DebugRandom.new(42)
		for _ = 1, n do
			r:NextNumber()
		end
		local saved = r:Serialize()
		local ms = timed(1, function()
			DebugRandom.deserialize(saved)
		end) / 1000
		print(`restore | DebugRandom.deserialize after {named} draws | {string.format("%.2f", ms)} ms`)
	end
end

---------------------------------------------------------------- recording

local INPUTS = 1000

-- Inputs as a client's UserInputService gives them, one a frame: a key down, then up.
local function input(i)
	return {
		UserInputType = { Value = 8 }, -- Keyboard
		UserInputState = { Value = if i % 2 == 1 then 0 else 2 }, -- Begin, End
		KeyCode = { Value = 97 + ((i - 1) // 2) % 26 }, -- A to Z, each down and up
	}
end
local inputs = table.create(INPUTS)
for i = 1, INPUTS do
	inputs[i] = input(i)
end

do
	local kept
	local us = timed(20, function()
		kept = table.create(INPUTS)
		local t = 0
		for i = 1, INPUTS do
			local o = inputs[i]
			t += 1 / 60
			local key = o.KeyCode.Value
			table.insert(kept, {
				type = o.UserInputType.Value,
				state = o.UserInputState.Value,
				key = if key == 0 then nil else key,
				time = t,
			})
		end
	end)
	print(`record | by hand: a table per input in a list | {string.format("%.3f", us / INPUTS)} µs an input | keeps all {#kept}`)
end

do
	-- Rivet's runtime, as compiler/src/runtime.rs writes it for every server remote: the last 12
	-- calls, for a stop to name.
	local heard, at, hearing = {}, 0, setmetatable({}, { __mode = "k" })
	local function rivet_heard(player, name: string, how: string, ...: any)
		local call = { os.clock(), player, name, how, table.pack(...) }
		at = at % 12 + 1
		heard[at] = call
		hearing[coroutine.running()] = call
	end
	local player = { Name = "Ana", UserId = 1 }
	local us = timed(20, function()
		for i = 1, INPUTS do
			rivet_heard(player, "strike", "in", i, "Rock")
		end
	end)
	print(`record | Rivet: the last 12 remote calls a server heard | {string.format("%.3f", us / INPUTS)} µs a call | keeps 12, named in a stop`)
end

if roblox then
	print("record | input-capturer 0.1.3 | needs a client: it stops on a server, and a Luau execution task is one")
else
	local RunService = game:GetService("RunService")
	local UserInputService = game:GetService("UserInputService")
	__standin_client = true
	local ok, Capturer = pcall(function()
		return TS.import(Packages, Packages.node_modules["@rbxts"]["input-capturer"].out)
	end)
	__standin_client = false
	if not ok then
		print(`record | input-capturer 0.1.3 | does not start: {Capturer}`)
		-- Its serializer was published without the schema it needs, so the module stops as it
		-- loads. With serde.luau swapped for one that passes the list through, the rest runs.
		__bundle.reset()
		local out = Packages.node_modules["@rbxts"]["input-capturer"].out
		__bundle.preload(out.serde, {
			serialize = function(list)
				return table.clone(list)
			end,
			deserialize = function(list)
				return list
			end,
		})
		__standin_client = true
		ok, Capturer = pcall(function()
			return TS.import(Packages, out)
		end)
		__standin_client = false
		print(`record | input-capturer 0.1.3, serde swapped | {if ok then "starts" else `does not start: {Capturer}`}`)
	end
	if ok then
		-- Every input goes through the signals, so the same frames and inputs while it is not
		-- capturing are timed beside it: the difference is what capturing adds.
		local signalAlone = timed(20, function()
			for i = 1, INPUTS do
				RunService.RenderStepped:Fire(1 / 60)
				UserInputService.InputBegan:Fire(inputs[i], false)
			end
		end)
		local us = timed(20, function()
			Capturer.startCapture()
			for i = 1, INPUTS do
				RunService.RenderStepped:Fire(1 / 60)
				UserInputService.InputBegan:Fire(inputs[i], false)
			end
			Capturer.stopCapture()
		end)
		print(
			`record | input-capturer 0.1.3: startCapture, InputBegan | {string.format("%.3f", (us - signalAlone) / INPUTS)} µs an input | the frame and the input's signals, not capturing, {string.format("%.3f", signalAlone / INPUTS)}`
		)

		-- Replay: the inputs it gives back, in order, once each.
		local function replay(frames)
			Capturer.startCapture()
			for i = 1, 4 do
				for _ = 1, frames[i] do
					RunService.RenderStepped:Fire(1 / 60)
				end
				UserInputService.InputBegan:Fire(inputs[i], false)
			end
			Capturer.stopCapture()
			local got, status = {}, "?"
			pcall(function()
				local promise = Capturer.replay(Capturer.getCaptured(), function(entry)
					table.insert(got, entry.key)
					if #got > 40 then
						error("called back more than 40 times for 4 inputs", 0)
					end
				end)
				for _ = 1, 600 do
					__frame(1 / 60)
				end
				status = promise:getStatus()
			end)
			return `gave back {table.concat(got, ", ", 1, math.min(#got, 6))}{if #got > 6 then `, ... ({#got} in all, then the bench stopped it)` else ""}; its promise after 10 s: {status}`
		end
		print(`replay | input-capturer 0.1.3: 4 keys a frame apart (97, 97, 98, 98) | {replay({ 1, 1, 1, 1 })}`)
		print(`replay | input-capturer 0.1.3: two keys in the same frame | {replay({ 1, 0, 1, 1 })}`)
	end
end
