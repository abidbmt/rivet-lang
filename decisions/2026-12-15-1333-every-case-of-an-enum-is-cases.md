2026-12-15  Every case of an enum, in order, is `Ore.cases`, never a list written by hand
  before:  pub enum Ore {
               Stone
               Copper
               Iron
               Silver
               Gold
               Crystal

               fn all() -> [Ore] {
                   [.Stone, .Copper, .Iron, .Silver, .Gold, .Crystal]
               }
           }

           var left = roll * total(Ore.all(), |o| chance(zone, o))

           for ore in Ore.all() {
               left -= chance(zone, ore)
           }

           Text: "Journal: {count(Fish.all(), |f| caught(f))} of {Fish.all().len()}"
  after:   pub enum Ore {
               Stone
               Copper
               Iron
               Silver
               Gold
               Crystal
           }

           var left = roll * total(Ore.cases, |o| chance(zone, o))

           for ore in Ore.cases {
               left -= chance(zone, ore)
           }

           Text: "Journal: {count(Fish.cases, |f| caught(f))} of {Fish.cases.len()}"
  why:     ten enums in nine games wrote every case twice, once as cases and once in `fn all()`, and a case added to
           the first and not the second was skipped with no word: a seventh ore left out of quarry's list would never
           grow in a rock. Rivet has the list, so it gives it. A value, not a call: it is the enum's cases, as
           `Players.playing` is who plays, and Swift's `allCases` and Kotlin's `entries` are properties (Swift
           SE-0194; Kotlin KEEP 283, which replaced `values()` because a call hid that it made a new array). Named
           `cases`, Rivet's word for them, not `all`: `.all` already sends a client remote to every player, and a
           built-in `all()` would take a name a game's own function may want. Only an enum whose cases hold nothing
           has it, as in Swift. It is a new list each read, as `fn all()` gave, so changing it changes nothing else;
           `for x in Ore.cases` makes no list (a numeric `for` over the case numbers) and `Ore.cases.len()` is a
           number, so both are faster than the function was.
           The old form is an error whose fix takes the function out and writes `Ore.cases` at each call, for any
           function of the enum that gives every case in order, whatever its name; a list of every case written out
           anywhere else warns (`every_case`), its sure fix `Ore.cases`. `fn cases` in an enum is an error, and
           `for ore in Ore` says `Ore.cases`. A list of some cases, `fn buyable() -> [Weapon]`, stays as written.
           Kept apart: `for spinner in Spinner` and `for spark in Spark` walk what is in the game now, which
           changes; an enum's cases are fixed, a list games pass to `pick`, `count` and `.len()`.
           It replaces the `all()` that 2026-12-15-0519 put inside each enum: twelve lists in eleven games are gone.
           Proof: quarry with a seventh ore added to the enum alone grows it, sells it and counts it in a bag.
           Not built: `cases` in the typed modules Luau code requires (`Rivet.rules.Ore.all` went with the
           function); no Luau code in the place uses one.
  undo:    easy: `enum_cases` in check.rs, the `Each` over case numbers in luau.rs, `every_case` in lints/older.rs
