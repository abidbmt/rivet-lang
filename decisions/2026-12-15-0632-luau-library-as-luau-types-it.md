2026-12-15  Luau's library as Luau types it; Luau's globals that Anvil writes another way name the form
  before:  let wares = string.split(line, ",")          -- any
           let at = table.find(wares, "lamp")          -- "`table.find` takes 3 values, and is given 2"
           let last = table.remove(wares)              -- "`table.remove` takes 2 values, and is given 1"
           let shown = tostring(score)                 -- "no name `tostring` here"
  after:   let wares = string.split(line, ",")          -- [string]
           let at = table.find(wares, "lamp") ?? 0     -- int?
           let last = table.remove(wares) ?? "none"    -- string?, and a warning: `wares.pop()`
           let shown = tostring(score)                 -- "`tostring(x)` is `"{x}"` in Anvil"
  why:     rank 13 of the language's ranking (L16): 0.24 per 1,000 lines in 19% of the collection's
           projects. The docs Anvil's API comes from type a table `any` and mark some of Luau's `T?`
           parameters as needed, so `table.find` wanted its start and `string.split` gave `any`. Luau's own
           definitions (0.750, `EmbeddedBuiltinDefinitions.cpp`, `BuiltinDefinitions.cpp`) say more:
           `find: <V>(haystack: {V}, needle: V, init: number?) -> number?`. The API tool now writes those
           for `table` (find, remove, insert's two forms, concat, sort, create, move, maxn, clone for a
           list and for a map) and `string.split`, as overrides with Luau's line beside each, and api.txt
           takes type parameters after a function's name, `find[V](...)`, learned at a call as an Anvil
           generic function's are. A list and its item must agree, so `table.insert(scores, "ten")` is
           an error. Where a list or map has a method for the job, the call warns and names it
           (`table.insert(list, x)` is `list.push(x)`), as Anvil's other Luau-way warnings do; `find`,
           `create`, `move` and an insert at a place have no method and don't warn. `tostring` and the
           other globals stay out, each with an error that names Anvil's form, since each has one that
           does more: `"{x}"` shows a list as `[1, 2]` where `tostring` shows `table: 0x...`; `int.parse`
           gives an `int?` where `tonumber` gives `number?`; `is` narrows where `typeof` gives a string;
           `for`, `catch`, `list...`, `await task.wait`, `after`. Anvil has no metatables, so `rawget`
           and the rest say `t[k]` is already raw. Typing `tostring` as Luau does (`<T>(T) -> string`)
           was the other way: it works, but it puts two ways to show a value in the language, and the
           Luau one is wrong for every list, map and struct.
           A fix with it: a value `print` showed, named as a local the checker makes for showing (`parts`,
           `value`, `key`), warned that it was never read; those locals have no width now.
  undo:    easy: `OVERRIDES` in tools/roblox-api.py, then api.txt written again; `LUAU_HABITS` (check.rs);
           `Lint::TableCall` (lints/older.rs)
