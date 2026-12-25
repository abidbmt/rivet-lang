-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_thread, rivet_unwind

local Spark = rivet_entity("Spark", {"at"})
local Spark_at = Spark.at

local function rivet_add_Spark(v1)
	local free = Spark[3]
	local s = #free

	if s > 0 then
		local f = free[s]
		free[s] = nil
		s = f
	else
		s = Spark[1] + 1
		Spark[1] = s
	end

	Spark[2] += 1
	local n = (Spark[4][s] or 0) + 1
	Spark[4][s] = n
	local h = s + n * 16777216
	Spark[5][s] = h
	Spark_at[s] = v1
	return h
end

local rivet_goes_Mode = {
	names = { "Idle", "Busy" },
	ways = {
		"Idle goes to Busy",
		"Busy goes to Idle",
	},
	{ [2] = true },
	{ [1] = true },
}

local failed: {any} = {1, 2, 3}

local function both(spark, a: number, b: number, spark_slot)
	if not spark_slot then
		spark_slot = spark % 16777216

		if Spark[5][spark_slot] ~= spark then
			spark_slot = nil
		end
	end

	return Spark_at[spark_slot or rivet_slot(Spark, spark)] * 100 + a * 10 + b
end

local function add(i: number)
	return both(rivet_add_Spark(i), failed[i] or rivet_past_end(failed, i), failed[i] or rivet_past_end(failed, i))
end

rivet_logs:Output("add {add(1)}, {Spark.len()} there", { ["add(1)"] = add(1), ["Spark.len()"] = Spark[2] })

task.delay(0, rivet_thread("`after` at kinds-in-order.rivet:25", function()
	print(add(5))
end, true))

task.delay(1, rivet_thread("`after` at kinds-in-order.rivet:29", function()
	rivet_logs:Output("the stop came after the add: {Spark.len()} there", { ["Spark.len()"] = Spark[2] })
end, true))

local function end_(box: {any}, life)
	local before: number = box[1]
	rivet_life_end(life)
	local later: number = box[1]
	return `{before}, then {later}`
end

local box: {any} = {0}
task.spawn(rivet_tie(coroutine.create(rivet_thread("`spawn` at kinds-in-order.rivet:44", @native function()
	local _1 = rivet_defer(function()
		box[1] += 1
	end)

	while true do
		task.wait(1)
	end

	rivet_done(_1)
end)), life))

rivet_logs:Output("a lifetime ended: {end(box, life)}", { ["end(box, life)"] = end_(box, life) })

local function hear(bell: {any}, life)
	local before: number = bell[1]

	life:Connect(rivet_thread("`on` at kinds-in-order.rivet:64", function()
		bell[1] += 1
	end, true))

	local later: number = bell[1]
	return `{before}, then {later}`
end

rivet_logs:Output("heard at once: {hear(Bell(rung: 0), life)}", { ["hear(Bell(rung: 0), life)"] = hear({0}, life) })

local function turn(guard: {any})
	local before: number = guard[2]
	local _2
	local _3 = guard[1]

	if _3 == 0 then
		_2 = 1
	else
		_2 = 2
	end

	rivet_go(rivet_goes_Mode, _2, 2, "guard.mode")
	guard[1] = 1
	rivet_went(guard, "mode")
	local later: number = guard[2]
	return `{before}, then {later}`
end

local guard: {any} = {0, 0}

task.spawn(rivet_tie(coroutine.create(rivet_thread("`spawn` at kinds-in-order.rivet:94", @native function()
	local _4 = rivet_defer(function()
		guard[2] += 1
	end)

	while true do
		task.wait(1)
	end

	rivet_done(_4)
end)), rivet_state_life(guard, "mode")))

rivet_logs:Output("a state left: {turn(guard)}", { ["turn(guard)"] = turn(guard) })

local function sum(a: number, b: number, c: number)
	return a + b + c
end

local function split(players: number, i: number)
	return sum(10 // (if players == 0 then rivet_nonzero(0, "//") else players), failed[i] or rivet_past_end(failed, i), failed[i] or rivet_past_end(failed, i))
end

local function lost(players: number)
	local _: number = 10 % (if players == 0 then rivet_nonzero(0, "%") else players)
	return 1
end

rivet_logs:Output("split {split(2, 1)}, {lost(3)}", { ["split(2, 1)"] = split(2, 1), ["lost(3)"] = lost(3) })

task.delay(2, rivet_thread("`after` at kinds-in-order.rivet:122", function()
	print(split(0, 5))
end, true))

task.delay(3, rivet_thread("`after` at kinds-in-order.rivet:126", function()
	print(lost(0))
end, true))
