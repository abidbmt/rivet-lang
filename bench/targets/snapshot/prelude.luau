local ROUNDS, SNAPSHOTS, CASTS, COUNT = 7, 200, 2000, 100
-- A state is 0 Idle, 1 Running, 2 Attacking or 3 Dead; a spell 0 Fire, 1 Ice or 2 Heal.
local ATTACKING, HEAL = 2, 2
local NAN, INF = 0 / 0, math.huge

-- The world the server keeps, a table for each entity, as Rivet keeps it.
local world = {}
for k = 1, COUNT do
	world[k] = {
		id = k * 613 % 65536,
		position = Vector3.new((k * 37 % 1000 - 500) * 0.25, k % 50 * 0.5, (k * 91 % 1000 - 500) * 0.25),
		health = k * 7 % 101,
		state = k % 4,
	}
end
local function tick(s: number)
	for k = 1, COUNT do
		local e = world[k]
		e.position += Vector3.new(0.25, 0, -0.25)
		e.health = (k * 7 + s) % 101
		e.state = (k + s) % 4
	end
end

-- What the client adds up from each snapshot, and the server from each cast it takes.
local seen, spot, attacking = 0, 0, 0
local casts, aim, heals = 0, 0, 0

local player = rivet_bench_player
local function middle(times: { number }): number
	table.sort(times)
	return math.floor(times[(#times + 1) // 2] * 1e9 + 0.5) / 1000
end

-- Times a form: `send(player)` sends one snapshot of the world, `send_casts()` sends CASTS casts
-- (spell c % 3 at Vector3(c % 200 * 0.5 - 50, 2, c % 300 * 0.25) for c = 1, CASTS),
-- and every payload in `bad` is fired at the server as a cheating client would, and refused, by a
-- check or by a stop in the server's handler, which Roblox would print and go on.
local function run(form: string, cast: any, bad: { { any } }, send: (any) -> (), send_casts: () -> ())
	rivet_bench_weighed.cast = true
	for _, payload in bad do
		pcall(cast.FireServer, cast, table.unpack(payload))
	end
	assert(casts == 0, `{form} took a cast a cheating client sent`)
	rivet_bench_weighed.cast = nil
	local snapshot_times, cast_times = {}, {}
	local s = 0
	for _ = 1, ROUNDS do
		local took = 0
		for _ = 1, SNAPSHOTS do
			s += 1
			tick(s)
			local started = os.clock()
			send(player)
			took += os.clock() - started
		end
		table.insert(snapshot_times, took / SNAPSHOTS)
		local started = os.clock()
		send_casts()
		table.insert(cast_times, (os.clock() - started) / CASTS)
	end
	print(`{middle(snapshot_times)} us a snapshot, {form}: seen {seen}, spot {spot}, attacking {attacking}`)
	print(`{middle(cast_times)} us a cast, {form}: casts {casts}, aim {aim}, heals {heals}`)
end
