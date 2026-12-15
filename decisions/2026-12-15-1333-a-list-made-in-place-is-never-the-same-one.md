2026-12-15  `==` with a list, map, set or struct just made is an error, and says what to compare
  before:  test("nobody carries a gem at the start") {
               expect(carried == [:])   -- compiles, and always fails
           }
  after:   main.rivet:2:12: error[same]: this is always false: `[:]` makes a new map, and `==` asks
                            whether two are the same map
             help: to ask whether it is empty: `carried.len() == 0`

           test("nobody carries a gem at the start") {
               expect(carried.len() == 0)
           }
  why:     game 25's slip. `==` keeps one meaning, the same value: a number, string, case or value
           struct by what it holds, and a list, map, set or plain struct only as itself, as Luau and a
           generic `T` compare it and as a map's keys find it. Comparing items instead would make
           `a == b` true while `m[a]` and `m[b]` differ, and hide a walk of every item inside `==`. So
           the mistake is caught where it can only be one: one side made in place (`[]`, `[:]`,
           `Set([])`, `[1, 2]`, `Spot(...)`, `copy()`, `filter`, `map`, `list[a..b]`), with `==`,
           `!=`, `contains` or a set's `has`. The help writes the comparison meant when it is short:
           `route.len() == 2 and route[1] == "spawn" and route[2] == "cave"`, `start.x == 1 and
           start.y == 2`, and the editor offers it as a fix. No `is_empty()`: `len() == 0` was
           already the form in 40 places, and a map's or set's `len()` compared with 0 is now
           `next(m) == nil`, so it never counts the keys.
  undo:    easy: `never_same` and `never_held` in check.rs; `MapEmpty` is one node in typed.rs and luau.rs
