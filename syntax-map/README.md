# The syntax map

Step 3 of [plan.md](../plan.md): every form Rivet will likely need, written in three syntax families over the same game code, with where each family blocks something later. Family B, braces, was picked on 2026-12-13 ([decisions.md](../decisions.md)). Its forms now live in [language.md](../language.md), built or planned. Its files here are parser tests (compiler/tests/syntax.rs), and are rewritten with every change to how Rivet looks. A and C stay as they were written, as the record of what B was picked over.

| File | What it is |
|---|---|
| `coin-field.rivet` | Game 1, Coin field, as planned: coins, a leaderboard, coins that come back |
| `coin-manager.rivet` | Real code: simple-game's [CoinManager.lua](../carried/ports/simple-game/original/CoinManager.lua) (MIT, © 2026 TheGamerBay, [license](../carried/ports/simple-game/original/LICENSE)) |
| `wave-step.rivet` | Entities and a hot step: the wave round's enemies, path and buildings |
| `game-forms.rivet` | Modules, server and client, remotes, saved data, tags, screens, timers and cleanup. The saving is simple-game's [GameLogic.lua](../carried/ports/simple-game/original/GameLogic.lua) |
| `the-rest.rivet` | Types, generics, traits, errors, matching, loops and the small expressions |
| [real/](real/README.md) | Real code: six files from six collected projects in Rivet, each beside its original and license ([research/real-code.md](../research/real-code.md)) |

## The three families

Everything that does not depend on how blocks are written is the same in all three: `--` comments, `let` and `var`, `fn`, `T?` with `?.`, `??` and `!`, `"{x}"` in every string, methods called with `.`, `match` patterns, attributes `@name(...)`, and the game forms as words before a declaration (`server fn`, `remote fn`, `saved struct`, `entity struct`, `tag struct`). The families differ where blocks, records and closures meet.

| | A: `end` blocks, Luau's shape | B: braces | C: indentation, Python's shape |
|---|---|---|---|
| A function | `fn f(x: int) -> int` … `end` | `fn f(x: int) -> int {` … `}` | `fn f(x: int) -> int:` + indent |
| If | `if a then` … `elseif b then` … `else` … `end` | `if a {` … `} else if b {` … `} else {` … `}` | `if a:` … `else if b:` … `else:` |
| If as a value | `if a then x else y` | `if a { x } else { y }` | `x if a else y` |
| Loops | `while a do` … `end`, `for i = 1, n do` | `while a {` … `}`, `for i in 1..n {` | `while a:`, `for i in 1..n:` |
| Match | `match g` / `case Walking then` … `end` | `match g { Walking => … }` | `match g:` / `case Walking:` |
| A record | `Kind { value = 1, size = 2.5 }` | `Kind(value: 1, size: 2.5)` | `Kind(value=1, size=2.5)` |
| An Instance | `Part { Name = "Coin", Parent = workspace }` | `Part(Name: "Coin", Parent: workspace)` | `Part(Name="Coin", Parent=workspace)` |
| List, map | `{1, 2}`, `{ Ana = 9 }`, both `{}` empty | `[1, 2]`, `["Ana": 9]`, `[:]` | `[1, 2]`, `{"Ana": 9}`, `{}` |
| Closure | `fn(c) return c.value end` | `\|c\| c.value`, `\|c\| { … }` | `\|c\| c.value`, one line only |
| A block passed on | `after(5) do` … `end` | `after(5) {` … `}` | `after(5):` + indent |
| An event | `on coin.Touched do \|hit\|` … `end` | `on coin.Touched \|hit\| {` … `}` | `on coin.Touched \|hit\|:` + indent |
| Generics | `fn first<T>(xs: {T})` | `fn first[T](xs: [T])` | `fn first[T](xs: [T])` |
| Joining strings | `a .. b` | `a + b` | `a + b` |

The same five files in each family:

| | A | B | C |
|---|---|---|---|
| Lines | 441 | 441 | 366 |
| Lines that are only a closer (`end`, `}`) | 80 | 83 | 5 |
| Characters, not counting spaces and comments | 7,604 | 7,113 | 7,079 |

## Where each family blocks something later

**A, `end` blocks.**
- `..` joins strings, as in Luau, so ranges need another form: `for i = 1, n do`, and `range(1, n)` as a value. A range pattern (`case 1..9`) has no form.
- `<T>` generics, as in Luau, leave an explicit type at a call with no good spelling: `<` is a comparison, which is why Luau has `f<<T>>()`.
- `{}` is a list, a map, a record and an Instance's properties. An empty `{}` needs a type to say which (pain 6 stays in the syntax).
- Code nests with `end` and data with `{}`, so a screen that mixes children and code switches notation inside one tree.
- `do` opens both a loop body and a passed block, so `while ready() do` can never pass a block to `ready`.
- Every block costs `then` or `do` and an `end`; a one-line `match` arm still needs `case … then return …`.

**B, braces.**
- `{` after an expression always opens a block. So a record is built with `Kind(value: 1)`, not `Kind { value = 1 }`, and a map literal is `[k: v]`, not `{k: v}`.
- A passed block (`after(5) { … }`) is a statement, never part of an expression: `let x = after(5) { … }` has no form.
- `|` is taken by closures' parameters in expressions, so it is not an operator there. Bit operations stay functions, as in Luau's `bit32`.
- `.Walking` (a case with its type known) cannot start a line, since a line starting with `.` continues the one above. A block whose value is a case writes it in full, `Goal.Walking`.
- An explicit type at a call is written like an index, `f[int](x)`, and the checker tells them apart. A type that is not also an expression, such as `int?`, needs a `type` name there.

**C, indentation.**
- A block cannot sit inside an expression. A closure of more than one line has no form: the-rest.rivet's `spread` needs a named inner function where A and B pass a closure.
- `:` ends a block's first line and also gives a type, so `tag struct Spinner: BasePart:` carries both.
- An empty block needs a word (`pass`).
- A line indented one step too few leaves its block with no error: the program changes, and nothing says so (the sheet's "catches mistakes early").
- Code pasted from the DevForum, Discord or a chat often loses or mixes its whitespace, and then means something else.

## The pick

B. Braces nest the same way everywhere, from `if` to closures to screens, so a block can sit inside an expression and a screen's tree is plain code. C cannot put a block inside an expression, and loses mistakes in whitespace; A spends `then`, `do` and `end` on every block, and gives up ranges and explicit generics to keep Luau's `..` and `<T>`. B is the same length as A and close to C in characters. What B gives up (no `{ }` records, passed blocks only as statements) costs one form each, written above.
