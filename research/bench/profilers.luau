-- Pain 39: every profiler in the collection that a game calls, on one job: 20 systems a frame,
-- each a small piece of work, each measured by the library the way its README measures one. The
-- cost is what measuring adds to a system, against the work alone. Off Roblox the stand-in plays
-- a Studio playtest (RunService:IsStudio() is true), where Tracy and Lori record; on Roblox it is
-- a live server, where they do what they do there. Then what each kept. Built and run by
-- research/bench/profilers.sh.

local roblox = not __standin
if not roblox then
	__standin_studio = true
end

local TS = require(Packages.rbxts_include.RuntimeLib)
local function rbxts(name, path)
	local package = Packages.node_modules["@rbxts"][name]
	return TS.import(Packages, if path then package[path] else package)
end

local N = 20
local FRAMES = 1000
local RUNS = 9

local sink = 0
local function work()
	local s = 0
	for i = 1, 30 do
		s += i * i
	end
	sink += s
end

local names = {}
for i = 1, N do
	names[i] = `system{i}`
end

-- Each form: setup() gives run(i), which runs system i measured, and optionally frame() for the
-- end of a frame, after(), untimed, once the runs are done, and kept(), what it holds then.
local forms = {}
local function form(name, setup)
	table.insert(forms, { name = name, setup = setup })
end

form("nothing: the work alone", function()
	return { run = function()
		work()
	end }
end)

form("by hand: os.clock before and after", function()
	local total = table.create(N, 0)
	return {
		run = function(i)
			local t = os.clock()
			work()
			total[i] += os.clock() - t
		end,
		kept = function()
			return `a total for each of {#total} systems`
		end,
	}
end)

form("Roblox: debug.profilebegin and profileend", function()
	return { run = function(i)
		debug.profilebegin(names[i])
		work()
		debug.profileend()
	end }
end)

form("tracy-luau: ZoneBegin and ZoneEnd", function()
	local Tracy = require(Packages.Tracy)
	local ZoneBegin, ZoneEnd = Tracy.ZoneBegin, Tracy.ZoneEnd
	return {
		run = function(i)
			ZoneBegin(names[i])
			work()
			ZoneEnd()
		end,
		-- Tracy sends what it holds on a frame at least 0.25 s after its last send: frames
		-- for 0.6 s, untimed, so its send is counted.
		after = function()
			local t = os.clock()
			repeat
				if roblox then
					task.wait()
				else
					__frame(1 / 60)
				end
			until os.clock() - t > 0.6
		end,
		kept = function()
			local s = Tracy.GetStats()
			local bytes = s.BytesSent + s.PendingBytes
			return `active {Tracy.IsActive()}; {math.round(bytes / (RUNS * FRAMES))} bytes a frame; {s.BatchesSent} sends of {s.BytesSent // 1024} KB took {string.format("%.1f", s.FlushSeconds * 1e3)} ms of the game's time, {s.PendingBytes // 1024} KB waiting`
		end,
	}
end)

form("Lori: time() and done()", function()
	local Lori = require(Packages.Lori)
	local lori = Lori.create()
	return {
		run = function(i)
			local done = lori:time("bench", names[i])
			work()
			done()
		end,
		kept = function()
			return `active {lori:isActive()}; a trace only for a call past its slow line ({lori.config.slowTraceMs} ms)`
		end,
	}
end)

local function jabbyForm(package)
	return function()
		local jabby = rbxts(package, "out")
		local scheduler = jabby.scheduler.create()
		local ids = {}
		for i = 1, N do
			ids[i] = scheduler:register_system({ name = names[i] })
		end
		return {
			run = function(i)
				scheduler:run(ids[i], work)
			end,
			kept = function()
				return `{#scheduler.system_frames[ids[1]]} frames kept for a system`
			end,
		}
	end
end
form("jabby 0.5.1: scheduler:run", jabbyForm("jabby"))
form("ebba 0.2.5: scheduler:run", jabbyForm("ebba"))

form("gorp (gorp-ts): scheduler:system, finish each frame", function()
	local gorp = require(Packages.gorp_ts.main).default
	local scheduler = gorp.scheduler("bench")
	return {
		run = function(i)
			scheduler:system(names[i], work)
		end,
		frame = function()
			scheduler:finish()
		end,
		kept = function()
			local data = scheduler.system_data[1]
			return if data then `a rolling average of {#data.average.values or 0} for a system` else "nothing"
		end,
	}
end)

local function median(xs)
	table.sort(xs)
	return xs[(#xs + 1) // 2]
end

local bare
for _, f in forms do
	local ok, made = pcall(f.setup)
	if not ok then
		print(`does not start | {f.name} | {string.gsub(tostring(made), "\n.*", "")}`)
		continue
	end
	local run, frame = made.run, made.frame
	local times = {}
	local fine, err = pcall(function()
		for r = 1, RUNS do
			local t = os.clock()
			for _ = 1, FRAMES do
				for i = 1, N do
					run(i)
				end
				if frame then
					frame()
				end
			end
			table.insert(times, (os.clock() - t) / FRAMES)
			-- Untimed: a frame for whatever the library does at the end of one (Tracy sends),
			-- and a wait on Roblox, which stops a script that runs too long without one.
			if roblox then
				task.wait()
			else
				__frame(1 / 60)
			end
		end
	end)
	if not fine then
		print(`stops | {f.name} | {string.gsub(tostring(err), "\n.*", "")}`)
		continue
	end
	local t = median(times) * 1e6
	bare = bare or t
	if made.after then
		made.after()
	end
	local kept = if made.kept then made.kept() else ""
	print(`20 systems measured, a frame | {f.name} | {string.format("%.2f", t)} µs | {string.format("%.3f", (t - bare) / N)} µs a system more than the work | {kept}`)
end
