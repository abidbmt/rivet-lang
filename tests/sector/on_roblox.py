"""The judge's game and the front of three towns on real servers, with Roblox's own stores and messages.

    python3 tests/sector/on_roblox.py judge    # three servers; the one that runs all sectors dies; about 5 minutes
    python3 tests/sector/on_roblox.py front    # two servers; about 2 minutes

Each server is a Luau execution task of the scratch place, a process of its own. One write in ten is
told that it failed after it was done. The run's keys are deleted at its end.
"""
import json, re, sys, tempfile, time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from run import HERE, NAMES, REPO, program

sys.path.insert(0, str(REPO / 'tools'))
import importlib
roblox = importlib.import_module('roblox-run')

PLACES = json.loads((REPO / 'tools/roblox-test-place.json').read_text())
TASKS = f"{roblox.API}/cloud/v2/universes/{PLACES['universe']}/places/{PLACES['scratch']}/luau-execution-session-tasks"

WORLD = '''
workspace:SetAttribute("Run", RUN)
workspace:SetAttribute("Role", ROLE)
local count = { read = 0, write = 0, publish = 0, heard = 0, told = 0, failed = 0 }
local real = game
-- As Roblox's own is: with methods, and not a table.
local function a_thing(methods)
	local thing = newproxy(true)
	getmetatable(thing).__index = methods
	return thing
end
local function counted(store)
	return a_thing({
		GetAsync = function(_, ...) count.read += 1; return store:GetAsync(...) end,
		UpdateAsync = function(_, ...)
			count.read += 1; count.write += 1
			local got = table.pack(store:UpdateAsync(...))
			if math.random() < 0.1 and not workspace:GetAttribute("Quiet") then count.told += 1; error("504: made up, after it was written", 0) end
			return table.unpack(got, 1, got.n)
		end,
	})
end
local stores = {}
local services = {
	LogService = {}, -- so that `print` hears every line
	DataStoreService = { GetDataStore = function(_, name, scope)
		stores[name] = stores[name] or counted(real:GetService("DataStoreService"):GetDataStore(name, scope))
		return stores[name]
	end },
	MessagingService = {
		PublishAsync = function(_, ...)
			count.publish += 1
			local ok, err = pcall(real:GetService("MessagingService").PublishAsync, real:GetService("MessagingService"), ...)
			if not ok then count.failed += 1; error(err, 0) end
		end,
		SubscribeAsync = function(_, topic, f)
			return real:GetService("MessagingService"):SubscribeAsync(topic, function(m) count.heard += 1; f(m) end)
		end,
	},
}
local lines = {}
local began = workspace:GetServerTimeNow()
local function say(...)
	table.insert(lines, string.format("%.2f %s", workspace:GetServerTimeNow(), table.concat({ ... }, " ")))
end
local a_game = { PlaceId = game.PlaceId, JobId = `s{ROLE}`, GetService = function(_, n) return services[n] or real:GetService(n) end, BindToClose = function() end }
task.wait(LATER)
task.spawn(rivet_game, a_game, workspace, task, Instance, typeof, Vector3, math, os, say, function(...) say("warned", ...) end)
task.wait(LASTS)
if ROLE == 1 or not DIES then
	workspace:SetAttribute("Quiet", true)
	task.wait(QUIET)
end
for _, line in lines do print("> " .. line) end
print("count " .. game:GetService("HttpService"):JSONEncode(count) .. string.format(" in %.0f s", workspace:GetServerTimeNow() - began))
if ROLE == 1 then
	local store = real:GetService("DataStoreService"):GetDataStore("Front Valley" .. RUN, "global")
	local fresh = Instance.new("DataStoreGetOptions"); fresh.UseCache = false
	for _, name in { "Mill", "Ford", "Hill" } do
		print("key " .. name .. " " .. game:GetService("HttpService"):JSONEncode((store:GetAsync(name, fresh))))
		store:RemoveAsync(name)
	end
end
'''

# What each server of the front does, in Rivet, after the front's own page.
DRIVER = '''
let role = workspace.GetAttribute("Role") as? int ?? 0
var trips = 0

for name in ["Mill", "Ford", "Hill"] {
    spawn {
        let town = await front.open(name)

        town.changed() until evening |now| {
            print("sees {name} {now.side} {now.supplies}")
        }

        while workspace.GetAttribute("Quiet") != true {
            await task.wait(1 + math.random() * 3)
            trips += 1
            let trip = "{role}-{trips}"
            let to = ["Mill", "Ford", "Hill"][math.random(1, 3)]
            let n = math.random(1, 9)
            print("asked {name} {trip} {n} {to}")
            let done = await town.order(.Convoy(town.now.side, n: n, to: to))
            print("{if done { "done" } else { "refused" }} {name} {trip}")
        }
    }
}
'''


def server(script):
    made = roblox.request('POST', TASKS, json.dumps({'script': script, 'timeout': '290s'}).encode(), 'application/json')
    url = f"{roblox.API}/cloud/v2/{made['path']}"
    while made['state'] not in roblox.DONE:
        time.sleep(6)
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


def main():
    which = sys.argv[1]
    run = f' {which} {int(time.time()) % 1000000}'
    with tempfile.TemporaryDirectory() as folder:
        text = program(None, Path(folder), which, DRIVER if which == 'front' else '').split('-- A pretend Roblox')[0]
    text = text.replace('name = "Valley",', f'name = "Valley{run}",')
    lasts = {'judge': [170, 60, 170], 'front': [80, 80]}[which]
    scripts = [f'local ROLE, RUN, LASTS, DIES, QUIET, LATER = {i + 1}, "{run}", {t}, {"true" if which == "judge" and i == 1 else "false"}, 60, {20 if which == "judge" and i != 1 else 0}\n' + text + WORLD for i, t in enumerate(lasts)]
    with ThreadPoolExecutor(len(scripts)) as pool:
        said = list(pool.map(server, scripts))
    out = HERE / 'out'
    out.mkdir(exist_ok=True)
    for i, lines in enumerate(said):
        (out / f'{which}-{i + 1}.txt').write_text('\n'.join(lines) + '\n')
    judge(which, said)


def judge(which, said):
    keys, orders, wrong, waits = {}, {}, [], []
    for i, lines in enumerate(said):
        print(lines[-1], *[l for l in lines if l.startswith('count')], sep='\n')
        for line in lines:
            if line.startswith('key '):
                _, name, value = line.split(' ', 2)
                keys[name] = json.loads(value)
            words = line.split(' ')
            if words[0] != '>':
                continue
            if words[2] == 'asked':
                name = ' '.join(words[4:]) if which == 'judge' else words[4]
                orders[name] = {'at': float(words[1]), 'sector': words[3], 'rest': words[5:]}
            elif words[2] in ('done', 'refused'):
                name = ' '.join(words[4:])
                orders[name]['answer'] = words[2]
                waits.append(float(words[1]) - orders[name]['at'])
            elif words[2] == 'warned':
                print(line)
    if len(keys) != 3:
        sys.exit('no keys at the end')
    if which == 'judge':
        ledger = {name: key['state']['done'] or {} for name, key in keys.items()}
        for name, done in ledger.items():
            wrong += [f'{name}: {what} counted {n} times' for what, n in done.items() if n != 1 or 'never' in what or what.startswith('an ')]
        for what, o in orders.items():
            n = ledger[o['sector']].get(what, 0)
            if o.get('answer') == 'done' and n != 1 or o.get('answer') == 'refused' and n != 0:
                wrong.append(f"{what} {o['answer']} and counted {n} times")
            if n == 1 and what.endswith('send') and sum(d.get(what + ' brought', 0) + d.get(what + ' back', 0) for d in ledger.values()) != 1:
                wrong.append(f'{what} never arrived')
        taken = 3 * sum(what.endswith('take') for d in ledger.values() for what in d)
        if sum(k['state']['supplies'] for k in keys.values()) != 3000 - taken:
            wrong.append('supplies made or lost')
    else:
        moved = {'Mill': 200, 'Ford': 50, 'Hill': 200}
        for what, o in orders.items():
            if o.get('answer') == 'done':
                n, to = int(o['rest'][0]), o['rest'][1]
                fits = (o['sector'] == 'Hill') == (to == 'Hill')
                if fits:
                    moved[o['sector']] -= n
                    moved[to] += n
            elif 'answer' not in o:
                wrong.append(f'{what} never answered')
        for name, n in moved.items():
            if keys[name]['state']['supplies'] != n:
                wrong.append(f"{name} has {keys[name]['state']['supplies']} supplies, not {n}")
    for name, key in keys.items():
        print(name, 'turn', key['turn'], 'supplies', key['state']['supplies'], 'still sending', len(key['out'] or []), 'bytes', len(json.dumps(key)))
        if key['out']:
            wrong.append(f'{name} still sends something')
    turns = sorted((float(l.split(' ')[1]), i + 1, l.split(' ')[3], l.split(' ')[4]) for i, lines in enumerate(said) for l in lines if l.startswith('> ') and l.split(' ')[2] == 'runs')
    print('turns:', *[f'{name} {turn} on server {i} at {at - turns[0][0]:.1f} s' for at, i, name, turn in turns], sep='\n  ')
    waits.sort()
    print(f"{len(orders)} orders, {sum('answer' in o for o in orders.values())} answered, the middle one after {waits[len(waits) // 2]:.2f} s, 99 in 100 within {waits[int(len(waits) * 0.99)]:.1f} s")
    print('\n'.join(wrong[:20]) or 'right')
    sys.exit(bool(wrong))


if __name__ == '__main__':
    main()
