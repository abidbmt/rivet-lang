2026-12-15  What the second condensing pass kept apart, and why, so the next pass doesn't try again
  before:  on Players.entered |player, stay|     on pad.entered |player, stay|     on Garden.added |player, garden|
           Players.playing                      pad.players
           on stay.ended                        until player                     until stay
           until arena    until life    until guard.watch    Heavy.animate(body) until log
           Patrol(stop: int) -> Listen | Chase  fn walk(to: Vector3) -> bool
           await brought                        on brought |player, nectar|      on part.Touched |hit|
           brought(player, 12)                  show_text(player, "hi")          seed_pack.buy()
           Moment.now()                         os.clock()                       time()        os.time()
           every(5) { }                         after(5) { }                     count_down(10, shown)
           Hit(part, at, normal, player)        aim.at    aim.part
           @limit(per_second: 4) server remote fn ...    @limit(per_second: 4) throw: Aim    @limit(text: 500)
           let Shot(from, to) = shot            Move(from, to) => ...
           for (i, name) in names.enumerate()   for (name, age) in ages
           value struct Tile                    struct Tile                      (int, int)
           prices: int...                       total_cost(basket...)            list[2..3]    1..10
           await Garden.trade(a, b, |x, y| { ... })    Garden.of(player)
           Model(Name: "Crate") { let lid = Part() }   if ok { let lid = Part() }
           @latest client remote fn show_wind(...)     synced var ends = Moment.now()
  after:   each the same
  why:     `entered` is one idea in both places, a player coming in, once until they go, with `stay` ending as
           they go; `Players.entered`'s `stay` ends as `until player` would, and is there so the two read
           alike. `Garden.added` runs as a save loads, which may be before the player can play, so it is not `entered`.
           `Players.playing` and `pad.players` are both who is in now, but `Players` is already the service's
           name, so its list reads `playing`; `Players.players` and `pad.playing` read worse in every game.
           A lower-case member is Rivet's and a capitalised one Roblox's (`entered`, `playing`, `ended`,
           `added`, `mine` beside `Touched`, `PlayerAdded`, `Ended`), so a reader knows where to look it up.
           `until` is "lasts while this lasts" for an Instance, a `Lifetime`, a state's place and a call's
           moves; each ends what is tied to it when it ends, and a place's case ends when the place is set.
           `->` after a case says where it goes, after a function's values what it gives back: both read
           "what comes after", a case never gives back a value, and `|` is "or", as between a `match`'s arms.
           `await brought` waits for a game's own event, as Luau's `:Wait()`; a Roblox event isn't awaited:
           no game waits for one once, and one would need what `await x as? T` has, a `nil` when its Instance
           goes, so it is left for the game that needs it.
           Calling an event runs its handlers and calling a client remote runs it on the client, each what a
           call says; a product's call ran nothing until a purchase, so it is `.buy()` (first pass).
           A `Moment` is the clock every side shares; `os.clock()` times one side (the games' cooldowns),
           `time()` is the seconds since this server or client started, `os.time()` a date a save keeps. Only
           `workspace.GetServerTimeNow()` was the same idea, and it now warns.
           `every` repeats on a schedule, `after` runs once, `count_down` ends at 0 and gives each second; each
           is its own job, and the warnings name `every` and `after` where `spawn` and `task` do them by hand.
           A `Hit` exists only when a ray meets a part; an aim always has a point, the ray's end when it meets
           nothing, so `aim.part` may be `nil` and `hit.part` never is. Their shared fields share names.
           `@limit(per_second:)` is the same cap on a remote and on a press, and `@limit(text:)` caps a value a
           client sends: each limits what a client may send.
           A struct's pattern goes by name, as a struct is made by name; a case's by place, as a case is made
           in order and its values may be unnamed. Where a name could mean either, it now must mean both
           (the entry before this one).
           A list's walk gives items, so its places are asked for, `enumerate()`; a map has no item without
           its key, so its walk gives both.
           A value struct is equal by value and a map key; a plain struct is shared and changes; a tuple is
           Luau's several values, never a table, so it has no `==` and no name. Each does what the others can't.
           `int...` takes values, `list...` gives a list's; `list[a..b]` counts as `for i in a..b` does.
           `trade` changes two saves at once, all or nothing; `of` reads one. A trade's function that leaves
           with `return` changes nothing, so it refuses, as Bazaar reads: `let give = giver.gem ?? return`.
           An Instance's block is the tree's contents, run once where it is written, so a `let` in it is seen
           after it, as one on the tree's line would be; an `if`'s block may not run, so its names end with it.
           `@latest` is a value the server changes every frame where only the newest matters, sent unreliably;
           a time every side counts to is a synced `Moment`, sent once. language.md's sample of `@latest` was a
           clock, which is now a gust of wind, and its other samples now show the form Rivet's own warnings
           name: a button, not `InputBegan`; `"{x}!"`, not `x + "!"`; a map keyed by `string`, not `Player`.
           Question 3: `pad.players`, `Players.playing` and `Moment.now()` are reads, `m[k] += 1` makes a
           missing count 0, and a set of a state's place ends what is tied `until` it, which the `until`
           says where it is written; none does more than it reads as.
           Question 4: the "can't"s of `event fn` (no `...` yet), `every` and `on` in a function (`until`),
           operators (the struct comes first), `T...` (called, not held), a value struct's fields and a state
           in a map (not checked) each follow from what the form is, or are planned and say so.
           Question 5: `trade` and `crash` are in Bazaar alone, `->` and `until x.hold` in Gallery, value
           structs and operators in Hedge, `defer` in Lobby, `event fn` in Apiary and Clocktower; traits,
           bounds, `while let`, named loops, struct patterns, `T...`, `@latest`, `@was` and `client entity
           struct` in none. Each is the one form for its job, and step 20 asked for the general ones.
           Question 6: no new name changes what code does. One old one does: a saved struct's name is its
           data store's, so renaming `saved struct Garden` starts every player fresh; that is work of its own,
           under "Start now" in the state file.
           Question 7: `rivet.time`, `rivet.hits` and `rivet.random` are the framework's. `entered`, `players`
           and `Players.entered` are events and members on Roblox's own classes, which Rivet code can't add
           (`impl` for a Roblox class is planned); `every`, `event fn`, `Moment`, `trade`, `->` and
           `enumerate()` are the compiler's because it checks them (`until`, types both ways, a moment's
           arithmetic, a trade's function can't wait, moves) or makes them faster (a handler gets a thread
           only when it waits, a screen keeps each row walked with its place while its item stays).
  undo:    nothing to undo
