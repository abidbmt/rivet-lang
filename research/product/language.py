"""Language features: what Rivet has of each, which of eight languages have it (each read from
its own reference, sources.md), the Luau form that does the same job in the collected Roblox
code (research/forms), and our own code's workarounds (own.py, read by hand).

Rivet's column was first checked on the compiler at commit 0a79c74 (2026-12-15, PR 117), each with a short
program run through `rivet run`, the error it gave quoted; checked again on main at PR 205 (2026-12-15), when
every feature was built, each naming its pull request. `own` is own.py's count then, each match read.

Language columns: rust go gleam zig ts swift kotlin luau. A cell is y, p, n, or - where the
feature has no meaning in that language (Gleam has no loops to label).
"""

LANGS = ['rust', 'go', 'gleam', 'zig', 'ts', 'swift', 'kotlin', 'luau']


def std(s):
    v = s.split()
    assert len(v) == len(LANGS) and set(v) <= set('ynp-'), s
    return dict(zip(LANGS, v))


# luau: names of calls counted per project in research/forms/out/forms.json, or a form in
# research/forms/out/summary.json (prefixed form:), or None where no Luau form does the job.
# own: the count own.py finds in examples/ and ports/, after reading each match.
FEATURES = [
    dict(id='L1', name='Sort a list',
         rivet='built: `list.sort(|a, b| a > b)`, stable (PR 114, 2026-12-15); before it, three games sorted by hand',
         std=std('y y y y y y y y'),
         luau=['table.sort'], own=0),
    dict(id='L2', name='Find, contains, map, filter and pop on a list',
         rivet='built: `find`, `contains`, `filter`, `map` and `pop` (PR 129); the games find with them (decisions/2026-12-15-0501). Four loops stay: two in the games walk a tag struct (`for tree in Tree`), which is no list, and two in the Vesteria port keep the shape of its original',
         std=std('y p y n y y y p'),
         luau=['table.find', 'table.remove'], own=4, where='examples/fireflies/round.rivet:44',
         before='''fn row_of(player: Player) -> Row? {
    for row in board {
        if row.name == player.Name {
            return row
        }
    }

    nil
}'''),
    dict(id='L3', name='Print and interpolate any value: a list, a map, a struct',
         rivet='built: `print` and `"{x}"` take any value, a list, a map or a struct (PR 129)',
         std=std('y y y y y y y p'),
         luau=None, own=None,
         before='print("{spot.X}, {spot.Y}, {spot.Z}")'),
    dict(id='L4', name='Traits: one behaviour named across types',
         rivet='built: `trait Priced`, `struct Ware: Priced` (PR 135)',
         std=std('y y n n y y y n'),
         luau=None, own=0),
    dict(id='L5', name='Methods on enums',
         rivet="built: methods on enums, `ore.worth()` (PR 148); 67 of the 80 functions became methods (decisions/2026-12-15-0500). The 17 left live in the file that draws or places the case, a look file's colours or a market's parts, since a method is written inside its enum and Rivet has no `impl` from another file yet (plan step 23)",
         std=std('y p n y n y y n'),
         luau=None, own=17, where='examples/quarry/rules.rivet:34',
         before='''pub fn worth(ore: Ore) -> int {
    match ore {
        Stone => 1
        Copper => 3
        Iron => 7
        Silver => 15
        Gold => 32
        Crystal => 80
    }
}'''),
    dict(id='L6', name='Type aliases',
         rivet='built: `type Row = [string: int]` (PR 129), and a type of its own, `type Coins: int` (PR 214)',
         std=std('y y y y y y y y'),
         luau=['form:type_alias'], own=4),
    dict(id='L7', name='Multi-line strings',
         rivet='built: `"""` strings, in language.md since PR 171',
         std=std('y y y y y y y p'),
         luau=None, own=0),
    dict(id='L8', name='Operators on your own structs',
         rivet='built: `fn +(self, other: Money)` (PR 171)',
         std=std('y n n n n y y y'),
         luau=None, own=0),
    dict(id='L9', name='Functions that take any number of values',
         rivet='built: `prices: int...` (PR 163)',
         std=std('n y n p y y y y'),
         luau=['form:varargs'], own=0),
    dict(id='L10', name='Break or continue an outer loop by its label',
         rivet='built: `break rows` and `continue rows` (PR 152)',
         std=std('y y - y y y y n'),
         luau=None, own=0),
    dict(id='L11', name='Take a struct apart into names',
         rivet='built: `let Tile(x, y: row) = tile` (PR 169)',
         std=std('y n y p y p y n'),
         luau=None, own=1),
    dict(id='L12', name='`assert`',
         rivet='built: `assert` (PR 129)',
         std=std('y n y y n y y y'),
         luau=['assert()'], own=0),
    dict(id='L13', name='Bounds on generic types: `T: Priced`',
         rivet='built: `fn cheapest[T: Priced]` (PR 135). The four generic functions still handed a function are handed a different one at each call (`total(items, |o| chance(zone, o))`), which no bound names',
         std=std('y y n p y y y n'),
         luau=None, own=4),
    dict(id='L14', name='Structs equal by value, and as map keys',
         rivet='built: `value struct`, equal by value and a map key by value (PR 159)',
         std=std('y y y p n y y p'),
         luau=None, own=0),
    dict(id='L15', name='A sub-list by range: `list[2..4]`',
         rivet='built: `list[a..b]` (PR 156)',
         std=std('y y n y y y y p'),
         luau=['table.move'], own=2),
    dict(id='L16', name='Luau\'s library typed as Luau types it',
         rivet="built: `table.find`, `table.remove` and `string.split` take and give what Luau's own types say (PR 171)",
         std=None,  # Rivet's own: how it reads Luau's library
         luau=['string.split', ':split'], own=0),
]

assert len({f['id'] for f in FEATURES}) == len(FEATURES)
