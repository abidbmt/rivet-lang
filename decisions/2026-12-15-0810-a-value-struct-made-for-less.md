2026-12-15  A value struct's pool is keyed field by field, and one of constants is made once
  before:  local rivet_pool_Cell = setmetatable({}, {__mode = "v"})

           local function rivet_make_Cell(v1: any, v2: any): any
               local key = string.pack("<dd", v1 + 0, v2 + 0)
               local made = rivet_pool_Cell[key]

               if made == nil then
                   made = {x = v1, y = v2}
                   rivet_pool_Cell[key] = made
               end

               return made
           end

           local _1 = {rivet_make_Cell(2, 0), rivet_make_Cell(-2, 0), rivet_make_Cell(0, 2), rivet_make_Cell(0, -2)}
  after:   local rivet_pool_Cell = setmetatable({}, rivet_value_weak)

           @native local function rivet_make_Cell(v1: any, v2: any): any
               local row = rivet_pool_Cell[v1]
               local made = row and row[v2]

               if made == nil then
                   made = rivet_value_find(rivet_pool_Cell, {x = v1, y = v2}, v1, v2)
               end

               return made
           end

           local Cell_2_0 = rivet_make_Cell(2, 0)
           local Cell_m2_0 = rivet_make_Cell(-2, 0)
           local Cell_0_2 = rivet_make_Cell(0, 2)
           local Cell_0_m2 = rivet_make_Cell(0, -2)

           local _1 = {Cell_2_0, Cell_m2_0, Cell_0_2, Cell_0_m2}
  why:     the brief "A value struct made for less". The packed key made a new string for every value struct
           made; a pool of rows, one level a field, finds one made already by a read a field, with no string
           and no table: about 30 ns in plain Luau, where a new `{x, y}` takes 60 to 100 and the packed key
           120. A value is its own key, so a number, a string, a Vector3, an Instance or an enum item finds by
           what it is, and `-0` as `0`, as before; `nil` and NaN, which can't be keys, get keys of their own in
           `rivet_value_find`, the one way taken when a row or the value isn't there yet. Each row holds what it
           finds weakly, as the pool did, and `rivet_value_up` keeps a row while anything under it is held
           (tests/cases/value-pool.rivet: 200,000 cells made, 200 kept, all still found once Luau frees the
           rest). At -O1 a value struct of constants inside a loop, a function or a handler is a local at the
           top, at most 32 a module; its pool would give the same table each time anyway. One with a field of
           `-0` stays where it is, since the pool keeps the first of `-0` and `0` made. The make function is
           `@native` when one is made in a native function or a loop. Hedge carves a maze in 73.8 µs
           interpreted, was 201, and 54.0 native, was 163; the list of bools took 70.5 and 42.6 (the middle of
           21 runs each, in turn, on one machine). The gardener's way is level with the bools, 69.1 and 49.2.
  undo:    easy: `value_pool`, `made_once` and `hot_exprs` in luau.rs, `runtime::VALUE_POOL`, `Storage::made_once`
