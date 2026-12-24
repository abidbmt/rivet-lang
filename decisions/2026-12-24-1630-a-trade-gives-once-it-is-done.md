2026-12-24  A trade takes at once and gives once it is done, and the store gets each save as it was when the trade began
  before:  let sold = await Chest.trade(seller, buyer, |from, to| {
               from.gems -= 1
               to.gems += 1             -- the buyer's at once; put back with the whole field when it failed
           })
  after:   the same lines: the seller's gem is gone at once, and the buyer's comes when `sold` is true
  why:     Tried in storms that earn and spend beside each trade: with both sides changed at once, 19 of 200 copied or
           lost a gem, since what was bought with a gem stayed when the gem went back. Taking first needs nothing taken
           back later. The writes hold the save as the trade began, so no write mixes the trade with what came after.
  undo:    medium: `noted`, `split` and `ended` in `rivet_saved_start`; `traded_and_used` in tests/saving shows why
