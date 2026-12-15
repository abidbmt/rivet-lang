"""Language features: what Rivet has of each, which of eight languages have it (each read from
its own reference, sources.md), the Luau form that does the same job in the collected Roblox
code (research/forms), and our own code's workarounds (own.py, read by hand).

Rivet's column was checked on the compiler at commit 0a79c74 (2026-12-15, PR 117), each with a short
program run through `rivet run`; the error it gave is quoted.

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
         rivet='part: `retain` filters in place; `table.find` wants all 3 values and `table.remove` 2; no `find`, `contains`, `map`, `filter` or `pop` (map, filter and pop are Planned)',
         std=std('y p y n y y y p'),
         luau=['table.find', 'table.remove'], own=19, where='examples/fireflies/round.rivet:44',
         before='''fn row_of(player: Player) -> Row? {
    for row in board {
        if row.name == player.Name {
            return row
        }
    }

    nil
}'''),
    dict(id='L3', name='Print and interpolate any value: a list, a map, a struct',
         rivet='missing: "`print` takes a number, a string or a bool, and this is [int]"',
         std=std('y y y y y y y p'),
         luau=None, own=None,
         before='print("{spot.X}, {spot.Y}, {spot.Z}")'),
    dict(id='L4', name='Traits: one behaviour named across types',
         rivet='planned: `trait Priced` and `impl Priced for Item` in language.md; "`trait` is planned, not built yet"',
         std=std('y y n n y y y n'),
         luau=None, own=0),
    dict(id='L5', name='Methods on enums',
         rivet='planned: "a method is planned, not built yet"; games write a free function per fact of a case',
         std=std('y p n y n y y n'),
         luau=None, own=77, where='examples/quarry/rules.rivet:34',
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
         rivet='planned: "`type` is planned, not built yet"',
         std=std('y y y y y y y y'),
         luau=['form:type_alias'], own=6),
    dict(id='L7', name='Multi-line strings',
         rivet='built: `"""` strings run (compiler/src/syntax/lexer.rs:664), but language.md still lists them under Planned',
         std=std('y y y y y y y p'),
         luau=None, own=0),
    dict(id='L8', name='Operators on your own structs',
         rivet='missing: "`+` does not work on V and V"',
         std=std('y n n n n y y y'),
         luau=None, own=0),
    dict(id='L9', name='Functions that take any number of values',
         rivet='missing: a function takes a list instead',
         std=std('n y n p y y y y'),
         luau=['form:varargs'], own=0),
    dict(id='L10', name='Break or continue an outer loop by its label',
         rivet='missing: "`\'` is not part of Rivet"',
         std=std('y y - y y y y n'),
         luau=None, own=0),
    dict(id='L11', name='Take a struct apart into names',
         rivet='part: tuples and enum cases come apart; "a pattern after `let` is planned, not built yet"',
         std=std('y n y p y p y n'),
         luau=None, own=1),
    dict(id='L12', name='`assert`',
         rivet='missing: "no name `assert` here"; a test has `expect`, game code writes `if not ok { error(...) }`',
         std=std('y n y y n y y y'),
         luau=['assert()'], own=0),
    dict(id='L13', name='Bounds on generic types: `T: Priced`',
         rivet='planned: `fn cheapest[T: Priced]` in language.md; a generic function is handed a function instead',
         std=std('y y n p y y y n'),
         luau=None, own=5),
    dict(id='L14', name='Structs equal by value, and as map keys',
         rivet='missing: `P(x: 1) == P(x: 1)` is false, and a struct key finds only that same struct',
         std=std('y y y p n y y p'),
         luau=None, own=0),
    dict(id='L15', name='A sub-list by range: `list[2..4]`',
         rivet='missing: "a range, `a..b`, goes after `for x in`"',
         std=std('y y n y y y y p'),
         luau=['table.move'], own=2),
    dict(id='L16', name='Luau\'s library typed as Luau types it',
         rivet='part: `string.split` gives `any`; "`table.find` takes 3 values, and is given 2"; "`table.remove` takes 2 values, and is given 1"; `tostring` is no name',
         std=None,  # Rivet's own: how it reads Luau's library
         luau=['string.split', ':split'], own=0),
]

assert len({f['id'] for f in FEATURES}) == len(FEATURES)
