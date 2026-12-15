-- Pain 60: every state machine and behaviour tree library in the collection, on one guard, beside
-- two ways by hand and Rivet. The guard patrols, listens when it hears something, chases what it
-- sees, searches when it loses it, and gives up back to its patrol:
--   Patrol -> Listen | Chase      hear, see
--   Listen -> Search | Chase      lose, see
--   Chase  -> Search | Patrol     lose, give_up
--   Search -> Chase  | Patrol     see, give_up
-- Each version is a file in states/ (states/ts/src/ for the roblox-ts ones), written as its README
-- or docs write it, and hands this file:
--   make(typo)        a guard in Patrol; with typo, its "Listen" written "Lisen" where hear goes
--   hear, see, lose, give_up (guard)   the events, as the game calls them
--   name(guard)       the state it is in, or what a tree did last
--   go(guard, to)     a move straight to a state, where the library has one
--   send(guard, e)    an event by its name, where events are names
--   frame(guards, dt) what the game calls each frame, where the library asks for it
--   stop(guard)       where a guard has something to end
-- The hooks each version is given, enter(name) and exit(name), are wired to the library's own
-- (OnEnter, entry, onStart...) where it has them.
--
-- The checks, each on a new guard:
--   the story     hear, see, lose, see, lose, give_up: the state after each, read at once
--   the hooks     on hear in Patrol: which ran, at once or later in the frame
--   a wrong event hear while chasing, which the guard's moves don't allow
--   a wrong move  a move straight to Listen while chasing, where the library has one
--   a misspelt state and a misspelt event: what happens when the game runs it
-- The costs, for 1,000 guards, the middle of 5 rounds: making one; one move of the story (all
-- six events on every guard, and the deferred work after); where the library has one, a move
-- straight to a state (Chase, Search, Patrol, each allowed); a frame with every guard waiting in
-- Patrol, with what the library asks the game to call each frame; and off Roblox, the memory each
-- guard holds, and what it still holds once its guard is gone.
-- Built and run by research/bench/states.sh.
local ONLY = __only
local clock = os.clock
local RunService = game:GetService("RunService")
local GUARDS, ROUNDS, FRAMES = 1000, 5, 21
local STORY = { "hear", "see", "lose", "see", "lose", "give_up" }
local STRAIGHT = { "Chase", "Search", "Patrol" }
local WANT = "Listen Chase Search Chase Search Patrol"

local names = {
	"by hand",
	"checked by hand",
	"Rivet",
	"RobloxStateMachine",
	"roblox-state-machine",
	"finite-state-machine",
	"fsm",
	"hsm",
	"hfsm",
	"Velover FSM",
	"zarch",
	"Arch",
	"Canopy",
	"XState",
	"BehaviorTree",
	"btrees5",
	"behaviour-tree",
	"Velover BehaviorTree",
}
local files = {
	["by hand"] = "by-hand",
	["checked by hand"] = "by-hand-checked",
	["Rivet"] = "rivet",
	["RobloxStateMachine"] = "robloxstatemachine",
	["roblox-state-machine"] = "denispionicul",
	["finite-state-machine"] = "bytebit",
	["fsm"] = "zyrakia",
	["hsm"] = "hsm",
	["hfsm"] = "hfsm",
	["Velover FSM"] = "velover",
	["zarch"] = "zarch",
	["Arch"] = "arch",
	["Canopy"] = "canopy",
	["XState"] = "xstate",
	["BehaviorTree"] = "behaviortree",
	["btrees5"] = "btrees5",
	["behaviour-tree"] = "samuzen",
	["Velover BehaviorTree"] = "velover-bt",
}

-- Compiled roblox-ts asks ReplicatedStorage for rbxts_include, where roblox-ts puts it; the
-- versions' asks go to Packages, where it is (states.sh builds with --game=Game), and every other
-- service is Roblox's own. RuntimeLib finds the packages by walking up from the module that asks.
__bench_game = {
	GetService = function(_, name)
		return if name == "ReplicatedStorage" then Packages else game:GetService(name)
	end,
}

-- Warnings are caught: a library's warning is one of its answers.
local said: { string }? = nil
local realwarn = warn
warn = function(...)
	if said then
		local parts = {}
		for i = 1, select("#", ...) do
			table.insert(parts, tostring((select(i, ...))))
		end
		table.insert(said, table.concat(parts, " "))
	else
		realwarn(...)
	end
end

-- The hooks every version is given: they write to `log` while a check reads it.
local log: { string }? = nil
local on = {
	enter = function(name)
		if log then
			table.insert(log, "enter " .. tostring(name))
		end
	end,
	exit = function(name)
		if log then
			table.insert(log, "exit " .. tostring(name))
		end
	end,
}

local function cut(text: string, n: number)
	text = string.gsub(text, "\n", " / ")
	text = string.gsub(text, "^[%w%._%-%[%]\"@/ ]+:%d+: ", "")
	text = string.gsub(text, "table: 0x%x+", "table: 0x...")
	return if #text > n then string.sub(text, 1, n) .. "..." else text
end
local function probe(name: string, what: string, answer: any)
	print(`probe | {name} | {what} | {answer}`)
end
local function timed(name: string, what: string, us: number)
	print(string.format("time | %s | %s | %.3f us", name, what, us))
end
local function middle(list)
	table.sort(list)
	return list[(#list + 1) // 2]
end
local function settle()
	__flush()
end

-- What happened when a guard in `was` was asked to do what it may not.
local function outcome(ok: boolean, err: any, warned: { string }, now: string, was: string)
	if not ok then
		return `stops: {cut(tostring(err), 200)}`
	elseif #warned > 0 then
		return `warns "{cut(warned[1], 160)}"; in {now}`
	elseif now == was then
		return `nothing happens; in {now}`
	else
		return `moves; in {now}`
	end
end

-- A frame's cost: off Roblox, the stand-in's frame timed whole; on Roblox, the time between a
-- Heartbeat handler connected before any library is loaded and one connected after the guards
-- are made, so a library's own Heartbeat connection, made when it loads or when a guard is
-- made, runs between the two. `between` is called before the second is connected.
local fifo = true
if not __standin then
	local seen = {}
	local a = RunService.Heartbeat:Connect(function()
		table.insert(seen, "a")
	end)
	local b = RunService.Heartbeat:Connect(function()
		table.insert(seen, "b")
	end)
	while #seen < 4 do
		task.wait()
	end
	a:Disconnect()
	b:Disconnect()
	fifo = seen[1] == "a"
	probe("all", "Heartbeat ran handlers connected a, b in the order", `{seen[1]} {seen[2]}`)
end
local first, samples = nil, nil
if not __standin then
	RunService.Heartbeat:Connect(function()
		if not samples then
			return
		elseif fifo then
			first = clock()
		elseif first then
			table.insert(samples, clock() - first)
			first = nil
		end
	end)
end
local function frame_cost(between: () -> ()): number
	if __standin then
		between()
		local times = {}
		for i = 1, FRAMES do
			local t0 = clock()
			__frame()
			times[i] = clock() - t0
		end
		return middle(times)
	end
	between()
	first, samples = nil, {}
	local inner = RunService.Heartbeat:Connect(function()
		if not fifo then
			first = clock()
		elseif first then
			table.insert(samples, clock() - first)
			first = nil
		end
	end)
	while #samples < FRAMES + 1 do
		task.wait()
	end
	inner:Disconnect()
	local taken = samples
	first, samples = nil, nil
	table.remove(taken, 1)
	return middle(taken)
end

local function memory(): number
	if __standin then
		collectgarbage("collect")
	end
	return collectgarbage("count")
end

local function run(name: string)
	local v = require(Packages.Game[files[name]])(on, Packages)
	said = {}

	-- The story, read at once after each event.
	do
		local g = v.make()
		settle()
		local seen = {}
		for _, event in STORY do
			v[event](g)
			table.insert(seen, tostring(v.name(g)))
		end
		local story = table.concat(seen, " ")
		settle()
		probe(name, "the story, each state read at once", if story == WANT then "right" else `{story} (should be {WANT})`)
		if v.stop then
			v.stop(g)
		end
	end

	-- The hooks, on hear in Patrol.
	do
		local g = v.make()
		settle()
		log = {}
		v.hear(g)
		local now = table.concat(log, ", ")
		log = {}
		settle()
		local later = table.concat(log, ", ")
		log = nil
		probe(
			name,
			"the hooks on hear in Patrol",
			if now == "" and later == "" then "none" else `{if now == "" then "nothing" else now} at once{if later == "" then "" else `; {later} later`}`
		)
		if v.stop then
			v.stop(g)
		end
	end

	-- What the guard may not do, each asked of a guard chasing.
	local function chasing()
		local g = v.make()
		v.see(g)
		settle()
		return g
	end
	local function ask(what: string, g, f: () -> ())
		local was = tostring(v.name(g))
		said = {}
		local ok, err = pcall(f)
		settle()
		local now = if ok then tostring(v.name(g)) else "?"
		if not ok then
			local fine, n = pcall(v.name, g)
			now = if fine then tostring(n) else "?"
		end
		probe(name, what, outcome(ok, err, said, now, was))
		said = {}
		if v.stop then
			pcall(v.stop, g)
		end
	end
	do
		local g = chasing()
		ask("hear while chasing", g, function()
			v.hear(g)
		end)
	end
	if v.go then
		local g = chasing()
		ask("a move straight to Listen while chasing", g, function()
			v.go(g, "Listen")
		end)
		local h = chasing()
		ask('a move straight to "Lisen" while chasing', h, function()
			v.go(h, "Lisen")
		end)
	else
		probe(name, "a move straight to Listen while chasing", "none to make")
	end
	do
		said = {}
		local ok, g = pcall(v.make, true)
		if not ok then
			probe(name, 'hear in Patrol, its "Listen" written "Lisen"', `stops when made: {cut(tostring(g), 200)}`)
		elseif #said > 0 then
			probe(name, 'hear in Patrol, its "Listen" written "Lisen"', `warns when made: "{cut(said[1], 160)}"`)
			if v.stop then
				pcall(v.stop, g)
			end
		else
			settle()
			ask('hear in Patrol, its "Listen" written "Lisen"', g, function()
				v.hear(g)
			end)
		end
	end
	if v.send then
		local g = v.make()
		settle()
		ask('the event "heer" in Patrol', g, function()
			v.send(g, "heer")
		end)
	end
	said = {}

	-- The costs.
	local makes, moves, straight, frames, held, kept = {}, {}, {}, nil, nil, nil
	for round = 1, ROUNDS do
		local before = memory()
		local bare = if round == 1 then frame_cost(function() end) else 0
		local guards = table.create(GUARDS)
		local t0 = clock()
		for i = 1, GUARDS do
			guards[i] = v.make()
		end
		table.insert(makes, (clock() - t0) / GUARDS * 1e6)
		settle()
		if round == 1 then
			held = (memory() - before) * 1024 / GUARDS
		end
		local wrong = 0
		local t1 = clock()
		for _, event in STORY do
			local f = v[event]
			for i = 1, GUARDS do
				f(guards[i])
			end
		end
		settle()
		table.insert(moves, (clock() - t1) / (GUARDS * #STORY) * 1e6)
		if v.go then
			local go = v.go
			local t2 = clock()
			for _, to in STRAIGHT do
				for i = 1, GUARDS do
					go(guards[i], to)
				end
			end
			settle()
			table.insert(straight, (clock() - t2) / (GUARDS * #STRAIGHT) * 1e6)
		end
		for i = 1, GUARDS do
			if v.name(guards[i]) ~= "Patrol" then
				wrong += 1
			end
		end
		if wrong > 0 then
			probe(name, "guards not back in Patrol after the story", wrong)
		end
		if round == 1 then
			local connection
			local cost = frame_cost(function()
				if v.frame then
					connection = RunService.Heartbeat:Connect(function(dt)
						v.frame(guards, dt)
					end)
				end
			end)
			if connection then
				connection:Disconnect()
			end
			frames = (cost - bare) * 1e6
		end
		if v.stop then
			for i = 1, GUARDS do
				v.stop(guards[i])
			end
		end
		table.clear(guards)
		guards = nil
		settle()
		if round == 1 then
			kept = (memory() - before) * 1024 / GUARDS
		end
		if not __standin then
			task.wait()
		end
	end
	timed(name, "make a guard", middle(makes))
	timed(name, "a move", middle(moves))
	if #straight > 0 then
		timed(name, "a move straight to a state", middle(straight))
	end
	timed(name, "a frame, 1,000 guards waiting", math.max(frames, 0))
	if __standin then
		print(string.format("memory | %s | each guard holds | %d bytes", name, held))
		print(string.format("memory | %s | each guard keeps once gone | %d bytes", name, math.max(kept, 0)))
	end
	said = nil
end

local finished = false
task.spawn(function()
	for _, name in names do
		if ONLY == nil or table.find(string.split(ONLY, ","), name) then
			local ok, err = xpcall(run, debug.traceback, name)
			if not ok then
				said = nil
				log = nil
				print(`states | {name} | failed: {cut(tostring(err), 400)}`)
			end
		end
	end
	finished = true
end)
local waited = 0
while not finished and waited < 100 do
	if __standin then
		__frame()
		waited += 1 / 60
	else
		waited += task.wait(1)
	end
end
if not finished then
	print("states | all | stopped at 100 s")
end
