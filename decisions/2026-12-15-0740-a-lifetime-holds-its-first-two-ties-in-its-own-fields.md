2026-12-15  A Lifetime holds its first two ties in its own fields, and a handler joins its event's list in place
  before:  -- `let life = Lifetime()`, `on hit until life |n| { ... }`, `hit(i)`, `life.end()`
           local life = rivet_life()

           rivet_tie(hit:Connect("`on` at main.rivet:55", function(n: number)
               heard += n
           end), life)

           rivet_fire(hit, i % 100)
           rivet_life_end(life)

           -- rivet_life made the lifetime, its `items` and `threads` and the weak table's
           -- metatable; Connect copied the handler list; rivet_life_end listed { n, item } pairs,
           -- sorted them with a new function, and Disconnect copied the list again
  after:   local life = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)

           rivet_event_on(hit, "`on` at main.rivet:55", function(n: number)
               heard += n
           end, life)

           rivet_fire(hit, i % 100)
           rivet_life_end(life)

           -- the handler goes on the end of the list as it is, and into the lifetime's `a`;
           -- rivet_life_end ends `b`, then `a`, with no list and no sort; the handler is marked,
           -- and a call skips it, until over half the list is marked and a new list holds the rest
  why:     the brief from game 21 (PR 116) and pain 59's research (PR 168): a watch, one handler connected `until life`, one call and the end, cost 0.88 µs off Roblox (2.9x the target by hand) and 2.89 on Roblox, where by hand took 0.62 and LuauSignal 0.80. A lifetime is now one table of four fields made with it, so tying never grows it; a third tie or a thread moves its ties into the numbered map, and the order stays last tied first. Since a call goes over its list up to the length it had when it began, a handler that joins can go on the end in place; one that ends is marked, so a call already going over the list still sees it whole. `Lifetime()` is written as the table itself, a call less. Off Roblox (bench/targets/events/off.out): a churn 0.638 µs interpreted, 1.52x the target, against LuauSignal's 0.578; 0.443 native, against LuauSignal's 0.562; by instructions (callgrind) 7,268 a churn, LuauSignal 7,286. On Roblox (research/bench/events.sh, 10 tasks): 0.75 µs a watch, LuauSignal 0.69, by hand 0.43; a wait and its call 1.74, by hand 1.64, LuauSignal 2.16; every question the research asks answered as before. What is left against LuauSignal interpreted is the three tables a watch makes, the handler, its node and the lifetime, where LuauSignal makes one. Tried too: the handlers' functions in a list of their own beside the nodes made a call 5% fewer instructions (2,362 against 2,491) and a churn 3% more, so not taken here; and copying the list on each end, as the target does, was slower (0.78 µs a churn against 0.66). tests/cases/lifetime-ties shows the order with one, two and three ties, a lifetime within another that ends first, and handlers coming and going between calls; the runtime before printed the same.
  undo:    easy: runtime.rs's LIFE and EVENTS as they were, `rivet_tie(hit:Connect(...), life)` in luau.rs's `on`, and `rivet_life()` for `Lifetime()`
