"""Plants one mistake at a time in framework/act.rivet, and says which test finds it.

    python3 tests/act-at-once/library_mistakes.py [numbers]    # all of them: about 3 minutes

Each is tried on the library's own tests (`edges`), the page's game (`dash`), the programs that must
stop (`stops`), then the fight at 150 ms with 2% lost, until one finds it.
"""
import re, shutil, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
LIBRARY = (HERE.parent.parent / 'framework/act.rivet').read_text()
LATE = ['--ping', '150', '--loss', '2']
GAMES = [('edges', []), ('stops', []), ('dash', []), ('fight', LATE)]

# What it breaks, the library's line, and the wrong one.
MISTAKES = [
    ('never goes back','        if wrong {\n            self.must = false\n            self.go_back(tick)','        if self.must {\n            self.must = false\n            self.go_back(tick)'),
    ('own() not put back','            thing.own_part = copy_if(known)\n','            thing.own_part = thing.own_part ?? copy_if(known)\n'),
    ('presses not put back','            hold_again(thing.presses, track.held)\n            wind(thing.near, self.mine, tick)','            wind(thing.near, self.mine, tick)'),
    ('own() not compared',' and self.own_near_enough(memory.own, track.own)',''),
    ('held not compared','(thing.player != self.me or differs(memory.held, track.held) == nil)','true'),
    ('steps not run again','            self.run_step(self.at.tick, true)','            self.mine.tick = self.at.tick'),
    ('events told again','told.loose = told.loose or not told.claimed and told.tick > tick - SAME_EVENT or told.tick > tick','told.loose = false'),
    ('server events never claimed','                told.claimed = true\n                return','                told.claimed = true'),
    ('view may go back','math.max(sample.view, viewer.view)','sample.view'),
    ('no cap on messages','if viewer.messages > 150 {','if viewer.messages > 1e9 {'),
    ('not finite let in','value == value and math.abs(value) < math.huge','true'),
    ('any tick taken','if heard.tick > now + RATE * 3 or heard.tick < now - RATE * 3 {','if false {'),
    ('length not checked','if at == size { heard } else { nil }','heard'),
    ('held told to all','held: if theirs { thing.track.held } else { [] }','held: thing.track.held'),
    ('own() told to all','let with_own = theirs and (settled or own)','let with_own = settled or own'),
    ('own() told to all who meet it','                let row = row_of(thing, theirs, true, theirs)','                let row = row_of(thing, theirs, true, true)'),
    ('reach ignored','if (there - at).Magnitude <= reach','if 0 <= reach'),
    ('hands kept held for ever','let REPEAT = 6','let REPEAT = 100000'),
    ('one hands a message','let AGAIN = 5','let AGAIN = 1'),
    ('gone things stay','        for id in packet.gone {','        for id in [0][1..0] {'),
    ('leave does nothing','        self.by_player.remove(player)\n','' ),
    ('newest makes things','if not makes or not row.near {','if not row.near {'),
    ('kept() not wound','            wind(thing.kept_part, self.clock, tick)\n',''),
    ('hands of one who left','            wear(thing.hands, thing.presses, self.layout, nil, at.tick)\n',''),
    ('age of a press ignored','math.min(sample.pressed[i], tick), tick)','tick, tick)'),
    ('clock never jumps','if math.abs(margin) > FAR {','if false {'),
    ('presses with nothing kept','                    press.count = self.last?.presses[i] ?? 0','                    let _ = i'),
    ('own place not again','if again and self.moving {','if false {'),
    ('small changes untold','let near = differs(thing.near, track.near) != nil','let near = differs(thing.near, track.near, 1e-6) != nil'),
    ('told too early lost','            } else if viewer.fresh {','            } else if false {'),
    ('no steady','if self.newest != nil and track.streak >= 4','if false and track.streak >= 4'),
    ('freeze: the last wins','} else if thaws > self.thaws {','} else {'),
    ('beat in a freeze','steps > 0 and not self.frozen() and','steps > 0 and'),
    ('careful does nothing','if self.careful and not again {','if false {'),
    ('error in a step stops the rest','            spawn {\n                while next <= all.len() {\n                    next += 1\n                    self.step_one(all[next - 1])\n                }\n            }','            next += 1\n            self.step_one(all[next - 1])'),
    ('presses kept on add','                    press.heard = sample.presses[i]','                    press.heard = press.heard'),
    ('clock never slowed','by = if self.least > 4 { 4 - self.least } else { 0 }','by = 0'),
    ('server place now','        } else if not self.server or me == nil {','        } else if true {'),
    ('told between two steps, it goes back','            if thing.track.newest {\n                tick =','            if false {\n                tick ='),
    ('a press waits for its step','        if due == 0 and self.left >= 0 and self.has_new_press() {','        if false {'),
    ('a step more for each press','            due = 1\n            self.left -= 1\n','            due = 1\n'),
    ('an early step is a jump','                    here = from\n','                    here = here\n'),
    ('an early step, by its old case','return at_moment(blend_of(thing.near, before, -self.left)','return at_moment(blend_of(before, thing.near, 1 + self.left)'),
    ('a blow in their past','        self.tick + of.track.lag\n','        self.tick\n'),
    ('others as they are now','        while i > 1 and track.ticks[i] > tick {','        while false {'),
]


def planted(name, right, wrong):
    text = LIBRARY.replace(right, wrong, 1)
    if name == 'own() told to all who meet it':
        text = text.replace('                if theirs {\n                    viewer.own.push(thing.track.own!)\n                }\n            } else if known', '                viewer.own.push(thing.track.own!)\n            } else if known')
    return text


def failed(game, network, library):
    """The tests of `game` that fail with this library: none when it passes."""
    with tempfile.TemporaryDirectory() as folder:
        copy = Path(folder) / game
        shutil.copytree(HERE / game, copy)
        for file in copy.glob('*.rivet'):
            file.write_text(file.read_text().replace('use rivet.act.', 'use act.'))
        (copy / 'act.rivet').write_text(library)
        try:
            ran = subprocess.run(['rivet', 'test', str(copy)] + network, capture_output=True, text=True, timeout=120)
        except subprocess.TimeoutExpired:
            return ['no end']
    said = ran.stdout + ran.stderr
    if not re.search(r'\d+ tests?:', said):
        sys.exit(f'{game} does not build:\n{said[-900:]}')
    if game == 'stops':
        # Each of its tests must fail, and the third say that the other two things went on.
        return [line for line in STOPS if line not in said]
    return [line[6:].strip()[:60] for line in said.splitlines() if line.startswith('FAIL')]


STOPS = ['another `near.x`', "which isn't theirs", 'the three did 59, 60 and 60 steps']


def one(number):
    name, right, wrong = MISTAKES[number]
    for game, network in GAMES:
        found = failed(game, network, planted(name, right, wrong))
        if found:
            print(f'found   {number:2} {name}: {game}: {found[0]}', flush=True)
            return True
    print(f'MISSED  {number:2} {name}', flush=True)
    return False


numbers = [int(n) for n in sys.argv[1:]] or range(len(MISTAKES))
for number in numbers:
    if MISTAKES[number][1] not in LIBRARY:
        sys.exit(f'the library no longer has the line of {MISTAKES[number][0]}')
with ThreadPoolExecutor(3) as pool:
    found = list(pool.map(one, numbers))
print(f'{sum(found)} of {len(found)} found')
