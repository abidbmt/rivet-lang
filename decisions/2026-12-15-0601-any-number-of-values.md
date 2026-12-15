2026-12-15  Any number of values: `prices: int...`, a list inside; `total(list...)` gives a list's
  before:  fn announce(round: int, winners: [string]) {
               print("Round {round}: {winners.join(", ")}")
           }

           announce(3, ["Ana", "Bo"])
           announce(4, [])
  after:   fn announce(round: int, winners: string...) {
               print("Round {round}: {winners.join(", ")}")
           }

           announce(3, "Ana", "Bo")
           announce(4)
           announce(5, finalists...)
  why:     rank 10 of the language's ranking (L9): Luau code takes `...` in 69% of the collection's projects,
           4.49 times per 1,000 lines. The last parameter takes them; inside it is a list, new at each call,
           so the body is the code it would be with `[string]`. `...` after the type is how Luau, Swift and Go
           spell it, and the same three dots after a list at a call give its values (Go's spelling). In Luau
           the function takes the list: a call writes `{"Ana", "Bo"}` and `list...` writes `table.clone(list)`.
           Luau's own `...` with `{...}` inside was the other way: a Luau caller would pass values, not a list,
           but `table.unpack` stops at 8,000 values on Luau 0.750 (measured: 7,999 pass, 8,000 stop with "too
           many results to unpack"), so `total(list...)` would stop on a long list, and it costs an unpack and
           a pack where the clone is one copy. The clone keeps the list the function's own, as it is when values
           are given one by one; Go hands the caller's slice over instead, so a change inside shows outside.
           `...` takes a list's values only as all of the parameter's: `total(1, rest...)` is an error, as in
           Go, with the help to make one list first. A function that takes them is called, never held as a
           value (`|xs| total(xs...)` holds a call); a remote, an event and a trait's method take none yet,
           in Planned. `int?...` is refused: a list holds no nil.
  undo:    easy: `Param.many`, `Arg.spread` (syntax/tree.rs), `Slot::Many` and `Slot::Spread` (check.rs,
           `arrange`), `Tok::DotDotDot`
