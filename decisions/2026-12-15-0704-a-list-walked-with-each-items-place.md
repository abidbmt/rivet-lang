2026-12-15  A list walked with each item's place: `for (i, fish) in list.enumerate()`
  before:  for i in 1..Fish.all().len() {
               price_row(Fish.all()[i], i)
           }

           for i in 1..all.len() {
               all[i].rank = i
           }
  after:   for (i, fish) in Fish.all().enumerate() {
               price_row(fish, i)
           }

           for (i, line) in all.enumerate() {
               line.rank = i
           }
  why:     `for` gave a list's items or a range's numbers, never both, so 17 loops in the games and ports walked the
           places and read `list[i]` (harbor's two called `Fish.all()` each turn, with a past-end test each). Every
           rival walks both by naming them as a pair after a call: Rust `.iter().enumerate()`, Python
           `enumerate(xs)`, Swift `.enumerated()`, Kotlin `.withIndex()`, JavaScript `.entries()`; Go and Luau write
           `i, v` bare. Anvil already takes a pair apart after `for`, `for (key, value) in m`, and a bare `for i, x`
           would be a second way to write a pair beside `(a, b)`; `for (i, x) in list`, as a map does, can't be told
           from a list of tuples. `enumerate` is the name Rust and Python give it, and its place counts from 1, as
           `list[i]` does, so `list[i]` is `x`. It is a walk, not a list, so it is only a `for`'s head (an error
           elsewhere names the form): no list of pairs is made, and the Luau is Luau's own `for i, fish in list do`.
           It walks the list as `for x in list` does, an item pushed on the way included. Screens keep a row while
           its item stays at its place (`anvil_row` takes the place). The lint `index_loop` warns on `for i in
           1..list.len()` that reads `list[i]` and writes no item, where nothing can change the list on the way.
  undo:    easy: check.rs `for_enumerate`, `TStmt::Each`'s `key` on a list (`Program::walks_list`); lints/older.rs
           `index_loop`; runtime.rs ROWS `place`
