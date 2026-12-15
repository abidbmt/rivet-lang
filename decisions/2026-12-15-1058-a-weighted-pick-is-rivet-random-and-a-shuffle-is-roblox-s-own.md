2026-12-15  A weighted pick is `rivet.random`'s `pick`, and a shuffle is Roblox's own, on the stand-in too
  before:  -- examples/cove/rules.rivet; gavel wrote the same, harbor its own generic one
           pub fn pick(roll: int) -> Find {
               var left = roll

               for find in Find.all() {
                   left -= find.weight()

                   if left <= 0 {
                       return find
                   }
               }

               Find.BottleCap
           }

           bury(Vector3(x, 0, z), pick(math.random(1, 100)))
           expect(pick(41) == .OldCoin)

           let dice = Random.new()
           dice.Shuffle(deck)   -- in a test: skipped, "the stand-in server has no `Random.Shuffle`"
  after:   use rivet.random.{pick}

           bury(Vector3(x, 0, z), pick(Find.all(), |find| find.weight(), math.random()) ?? .BottleCap)
           expect(pick(Find.all(), |find| find.weight(), 0.4) == .OldCoin)

           let dice = Random.new()
           dice.Shuffle(deck)   -- in a test: shuffled on the stand-in, as Roblox does
  why:     pain 58 (research/helpers.md, asks 3 and 4). Three of our games wrote a weighted pick; every
           library's was right, and harbor's, 0.23 µs a pick of 10 on Roblox, was the cheapest written in
           Rivet (libraries 0.38 to 3.99), so it moves into the framework as harbor wrote it, generic, with
           a roll between 0 and 1 that a test gives as a number. Cove's and gavel's rolls of 1 to 100 are the
           same picks as (roll - 1) / 100, so their tests check the same edges. Roblox's own `Random:Shuffle`
           is right and the cheapest shuffle (15.6 µs for 1,000 against 52.6 by hand), so it stays the
           shuffle and needs no framework function; the stand-in's `Random` now shuffles as Roblox's docs
           say (creator-docs 922ac3d, 2026-12-15: Fisher-Yates over the list part, in place, an error on a
           hole), and tests/standin/probe.luau asks both sides seven questions, on real Roblox today: the items
           kept, the rest of the table kept, nothing given back, the same seed the same order, 9
           `NextInteger` draws for 10 items, and the hole's error word for word.
  undo:    easy: framework/random.rivet and its line in compiler/src/framework.rs; the stand-in's
           `Random.Shuffle` in compiler/src/standin/server.luau
