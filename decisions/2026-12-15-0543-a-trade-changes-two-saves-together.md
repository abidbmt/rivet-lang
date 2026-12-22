2026-12-15  `Hoard.trade(a, b, |x, y| { ... })` changes two players' saves together
  before:  let giver = Hoard.of(from) ?? return
           let taker = Hoard.of(to) ?? return
           giver.gems -= 1          -- each save written on its own, a minute apart at most:
           taker.gems += 1          -- a server that stops between them copies or loses the gem
  after:   let swapped = await Hoard.trade(from, to, |giver, taker| {
               if giver.gems < 1 {
                   return
               }

               giver.gems -= 1
               taker.gems += 1
           })
  why:     pain 65. Read beside each other: Lyra (a "pending" key, each record written with the trade's patch and
           what it held before, the key removed to commit), skilift (each key holds the trade's success and failure
           actions, a "finished" key kept forever), silo (a journal with leases any server may recover), Mailroom
           (a numbered status key with timeouts), Ledger (lock-free named ops, up to 29 keys), ProfileStore (no
           trade: change both without yielding, which a crash between the saves still breaks) and Tesmi's
           transaction (rollback in memory only). Anvil keeps its session locks, so Lyra's shape fits: a key in
           AnvilTrades is "pending", both saves are written holding the trade and the fields it changed as they
           were, then the key is "done" and removed. Lyra commits by removing the key, which a server that loads one
           save after taking its lock can't race; so here "done" and "undone" are each set only from "pending" in
           one UpdateAsync, and the loader marks "undone" first. Five writes a trade. The function runs once neither
           save is in another trade, with both as they are then, so its checks are never stale; it can't wait, and
           a trade that changes nothing was refused, so the call gives a plain bool. Before the key is written, a
           save writes the fields the trade changed as they were, so no save holds half a trade. A refused, left or
           unwritten trade puts back the fields it changed and runs what follows them. A game that never trades
           gets none of its Luau.
  undo:    medium: check.rs saved_trade, runtime.rs SAVED (trade, settle, write's hide, load's held)
