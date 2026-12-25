2026-12-25  Things by the thousand are a plain struct in a list, and `entity struct` is gone
  before:  entity struct Spark { age: number = 0 }
           Spark.add()
           for spark in Spark { if done(spark) { Spark.remove(spark) } }
  after:   struct Spark { age: number = 0 }
           let sparks: [Spark] = []
           sparks.push(Spark())
           sparks.retain(|spark| not done(spark))
  why:     The owner chose it, with the prices beside it. On Roblox's servers, ms a step: 50,000 enemies handed to a function 2.0 plain and 4.3 as entities, a whole game's step (the frontier) 4.7 and 5.8, but 2.3 and 1.1 in one loop that does it all.
           One form for one job: a struct needs no choice made for speed before the game is known, and 3,400 lines of the compiler went.
           What it costs: nothing says by itself that a struct was taken out of its list, so one that others keep has a `gone` field; and the swarm of bench/targets is behind its target again.
  undo:    hard: the compiler's part is in the history before this date
