"""Plants one mistake at a time in how others are drawn, and says which test finds it.

    python3 tests/others/mistakes.py [numbers]    # all of them: about 2 minutes

Each is tried on the tests of `kinds.rivet` alone, then of `touch.rivet`, `edges.rivet`, `lead.rivet`, `own.rivet` and `small.rivet`, then on the whole folder.
"""
import re, shutil, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
LIBRARY = {name: (HERE.parent.parent / f'framework/{name}.rivet').read_text() for name in ('act', 'motion')}
MISTAKES = [
    ('motion', 'breaks untold', '            if (speeds[i] - speeds[i + 1]).Magnitude > SHARP', '            if false and (speeds[i] - speeds[i + 1]).Magnitude > SHARP'),
    ('motion', 'being put elsewhere untold', '            return i\n        }\n    }\n\n    0\n', '            return 0\n        }\n    }\n\n    0\n'),
    ('motion', 'drawn between when put', ' and not points[i + 1].put {', ' {'),
    ('motion', 'stops unheard of', 'i == points.len() and not self.more and known > a.step', 'false'),
    ('motion', 'goes on at full speed', 'if since > self.guess {', 'if false {'),
    ('motion', 'no ease of a person', '                self.ease.add(\n                    was.Position - self.place!.Position,', '                let ease = RivetEase()\n                ease.add(\n                    was.Position - self.place!.Position,'),
    ('motion', 'no spare time', 'let SPARE = 2', 'let SPARE = 0'),
    ('motion', 'far more behind than it needs', 'let SPARE = 2', 'let SPARE = 5'),
    ('motion', 'a silence is lateness', 'self.time - last > SILENT', 'false'),
    ('motion', 'the clock jumps', 'let HURRY = 0.05', 'let HURRY = 5'),
    ('motion', 'the ease loses its speed', '                    speed_was - speed,', '                    Vector3.zero,'),
    ('motion', 'far is slid too', 'if self.off.Magnitude > math.max(FAR, going / 4 * self.slow) or not (sum < math.huge) {', 'if false {'),
    ('motion', 'a vehicle runs on for good', '    if steps <= RUN_ON {', '    if steps <= 100000 {'),
    ('act', 'own things step by step', '        var next = run.places[2] ?? here', '        var next = here'),
    ('act', 'a vehicle in the past', '        self.present = math.max(self.server_now.at, self.shown)', '        self.present = self.shown'),
    ('act', 'a vehicle judged as people are', '        } else if self.rules.is_vehicle(of) {\n            self.present\n', '        } else if false {\n            self.present\n'),
    ('act', "a vehicle's hands untold", '            row.hands = hands_of(thing.hands, self.layout, thing.track.held)', '            row.hands = hands_of(self.rules.hands, self.layout, thing.track.held)'),
    ('act', 'a rider judged in the world', '        self.carried(under, if whole { at } else { at.Lerp(next, shown - from) }, deep)', '        self.carried(0, if whole { at } else { at.Lerp(next, shown - from) }, deep)'),
    ('act', 'getting in without an ease', '            screen.enter(under, ', '            screen.enter(under, if true { nil } else '),
    ('act', 'a rider told by its own numbers', '            if under == 0 {\n                return on_it\n', '            if true {\n                return on_it\n'),
    ('act', 'news of a vehicle without an ease', '                run.hands = hands\n                run.news = true\n', '                run.hands = hands\n'),
    ('act', 'late news of a vehicle without an ease', 'run.news = run.news or run.pace < 1', 'run.news = run.news'),
    ('act', 'a put vehicle eased', '        let cuts = run.put and run.news', '        let cuts = false'),
    ('act', 'a gone vehicle kept', 'self.is_present(thing) and self.at.by_id[id] != nil {\n                self.lose(id)', 'self.is_present(thing) and self.at.by_id[id] != nil {\n                let _ = id'),
    ('act', 'nearer left out', 'self.moment.nearer = self.rules.nearer', 'self.moment.nearer = 0'),
    ('act', 'late vehicles never sent', '(samples[1].present - samples[1].view)', '(samples[1].view - samples[1].view)'),
    ('act', 'many things in one long message', 'let MOST_BYTES = 940', 'let MOST_BYTES = 94000'),
    ('act', 'a character still judged in its car', '                    thing.track.under[at.tick % BACK] = 0\n', ''),
    ('act', 'a character still drawn as a car', 'if row.moves == nil and track.moves {', 'if false {'),
    ('act', 'a way between her place and her seat', 'if self.rules.carrier(run.ghost) != self.rules.carrier(thing) or', 'if'),
    ('act', 'her own jump slid', '                if puts(thing.track.places[(tick - 1) % BACK], from, to) {', '                if false {'),
    ('act', 'a thing with no place drawn on', 'let under = if place == nil { NOWHERE } else { self.rules.carrier(thing) }', 'let under = self.rules.carrier(thing)'),
    ('act', 'a rider drawn without its car', 'if under != 0 and base == nil {', 'if false {'),
    ('act', 'her rider in the seat, not the car', 'return self.carried(rules.carrier(of), of.track.places[self.tick % BACK], deep)', 'return of.track.places[self.tick % BACK]'),
    ('act', "a state judged that no screen was told", 'if told or track.untold and (not track.steady or self.rules.is_vehicle(thing)) {', 'if told or track.untold {'),
    ('act', "a car's clock jumps without an ease", 'if math.abs(self.server_now.at - expected) > 1 {', 'if false {'),
    ('act', 'silence taken for agreement', 'track.newest = not makes or row.goes_on', 'track.newest = not makes'),
    ('act', 'a jet put elsewhere at each step', 'step.Magnitude > PUT and (step - last).Magnitude > PUT', 'step.Magnitude > PUT'),
    ('act', 'an angle the long way round', 'if math.abs(math.abs(y - x) - turn) < turn / 8 {', 'if false {'),
    ('act', 'a body a step at a time', 'to[key] = if after == nil { copied(item) } else', 'to[key] = if true { copied(item) } else'),
    ('act', 'a body judged at another moment than its place', 'if self.rules.is_vehicle(of) { self.present } else { self.view - self.rules.nearer }', 'self.view'),
    ('act', 'hands to come untold', 'let COMING = 12', 'let COMING = 0'),
    ('act', 'the others read in the middle of a step', 'if self.server { of.track.near } else { of.track.memories[self.tick - 1]?.near ?? of.near }', 'of.near'),
    ('act', 'put right to a step that is not known yet', '            if thing.track.tick > tick and thing.track.tick < tick + 5 {\n                return\n', '            if thing.track.tick > tick and thing.track.tick < tick + 5 {\n                break\n'),
    ('act', "another's new hands unheeded", '?? track.last_hands!, HARDLY) {\n                self.must = true', '?? track.last_hands!, HARDLY) {\n                self.must = self.must'),
    ('act', 'a car of all put elsewhere eased', 'run.put = run.put or track.put', 'run.put = run.put'),
    ('act', 'a rider a frame behind the car of all', 'self.sits(thing) ?? thing.track.drawn', 'thing.track.drawn'),
    ('act', 'a crash heard twice', 'thing?.player == self.me or thing?.track?.together == true {', 'thing?.player == self.me {'),
    ('act', 'a clock put right at once', 'let MOST_SLOWLY = 6', 'let MOST_SLOWLY = 0'),
    ('act', 'who watches sends nothing', 'if self.led().len() > 0 {', 'if self.own() != nil {'),
    ('act', 'a car of everybody waits for who gets its wheel', '            if not track.together {\n                track.memories = [:]\n                thing.near', '            track.memories = [:]\n\n            if not track.together {\n                thing.near'),
    ('act', 'a car of everybody waits for who loses its wheel', '            if not track.together {\n                track.shows = -1\n', '            if true {\n                track.shows = -1\n'),
    ('act', "another's hands before the word that they lead", 'or not makes and row.own != (known.player == self.me) {', '{'),
    ('act', 'a new driver in one frame', '(news or track.turned) and not moved', 'news and not moved'),
    ('act', 'the speed lost as she takes it', 'track.screen.next = track.screen.here + track.ways[1].path.speed / RATE', 'track.screen.next = track.screen.here'),
    ('act', 'a key pressed before is a press', '        self.take_over(thing)\n\n        let track = thing.track', '        let track = thing.track'),
    ('act', 'the oldest of her things first', 'if a.led == b.led { a.id < b.id } else { a.led < b.led }', 'a.id < b.id'),
    ('act', 'a truck from afar heard of late', '        if let viewer = self.viewer_of(player) {\n            viewer.fresh = true', '        if let viewer = self.viewer_of(player) {\n            viewer.fresh = viewer.fresh'),
    ('motion', 'a new driver slid as fast as any', 'let SLOW_TURN = 4', 'let SLOW_TURN = 1'),
    ('act', 'her own numbers stand between two steps', 'now.own_part = at_moment(blend_of(own, run?.ghost?.own_part ?? own, self.left), tick, self.left)', 'now.own_part = own'),
    ('act', 'her own numbers at once after a press', 'now.own_part = at_moment(blend_of(own, before, -self.left), tick, self.left)', 'now.own_part = own'),
    ('motion', 'put in a silence', 'if way > FAR + 3 * speed', 'if false and way > FAR + 3 * speed'),
    ('motion', 'the past after a freeze', 'if steps > 15 or self.time - last > SILENT {', 'if self.time - last > SILENT {'),
    ('motion', 'back in one frame after a stall', '> JUMPED {', '> JUMPED * 1000 {'),
    ('act', 'every vehicle runs its own step', '        least > sharp.fine * (if sharp.sight { 4 } else { 1 }) or', '        false and'),
    ('act', 'small in a sight too', '        least > sharp.fine * (if sharp.sight { 4 } else { 1 }) or', '        true or'),
    ('act', 'a sight makes all whole', 'edge: math.cos(math.min(math.atan(corner) * 1.3, math.pi)),', 'edge: -2,'),
    ('act', 'small behind her back, near by', 'least <= math.min(sharp.fine, sharp.plain)', 'false'),
    ('act', 'whole only once the sight is up', 'if sharp.sight { 4 } else { 1 }', '1'),
    ('act', 'eased into a sight', 'run.put = run.put or not run.small and self.jumped', 'run.put = run.put'),
    ('act', 'the one she aims at waits its turn', 'let MIDDLE = 0.9986', 'let MIDDLE = 2'),
    ('act', 'all start in one frame', 'let STARTS = 6', 'let STARTS = 600'),
    ('act', 'a small one slides where it was put', 'let jumps = run.put or', 'let jumps = false and run.put or'),
    ('act', 'a small one goes on past its stop', 'else if track.more or self.view <= base { self.place_on', 'else if true { self.place_on'),
    ('act', 'a small one straight on in a bend', 'let speed = turned(run.turning * ((run.over + steps) / 2 / RATE)) * run.speed', 'let speed = run.speed'),
    ('act', 'a small one leaves at no speed', 'run.leaves = if jumps { Vector3.zero } else { left * time - way }', 'run.leaves = Vector3.zero'),
    ('act', 'whole again from a stand', 'shown.next = shown.here + run.went(self.drawn_at) / RATE', 'shown.next = shown.here'),
    ('act', 'whole again without an ease', '        shown.at = track.drawn\n        shown.here', '        shown.at = nil\n        shown.here'),
    ('act', 'the first way too short', 'let looks = LOOKS + if begins { thing.id % LOOKS } else { 0 }', 'let looks = if begins { 1 } else { LOOKS }'),
    ('act', 'a small one asked for stays small', 'whole(of)\n', 'let _ = whole\n'),
    ('act', 'asked for once, whole for good', 'let ASKED = 60', 'let ASKED = 60000'),
    ('act', 'a copy shares what is inside', 'to[key] = copied(item)', 'to[key] = item'),
    ('act', 'a clock inside left unwound', 'if item as? [string: any] != nil {\n            wind(', 'if false {\n            wind('),
    ('motion', 'the lateness of the quickest', 'let SURE = 0.95', 'let SURE = 0.05'),
    ('motion', 'old lateness kept', 'let LOOK_BACK = 3 * RATE', 'let LOOK_BACK = 300 * RATE'),
]


def failed(library, alone):
    """The first test that fails with this library, or nothing."""
    with tempfile.TemporaryDirectory() as folder:
        copy = Path(folder) / 'others'
        shutil.copytree(HERE, copy)
        if alone:
            (copy / f'{alone}.rivet').replace(copy / 'main.rivet')
        for name, text in library.items():
            (copy / f'{name}.rivet').write_text(text)
        for file in copy.glob('*.rivet'):
            file.write_text(re.sub(r'use rivet\.(act|motion)\.', r'use \1.', file.read_text()))
        try:
            ran = subprocess.run(['rivet', 'test', str(copy)], capture_output=True, text=True, timeout=300)
        except subprocess.TimeoutExpired:
            return 'no end'
    said = ran.stdout + ran.stderr
    if not re.search(r'\d+ tests?:', said):
        sys.exit(f'it does not build:\n{said[-900:]}')
    return next((line[6:].strip()[:80] for line in said.splitlines() if line.startswith('FAIL')), None)


def one(number):
    file, name, right, wrong = MISTAKES[number]
    library = dict(LIBRARY, **{file: LIBRARY[file].replace(right, wrong, 1)})
    found = failed(library, 'kinds') or failed(library, 'touch') or failed(library, 'edges') or failed(library, 'lead') or failed(library, 'own') or failed(library, 'small') or failed(library, None)
    print(f'{"found  " if found else "MISSED "} {number:2} {name}{": " + found if found else ""}', flush=True)
    return bool(found)


numbers = [int(n) for n in sys.argv[1:]] or range(len(MISTAKES))
for number in numbers:
    if MISTAKES[number][2] not in LIBRARY[MISTAKES[number][0]]:
        sys.exit(f'the library no longer has the line of {MISTAKES[number][1]}')
with ThreadPoolExecutor(3) as pool:
    found = list(pool.map(one, numbers))
print(f'{sum(found)} of {len(found)} found')
