2026-12-15  A clock row keeps the fields it reads as columns when no code writes them, and `clock` floors once
  before:  -- each frame, for each row: the struct, then its fields through it
           for _12 = #_10, 1, -1 do
               local _14: {any} = _13[_12]
               local _15 = _14.name .. " " .. clock_since(_14.started, 1)

           -- where the label is made
           rivet_tick(rivet_ticks[2], _24, _25, row)

           -- framework/time.rivet: with places, a second floor and whole-number check
           return string.format("%s.%0{places}d", clock(ticks // scale), ticks % scale)
  after:   for _12 = #_10, 1, -1 do
               local _15: string = _13[_12]
               local _16: number = _14[_12]
               local _17 = _15 .. " " .. clock_since(_16, 1)

           rivet_tick(rivet_ticks[2], _26, _27, row.name, row.started)

           return string.format("%s.%0{places}d", whole_clock(ticks // scale), ticks % scale)
  why:     the brief from PR 162 (plan step 12): clocks were 1.04x the target interpreted and 1.03x native, half of the rest the whole-number check after each `math.floor` in `clock`, most of the rest each row's fields read through its table where the target keeps arrays. A struct a clock property names from around it, of which it reads only fields that no code writes (so none it follows), is kept as one column a field, read once where the row is made; a field code writes still follows its changes through the struct. `clock` with places hands its whole seconds, already whole, to `whole_clock`, so it floors and checks once: the same text and the same stops as before on 3.6 million inputs, places 0 to 3, with NaN, the infinities and 2^60. On bench/targets/clocks (off.out): 0.986x the target interpreted and 0.993x native, run by run; by instructions (callgrind) 0.975x and 0.985x, fewer than the target's.
  undo:    easy: `field_columns` in luau.rs keeps every struct whole, and `clock` calls itself again
