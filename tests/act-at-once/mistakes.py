"""Puts one small mistake at a time into the fight and says which tests notice, on each network."""
import subprocess, tempfile, os, sys, shutil
from concurrent.futures import ThreadPoolExecutor
here = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'fight')
s = open(here + '/fight.rivet').read()
M = [
 ('attack: Press = Press(keep: 0.35)', 'attack: Press = Press(keep: 1.0)'),
 ('''        1 => {
            if f.hands.block {
                go(f, .Guard)
            }
        }''', '        1 => {}'),
 ('n < 3 and f.hands', 'n < 4 and f.hands'),
 (' or struck.contains(foe.id)', ''),
 ('foe.near.doing is .Dead or struck', 'struck'),
 ('let PARRY = 0.20', 'let PARRY = 0.30'),
 ('let PARRIED = 0.9', 'let PARRIED = 0.6'),
 ('let seen = at.seen(foe).near', 'let seen = foe.near'),
 ('move.damage / 4', 'move.damage / 2'),
 ('go(foe, .Stagger(move.stagger))', 'go(foe, .Stagger(0.35))'),
 ('        f.near.since.freeze(HIT_STOP)\n', ''),
 ('''        if at.server {
            foe.near.since.freeze(HIT_STOP)
        }
''', ''),
 ('Cut(_, _, _) => 0.4', 'Cut(_, _, _) => 0.45'),
 ('Guard => 0.55', 'Guard => 0.5'),
 ('Stagger(_) => 0.0', 'Stagger(_) => 1.0'),
 ('?? 0) + 1, 3)', '?? 0) + 1, 4)'),
 ('    f.near.slow = Slow(stacks: math.min((f.near.slow?.stacks ?? 0) + 1, 3))',
  '    let old = f.near.slow\n    f.near.slow = Slow(stacks: math.min((old?.stacks ?? 0) + 1, 3), since: old?.since ?? Since())'),
 ('    for soak in f.own().soaks {\n        let soaked', '    f.own().soaks.sort(|a, b| a.id > b.id)\n\n    for soak in f.own().soaks {\n        let soaked'),
 ('if target.kept().casters[shield.id] == by.id {', 'if target.kept().casters[shield.id] == -5 {'),
 ('burn.since.beat(0.5)', 'burn.since.beat(1)'),
 ('.Position).Magnitude <= 30', '.Position).Magnitude <= 3000'),
 ('by.kept().shield_at < 5', 'by.kept().shield_at < 1'),

 ('f.near.since.age(), f.near.since.tick()', '0, f.near.since.tick()'),
 ('        if soak.left <= 0 {', '        if soak.left < 0 {'),
 ('let SAFE = 0.25', 'let SAFE = 0.40'),
 ('seen.doing is .Dodge and seen', 'foe.near.doing is .Dodge and seen'),
 ('        f.near.ward = nil\n    } else {\n        harm(f, amount)\n    }', '        f.near.ward = nil\n    }\n\n    harm(f, amount)'),
 ('target.near.ward = Ward()', 'target.near.ward = target.near.ward ?? Ward()'),
 ('let DODGE = 0.40', 'let DODGE = 0.60'),
 ('Dodge => 1.5', 'Dodge => 1.4'),
 ('by.kept().ward_at < 5', 'by.kept().ward_at < 1'),
 ('by.near.doing is not .Dead and target.near.doing is not .Dead and ', ''),
 ('            if began {\n                at.tell(.Whoosh(f.id))\n            }', '            at.tell(.Whoosh(f.id))'),
]
only = [int(n) for n in sys.argv[1:]]
SECRET = s.replace('pub struct Own {\n    soaks: [Soak] = []\n}', 'pub struct Own {}').replace('    shields: [Shield] = []\n', '    shields: [Shield] = []\n    soaks: [Soak] = []\n').replace('.own().soaks', '.near.soaks')
M.append((s, SECRET))
def run(job):
    i, (a, b), net = job
    assert a in s, a
    d = tempfile.mkdtemp()
    shutil.copytree(here, d + '/g')
    open(d + '/g/fight.rivet', 'w').write(s.replace(a, b, 1))
    if b == SECRET:
        # The harness then finds the soaks where they are told.
        scene = open(d + '/g/scene.rivet').read()
        for old, new in [('if let own = f.own_part {', 'if f.near.health >= 0 {'), ('own.soaks', 'f.near.soaks')]:
            assert old in scene
            scene = scene.replace(old, new)
        open(d + '/g/scene.rivet', 'w').write(scene)
    out = subprocess.run(['rivet', 'test', d + '/g'] + net, capture_output=True, text=True)
    shutil.rmtree(d)
    text = out.stdout + out.stderr
    bad = [l.split('  ')[1].split('.')[0].strip() for l in text.splitlines() if l.startswith('FAIL')]
    if 'tests:' not in text: sys.exit(text[-600:])
    return i, net, bad
jobs = [(i, m, net) for i, m in enumerate(M) if not only or i in only for net in ([], ['--ping', '150', '--loss', '2'])]
missed = {(): 0, 1: 0}
with ThreadPoolExecutor(os.cpu_count()) as pool:
    got = {}
    for i, net, bad in pool.map(run, jobs): got[(i, bool(net))] = bad
for i, (a, b) in enumerate(M):
    if (i, False) not in got: continue
    p, l = got[(i, False)], got[(i, True)]
    print('perfect:', ','.join(p) or 'MISSED', '| 150 ms, 2%:', ','.join(l) or 'MISSED', '|', a[:60].replace('\n', ' '))
print(sum(bool(got.get((i, False))) for i in range(len(M))), 'and', sum(bool(got.get((i, True))) for i in range(len(M))), 'of', len(M))
sys.exit(any(not a and not got.get((i, True)) for (i, lossy), a in got.items() if not lossy))
