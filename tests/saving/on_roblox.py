"""Two real servers over Roblox's own stores and messages: one has a save, and the other asks things of it.

    python3 tests/saving/on_roblox.py    # about a minute

Each server is a Luau execution task of the scratch place, a process of its own, that runs `main.rivet`. The run's keys
are deleted at its end.
"""
import importlib, json, subprocess, sys, tempfile, time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parent.parent
sys.path.insert(0, str(REPO / 'tools'))
sys.path.insert(0, str(REPO / 'tests/sector'))
from on_roblox import server
from run import rivet

HOLDER = '''
local over = nil
local began = os.clock()
local purse = kind:hold(USER, { Connect = function(_, f) over = f end })
print("held", purse ~= nil)
while #purse.bag < 16 and os.clock() - began < 90 do task.wait(0.1) end
purse.count += 1
task.wait(1)
over()
task.wait(20)
print("heard", #said)
'''
ASKER = '''
task.wait(12)
local answers, never, waits = 0, 0, {}
local function award(user, name)
	local began = os.clock()
	local bag = kind:ask(user, "award", { name = name, uses = 0 }, 1)
	table.insert(waits, os.clock() - began)
	if bag then answers += 1 else never += 1 end
end
-- A save is written 5 times in a row, then every 6 s: each of these is a write, and the rest are one or two.
for i = 1, 4 do award(USER, `one {i}`) end
print("each", table.concat(waits, " "))
waits = {}
local left = 12
for i = 1, 12 do task.spawn(function() award(USER, `many {i}`); left -= 1 end) end
while left > 0 do task.wait() end
print("many", math.max(table.unpack(waits)))
print("slip", kind:ask(USER, "slip", {}))
waits = {}
award(USER + 1, "nobody's")
print("nobody", waits[1])
task.wait(8)
waits = {}
award(USER, "after")
print("after", waits[1])
task.wait(3)
local store = game:GetService("DataStoreService"):GetDataStore("Purse")
local fresh = Instance.new("DataStoreGetOptions"); fresh.UseCache = false
for user = USER, USER + 1 do
	local save, info = store:GetAsync(`player_{user}`, fresh)
	print("save", game:GetService("HttpService"):JSONEncode({ save = save, lock = info:GetMetadata().rivet_lock, users = info:GetUserIds() }))
	store:RemoveAsync(`player_{user}`)
end
print("answers", answers, never)
'''


def main():
    with tempfile.TemporaryDirectory() as folder:
        folder = Path(folder)
        (folder / 'main.rivet').write_text((HERE / 'main.rivet').read_text())
        built = subprocess.run([rivet(), 'build', str(folder)], capture_output=True, text=True)
        if built.returncode != 0:
            raise SystemExit(built.stdout + built.stderr)
        luau = (folder / 'build/luau/main.luau').read_text()
    start = 'rivet_saved_start({Purse})'
    text = (f'local USER = {880000000000 + int(time.time()) % 100000000 * 10}\nlocal kind, said = nil, {{}}\n'
            f'local function rivet_game(print, expose)\n{luau.replace(start, "expose(Purse) " + start)}\nend\n'
            'rivet_game(function(line) table.insert(said, line) end, function(k) kind = k end)\n')
    with ThreadPoolExecutor(2) as pool:
        said = list(pool.map(server, [text + HOLDER, text + ASKER]))
    print(*said[0], '', *said[1], sep='\n')
    lines = [line for each in said for line in each]
    saves = [json.loads(line[5:]) for line in lines if line.startswith('save ')]
    wrong = []
    if len(saves) != 2 or 'answers 18 0' not in lines or 'slip false' not in lines:
        sys.exit('not all was answered')
    for save, things in zip(saves, (17, 1)):
        names = [thing['name'] for thing in save['save']['bag']]
        if len(names) != things or len(set(names)) != things or save['save']['gems'] != 10 + things:
            wrong.append(f'{len(names)} things, {len(set(names))} of them different, {save["save"]["gems"]} gems')
        if save.get('lock') or len(save['users']) != 1:
            wrong.append('the save is still held, or nobody\'s')
    if 'heard 16' not in lines:
        wrong.append('the server that has the save heard of another number')
    print('\n'.join(wrong) or 'right')
    sys.exit(bool(wrong))


if __name__ == '__main__':
    main()
