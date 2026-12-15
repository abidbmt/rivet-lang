2026-12-15  `trade` stays the compiler's: it is a part of saving, which a save's write and load carry
  before:  let swapped = await Hoard.trade(from, player, |giver, taker| {   -- Bazaar's swap, the compiler's form
               add(giver, give, -1)
               add(taker, give, 1)
           })
  after:   let swapped = await Hoard.trade(from, player, |giver, taker| {   -- the same line, still the compiler's
               add(giver, give, -1)
               add(taker, give, 1)
           })

           impl Hoard {                                 -- what a framework `trade` would be: no form makes a
               fn trade(a: Player, b: Player, change: fn(Hoard, Hoard)) -> bool {   -- method of every saved struct
                   ...                                  -- each save's session: live, leaving, in a trade
                   ...                                  -- its fields as the save holds them, to put back
               }
           }
  why:     plan step 23 says `trade` was the compiler's because only it could check "can't wait". That
           reason is gone: a function value `|x, y| ...` can't wait (2026-12-15-1600), so `change:
           fn(Hoard, Hoard)` says it, as the checker already types it. What keeps `trade` is that most of
           it is saving's own steps, not trade's: the write that leaves out a trade not yet marked in
           `RivetTrades`, the load that marks a pending one undone and reads the save as it was before it,
           and the lock checked inside the same `UpdateAsync`. Written in Rivet, `trade` needs saving's
           sessions and its write and load as Rivet too, which is moving saving into the framework, a step
           the plan doesn't take. The games' code reads the same either way: Bazaar's swap above, and
           Vesteria's trading, which its port writes on the same line (research/large-games/vesteria.md,
           pains 21 and 65). So of step 23's four, `every`, `entered`, `players` and `Players.entered` are
           the framework's, and `trade` stays with saving.
  undo:    easy: this changes nothing; moving it means saving's runtime written in Rivet first
