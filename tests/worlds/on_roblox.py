"""The world on real servers, with Roblox's own data stores, in the "Rivet publish check" place.

    python3 tests/worlds/on_roblox.py size 1000     # so many pieces: what they cost to keep, and to read again
    python3 tests/worlds/on_roblox.py storm         # three servers, one dies, one closes: is anything lost or doubled?

Each server is a Luau execution task, a process of its own. A task has no players, so `storm` gives each
server some that are only tables. One write in ten is told that it failed after it was done. The run's keys
are deleted at its end.
"""
import importlib, json, os, sys, tempfile, time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from run import HERE, REPO, built

sys.path.insert(0, str(REPO / 'tools'))
roblox = importlib.import_module('roblox-run')

PLACES = json.loads((REPO / 'tools/roblox-test-place.json').read_text())
TASKS = f"{roblox.API}/cloud/v2/universes/{PLACES['universe']}/places/{PLACES['scratch']}/luau-execution-session-tasks"

# The services as the game sees them: the real ones, counted. `FAULTS` of the writes say that they failed
# after they were done.
WORLD = '''
local real = game
local Heartbeat = real:GetService("RunService").Heartbeat
local count = { read = 0, write = 0, failed = 0, told = 0 }
local longest, least, start, starts = 0, math.huge, 0, 0
local HttpService = real:GetService("HttpService")
-- How long the game's own lines run before they wait again: the longest, and the whole of each frame.
local mine, frame, whole, over = {}, 0, 0, 0
local function begin() mine[coroutine.running()] = os.clock() end
local slow
local function rest()
	local t = mine[coroutine.running()]
	if t then
		local took = os.clock() - t
		frame += took
		if took > 0.004 then slow(took) end
		mine[coroutine.running()] = nil
	end
end
local a_task = table.clone(task)
a_task.wait = function(n) rest(); local r = task.wait(n); begin(); return r end
-- As Roblox's own is: with methods, and not a table.
local function a_thing(methods)
	local thing = newproxy(true)
	getmetatable(thing).__index = methods
	return thing
end
local function counted(store)
	return a_thing({
		GetAsync = function(_, ...)
			count.read += 1
			rest()
			local got = table.pack(pcall(store.GetAsync, store, ...))
			begin()
			if not got[1] then count.failed += 1; error(got[2], 0) end
			return table.unpack(got, 2, got.n)
		end,
		RemoveAsync = function(_, ...) return store:RemoveAsync(...) end,
		UpdateAsync = function(_, key, f)
			count.read += 1
			local inside = 0
			rest()
			local me, got, waits = coroutine.running(), nil, false
			local t0 = os.clock()
			task.spawn(function() got = table.pack(pcall(store.UpdateAsync, store, key, function(...)
				local t = os.clock()
				local out = table.pack(f(...))
				inside = os.clock() - t
				if out[1] ~= nil then count.write += 1 end
				longest = math.max(longest, inside)
				return table.unpack(out, 1, out.n)
			end)); if waits then task.spawn(me) end end)
			start = math.max(start, os.clock() - t0)
			starts += os.clock() - t0
			if not got then waits = true; coroutine.yield() end
			begin()
			if not got[1] then count.failed += 1; error(got[2], 0) end
			if math.random() < FAULTS and not workspace:GetAttribute("Quiet") then count.told += 1; error("504: made up, after it was written", 0) end
			return table.unpack(got, 2, got.n)
		end,
	})
end
local lines, began = {}, os.clock()
local frames = {}
function slow(took)
	table.insert(lines, string.format("  %.2f one run took %.1f ms: %s", workspace:GetServerTimeNow(), took * 1000, (string.gsub(debug.traceback(nil, 3), "%s+", " "))))
end
-- What the machine itself does to a run: a tenth of a millisecond of sums each frame, timed like the world.
local still, stopped = 0, 0
local last = os.clock()
local function say(...)
	rest()
	local text = table.concat({ ... }, " ")
	table.insert(lines, string.format("%.2f %s", workspace:GetServerTimeNow(), text))
	if string.sub(text, 1, 5) == "phase" or string.sub(text, 1, 6) == "loaded" then
		table.sort(frames)
		local n = #frames
		if n > 0 then
			table.insert(lines, string.format("  until then %d frames: the middle one %.1f ms, 99 in 100 under %.1f, the longest %.1f; the world's own part of a frame at most %.2f ms, over 4 ms in %d (0.1 ms of plain sums: %.2f, in %d), inside a key %.2f, to start a request %.2f, all of them %.2f; %d reads, %d writes, %d failed; at least %d requests left",
				n, frames[(n + 1) // 2] * 1000, frames[math.ceil(n * 0.99)] * 1000, frames[n] * 1000, whole * 1000, over, still * 1000, stopped, longest * 1000, start * 1000, starts * 1000, count.read, count.write, count.failed, least))
		end
		frames, longest, least, whole, frame, over, still, stopped, start, starts = {}, 0, math.huge, 0, 0, 0, 0, 0, 0, 0
		count.read, count.write, count.failed = 0, 0, 0
		last = os.clock()
	end
	begin()
end
Heartbeat:Connect(function()
	local now = os.clock()
	table.insert(frames, now - last)
	last = now
	local x = 0
	for i = 1, 15000 do x += math.sqrt(i) end
	local took = os.clock() - now
	still = math.max(still, took)
	if took > 0.004 then stopped += 1 end
	whole = math.max(whole, frame)
	if frame > 0.004 then over += 1 end
	frame = 0
end)
local function a_typeof(v) return if type(v) == "table" and rawget(v, "UserId") then "Instance" else typeof(v) end
local function a_server(role, players)
	local stores, closers = {}, {}
	local services = {
		LogService = {},
		Players = players,
		DataStoreService = { GetDataStore = function(_, name, scope)
			stores[name] = stores[name] or counted(real:GetService("DataStoreService"):GetDataStore(name .. RUN, scope))
			return stores[name]
		end, GetRequestBudgetForRequestType = function(_, kind)
			local t = os.clock()
			local left = real:GetService("DataStoreService"):GetRequestBudgetForRequestType(kind)
			start = math.max(start, os.clock() - t)
			least = math.min(least, left)
			return left
		end },
	}
	local a_game = {
		PlaceId = 2, PlaceVersion = 1, JobId = `s{role}`,
		ServerRestartScheduled = { Connect = function() end },
		GetService = function(_, name) return services[name] or real:GetService(name) end,
		BindToClose = function(_, f) table.insert(closers, f) end,
	}
	task.spawn(program, a_game, workspace, Instance, a_task, os, DateTime, Enum, Vector3, a_typeof, math, say, function(...) say("warned", ...) end)
	return closers
end
local function no_players(n)
	local list = {}
	for i = 1, n do list[i] = { UserId = i, Name = `P{i}`, Parent = workspace } end
	return {
		PlayerAdded = { Connect = function() end }, PlayerRemoving = { Connect = function() end },
		GetPlayers = function() return table.clone(list) end,
	}
end
'''

SIZE = '''
workspace:SetAttribute("Count", COUNT)
local fixed = os.clock()
local x = 0
for i = 1, 5000000 do x += math.sqrt(i) end
say(string.format("5 million square roots took %.1f ms here", (os.clock() - fixed) * 1000))
last = os.clock()
task.wait(8)
say("phase begun, nothing ran before")
local closers = a_server(1, no_players(1))
while not workspace:GetAttribute("Over") and os.clock() - began < 270 do task.wait(0.5) end
for _, f in closers do f() end
for _, line in lines do print("> " .. line) end
'''

STORM = '''
local function event()
	local heard = {}
	return {
		Connect = function(_, f)
			heard[f] = true
			return { Connected = true, Disconnect = function(c) c.Connected = false; heard[f] = nil end }
		end,
		fire = function(...) for f in table.clone(heard) do task.spawn(f, ...) end end,
	}
end
local here = {}
local players = {
	PlayerAdded = event(), PlayerRemoving = event(),
	GetPlayers = function() local list = {}; for _, p in here do table.insert(list, p) end; return list end,
	GetPlayerByUserId = function(_, id) return here[id] end,
}
local function leave(user)
	local p = here[user]
	if p == nil then return end
	here[user] = nil
	say(`leaves {user}`)
	players.PlayerRemoving.fire(p)
	task.defer(function() p.Parent = nil end)
end
local function join(user)
	local p = { UserId = user, Name = `P{user}`, Parent = workspace, LocaleId = "en-us" }
	function p.Kick(_, why) say(`kicked {user} {why}`); leave(user) end
	here[user] = p
	say(`joins {user}`)
	players.PlayerAdded.fire(p)
end
local function at(t) task.wait(math.max(0, T0 + t - workspace:GetServerTimeNow())) end
at(FROM)
local closers = a_server(ROLE, players)
for _, step in PLAN do
	at(step[1])
	if step[2] == "join" then join(step[3])
	elseif step[2] == "leave" then leave(step[3])
	elseif step[2] == "quiet" then workspace:SetAttribute("Quiet", true)
	elseif step[2] == "close" then
		say("closes")
		for user in table.clone(here) do leave(user) end
		local left = #closers
		for _, f in closers do task.spawn(function() f(); left -= 1 end) end
		local till = os.clock() + 30
		while left > 0 and os.clock() < till do task.wait(0.1) end
		say(`closed, {left} still at it`)
	end
end
for _, line in lines do print("> " .. line) end
print(`count {HttpService:JSONEncode(count)}`)
if ROLE == 3 then
	local fresh = Instance.new("DataStoreGetOptions"); fresh.UseCache = false
	for name, keys in { ["World Valley"] = { "-1,0", "0,0", "servers" }, Soldier = { "player_1", "player_2", "player_3", "player_4" } } do
		local store = real:GetService("DataStoreService"):GetDataStore(name .. RUN, "global")
		for _, key in keys do
			print(`key {name}/{key}\t{HttpService:JSONEncode((store:GetAsync(key, fresh)))}`)
			store:RemoveAsync(key)
		end
	end
end
'''

# When who is where, in seconds. The second server wants the squares that the first one has, and dies with
# them. The third waits until it counts as dead, and everybody comes back to it.
BEGINS = [0, 35, 125]
PLANS = [
    [(0, 'join', u) for u in (1, 2, 3, 4)] + [(45, 'leave', 1), (75, 'leave', 2), (90, 'close')],
    [(46, 'join', 1), (75, 'join', 2), (92, 'join', 3), (93, 'join', 4), (140, 'die')],
    [(142 + u, 'join', u) for u in (1, 2, 3, 4)] + [(240, 'quiet'), (345, 'close')],
]


def storm():
    run = f' {int(time.time()) % 1000000} {os.getpid()}'
    began = int(time.time()) + 25
    game = program('judge')
    scripts = []
    for i, plan in enumerate(PLANS):
        steps = ', '.join('{%s}' % ', '.join(json.dumps(part) for part in step) for step in plan)
        scripts.append(f'local RUN, ROLE, FROM, T0, FAULTS = "{run}", {i + 1}, {BEGINS[i]}, {began}, 0.1\nlocal PLAN = {{{steps}}}\n' + game + WORLD + STORM)

    def later(i):
        # A task may run for five minutes, so the last one starts later.
        time.sleep(BEGINS[i])
        return server(scripts[i])

    with ThreadPoolExecutor(len(scripts)) as pool:
        said = list(pool.map(later, range(len(scripts))))
    return said


def judge(said):
    # What the players were told of each wall, against what the store has at the end.
    walls, wrecks, keys, wrong, lines = {}, {}, {}, [], []
    for i, part in enumerate(said):
        for line in part:
            if line.startswith('key '):
                name, value = line[4:].split('\t', 1)
                keys[name] = json.loads(value)
            elif line.startswith('> ') and line[2] != ' ' and len(line.split(' ')) > 2:
                lines.append((float(line.split(' ')[1]), i + 1, line.split(' ')[2:]))
            elif line.startswith(('count', '---')):
                print(line)
    lines.sort(key=lambda line: line[0])
    for at, i, words in lines:
        what, thing = words[0], words[1] if len(words) > 1 else ''
        if what == 'asked':
            walls[thing] = 'asked'
        elif what == 'built' and walls[thing] == 'asked':
            walls[thing] = 'built'
        elif what == 'not':
            walls[thing] = 'not'
        elif what == 'takes':
            walls[thing] = 'taken?' if walls[thing] == 'built' else walls[thing] + '?'
        elif what == 'took':
            walls[thing] = 'taken'
        elif what == 'wreck':
            wrecks[thing] = at
        elif what in ('loaded', 'closes', 'closed,', 'joins', 'warned', 'kicked'):
            print(f"  {at - lines[0][0]:6.1f} s  server {i}: {' '.join(words)}")
    if len(keys) != 7:
        return ['the last server gave no keys']
    end = lines[-1][0]
    bags = shells = 0
    standing, rests, crates = [], set(), 0
    for name, value in keys.items():
        if name.startswith('Soldier'):
            bag = value['bag']
            bags += bag['things'].get('sandbag', 0)
            shells += bag['things'].get('shell', 0)
            wrong += [f'{name} still has {part}' for part in ('open', 'over') if bag.get(part)]
            wrong += [f'{name} has {n} of {what}' for what, n in bag['things'].items() if n < 0]
        elif name.endswith('servers'):
            wrong += [f'{len(value)} servers still count as there'] if value else []
        else:
            wrong += [f'{name} still remembers {len(value["done"])} trades'] if value.get('done') else []
            for text in filter(None, value['things']):
                kind, till, body = text.split('|', 2)
                it = json.loads(body.translate(str.maketrans('\'"', '"\'')))
                if kind == 'wall':
                    standing.append(it['id'])
                elif kind == 'wreck':
                    rests.add(it['id'])
                else:
                    crates += 1
                    shells += it['shells']
    wrong += [f'the wall {w} stands twice' for w in set(standing) if standing.count(w) > 1]
    wrong += [f'the wall {w} stands, and is {walls[w]}' for w in standing if walls[w] in ('not', 'taken')]
    wrong += [f'the wall {w} was built, and is gone' for w, how in walls.items() if how == 'built' and w not in standing]
    wrong += [f'the wreck {w} is gone' for w, at in wrecks.items() if end < at + 60 and w not in rests]
    if bags + 3 * len(standing) != 120:
        wrong.append(f'there are {bags + 3 * len(standing) - 120} sandbags too many')
    if crates != 2 or shells != 80 + 200:
        wrong.append(f'{crates} crates and {shells - 280} shells too many')
    how = list(walls.values())
    print(f"{len(how)} walls asked for, {how.count('built') + how.count('taken')} built for sure, {how.count('taken')} taken down, {len(standing)} stand at the end")
    return wrong


SWEEP = '''
local store = game:GetService("DataStoreService"):GetDataStore("World Size" .. RUN, "global")
for x = 0, 7 do for z = 0, 7 do pcall(store.RemoveAsync, store, `{x},{z}`) end end
pcall(store.RemoveAsync, store, "servers")
print("> swept")
'''


def server(script):
    made = roblox.request('POST', TASKS, json.dumps({'script': script, 'timeout': '298s'}).encode(), 'application/json')
    url = f"{roblox.API}/cloud/v2/{made['path']}"
    while made['state'] not in roblox.DONE:
        time.sleep(5)
        made = roblox.request('GET', url)
    said, token = [], ''
    while True:
        page = roblox.request('GET', f'{url}/logs?view=STRUCTURED&maxPageSize=10000' + (f'&pageToken={token}' if token else ''))
        for part in page.get('luauExecutionSessionTaskLogs', []):
            said += [m['message'] for m in part['structuredMessages']]
        token = page.get('nextPageToken', '')
        if not token:
            break
    return said + [f"--- {made['state']} {made.get('error', '')}"]


def program(game):
    with tempfile.TemporaryDirectory() as folder:
        luau = built((REPO / 'framework/worlds.rivet').read_text(), Path(folder) / game, (HERE / game / 'main.rivet').read_text())
    return f"local function program(game, workspace, Instance, task, os, DateTime, Enum, Vector3, typeof, math, print, warn)\n{luau}\nend\n"


def main():
    run = f' {int(time.time()) % 1000000} {os.getpid()}'
    out = HERE / 'out'
    out.mkdir(exist_ok=True)
    if sys.argv[1] == 'size':
        count = int(sys.argv[2])
        script = f'local RUN, COUNT, FAULTS = "{run}", {count}, 0\n' + program('size') + WORLD + SIZE
        said = server(script) + ['--- the next server'] + server(script)
        said = [line for line in said if 'was added to queue' not in line]
        (out / f'size-{count}-{int(time.time())}.txt').write_text('\n'.join(said) + '\n')
        print('\n'.join(said))
        print(server(f'local RUN = "{run}"\n' + SWEEP)[0])
    else:
        said = storm()
        for i, lines in enumerate(said):
            (out / f'storm-{i + 1}.txt').write_text('\n'.join(lines) + '\n')
        print('\n'.join(judge(said)) or 'right')


if __name__ == '__main__':
    main()
