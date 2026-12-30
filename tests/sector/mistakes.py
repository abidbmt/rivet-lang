"""Plants one mistake at a time in `framework/sector.rivet` or the `framework/stored.rivet` it keeps with, and says whether the judge finds it.

    python3 tests/sector/mistakes.py [numbers]    # all of them: about 3 minutes

Each fights 24 wars, after the two rounds of what the wars don't ask.
"""
import sys, tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from run import REPO, program, wars

LIBRARY = (REPO / 'framework/sector.rivet').read_text()
STORED = (REPO / 'framework/stored.rivet').read_text()
MISTAKES = [
    ('number of a sent order not checked', [
        ('if order.n <= taken.n {',
         'if order.n <= taken.n and order.from == SERVER {'),
    ]),
    ('turn not compared', [
        ('order.turn != 0 and order.turn != key.turn',
         'order.turn < 0'),
    ]),
    ('outbox cleared when carried, not when arrived', [
        ('                to.wake()\n            }\n        }\n    }',
         '                to.wake()\n                self.has_arrived(sent.to, sent.n)\n            }\n        }\n    }'),
    ]),
    ('refusal forgotten', [
        ('taken.refused.push(order.n)',
         'taken.at = now'),
    ]),
    ('first refusal of a batch forgotten on a retry', [
        ('taken.refused.retain(|n| n >= oldest)',
         'taken.refused.retain(|n| n > order.n)'),
    ]),
    ('an older key or message taken', [
        ('if self.known and key.version < was.version {',
         'if self.known and key.version < 0 {'),
        ('(news["version"] as? int ?? 0) <= self.key.version',
         '(news["version"] as? int ?? 0) <= 0'),
        ('key.changed > was.changed {',
         'key.changed != was.changed {'),
    ]),
    ('a turn given back without looking whose it is', [
        ('if leaving != 0 and key.runner == SERVER and key.turn == leaving {',
         'if leaving != 0 {'),
    ]),
    ('a turn is not stopped when it runs out or is lost', [
        ('            if now >= turn.till {\n                self.stop_turn()\n            }',
         '            if now >= turn.till + 9999 {\n                self.stop_turn()\n            }'),
        ('        if done.lost {\n            self.stop_turn()',
         '        if done.lost and self.over_yet() {\n            self.stop_turn()'),
        ('    fn say(self) {',
         '    fn over_yet(self) -> bool {\n        self.failed > 99\n    }\n\n    fn say(self) {'),
    ]),
    ('a turn taken 15 s before it runs out', [
        ('key.till + MARGIN < now)',
         'key.till < now + 15)'),
        ('self.claim_at = key.till + MARGIN',
         'self.claim_at = key.till - 15'),
    ]),
    ('a server is forgotten after 20 s, not a day', [
        ('let FORGOTTEN = 86400',
         'let FORGOTTEN = 20'),
    ]),
    ('sectors are forgotten after a day too', [
        ('if string.sub(from, 1, 1) != "@" and taken.at',
         'if taken.at'),
    ]),
    ('orders of a server that died are not brought by others', [
        ('                self.bring(BRINGING)\n',
         ''),
    ]),
    ('no waiting longer after a request that failed', [
        ('let wait = math.min(2 ^ (self.failed - 1), PATIENCE) * (0.75 + math.random() / 2)',
         'let wait = 0'),
    ]),
    ('a read each second from each server', [
        ('let READS = 30',
         'let READS = 1'),
    ]),
    ('`set` leaves no line in the log', [
        ('            key.log.push(SectorLine(at: now, by: order.by, text: order.why))\n',
         '            key.log = key.log\n'),
    ]),
    ('a new field of the game is not filled', [
        ('                        if state[field] == nil {',
         '                        if state[field] == nil and field == "" {'),
    ]),
    ('never listens to messages', [
        ('        var wait = 1.0\n',
         '        var wait = 1.0\n\n        if self.open {\n            return\n        }\n'),
    ]),
    ('closing gives no turn back', [
        ('            sector.leave()\n            sector.write_at',
         '            sector.write_at'),
    ]),
    ('an arrival clears the outbox of every sector', [
        ('key.out.retain(|sent| sent.to != to or sent.n > n)',
         'key.out.retain(|sent| sent.n > n)'),
    ]),
    ('what a refused or broken order sent goes out all the same', [
        ('} else if not self.front.obey(state, unpacked(order.order), at) {\n                return\n            }\n',
         '} else if not self.front.obey(state, unpacked(order.order), at) {\n                leaves = at.sending.map(|one| RivetSectorSent(n: 0, to: one.to, at: now, order: packed_order(one.order), back: packed_order(one.back)))\n                return\n            }\n'),
        ('        if made == nil {\n            return nil\n        }\n\n        for sent in leaves {\n            key.sent = number_after(key.sent, now)\n            sent.n = key.sent\n            key.out.push(sent)\n        }\n',
         '        for sent in leaves {\n            key.sent = number_after(key.sent, now)\n            sent.n = key.sent\n            key.out.push(sent)\n        }\n\n        if made == nil {\n            return nil\n        }\n'),
    ]),
    ('a write that failed is taken for done', [
        ('            return\n        }\n\n        self.failed = 0',
         '            if self.failed > 1 {\n                return\n            }\n        }\n\n        self.failed = 0'),
    ]),
    ('a late order of a turn answered true though the turn is lost: refused under the number before', [
        ('taken.refused.push(order.n)',
         'taken.refused.push(if order.turn != 0 { order.n - 1 } else { order.n })'),
    ]),
    ('sent orders brought newest first', [
        ('        for sent in self.key.out {\n            -- They',
         '        for i in 1..self.key.out.len() {\n            let sent = self.key.out[self.key.out.len() - i + 1]\n\n            -- They'),
    ]),
    ('a sending skipped, and a later one brought', [
        ('later.has(sent.to) or sent.at',
         'sent.at'),
    ]),
    ('a map from 0 taken for a list', [
        ('if at >= 1 {',
         'if at >= 0 {'),
    ]),
    ('numbers that go back with their key', [
        ('math.max(last + 1, math.floor(seconds as? number ?? 0))',
         'if seconds == nil { 0 } else { last + 1 }'),
    ]),
    ('a message without the fields it knows', [
        ('let key = self.key_from(news)',
         'let plain: any = news\n        let key: RivetSectorKey = plain'),
    ]),
    ('the last look at the key long ago', [
        ('let READS = 30',
         'let READS = 3000'),
    ]),
    ('no margin between two clocks', [
        ('let MARGIN = 2',
         'let MARGIN = 0'),
    ]),
]


def tried(number):
    name, changes = MISTAKES[number]
    text, stored = LIBRARY, STORED
    for old, new in changes:
        if old not in text and old not in stored:
            return number, name, 'NOT PLANTED: ' + old[:80]
        text, stored = text.replace(old, new), stored.replace(old, new)
    with tempfile.TemporaryDirectory() as folder:
        try:
            said = wars(program(text, Path(folder), stored=stored), Path(folder), 1, 24)
        except SystemExit as error:
            return number, name, 'NOT BUILT: ' + str(error)[:400]
    lines = [line.strip() for line in said.splitlines()]
    found = [line for line in lines if line.startswith('wrong 1: ')]
    broken = [i for i, line in enumerate(lines) if line.startswith('war ') and i + 1 < len(lines)]
    if found:
        return number, name, 'found: ' + found[0][9:]
    if broken:
        return number, name, 'found: ' + lines[broken[0] + 1]
    if not any(' wrong 0 ' in line for line in lines):
        return number, name, 'found: ' + said[-200:]
    return number, name, 'MISSED'


def main():
    asked = [int(n) - 1 for n in sys.argv[1:]] or range(len(MISTAKES))
    bad = 0
    with ThreadPoolExecutor(4) as pool:
        for number, name, said in pool.map(tried, asked):
            bad += not said.startswith('found')
            print(f'{number + 1:2} {name}: {said[:170]}', flush=True)
    print(f'{len(asked) - bad} of {len(asked)} found')
    sys.exit(bad > 0)


if __name__ == '__main__':
    main()
