-- Pain 55: every debug-draw library in the collection, on one job: 100 lines that move each
-- frame, drawn on a server for 60 frames, the way a developer watches hitboxes or paths on a live
-- server. Each draws as its README draws a line that changes every frame: those drawn anew each
-- frame (immediate) draw 100 and run the library's own frame step; those that keep a line
-- (retained) make 100 once and move them. The frames run back to back, without yielding, so no
-- library's own Heartbeat or render-step connection runs between them; a library's step is called
-- where it is one, so every row is the same work: 100 lines changed and shown, once. Then the
-- cost of the same 100 calls with the library's switch off, which is what draws left in a live
-- game cost when nobody watches. Last, for the libraries whose step waits for a client's render
-- step, the same draws for 120 real frames on the server, as a game left drawing there would make
-- them: what piles up. Built and run by research/bench/live-draw.sh.

_G.UTIL_TARGET = "roblox"
local TS = require(Packages.rbxts_include.RuntimeLib)
local function rbxts(name)
	return TS.import(Packages, Packages.node_modules["@rbxts"][name].out)
end

local LINES, FRAMES, RUNS = 100, 60, 5
local from, to = table.create(LINES), table.create(LINES)
local seed = Random.new(55)
for i = 1, LINES do
	from[i] = Vector3.new(seed:NextNumber(-50, 50), seed:NextNumber(0, 20), seed:NextNumber(-50, 50))
	to[i] = from[i] + Vector3.new(seed:NextNumber(-5, 5), seed:NextNumber(-5, 5), seed:NextNumber(-5, 5))
end
local shift = table.create(FRAMES)
for f = 1, FRAMES do
	shift[f] = Vector3.new(f * 0.01, 0, 0)
end

local function result(label, name, text)
	print(`{label} | {name} | {text}`)
end

-- Each library: { setup() -> frame(f), off() -> frame(f) or nil, what it uses }.
local libraries = {}
local function add(name, build)
	table.insert(libraries, { name, build })
end

add("by hand, one WireframeHandleAdornment", function()
	local wire = Instance.new("WireframeHandleAdornment")
	wire.Adornee = workspace.Terrain
	wire.Parent = workspace.Terrain
	local DRAW = true
	local function frame(f)
		wire:Clear()
		local s = shift[f]
		for i = 1, LINES do
			wire:AddLine(from[i] + s, to[i] + s)
		end
	end
	local function off(f)
		if DRAW then
			return
		end
		frame(f)
	end
	return frame, off
end)

add("by hand, 100 LineHandleAdornments", function()
	local lines = table.create(LINES)
	for i = 1, LINES do
		local line = Instance.new("LineHandleAdornment")
		line.Adornee = workspace.Terrain
		line.Parent = workspace.Terrain
		lines[i] = line
	end
	return function(f)
		local s = shift[f]
		for i = 1, LINES do
			local a, b = from[i] + s, to[i] + s
			local line = lines[i]
			line.CFrame = CFrame.lookAt(a, b)
			line.Length = (b - a).Magnitude
		end
	end
end)

add("gizmo (christopher-buss), line.draw", function()
	local Gizmo = require(Packages.Gizmo)
	local step = Gizmo.bench_step
	Gizmo.bench_on()
	return function(f)
		local s = shift[f]
		for i = 1, LINES do
			Gizmo.line.draw(from[i] + s, to[i] + s)
		end
		step()
	end, function(f)
		local s = shift[f]
		Gizmo.bench_off()
		for i = 1, LINES do
			Gizmo.line.draw(from[i] + s, to[i] + s)
		end
	end
end)

add("better-gizmos (@rbxts), line:assign", function()
	local Gizmo = require(Packages.BetterGizmos)
	local outputs = table.create(LINES)
	for i = 1, LINES do
		outputs[i] = Gizmo.line:draw(from[i], to[i])
	end
	return function(f)
		local s = shift[f]
		for i = 1, LINES do
			Gizmo.line:assign(outputs[i], from[i] + s, to[i] + s)
		end
	end
end)

add("ceive-im-gizmo, Ray:Draw", function()
	local Ceive = require(Packages.Ceive)
	return function(f)
		local s = shift[f]
		Ceive.DoCleaning()
		for i = 1, LINES do
			Ceive.Ray:Draw(from[i] + s, to[i] + s)
		end
	end, function(f)
		local s = shift[f]
		Ceive.SetEnabled(false)
		for i = 1, LINES do
			Ceive.Ray:Draw(from[i] + s, to[i] + s)
		end
	end, function(f)
		local s = shift[f]
		Ceive.SetEnabled(true)
		Ceive.DoCleaning()
		for _ = 1, 120 do
			for i = 1, LINES do
				Ceive.Ray:Draw(from[i] + s, to[i] + s)
			end
			task.wait()
		end
		return `{Ceive.ActiveRays} lines held after the last frame: each Draw schedules a cleaning with task.delay`
	end
end)

add("gizmos (snarlyzoo, @rbxts), drawLine", function()
	local Gizmos = require(Packages.RbxtsGizmos)
	return function(f)
		local s = shift[f]
		for i = 1, LINES do
			Gizmos:drawLine(from[i] + s, to[i] + s)
		end
		Gizmos:forceUpdate()
	end, function(f)
		local s = shift[f]
		Gizmos.enabled = false
		for i = 1, LINES do
			Gizmos:drawLine(from[i] + s, to[i] + s)
		end
	end, function(f)
		local s = shift[f]
		Gizmos.enabled = true
		Gizmos:forceUpdate()
		for _ = 1, 120 do
			for i = 1, LINES do
				Gizmos:drawLine(from[i] + s, to[i] + s)
			end
			task.wait()
		end
		local t = os.clock()
		Gizmos:forceUpdate()
		return string.format("nothing was drawn; the next step drew all 120 frames' lines at once, in %.0f us: its queue is emptied only by its render step, which a server never runs", (os.clock() - t) * 1e6)
	end
end)

add("visualize (@rbxts), line", function()
	local Visualize = rbxts("visualize").Visualize
	return function(f)
		local s = shift[f]
		for i = 1, LINES do
			Visualize:line(from[i] + s, to[i] + s)
		end
		Visualize:step()
	end, function(f)
		local s = shift[f]
		Visualize.config.enabled = false
		for i = 1, LINES do
			Visualize:line(from[i] + s, to[i] + s)
		end
	end, function(f)
		local s = shift[f]
		Visualize.config.enabled = true
		local before = #workspace.Terrain:GetChildren()
		for _ = 1, 120 do
			for i = 1, LINES do
				Visualize:line(from[i] + s, to[i] + s)
			end
			task.wait()
		end
		return `{#workspace.Terrain:GetChildren() - before} more adornments; it steps on Heartbeat on a server`
	end
end)

add("perceive, line", function()
	local perceive = require(Packages.Perceive).perceive
	return function(f)
		local s = shift[f]
		for i = 1, LINES do
			perceive.line(from[i] + s, to[i] + s)
		end
		perceive.step()
	end
end)

add("rbx-draw (Quenty's Draw), updateRay", function()
	local Draw = require(Packages.Draw)
	local parts = table.create(LINES)
	for i = 1, LINES do
		parts[i] = Draw.ray(Ray.new(from[i], to[i] - from[i]))
	end
	return function(f)
		local s = shift[f]
		for i = 1, LINES do
			Draw.updateRay(parts[i], Ray.new(from[i] + s, to[i] - from[i]))
		end
	end
end)

local function time(frame)
	local runs = table.create(RUNS)
	for r = 1, RUNS do
		local t = os.clock()
		for f = 1, FRAMES do
			frame(f)
		end
		runs[r] = (os.clock() - t) / FRAMES * 1e6
	end
	table.sort(runs)
	return runs[(RUNS + 1) // 2]
end

for _, entry in libraries do
	local name, build = entry[1], entry[2]
	if __only and name ~= __only then
		continue
	end
	local instances = #workspace:GetDescendants()
	local ok, frame, off, live = pcall(build)
	if not ok then
		result("loads", name, `no: {frame}`)
		continue
	end
	local okRun, err = pcall(frame, 1)
	if not okRun then
		result("draws", name, `stops: {err}`)
		continue
	end
	local us = time(frame)
	result("100 lines a frame", name, string.format("%.1f us a frame, %.2f us a line; %d Instances made", us, us / LINES, #workspace:GetDescendants() - instances))
	if off then
		local okOff, errOff = pcall(off, 1)
		if okOff then
			result("100 lines a frame, switched off", name, string.format("%.2f us a frame", time(off)))
		else
			result("switched off", name, `stops: {errOff}`)
		end
	end
	if live then
		local okLive, text = pcall(live, 1)
		result("120 real frames on a server, drawing only", name, okLive and text or `stops: {text}`)
	end
end
