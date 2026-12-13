--!optimize 2
-- Sharing, branch F, one owner with a key into a pool: main's bar with what F's meaning changes, written by
-- sketch/stages/1-wave-step/sharing/f/runs/bar_f.py, which says what each change is. A building is moved into the
-- pool and marked with it; a key is the building; `buildings[key]` stops once it is removed, `get` gives absent.
-- The bar of limit 3 for stage 1, the wave round's step (../step.rivet): the Luau a careful writer
-- would write for the same game by hand, with the same meaning as limit 1 asks: the checks the
-- compiler writes, each written as carefully optimized Luau would write it, stopping with the same
-- message and the same state. Checks the compiler writes on a value that can never fail them are
-- left out: a constant written in the file (`RANGE`), and the bounds of a place that is only read.
-- Outside the timed step every check the compiler writes is kept, but its second test of `wave + 1`
-- (step.rivet:196), which tests the value step.rivet:195 has just passed.
--   * A kind is kept as the control flow frame's hand-written Luau keeps it
--     (sketch/04-flow/frame/slice/luau/b.luau): an enemy's `goal` names its case, and `target`,
--     `since` and `ends` hold its data; the round is three file locals.
--   * A `match` is an `if` chain on a local, the last case untested.
--   * A value worked out the same way for every enemy (`SPEED * dt`, whether `now` is NaN) is worked
--     out once before the loop, and tested where the game reads it, so a stop leaves the same state.
--   * `v.Magnitude` and `v.Unit` are `vector.magnitude(v)` and `vector.normalize(v)`.
--   * Found faster on 2026-12-02 (bar-search/README.md), and so the bar since: an enemy's fields are kept
--     one list per field, as an ECS keeps them (`enemies[i]` is its goal, `E_position[i]` its position);
--     `building_at` and `cell` are written in place in the step; each number and vector is named with
--     its type, which native code reads; and the `match` tests the case most enemies are in, `Walking`,
--     first. The bars before are bar-search/first.luau and bar-search/order.luau.
-- Since 2026-12-10 (queue row 70), the step's meaning as it stands on main, which tests/hands/ checks on 19 worlds
-- at every level: a list read past its end stops at its line (the errors pair, R: `PATH[enemy.next]`), read
-- before the cell the enemy stands on, as the step reads it; the cell's stops say `math.round(at.X / CELL)`; and
-- each stop names the line of step.rivet the compiler names today (tools/hands-lines.py). The bar before is this
-- file at 3d915b6, whose stops named the list of structs' step (lists/step.rivet) and which had no stop past the
-- path's end.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- D27 B and D31 B: a comparison with a NaN side stops, naming the side.
local function _rivet_cmp_nan(a: number, left: string, right: string, at: string, ...)
    error(`compared with NaN: {if a ~= a then left else right} is NaN ({at})`, 0)
end
-- D7 A with D8 B: an int step past ±2^52 stops.
local function _rivet_int_stop(r: number, what: string, at: string, ...)
    error(`past the int's range: {what} gives {r} ({at})`, 0)
end
-- D4 A: a fraction made whole that has no whole value within the int's range stops.
local function _rivet_whole_stop(r: number, what: string, at: string, ...)
    error(`made whole: {what} is {r}, not a whole number within the int's range ({at})`, 0)
end
-- D29 B: a step whose result is NaN stops.
local function _rivet_nan_stop(what: string, at: string, ...)
    error(`made a NaN: {what} ({at})`, 0)
end
-- Sharing, F: `pool[key]` stops once the key's record is removed.
local function _rivet_pool_gone(what: string, at: string, ...)
    error(`removed: {what} reads a record its pool no longer holds ({at})`, 0)
end
-- Errors, R: a list read stops past the end.
local function _rivet_past_end(list: any, i: any, what: string, at: string, ...)
    error(`past the end: {what} reads place {i} of {#list} ({at})`, 0)
end


local GRID = 24
local PATH = { Vector3.new(0, 0, 12), Vector3.new(9, 0, 12), Vector3.new(9, 0, 4), Vector3.new(23, 0, 4) }
local WAVES = { 6, 10, 0, 16 }
local WIDTH = { wall = 1, turret = 2 }
local DEPTH = { wall = 3, turret = 2 }
local SPAWN_TRIES = 3
local SPEED = 4
local SWING = 1
local RANGE = 6
local DAMAGE = 6
local STUN = 0.5
local REST = 5
local MAX = 4503599627370496

local message = ReplicatedStorage.Remotes.Message
local rng = Random.new(7)
local round, round_ends, round_wave, round_since = "Lobby", 10, 0, 0
local base_health = 20
local grid = {}
local buildings = {}
-- One list per field (2026-12-02, bar-search/README.md): enemy i is `enemies[i]`, its goal, with its
-- position in E_position[i], and so on. A field with no value is `false`, so every list stays a list.
local enemies = {}
local E_position, E_next, E_health, E_target, E_since, E_ends = {}, {}, {}, {}, {}, {}

local function cell(x: number, z: number): number
	local c = x * GRID
	if c > MAX or c < -MAX then _rivet_int_stop(c, "x * GRID", "step.rivet:92") end
	c += z
	if c > MAX or c < -MAX then _rivet_int_stop(c, "x * GRID + z", "step.rivet:92") end
	return c
end

local function building_at(at: vector)
	local x = math.round(at.X)
	if not (x >= -MAX and x <= MAX) then _rivet_whole_stop(x, "math.round(at.X / CELL)", "step.rivet:95") end
	local z = math.round(at.Z)
	if not (z >= -MAX and z <= MAX) then _rivet_whole_stop(z, "math.round(at.Z / CELL)", "step.rivet:95") end
	return grid[cell(x, z)]
end

local function place(what, x0, z0)
	local r = #buildings + 1
	local b = { what = what, x = x0, z = z0, health = 30, fired = 0, kills = 0, _pool = buildings, _row = r }
	buildings[r] = b
	-- Outside the timed step: the int checks are kept as the compiler writes them. Branch B of where a
	-- list counts from writes the cells `x0..<x0 + WIDTH[what]`, whose last value `xe - 1` needs no check.
	local xe = x0 + WIDTH[what]
	if xe > MAX or xe < -MAX then _rivet_int_stop(xe, "x0 + WIDTH[what]", "step.rivet:101") end
	for x = x0, xe - 1 do
		local ze = z0 + DEPTH[what]
		if ze > MAX or ze < -MAX then _rivet_int_stop(ze, "z0 + DEPTH[what]", "step.rivet:102") end
		for z = z0, ze - 1 do
			grid[cell(x, z)] = b
		end
	end
end

local function fire(turret, now: number)
	if turret.what ~= "turret" or turret.health <= 0 then return end
	local since = now - turret.fired
	if since ~= since then _rivet_nan_stop("now - turret.fired", "step.rivet:109") end
	if since < SWING then return end
	local x, z = turret.x + 1, turret.z + 1
	if x > MAX or x < -MAX then _rivet_int_stop(x, "turret.x + 1", "step.rivet:110") end
	if z > MAX or z < -MAX then _rivet_int_stop(z, "turret.z + 1", "step.rivet:110") end
	local center: vector = Vector3.new(x, 0, z)
	local G, P, H, EN = enemies, E_position, E_health, E_ends
	for i = 1, #G do
		if H[i] <= 0 then continue end
		local p: vector = P[i]
		local d = vector.magnitude(p - center)
		if d ~= d then _rivet_cmp_nan(d, "enemy.position.distance(center)", "RANGE", "step.rivet:112") end
		if d > RANGE then continue end
		turret.fired = now
		H[i] -= DAMAGE
		if H[i] <= 0 then
			G[i] = "Dead"
			local k = turret.kills + 1
			if k > MAX or k < -MAX then _rivet_int_stop(k, "turret.kills + 1", "step.rivet:117") end
			turret.kills = k
		else
			local ends = now + STUN
			if ends ~= ends then _rivet_nan_stop("now + STUN", "step.rivet:119") end
			G[i] = "Stunned"
			EN[i] = ends
		end
		return
	end
end

local function step(now: number, dt: number)
	local reach = SPEED * dt
	local now_nan = now ~= now
	local G, P, NX, H, TG, SN, EN = enemies, E_position, E_next, E_health, E_target, E_since, E_ends
	for i = 1, #G do
		local goal = G[i]
		if goal == "Walking" then
			local to: vector = PATH[NX[i]]
			if to == nil then _rivet_past_end(PATH, NX[i], "PATH[enemy.next]", "step.rivet:130") end
			local position: vector = P[i]
			local x = math.round(position.X)
			if not (x >= -MAX and x <= MAX) then _rivet_whole_stop(x, "math.round(at.X / CELL)", "step.rivet:95") end
			local z = math.round(position.Z)
			if not (z >= -MAX and z <= MAX) then _rivet_whole_stop(z, "math.round(at.Z / CELL)", "step.rivet:95") end
			local c = x * GRID
			if c > MAX or c < -MAX then _rivet_int_stop(c, "x * GRID", "step.rivet:92") end
			c += z
			if c > MAX or c < -MAX then _rivet_int_stop(c, "x * GRID + z", "step.rivet:92") end
			local b = grid[c]
			if b ~= nil and b._pool ~= buildings then _rivet_pool_gone("buildings[key]", "step.rivet:131") end
			if b ~= nil and b.health > 0 then
				G[i] = "Breaking"
				TG[i] = b
				SN[i] = now
				continue
			end
			local d = to - position
			local m = vector.magnitude(d)
			if m ~= m then _rivet_cmp_nan(m, "enemy.position.distance(to)", "0.1", "step.rivet:133") end
			if m > 0.1 then
				if reach ~= reach then _rivet_nan_stop("SPEED * dt", "step.rivet:134") end
				local by = math.min(m, reach)
				if by ~= by then _rivet_nan_stop("math.min(d.magnitude, SPEED * dt)", "step.rivet:134") end
				P[i] = position + vector.normalize(d) * by
			elseif NX[i] == #PATH then
				local h = base_health - 1
				if h > MAX or h < -MAX then _rivet_int_stop(h, "baseHealth - 1", "step.rivet:136") end
				base_health = h
				H[i] = 0
				G[i] = "Dead"
			else
				local n = NX[i] + 1
				if n > MAX or n < -MAX then _rivet_int_stop(n, "enemy.next + 1", "step.rivet:140") end
				NX[i] = n
			end
		elseif goal == "Dead" then
			continue
		elseif goal == "Breaking" then
			local target = TG[i]
			if target._pool ~= buildings or not (target.health > 0) then
				G[i] = "Walking"
			else
				local t = now - SN[i]
				if t ~= t then _rivet_nan_stop("now - since", "step.rivet:144") end
				if t >= SWING then
					target.health -= 10
					SN[i] = now
				end
			end
		else -- Stunned, the one case left
			local ends = EN[i]
			if now_nan or ends ~= ends then _rivet_cmp_nan(now, "now", "ends", "step.rivet:152") end
			if now >= ends then
				G[i] = "Walking"
			end
		end
	end
end

local function free_spot()
	for _ = 1, SPAWN_TRIES do
		local spot = PATH[1] + Vector3.new(0, 0, rng:NextInteger(-2, 2))
		if building_at(spot) == nil then return spot end
	end
	return nil
end

local function spawn_wave(count)
	for _ = 1, count do
		local spot = free_spot()
		if spot == nil then continue end
		local n = #enemies + 1
		enemies[n], E_position[n], E_next[n], E_health[n] = "Walking", spot, 2, 12
		E_target[n], E_since[n], E_ends[n] = false, false, false
	end
end

local function end_round(won)
	round = "Over"
	message:FireAllClients(if won then "The base held" else "The base fell")
	for _, b in buildings do
		if b.kills > 0 then
			message:FireAllClients(`The {b.what} at {b.x}, {b.z}: {b.kills} kills`)
		end
	end
end

local function step_round(now)
	if round == "Lobby" then
		if now ~= now or round_ends ~= round_ends then _rivet_cmp_nan(now, "now", "ends", "step.rivet:189") end
		if now >= round_ends then
			round, round_wave, round_since = "Playing", 1, now
			spawn_wave(WAVES[1])
		end
	elseif round == "Playing" then
		local wave = round_wave
		if base_health <= 0 then
			end_round(false)
		elseif #enemies == 0 then
			local t = now - round_since
			if t ~= t then _rivet_nan_stop("now - since", "step.rivet:196") end
			if t < REST then return end
			if wave == #WAVES then
				end_round(true)
			else
				local w = wave + 1
				if w > MAX or w < -MAX then _rivet_int_stop(w, "wave + 1", "step.rivet:201") end
				round, round_wave, round_since = "Playing", w, now
				spawn_wave(WAVES[w])
			end
		end
	end
end

local function unblock(b)
	local xe = b.x + WIDTH[b.what]
	if xe > MAX or xe < -MAX then _rivet_int_stop(xe, "b.x + WIDTH[b.what]", "step.rivet:210") end
	for x = b.x, xe - 1 do
		local ze = b.z + DEPTH[b.what]
		if ze > MAX or ze < -MAX then _rivet_int_stop(ze, "b.z + DEPTH[b.what]", "step.rivet:211") end
		for z = b.z, ze - 1 do
			grid[cell(x, z)] = nil
		end
	end
end

local function clear()
	for i = #enemies, 1, -1 do
		if enemies[i] == "Dead" then
			local last = #enemies
			enemies[i], E_position[i], E_next[i], E_health[i] = enemies[last], E_position[last], E_next[last], E_health[last]
			E_target[i], E_since[i], E_ends[i] = E_target[last], E_since[last], E_ends[last]
			enemies[last], E_position[last], E_next[last], E_health[last] = nil, nil, nil, nil
			E_target[last], E_since[last], E_ends[last] = nil, nil, nil
		end
	end
	local n = #buildings
	local first = 0
	for i = 1, n do
		if buildings[i].health <= 0 then first = i; break end
	end
	if first == 0 then return end
	local was = table.move(buildings, first, n, 1, table.create(n - first + 1))
	for _, b in was do
		if b.health <= 0 then
			unblock(b)
			local r, last = b._row, #buildings
			local m = buildings[last]
			buildings[r] = m
			m._row = r
			buildings[last] = nil
			b._pool = nil
			b._row = nil
		end
	end
end

-- For the bench (bench.luau, `-a soa`): the enemies it makes as tables, put into the lists, and back.
local function _soa_load(list)
	local n = #list
	enemies = table.create(n)
	E_position, E_next, E_health = table.create(n), table.create(n), table.create(n)
	E_target, E_since, E_ends = table.create(n), table.create(n), table.create(n)
	for i, e in list do
		enemies[i], E_position[i], E_next[i], E_health[i] = e.goal, e.position, e.next, e.health
		E_target[i], E_since[i], E_ends[i] = e.target or false, e.since or false, e.ends or false
	end
end
local function _soa_tables()
	local out = table.create(#enemies)
	for i = 1, #enemies do out[i] = { position = E_position[i], next = E_next[i], health = E_health[i] } end
	return out
end

local function heartbeat(dt)
	local now = time()
	step(now, dt)
	for _, b in buildings do
		fire(b, now)
	end
	clear()
	step_round(now)
end

place("turret", 4, 15)
place("wall", 9, 7)
place("turret", 11, 8)
place("turret", 16, 6)
place("wall", 14, 3)

RunService.Heartbeat:Connect(heartbeat)
