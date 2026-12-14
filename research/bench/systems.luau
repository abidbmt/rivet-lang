-- Pain 36: every scheduler and hook runtime in the collection, on one job: 20 systems that run
-- each frame. Each library is set up as its README sets it up, on the same frame event: a table
-- with `Connect`, which matter's and planck's docs allow in place of RunService.Heartbeat, fired
-- once a frame, each handler under its own pcall. Then one system of the 20 stops on the third
-- frame: what runs in that frame and after, and on Roblox what the game is told. Then a hook in
-- every system every frame: `useThrottle(0.5)` where the library has one, `useChange({ k })`
-- where it has that, beside the same by hand. Last, on Roblox, what Roblox itself charges for a
-- frame event with 20 connections and with one. Built and run by research/bench/systems.sh.

local TS = require(Packages.rbxts_include.RuntimeLib)
local function rbxts(name, path)
	return TS.import(Packages, Packages.node_modules["@rbxts"][name][path])
end

local N = 20
local FRAMES = 500
local RUNS = 9

-- What each system does: `body(i)`, set by each job.
local body: (i: number) -> () = function() end

-- 20 named systems: topo-runtime keys a system by its name, and matter and planck show it.
local function system1() body(1) end
local function system2() body(2) end
local function system3() body(3) end
local function system4() body(4) end
local function system5() body(5) end
local function system6() body(6) end
local function system7() body(7) end
local function system8() body(8) end
local function system9() body(9) end
local function system10() body(10) end
local function system11() body(11) end
local function system12() body(12) end
local function system13() body(13) end
local function system14() body(14) end
local function system15() body(15) end
local function system16() body(16) end
local function system17() body(17) end
local function system18() body(18) end
local function system19() body(19) end
local function system20() body(20) end
local systems = {
	system1, system2, system3, system4, system5, system6, system7, system8, system9, system10,
	system11, system12, system13, system14, system15, system16, system17, system18, system19, system20,
}

-- The frame event. `spawned` runs each handler in its own thread, as Roblox's events do, so a
-- stop reaches the game as it would; otherwise each runs under pcall and a stop is kept in `told`.
local Beat = {}
Beat.__index = Beat
local told = {}
local function newBeat()
	return setmetatable({ handlers = {}, spawned = false }, Beat)
end
function Beat.Connect(self, fn)
	table.insert(self.handlers, fn)
	local connection = { Connected = true }
	function connection.Disconnect(c)
		c.Connected = false
		local at = table.find(self.handlers, fn)
		if at then
			table.remove(self.handlers, at)
		end
	end
	return connection
end
function Beat.fire(self, dt)
	for _, fn in table.clone(self.handlers) do
		if self.spawned then
			task.spawn(fn, dt)
		else
			local ok, message = pcall(fn, dt)
			if not ok then
				table.insert(told, tostring(message))
			end
		end
	end
end

-- Rivet's: the program research/bench/systems.rivet compiles to, its RunService a table whose
-- Heartbeat is the frame event.
local function rivet(name)
	return function(beat)
		_G.RivetBenchBeat = beat
		__bundle.reset()
		local program = require(Packages[name])
		return program
	end
end

local forms = {}
local function form(name, start)
	table.insert(forms, { name = name, start = start })
end

form("by hand, one loop", function(beat)
	beat:Connect(function(dt)
		for i = 1, N do
			systems[i](dt)
		end
	end)
end)
form("by hand, a connection each", function(beat)
	for i = 1, N do
		beat:Connect(systems[i])
	end
end)
form("Rivet, an `on` each", rivet("RivetSystems"))
form("matter 0.9.0-beta.0 (matter-ecs), Loop", function(beat)
	local Matter = require(Packages.matter)
	local loop = Matter.Loop.new(Matter.World.new())
	loop:scheduleSystems(systems)
	loop:begin({ default = beat })
end)
form("matter 0.8.4 (ukendio), Loop", function(beat)
	local Matter = require(Packages.matter_ukendio)
	local loop = Matter.Loop.new(Matter.World.new())
	loop:scheduleSystems(systems)
	loop:begin({ default = beat })
end)
form("@rbxts/matter 0.8.5, Loop", function(beat)
	local Matter = rbxts("matter", "lib")
	local loop = Matter.Loop.new(Matter.World.new())
	loop:scheduleSystems(systems)
	loop:begin({ default = beat })
end)
form("planck, a phase on the event", function(beat)
	local Planck = require(Packages.planck.Planck)
	local phase = Planck.Phase.new("Update")
	local scheduler = Planck.Scheduler.new():insert(phase, { Heartbeat = beat }, "Heartbeat")
	for _, s in systems do
		scheduler:addSystem(s, phase)
	end
end)
-- rubine runs a system once for each archetype its query matches; a system with no query is a
-- "task", run once a frame (its DESIGN.md). Both ways: tasks, and systems whose query matches one
-- entity, so each runs once a frame.
local function rubine(withQuery)
	return function(beat)
		local rubine = require(Packages.rubine.lib)
		local jecs = require(Packages.rubine.luau_packages.jecs)
		local world = jecs.world()
		local Here = world:component()
		world:set(world:entity(), Here, true)
		local scheduler = rubine.scheduler(world)
		local phase = rubine.phase(scheduler)
		for _, s in systems do
			local system = rubine.system(scheduler, s, phase)
			if withQuery then
				system.query_terms(Here)
			end
		end
		local stepper = rubine.stepper(function(step)
			local connection = beat:Connect(step)
			return function()
				connection:Disconnect()
			end
		end)
		rubine.run_pipelines(scheduler, stepper, { rubine.pipeline(scheduler, { phase }) })
	end
end
form("rubine, tasks in a phase", rubine(false))
form("rubine, systems of one entity in a phase", rubine(true))
form("jecs-topo-runtime 0.0.3, Loop", function(beat)
	local runtime = rbxts("jecs-topo-runtime", "src")
	local loop = runtime.Loop.new()
	for _, s in systems do
		loop:scheduleSystem(s)
	end
	loop:begin(beat)
end)
form("topo-runtime 0.8.0, a step each", function(beat)
	local runtime = require(Packages.topo_runtime)
	local loop = runtime.Loop.new()
	for _, s in systems do
		beat:Connect(loop:schedule(s))
	end
end)

local function median(xs)
	table.sort(xs)
	return xs[(#xs + 1) // 2]
end

local function started(f)
	local beat = newBeat()
	local ok, program = pcall(f.start, beat)
	if not ok then
		print(`does not start | {f.name} | {string.gsub(tostring(program), "\n.*", "")}`)
		return nil
	end
	return { beat = beat, program = program }
end

-- 1. Time: 20 systems that each add one.
local count = 0
body = function()
	count += 1
end
local beats = {}
for _, f in forms do
	beats[f] = started(f)
end
for _, f in forms do
	local s = beats[f]
	if not s then
		continue
	end
	local beat, program = s.beat, s.program
	local times = {}
	for _ = 1, RUNS do
		count = 0
		table.clear(told)
		local before = if program then program.ran() else 0
		local t = os.clock()
		for _ = 1, FRAMES do
			beat:fire(1 / 60)
		end
		table.insert(times, (os.clock() - t) / FRAMES)
		if program then
			count = program.ran() - before
		end
		if count ~= N * FRAMES then
			print(`ran wrong | {f.name} | {count} system runs in {FRAMES} frames; first stop: {told[1]}`)
			times = nil
			break
		end
	end
	if not times then
		continue
	end
	local t = median(times) * 1e6
	print(`20 systems, a frame | {f.name} | {string.format("%.2f", t)} µs | {string.format("%.3f", t / N)} µs a system`)
end

-- 2. A stop: system 5 stops on frame 3 of 6.
local STOP_LINE = debug.info(1, "l") + 5
local frame = 0
local ranIn = {}
body = function(i)
	if i == 5 and frame == 3 then
		error("out of ammo")
	end
	ranIn[frame] = (ranIn[frame] or 0) + 1
end

local roblox = not __standin
local gameTold = {}
if roblox then
	game:GetService("ScriptContext").Error:Connect(function(message, trace)
		table.insert(gameTold, { kind = "error", text = `{message}\n{trace}` })
	end)
	game:GetService("LogService").MessageOut:Connect(function(message, kind)
		if kind == Enum.MessageType.MessageWarning then
			table.insert(gameTold, { kind = "warning", text = message })
		end
	end)
end

local function oneLine(text)
	text = string.gsub(text, "\n", " / ")
	text = string.gsub(text, "table: 0x%x+", "table")
	return text
end

for _, f in forms do
	local stopForm = f
	if f.name == "Rivet, an `on` each" then
		stopForm = { name = f.name, start = rivet("RivetStop") }
	end
	local beat = newBeat()
	beat.spawned = roblox
	table.clear(told)
	table.clear(ranIn)
	frame = 0
	local ok, program = pcall(stopForm.start, beat)
	if not ok then
		continue
	end
	table.clear(gameTold)
	local rivetBefore = 0
	for k = 1, 6 do
		frame = k
		if program then
			rivetBefore = program.ran()
		end
		beat:fire(1 / 60)
		if program then
			ranIn[k] = program.ran() - rivetBefore
		end
	end
	if roblox then
		task.wait(0.3)
	end
	local counts = {}
	for k = 1, 6 do
		table.insert(counts, tostring(ranIn[k] or 0))
	end
	local heard = {}
	for _, message in told do
		table.insert(heard, { kind = "stop", text = message })
	end
	for _, t in gameTold do
		table.insert(heard, t)
	end
	local all = {}
	for _, t in heard do
		table.insert(all, `{t.kind}: {t.text}`)
	end
	local text = table.concat(all, "\n")
	local names = string.find(text, `:{STOP_LINE}:`) ~= nil or string.find(text, "systems%-stop%.rivet:%d+") ~= nil
	print(`a stop | {f.name} | systems run in frames 1 to 6: {table.concat(counts, ", ")} | told: {#heard} | names the line: {if names then "yes" else "no"}`)
	print(`what it said | {f.name} | {string.sub(oneLine(text), 1, 300)}`)
end

-- 3. Hooks: each library's hook in all 20 systems, every frame.
local hooks = {}
local function hook(name, formName, use)
	table.insert(hooks, { name = name, form = formName, use = use })
end
local fired = 0
local last = {}
local seen = {}
local k = 0
hook("by hand: a time kept per system", "by hand, one loop", function()
	return function(i)
		local now = os.clock()
		if last[i] == nil or now - last[i] >= 0.5 then
			last[i] = now
			fired += 1
		end
	end
end)
hook("by hand: a value kept per system", "by hand, one loop", function()
	return function(i)
		if seen[i] ~= k then
			seen[i] = k
			fired += 1
		end
	end
end)
hook("useThrottle, matter 0.9.0-beta.0", "matter 0.9.0-beta.0 (matter-ecs), Loop", function()
	local useThrottle = require(Packages.matter).useThrottle
	return function()
		if useThrottle(0.5) then
			fired += 1
		end
	end
end)
hook("useThrottle, matter 0.8.4 (ukendio)", "matter 0.8.4 (ukendio), Loop", function()
	local useThrottle = require(Packages.matter_ukendio).useThrottle
	return function()
		if useThrottle(0.5) then
			fired += 1
		end
	end
end)
hook("useThrottle, planck's matter hooks plugin", "planck, a phase on the event", function()
	return nil
end)
hook("useThrottle, jecs-topo-runtime 0.0.3", "jecs-topo-runtime 0.0.3, Loop", function()
	local useThrottle = rbxts("jecs-topo-runtime", "src").useThrottle
	return function()
		if useThrottle(0.5) then
			fired += 1
		end
	end
end)
hook("useThrottle, topo-hooks 0.5.1", nil, function()
	local useThrottle = TS.import(Packages, Packages.node_modules["@rbxts"]["topo-hooks"].out.useThrottle)
	return function()
		if useThrottle(0.5) then
			fired += 1
		end
	end
end)
hook("useChange, topo-hooks 0.5.1", nil, function()
	local useChange = TS.import(Packages, Packages.node_modules["@rbxts"]["topo-hooks"].out).useChange
	return function()
		if useChange({ k }) then
			fired += 1
		end
	end
end)
hook("useChange, jecs-hooks 0.0.2", "jecs-topo-runtime 0.0.3, Loop", function()
	local useChange = TS.import(Packages, Packages.node_modules["@rbxts"]["jecs-hooks"].out).useChange
	return function()
		if useChange({ k }) then
			fired += 1
		end
	end
end)
hook("useChange, pretty-matter-hooks 0.12.3", "@rbxts/matter 0.8.5, Loop", function()
	local useChange = TS.import(Packages, Packages.node_modules["@rbxts"]["pretty-matter-hooks"].out).useChange
	return function()
		if useChange({ k }) then
			fired += 1
		end
	end
end)
hook("useChange, matter-hooks (lasttalon)", "matter-hooks' own Matter, Loop", function()
	local useChange = require(Packages.mh["matter-hooks"]).useChange
	return function()
		if useChange({ k }) then
			fired += 1
		end
	end
end)

local plain = {}
for _, f in forms do
	plain[f.name] = f
end
-- matter-hooks requires the Matter beside it, which is @rbxts/matter: its Loop runs the hooks.
plain["matter-hooks' own Matter, Loop"] = {
	start = function(beat)
		local Matter = require(Packages.mh.Matter)
		local loop = Matter.Loop.new(Matter.World.new())
		loop:scheduleSystems(systems)
		loop:begin({ default = beat })
	end,
}
-- planck's hooks plugin runs matter's topo runtime around each system. Its Luau docs say
-- `MatterHooks.new()`; the module gives the plugin as `MatterHooks.Plugin`.
local function planckHooks(beat)
	local Planck = require(Packages.planck.Planck)
	local MatterHooks = require(Packages.planck.MatterHooks)
	local phase = Planck.Phase.new("Update")
	local scheduler = Planck.Scheduler.new():addPlugin(MatterHooks.Plugin.new()):insert(phase, { Heartbeat = beat }, "Heartbeat")
	for _, s in systems do
		scheduler:addSystem(s, phase)
	end
	return MatterHooks.useThrottle
end
-- topo-hooks runs in topo-runtime 0.5.6's Loop, the version npm installs beside it.
local function topoHooksLoop(beat)
	local runtime = TS.import(Packages, Packages.node_modules["@rbxts"]["topo-runtime"].lib)
	local loop = runtime.Loop.new()
	for _, s in systems do
		beat:Connect(loop:schedule(s))
	end
end

for _, h in hooks do
	local beat = newBeat()
	local ok, use
	if h.name == "useThrottle, planck's matter hooks plugin" then
		ok, use = pcall(planckHooks, beat)
		if ok then
			local useThrottle = use
			use = function()
				if useThrottle(0.5) then
					fired += 1
				end
			end
		end
	else
		ok, use = pcall(h.use)
		if ok then
			local start = if h.form then plain[h.form].start else topoHooksLoop
			local started, message = pcall(start, beat)
			if not started then
				ok, use = false, message
			end
		end
	end
	if not ok then
		print(`hook does not load | {h.name} | {string.gsub(tostring(use), "\n.*", "")}`)
		continue
	end
	body = use
	local times = {}
	local firedFirst = 0
	for run = 1, RUNS do
		fired = 0
		table.clear(told)
		local t = os.clock()
		for frameAt = 1, FRAMES do
			k = frameAt // 10
			beat:fire(1 / 60)
		end
		table.insert(times, (os.clock() - t) / FRAMES)
		if run == 1 then
			firedFirst = fired
		end
		if #told > 0 then
			print(`hook stops | {h.name} | {string.gsub(told[1], "\n.*", "")}`)
			break
		end
	end
	local t = median(times) * 1e6
	print(`20 systems with a hook, a frame | {h.name} | {string.format("%.2f", t)} µs | {string.format("%.3f", t / N)} µs a system | fired {firedFirst} times in the first {FRAMES} frames`)
end

-- 4. What Roblox charges for an event's connections: a BindableEvent fired with 20 connections,
-- and with one that calls the 20.
if roblox then
	body = function()
		count += 1
	end
	for _, many in { true, false } do
		local event = Instance.new("BindableEvent")
		if many then
			for i = 1, N do
				event.Event:Connect(systems[i])
			end
		else
			event.Event:Connect(function()
				for i = 1, N do
					systems[i]()
				end
			end)
		end
		local times = {}
		for _ = 1, RUNS do
			local t = os.clock()
			for _ = 1, FRAMES do
				event:Fire()
			end
			table.insert(times, (os.clock() - t) / FRAMES)
		end
		event:Destroy()
		print(`Roblox's event, fired | {if many then "20 connections" else "one connection calling the 20"} | {string.format("%.2f", median(times) * 1e6)} µs`)
	end
end
