"""Plants one mistake at a time in framework/act.rivet, and says which test finds it.

    python3 tests/act-at-once/library_mistakes.py [numbers]    # all of them: about 10 minutes
    python3 tests/act-at-once/library_mistakes.py --lines      # only whether the library has each one's line

Each is tried on the library's own tests (`edges`), the programs that must stop (`stops`), the faults it
once had (`../act-attack/short`), the page's game (`dash`), then the fight at 150 ms with 2% lost, until
one finds it.
"""
import os, re, shutil, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
LIBRARY = (HERE.parent.parent / 'framework/act.rivet').read_text()
LATE = ['--ping', '150', '--loss', '2']
GAMES = [('edges', []), ('since', []), ('kept', []), ('stops', []), ('../act-attack/short', []), ('dash', []), ('fight', LATE), ('../act-attack/games', [])]

# What it breaks, the library's line, and the wrong one.
MISTAKES = [
    ('never goes back','        if wrong {\n            self.must = false\n            self.go_back(tick)','        if self.must {\n            self.must = false\n            self.go_back(tick)'),
    ('own() not put back','        thing.own_part = self.rules.copy_own(own)\n\n        if let run','        thing.own_part = thing.own_part ?? self.rules.copy_own(own)\n\n        if let run'),
    ('presses not put back','        hold_again(thing.presses, track.held)\n        self.rules.near_walks.wind(thing.near, self.mine, tick)','        self.rules.near_walks.wind(thing.near, self.mine, tick)'),
    ('own() not compared',' and self.own_near_enough(memory.own, track.own)',''),
    ('held not compared','(thing.player != self.me or differs(memory.held, track.held) == nil)','true'),
    ('steps not run again','            self.run_step(self.at.tick, true)','            self.mine.tick = self.at.tick'),
    ('events told again','told.loose = told.loose or math.max(told.tick, told.was) > from','told.loose = false'),
    ('server events never claimed','        if let told = self.same_event(what, from, tick, again: false) {','        if let told = self.same_event(what, -1, tick, again: false) {'),
    ('view may go back','before + PACE, before + LEAP','0, before + LEAP'),
    ('no cap on messages','if viewer.messages > 150 {','if viewer.messages > 1e9 {'),
    ('not finite let in','value == value and math.abs(value) < math.huge','true'),
    ('any tick taken','if heard.tick > now + RATE * 3 or heard.tick < now - RATE * 3 {','if false {'),
    ('length not checked','if at == size { heard } else { nil }','heard'),
    ('held told to all','held: if theirs { thing.track.held } else { [] }','held: thing.track.held'),
    ('own() told to all','RivetRow(id: thing.id, near: with_near, goes_on: track.goes_on)','RivetRow(id: thing.id, near: with_near, goes_on: track.goes_on, own: with_own and thing.player != nil)'),
    ('own() told to all who meet it','                let row = row_of(thing, theirs, true, theirs)','                let row = row_of(thing, theirs, true, true)'),
    ('reach ignored','if (there - at).Magnitude <= reach','if 0 <= reach'),
    ('hands kept held for ever','let REPEAT = 6','let REPEAT = 100000'),
    ('one hands a message','let AGAIN = 4','let AGAIN = 0'),
    ('gone things stay','        for id in head.gone {','        for id in [0][1..0] {'),
    ('leave does nothing','        self.by_player.remove(player)\n','' ),
    ('newest makes things','if not makes or near == nil {','if near == nil {'),
    ('kept() not wound','            rules.kept_walks.wind(thing.kept(), self.clock, tick)\n',''),
    ('hands of one who left','            wear(thing.hands, thing.presses, self.layout, nil, at.tick)\n',''),
    ('age of a press ignored','math.min(sample.pressed[i], tick), tick)','tick, tick)'),
    ('clock never jumps','if math.abs(margin) > FAR {','if false {'),
    ('a line that stopped moves the clock','let DOUBT = 6','let DOUBT = 0'),
    ('a clock set back still waits for its old time','        self.doubted = math.min(self.doubted, to)\n',''),
    ('what is never lost does not say that the line goes on','        self.start(head.tick)\n        self.moment.word = self.moment.time\n','        self.start(head.tick)\n'),
    ('presses with nothing kept','            press.count = self.last?.presses[i] ?? 0','            let _ = i'),
    ('own place not again','if again and self.moving {','if false {'),
    ('small changes untold','let near = rules.near_sends.differs(thing.near, track.near)','let near = not rules.near_sends.agrees(thing.near, track.near)'),
    ('told too early lost','            } else if viewer.fresh or new {','            } else if false {'),
    ('new: only at their turn','        if not whole and self.added.len() == 0 {','        if not whole {'),
    ('new: everything again','if whole { outlook.things } else { outlook.newest }','outlook.things'),
    ('new: without its car','bottoms[outlook.under[thing.id] ?? thing.id] != nil)','self.added.any(|one| one.id == thing.id))'),
    ('new: her own seen late','        if let viewer = self.viewer_of(player) {\n            viewer.fresh = true\n        }\n\n        thing\n','        thing\n'),
    ('no steady','if track.streak >= 4','if false and track.streak >= 4'),
    ('freeze: the last wins','if thaws <= runs_from {','if false {'),
    ('beat in a freeze','steps > 0 and not self.frozen() and','steps > 0 and'),
    ('careful does nothing','if self.careful and not again {','if false {'),
    ('error in a step stops the rest','    while next <= all.len() {\n        var over','    if next <= all.len() {\n        var over'),
    ('presses kept on add','                    press.heard = sample.presses[i]','                    press.heard = press.heard'),
    ('clock never slowed','by = if self.least > 4 { 4 - self.least } else { 0 }','by = 0'),
    ('server place now','        } else if not self.server or me == nil {','        } else if true {'),
    ('told between two steps, it goes back','            if thing.track.newest {\n                tick','            if false {\n                tick'),
    ('an older count is a press','if newer > 0 and newer < 128 {','if newer > 0 {'),
    ('a screen may stand still','before + PACE, before + LEAP','before, before + LEAP'),
    ('a long frame not made up for','soon - math.max(math.ceil(self.stride - 0.1) - 2, 0)','margin'),
    ('a long frame not sent whole','math.min(due + AGAIN,','math.min(1 + AGAIN,'),
    ('age of an earlier press unknown','sample.pressed.push(heard.tick - buffer.readu8(b, at + 1))','sample.pressed.push(heard.tick - i + 1)'),
    ('a number that is none sent','if finite(sent) { sent } else { 0 }','sent'),
    ('the step before a jump forgotten','math.min(math.abs(told.tick - tick), math.abs(told.was - tick))','math.abs(told.tick - tick)'),
    ('an event claimed at the wrong step','            told.claimed = true\n            told.tick = tick\n            told.was = tick\n','            told.claimed = true\n'),
    ('an error in a sound stops the message','        spawn { self.heard(what) }','        self.heard(what)'),
    ('early hands of who has no thing left','            } else {\n                -- Nobody says any more how early her hands would come.\n                self.early = nil\n','            } else {\n'),
    ('a car without a place stays','        track.drawn = if run.places[tick] == nil { nil } else { track.drawn }\n',''),
    ('a late clock made up for in parts','by = 3 - self.least','by = math.min(12, 3 - self.least)'),
    ('a sound before its step forgotten','            self.told.push(RivetTold(from: from, what: what, tick: tick, was: tick, loose: true, claimed: true))\n',''),
    ('old margins believed','if tick < self.wait or tick + margin < self.first or tick + margin > self.at.tick + 4 {','if false {'),
    ('a margin of the last frame not believed','self.at.tick + 4 {','self.at.tick {'),
    ('a margin of the hands sent now not believed','math.min(tick + margin, self.at.tick)','tick + margin'),
    ('the start put right as slowly as later','if self.settled { HOLD_BACK } else { CATCH_UP * 2 }','HOLD_BACK'),
    ('hands are forgotten when the clock jumps','        self.turns = [:]\n        self.at.tick = to\n','        self.turns = [:]\n        self.samples = [:]\n        self.at.tick = to\n'),
    ('cars are later than what is told','math.max(goal, self.shown, self.view)','math.max(goal, self.shown)'),
    ('a new body without its own part','                    made.own_part = self.rules.copy_own(own)\n',''),
    ('a sound forgotten before the server spoke of it','math.min(self.at.tick - REMEMBERED, self.view - SAME_EVENT)','self.at.tick - REMEMBERED'),
    ('a sound of any thing is the one it told','open and told.from == from and far < least','open and far < least'),
    ('a passenger stays when the car is gone',' or carrier?.together == true or (under > 0',' or (under > 0'),
    ('how early hands come is learnt slowly','if math.abs(now - early) > MOST_SLOWLY { now } else {','if false { now } else {'),
    ('what every screen begins to run is as it was shown','            thing.near = self.rules.near_walks.copy(track.near)\n            self.rules.near_walks.wind(thing.near, self.mine, tick)\n        }\n','        }\n'),
    ('what every screen ran looks changed','                        track.showing = known.near\n',''),
    ('a press that comes late is lost','            } else if i == 1 {\n','            } else if false {\n'),
    ('one known much later is waited for',' and thing.track.tick < tick + 5 {',' {'),
    ('one known later is waited for when the clock jumped','if self.at.tick != self.first {','if true {'),
    ('put right to a step that is not known yet','if self.at.tick != self.first {','if false {'),
    ('one known later never joins','                if thing.track.tick == self.at.tick {','                if false {'),
    ('who gets into a car far off is alone','self.is_told(viewer, under, stays[under.id] != nil)','self.is_told(viewer, under, known)'),
    ('a sound forgotten by the step it moved to','math.max(told.tick, told.was) > math.min','told.tick > math.min'),
    ('who takes over runs before it is put right',' or thing.track.memories.len() == 0',''),
    ('who takes over has no own part yet','            thing.own_part = self.rules.copy_own(own)\n','            thing.own_part = nil\n'),
    ('who comes back at once never went','self.at.by_id[ahead.gone] != self.known[ahead.gone]','self.known[ahead.gone] == nil'),
    ('the own part of who gets it back is lost','            track.own = own\n',''),
    ('given on twice in one step, once is told','math.max(self.at.tick, thing.led + 1)','self.at.tick'),
    ('cars are drawn later than told','        if self.view > self.server_now.at + 2 {','        if false {'),
    ('what the server did before her side comes twice','loose: true, claimed: true','loose: tick > self.at.tick, claimed: true'),
    ('taken back, and never there again','            if told.undone {\n                self.play(what)\n            }\n',''),
    ('told again from before a jump of the clock','if math.abs(told.tick - tick) <= math.abs(told.was - tick) {','if true {'),
    ('a second jump of the clock forgets the step','                told.tick += by\n','                told.was = told.tick\n                told.tick += by\n'),
    ('a press waits for its step','        if due == 0 and self.left >= 0 and self.has_new_press() {','        if false {'),
    ('a step more for each press','            due = 1\n            self.left -= 1\n','            due = 1\n'),
    ('an early step is a jump','                    here = from\n','                    here = here\n'),
    ('an early step, by its old case','rules.near_blends.blend(thing.near, before, -self.left)','rules.near_blends.blend(before, thing.near, 1 + self.left)'),
    ('a blow in their past','        self.tick + of.track.lag\n','        self.tick\n'),
    ('others as they are now','        while i > 1 and track.ticks[i] > tick {','        while false {'),
    ('told from what the screen never had','let knows = knows_all or holds >= (viewer.knows[id] ?? (holds + 1))','let knows = true'),
    ('all of a step held too early','if self.tallied == self.moving_all and self.tally_count == self.count {','if self.tally_count == self.count {'),
    ('the second message of a step goes on from the first','self.write_news(its, one, 0)','self.write_news(its, one, last)'),
    ('gone, and there again','if not thing.gone and self.at.by_id[thing.id] == nil {','if self.at.by_id[thing.id] == nil {'),
    ('there as it was before it was hers','if not thing.gone and self.at.by_id[thing.id] == nil {','if not thing.gone {'),
    ('a step held before what is never lost','if self.tallied == self.moving_all and self.tally_count == self.count {','if self.tallied == self.moving_all {'),
    ('nobody says what they hold','if behind < 255 and heard.tick - behind <= now {','if false {'),
    ('who only watches says nothing','                    self.say_hands([])\n','                    let _ = self.watched\n'),
    ('what was told is taken as it is rounded','self.rules.own_sends.filled(told, mine)','told'),
    ('what messages still go on from is thrown away','self.ticks[2] <= since','self.ticks[2] <= since + HOLDS'),
    ('what comes twice is counted twice','            if tick > track.counted and not makes {','            if not makes {'),
    ('what is thrown away is counted','                if not makes or near == nil {\n                    return','                if not makes or near == nil {\n                    taken += 1\n                    return'),
    ('an older message is the newest','            if tick < track.tick or (not makes','            if (not makes'),
    ('a frozen machine holds what comes','if self.holds < 0 or ago < 0 or ago > 255 { 255 }','if self.holds < 0 or ago > 255 { 255 }'),
    ('what stopped halfway is never told','            let turned = track.turned\n            track.turned = true\n','            let turned = track.turned\n'),
    ('presses before the first message kept','            self.drop_presses()\n            return','            return'),
    ('frames as long as Roblox tells them','self.wrong - math.clamp(self.wrong, -SLACK, SLACK)','0'),
    ('frames as uneven as the clock is read','let SLACK = 0.1','let SLACK = 0'),
    ('who stopped at the first look is never seen','(asks or self.stopped.len() > 0) and','asks and'),
    ('told of before its row is made','            if near and not known {\n','            if near and not known {\n                viewer.knows[thing.id] = self.at.tick\n'),
    ('the others read in the middle of a step', 'if self.server { of.track.near } else { of.track.memories[self.tick - 1]?.near ?? of.near }', 'of.near'),
    ('a rider a frame behind the car of all', 'self.sits(thing) ?? thing.track.drawn', 'thing.track.drawn'),
    ('a crash heard twice', 'thing?.player == self.me or thing?.track?.together == true {', 'thing?.player == self.me {'),
    ('the step to come finds the others where they stood long ago','            self.stand_all(self.at.tick + 1)\n',''),
    ('begun earlier, in a freeze from now','self.began = math.max(tick, self.thaws) - steps','self.began = tick - steps'),
    ('a freeze that is over counts for what began before it','if self.thaws <= tick and self.began < self.thaws {','if false {'),
    ('an age before a freeze leaves it out','now + self.thaws - self.froze','math.max(now, self.thaws)'),
    ('one in no thing yet has no age','let now = if self.began < NO_STEP { UNPUT } else { moment }','let now = moment'),
    ('what was told of it, itself and no copy','walks.copy(near_at(self.track, tick) ?? self.near)','near_at(self.track, tick) ?? self.near'),
    ('a wait a step too long','step_of(self) < self.ends.began','step_of(self) <= self.ends.began'),
    ('a wait in a thing counts by whoever ran last','    it.ends.clock?.tick ?? step_now','    step_now'),
    ('the step to come not told to what no thing holds','        step_now = at.tick\n',''),
    ('what goes with a thing stays','        let its = kept.all[thing.id] ?? return\n        kept.all.remove(thing.id)\n','        let its = kept.all[thing.id] ?? return\n'),
    ('one that is gone is kept again','        if not thing.gone {\n            self.all[thing.id] = made\n        }','        self.all[thing.id] = made'),
    ('a screen says nothing of who left it','            for told in self.at.when_gone {\n                spawn { told(thing) }\n            }\n',''),
]


def planted(name, right, wrong):
    return LIBRARY.replace(right, wrong, 1)


def failed(game, network, library):
    """The tests of `game` that fail with this library: none when it passes."""
    with tempfile.TemporaryDirectory() as folder:
        copy = Path(folder) / 'game'
        shutil.copytree(HERE / game, copy)
        (Path(folder) / 'act.rivet').write_text(library)
        try:
            ran = subprocess.run(['rivet', 'test', str(copy)] + network, capture_output=True, text=True, timeout=120,
                                 env=dict(os.environ, RIVET_FRAMEWORK=folder))
        except subprocess.TimeoutExpired:
            return ['no end']
    said = ran.stdout + ran.stderr
    if not re.search(r'\d+ tests?:', said):
        sys.exit(f'{game} does not build:\n{said[-900:]}')
    if game == 'stops':
        # Each of its tests must fail, and the last four say that the rest went on.
        return [line for line in STOPS if line not in said]
    return [line[6:].strip()[:60] for line in said.splitlines() if line.startswith('FAIL')]


STOPS = ['another `near.x`', "which isn't theirs", 'the three did 59, 60 and 60 steps', 'her screen has 1 of 1 things, and x is 5 of 5',
         'the others were 2 steps behind at most, and 0 are wrong once it is over',
         'what the server alone knew was wrong for 1 step']


def one(number):
    name, right, wrong = MISTAKES[number]
    for game, network in GAMES:
        found = failed(game, network, planted(name, right, wrong))
        if found:
            print(f'found   {number:2} {name}: {game}: {found[0]}', flush=True)
            return True
    print(f'MISSED  {number:2} {name}', flush=True)
    return False


numbers = [int(n) for n in sys.argv[1:] if n != '--lines'] or range(len(MISTAKES))
for number in numbers:
    if MISTAKES[number][1] not in LIBRARY:
        sys.exit(f'framework/act.rivet no longer has the line of the mistake `{MISTAKES[number][0]}`: point {__file__} to where it is now')
if '--lines' in sys.argv:
    sys.exit()
with ThreadPoolExecutor(3) as pool:
    found = list(pool.map(one, numbers))
print(f'{sum(found)} of {len(found)} found')
