# Which forms real code writes most

The plan's research way 3: count the forms real Roblox code is written in, so that the most-written forms are Anvil's clearest and shortest. Counted on 2026-12-14 over the 1,046 collected projects, each at the commit [pains/](../pains/README.md) counted (`head` in `pains/out/code.json`). Every number is in [counts.md](counts.md).

## The answer

Anvil's spelling of the forms real code writes most is already as short as Luau's or shorter, with three exceptions, and the counts confirm the choices that rested on guesses. One form real code writes often has no short spelling in Anvil: a child found by its name. The trial on real code ([../real-code.md](../real-code.md)) found the rest of what to change.

Per 1,000 lines of Luau, the mean of games, libraries, frameworks and tools (games alone in brackets):

| Real code writes | Times | Luau | Anvil | Verdict |
|---|---:|---|---|---|
| A call | 343 (429) | `f(x)`, `obj:m(x)` | `f(x)`, `obj.m(x)` | Same length. One way to call a method, so `.` for `:` is never a slip. |
| A field read | 255 (367) | `a.b` | `a.b` | Same. |
| A name made | 170 (192) | `local x = v` | `let x = v` | Shorter. Only 19.5 of the 170 are ever assigned again (11%), so the name that never changes is the short default and `var` marks the rest. roblox-ts agrees: `const` 88, `let` 11.8. |
| A whole number, a decimal | 161, 15 | `3`, `0.5` | `3`, `0.5` | Same. Whole numbers are ten times as common, which backs `int` (pain 7). |
| A string | 152 | `"x"` | `"x"` | Same. |
| A property set | 44 (94) | `part.Anchored = true` | the same; on a new Instance, `Part(Anchored: true)` | `Instance.new` (4.9, games 10.7) and its sets become one call. |
| A call as a statement | 106 | `f(x)` | `f(x)` | Same. |
| A function | 77 | `local function f(a)` | `fn f(a: T)` | Shorter. |
| A `return` | 77 | `return v` | the last line is the value | 40 of the 77 functions end in `return v` (52%); Anvil writes none of those. |
| An `if` | 72 | `if c then` … `end` | `if c {` … `}` | Shorter. |
| A table made | 60 | `{x = 1}`, `{}`, `{1, 2}`, `{[k] = v}` | `Kind(x: 1)`, `[]` or `[:]`, `[1, 2]`, `[k: v]` | Records are the commonest (26, with 87 fields), then empty tables (23), lists (8.5) and keyed tables (1.3). A record is a struct, checked. |
| A field set from a local of its own name | 10.3 of 87 fields (games 4.6) | `{coins = coins}` | `Kind(coins: coins)` | No shorthand: about one field in eight, one in twenty in games. |
| A `require` | 20 (25) | `local M = require(path)` | `use file.{names}` | Shorter. |
| A service | 6.8 (15.8) | `local Players = game:GetService("Players")` | `Players` | Gone. |
| A closure | 29.5 | `function(x) return x.y end` | `\|x\| x.y` | 16.7 have one line or none and 7.5 only `return v`: the short form fits a quarter outright. Given to `:Connect` 4.6 (10.0): `on x.Event \|a\| { }`. |
| A loop over a table | 17.4 | `for _, v in t do` | `for v in list`, `for (k, v) in map` | 10.5 read only the value, 5.0 both, 0.3 only the key: the commonest loop is the shortest. |
| A guard | 16.7 | `if not x then return end` | `let x = y ?? return`, `if c { return }` | `if … return` is 11.4 + 5.3, `continue` 2.2. The guard is one line either way; Anvil's also names the value. |
| A default | 5.4 | `x or v` | `x ?? v` | Same length, and right when `x` is `false`. |
| A choice as a value | 9.0 | `if c then a else b` (6.0), `c and a or b` (3.0) | `if c { a } else { b }` | Longer than `c and a or b`, which is wrong when `a` is `false` or `nil`. |
| A length | 10.6 | `#t` | `t.len()` | Longer by four characters. Kept: one form for what a list or map can do, and `#` stays free. |
| A type cast | 16.2 | `x :: T` | `x as? T`, `x as T` | Longer, and checked where Luau's is not. Type tests (`typeof(x) == "Instance"`, 9.1) fold into `as?` and `is`. |
| A string joined | 17.3 | `a .. b` (6.8 chains of 10.9 `..`), `` `{a}` `` (10.5) | `"{a}{b}"` | One form, in every string. |
| A child by its name | 14.3 (34.7) | `model.Glow` (7.5, games 15.8), `model:FindFirstChild("Glow")` (3.7, games 10.0), `:WaitForChild` (3.1, games 8.9) | `model.FindFirstChild("Glow") as? BasePart ?? return`; since 2026-12-14 `model.Glow`, once `type ChestModel = Model { Glow: BasePart? }` names it | The longest of Anvil's common forms, and the commonest in games after properties: built as a `type` with children (decisions.md, 2026-12-14). |
| A call that waits | 5.9 (15.7) | `x:WaitForChild("A")` | `await x.WaitForChild("A", 10)` | One word longer, on purpose (pain 17). Followed by more of a chain 0.5 (games 1.6): `(await x.f()).y` is rare enough. |
| `table.insert` | 8.0 | `table.insert(t, v)` | `t.push(v)` | Shorter. |
| A `pcall` | 2.2, and 1.3 functions given to it | `local ok, err = pcall(function() … end)` | `try`, which passes the error up | Most real code handles the failure where it happens: Anvil now plans `catch` (decisions.md, 2026-12-14). |
| Several values | 5.0 returned, 5.0 taken from one call | `return a, b`, `local a, b = f()` | `(a, b)`, `let (a, b) = f()`, planned | Common enough to build tuples with the next game that returns two things. |
| `...` | 4.5 (games 2.3), in 69% of projects | `function f(...)` | none | Mostly a signal passing its values on; `Signal[T]` with a tuple `T` covers it. |

roblox-ts, the 115 projects of 300 lines or more, tools left out, says the same where it can: `const` 88 and `let` 11.8; closures 38.6, of which 15.8 are `(x) => value`; `for (const x of xs)` 10.9, with both key and value 3.8; record shorthand `{ a, b }` 4.0 of 20.5 records; `a?.b` 5.7 and `x!` 6.9; `x ?? v` 5.7.

## How it was counted

- **Luau:** every `.lua` and `.luau` file, parsed by Luau 0.750's own `luau-ast` (the JSON tree), walked by [forms.py](forms.py). The same files as pains/code.py: tests, vendored packages and build output left out, and a file copied into several projects counted once, in the one that had it first.
- **Data is left out:** a file whose table items number at least 100 and at least 0.8 per line is data (generated tables, word lists, keymaps). 150,080 lines in 475 files. 51,753 lines in 203 files Luau could not parse (old Lua syntax, templates) are left out too.
- **roblox-ts:** every `.ts` and `.tsx` file outside tests, parsed by TypeScript 5.9.3 and walked by [count-ts.js](count-ts.js), through [forms_ts.py](forms_ts.py).
- **Numbers:** as pains/rank.py does: a project's number is its count per 1,000 lines; a kind's is the mean over its projects with at least 300 lines (20 games, 367 libraries, 28 frameworks, 112 tools), so one big repository doesn't decide a kind; "all" is the mean of the four kinds, so games count as much as libraries though there are fewer of them.
- **What a count can't see:** which names a game reads that a Roblox object has. `field.child_by_name` counts `a.B` where `B` is not a member of any Roblox class in Anvil's API list, `a` is not a module or a library, and the chain starts at `game`, `workspace`, `script` or a call that gives an Instance: a lower bound. `local.names.assigned_later` counts names assigned again anywhere in their scope. Closures count one line by their source lines.
- **Limits:** the collection holds only 20 games of 300 lines or more; games are 10% of the lines, libraries half. That is why every number shows games beside the mean.

## Running it

```sh
python3 research/forms/clone.py /tmp/rc/heads                                # every project at its commit, about 4.5 GB
cmake --build ~/.cache/anvil-luau/0.750/build --target Luau.Ast.CLI          # after tools/build-luau.sh
python3 research/forms/forms.py /tmp/rc/heads research/forms/out/forms.json  # about 3 minutes
(cd /tmp/tsparse && npm install typescript@5.9.3)
NODE_PATH=/tmp/tsparse/node_modules python3 research/forms/forms_ts.py /tmp/rc/heads research/forms/out/forms-ts.json
python3 research/forms/report.py research/forms/out/forms.json research/forms/out/forms-ts.json   # counts.md, out/summary.json
python3 research/forms/pick.py research/forms/out/forms.json research/forms/out/files.json        # files for research/real-code.md
```

`out/forms.json` keeps each project's counts, the names it calls, its license and its commit, so `report.py` runs without the clones. `forms.py` also writes `out/files.json`, each licensed file's counts, which is too big to keep (13 MB) and is left out of git.
