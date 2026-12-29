"""Plants one mistake at a time in framework/act.rivet, and says which test finds it.

    python3 tests/act-at-once/library_mistakes.py [numbers]    # all of them: about 10 minutes
    python3 tests/act-at-once/library_mistakes.py 2/4          # the second quarter of them
    python3 tests/act-at-once/library_mistakes.py --lines      # only whether the library has each one's line

Each is tried on the library's own tests (`edges`), the programs that must stop (`stops`), the faults it
once had (`../act-attack/short`), the page's game (`dash`), what waits for late hands (`../act-attack/waits`),
then the fight at 150 ms with 2% lost, a machine that lies and random games, until one finds it.
"""
import os, re, shutil, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
LIBRARY = (HERE.parent.parent / 'framework/act.rivet').read_text()
LATE = ['--ping', '150', '--loss', '2']
GAMES = [('edges', []), ('since', []), ('kept', []), ('stops', []), ('../act-attack/short', []), ('dash', []), ('../act-attack/waits', []), ('fight', LATE), ('../act-attack/lies', []),
         ('../act-attack/games', [])]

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
    ('kept() not wound','            rules.kept_walks.wind(thing.kept(), clock, tick)\n',''),
    ('hands of one who left','            wear(thing.hands, thing.presses, self.layout, nil, at.tick)\n',''),
    ('age of a press ignored','math.min(sample.pressed[i], tick), tick)','tick, tick)'),
    ('clock never jumps','if math.abs(margin) > FAR or (margin > TOO_EARLY + self.stride and self.at.tick < self.hung + RATE) {','if false {'),
    ('a line that stopped moves the clock','let DOUBT = 6','let DOUBT = 0'),
    ('what is never lost does not say that the line goes on','        self.start(head.tick)\n        self.moment.word = self.moment.time\n','        self.start(head.tick)\n'),
    ('presses with nothing kept','            press.count = self.last?.presses[i] ?? 0','            let _ = i'),
    ('own place not again','if again and self.moving {','if false {'),
    ('small changes untold','let near = rules.near_sends.differs(thing.near, track.near)','let near = not rules.near_sends.agrees(thing.near, track.near)'),
    ('told too early lost','            } else if viewer.listens and (viewer.fresh or new) {','            } else if false {'),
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
    ('a long frame not sent whole','math.min(due + again,','math.min(1 + again,'),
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
    ('the start put right as slowly as later','if calm { HOLD_BACK } else { CATCH_UP * 2 }','HOLD_BACK'),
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
    ('given on twice in one step, once is told','math.max(self.at.newest(), thing.led + 1)','self.at.newest()'),
    ('cars are drawn later than told','        if self.view > self.server_now.at + 2 {','        if false {'),
    ('what the server did before her side comes twice','loose: true, claimed: true','loose: tick > self.at.tick, claimed: true'),
    ('taken back, and never there again','            if told.undone {\n                self.play(what)\n            }\n',''),
    ('told again from before a jump of the clock','if math.abs(told.tick - tick) <= math.abs(told.was - tick) {','if true {'),
    ('a second jump of the clock forgets the step','                told.tick += by\n','                told.was = told.tick\n                told.tick += by\n'),
    ('a press waits for its step','        if due == 0 and self.left >= 0 and self.has_new_press() {','        if false {'),
    ('a step more for each press','            due = 1\n            self.left -= 1\n','            due = 1\n'),
    ('an early step is a jump','                    here = from\n','                    here = here\n'),
    ('an early step, by its old case','rules.near_blends.blend(thing.near, before, -self.left)','rules.near_blends.blend(before, thing.near, 1 + self.left)'),
    ('a blow in their past','        self.newest() + of.track.lag\n','        self.tick\n'),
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
    ('an older message is the newest','            if stands < track.tick or tick < track.heard or (not makes','            if (not makes'),
    ('a frozen machine holds what comes','if self.holds < 0 or ago < 0 or ago > 255 { 255 }','if self.holds < 0 or ago > 255 { 255 }'),
    ('what stopped halfway is never told','            let turned = track.turned\n            track.turned = true\n','            let turned = track.turned\n'),
    ('presses before the first message kept','            self.drop_presses()\n            return','            return'),
    ('frames as long as Roblox tells them','self.wrong - math.clamp(self.wrong, -SLACK, SLACK)','0'),
    ('frames as uneven as the clock is read','let SLACK = 0.1','let SLACK = 0'),
    ('who stopped at the first look is never seen','(asks or self.stopped.len() > 0) and','asks and'),
    ('the others read in the middle of a step', 'if self.server { of.track.near } else { of.track.memories[self.tick - 1]?.near ?? of.near }', 'of.near'),
    ('a rider a frame behind the car of all', 'self.sits(thing) ?? thing.track.drawn', 'thing.track.drawn'),
    ('a crash heard twice', 'thing?.player == self.me or thing?.track?.together == true {', 'thing?.player == self.me {'),
    ('the step to come finds the others where they stood long ago','            self.stand_all(self.at.tick + 1)\n',''),
    ('begun earlier, in a freeze from now','self.began = math.max(tick, self.thaws) - steps','self.began = tick - steps'),
    ('a freeze that is over counts for what began before it','if self.thaws <= tick and self.began < self.thaws {','if false {'),
    ('an age before a freeze leaves it out','moment + thaws - froze','math.max(moment, thaws)'),
    ('one in no thing yet has no age','if self.began < NO_STEP { UNPUT } else { moment }','moment'),
    ('what was told of it, itself and no copy','walks.copy(near_at(self.track, tick) ?? self.near)','near_at(self.track, tick) ?? self.near'),
    ('a wait a step too long','step_of(self) < self.ends.began','step_of(self) <= self.ends.began'),
    ('a wait in a thing counts by whoever ran last','    it.ends.clock?.tick ?? step_now','    step_now'),
    ('the step to come not told to what no thing holds','        step_now = at.tick\n',''),
    ('what goes with a thing stays','        let its = kept.all[thing.id] ?? return\n        kept.all.remove(thing.id)\n','        let its = kept.all[thing.id] ?? return\n'),
    ('one that is gone is kept again','        if not thing.gone {\n            self.all[thing.id] = made\n        }','        self.all[thing.id] = made'),
    ('the clock runs ahead of every stop','self.is_doubted(soon < 2 - room)','self.is_doubted(soon < 2 - MOST_SLOWLY)'),
    ('the picture too old to shoot at','if self.rules.oldest < BACK - 2 {','if false {'),
    ('nobody waits for late hands','let WAITS = 18','let WAITS = 0'),
    ('what waited is done all at once','let AT_ONCE = 3','let AT_ONCE = 100'),
    ('who is always late waits always','                viewer.patience -= 1\n',''),
    ('a wait makes shots older than allowed',' - (viewer.ran - viewer.view))',')'),
    ('what is made in a late step has steps to do again','            ran: tick,\n','            ran: self.at.tick - 1,\n'),
    ('hers go by no clock while they wait','        viewer.clock.tick = tick\n','        viewer.clock.tick = self.at.tick\n'),
    ('what a late step put in goes by no clock','        for thing in theirs {\n            self.wind_whole(thing)\n        }\n',''),
    ('what she is given does its steps twice','thing.ran >= at.tick or ',''),
    ('getting into a car skips what waited','while viewer.now != nil and viewer.ran < now - 1 {','while false {'),
    ('hers are found where they waited','if moves and of.track.left_at == tick {','if false {'),
    ('the others hit her where she went later','                thing.track.left = self.rules.place_of(thing)\n','                thing.track.left = self.rules.place_of(thing)\n                stand(thing.track, tick, thing.track.left)\n'),
    ('her events told at the step of the server','if theirs { head.tick - head.late } else { head.tick }','head.tick'),
    ('hers are taken for newer than they are','if known.player == self.me { stood_at(known, head) } else { tick }','tick'),
    ('what the server misses is not sent again','if self.missing > 0 { tick - self.missing }','if false { 0 }'),
    ('an overtaken message is taken',' or tick < track.heard',''),
    ('a slow server waits for nothing','let held_up = viewer.newest <= self.began and','let held_up ='),
    ('a slow machine is waited for','(viewer.ran < now - 1 or now - viewer.heard_at > usual)','true'),
    ('a slow machine is waited for when a message is lost','if viewer.lump > 2 { viewer.lump * 2 }','if false { 0 }'),
    ('a game that waits for nobody waits','math.min(self.rules.waits, ','math.min(WAITS, '),
    ('a blow on her while she waits began long ago','        viewer.clock.tick = now\n',''),
    ('all start a turn at the step they waited at','            viewer.clock.tick = at.tick\n',''),
    ('the picture as old as a frame ago','(self.moment.time + dt * RATE)','self.moment.time'),
    ('nobody is told of the steps','            stepped(thing, at.tick)\n','            stepped(thing, at.newest())\n'),
    ('an error in a kind stops all','        each(self.stopped, theirs, |thing| thing.id, |thing| {\n            may = may and not self.rules.is_together(thing) and not self.rules.is_vehicle(thing)\n        })\n','        for thing in theirs {\n            may = may and not self.rules.is_together(thing) and not self.rules.is_vehicle(thing)\n        }\n'),
    ('what one who left leaves behind stands still','        self.by_player.remove(player)\n        self.wind_theirs(player)\n','        self.by_player.remove(player)\n'),
    ('after the server stood still she runs far ahead','let early_by_far = soon > TOO_EARLY','let early_by_far = false'),
    ('that both stood still is not noticed',' or (margin > TOO_EARLY + self.stride and self.at.tick < self.hung + RATE)',''),
    ('a machine that stood still goes on where it was','            past = math.max(due - (if before == self.hung { 10 } else { RATE }), 0)\n            due -= past\n','            due = math.min(due, 10)\n'),
    ('the time that a machine stood still counts twice','            due = math.max(due - (self.at.tick - before), 0)\n',''),
    ('a step before a freeze is after it','if moment <= froze { moment + thaws - froze }','if false { 0 }'),
    ('a screen says nothing of who left it','            for told in self.at.when_gone {\n                spawn { told(thing) }\n            }\n',''),
    ('what was sent before her machine stood still counts','            self.doubted = 0\n            self.first = self.at.tick + 1\n','            self.doubted = self.at.tick\n'),
    ('a slow machine stands still at every frame',' > TOO_EARLY + self.stride and',' > TOO_EARLY and'),
    ('what waited for the server came early',' and now > self.stood {',' {'),
    ('what came while the server stood still counts','            for viewer in self.viewers {\n                viewer.margin = UNHEARD\n            }\n','            let _ = self\n'),
    ('a machine that stood still is a slow one','math.min(due, 10) - self.stride','due - self.stride'),
    ('what carries one is looked for later','                        self.added.push(thing)\n                    }','                        let _ = thing\n                    }'),
    ('a jump leaves its steps behind','                thing.track.memories.remove(tick)\n            }','                let _ = thing\n            }'),
    ('a car drives on as somebody','            track.shows = -1\n            self.runs.remove(thing.id)\n        }\n\n        if track.runs_on {','            track.shows = -1\n        }\n\n        if track.runs_on {'),
    ('a hang is not made up for','self.takes * RATE < SPARE','false'),
    ('made up for however slow','self.takes * RATE < SPARE','true'),
    ('told before they listen','            if viewer.listens {','            if true {'),
    ('sounds from before they listened','viewer.listens and (viewer.fresh or new)','(viewer.fresh or new)'),
    ('nobody hears that they listen','            self.viewer_of(player)!.listens = true','            let _ = player'),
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
         'what the server alone knew was wrong for 1 step',
         'while hers waited long, the others did 200 steps of 200']


def one(number):
    name, right, wrong = MISTAKES[number]
    for game, network in GAMES:
        found = failed(game, network, planted(name, right, wrong))
        if found:
            print(f'found   {number:2} {name}: {game}: {found[0]}', flush=True)
            return True
    print(f'MISSED  {number:2} {name}', flush=True)
    return False


asked = [n for n in sys.argv[1:] if n != '--lines']
if asked and '/' in asked[0]:
    part, parts = map(int, asked[0].split('/'))
    numbers = range(part - 1, len(MISTAKES), parts)
else:
    numbers = [int(n) for n in asked] or range(len(MISTAKES))
for number in numbers:
    if MISTAKES[number][1] not in LIBRARY:
        sys.exit(f'framework/act.rivet no longer has the line of the mistake `{MISTAKES[number][0]}`: point {__file__} to where it is now')
if '--lines' in sys.argv:
    sys.exit()
with ThreadPoolExecutor(3) as pool:
    found = list(pool.map(one, numbers))
print(f'{sum(found)} of {len(found)} found')
sys.exit(not all(found))
