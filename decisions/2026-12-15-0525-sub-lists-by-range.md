2026-12-15  A sub-list by range: `list[a..b]`, past either end a stop
  before:  if feed.len() > 5 {
               let last: [Line] = []

               for i in (feed.len() - 4)..feed.len() {
                   last.push(feed[i])
               }

               feed = last
           }
  after:   if feed.len() > 5 {
               feed = feed[feed.len() - 4..feed.len()]
           }
  why:     rank 8 of the language's ranking (L15): two games copy part of a list by hand (beacons' kill feed,
           regatta's `without_last`). `a..b` already counts both ends in `for`, so `list[a..b]` is the items
           `for i in a..b` would read: a range that counts nothing gives an empty list, and a place past either
           end stops as `list[i]` does, naming the line. Python and JavaScript cut a range short at the end
           instead; that turns a wrong bound into a shorter list nobody notices, where a stop names the line
           (the sheet: a stop beats a wrong result), and `list[1..math.min(5, list.len())]` says "five or fewer"
           where it is meant. Rust, Go, Zig and Swift stop. It is a new list of the same items, as `copy()` is,
           so it can't be set. The Luau is `table.move` into `table.create(b - a + 1)` behind one bounds test.
  undo:    easy: `Builtin::SubList` (check.rs, the `Index` arm), `runtime::SUB_LIST`
