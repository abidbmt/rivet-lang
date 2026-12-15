2026-12-15  Game 27 is Fairground, a fair whose coins, tickets, degrees and studs are kinds of their own, for pain 66
  before:  -- the highest open pain a game can answer: 66 (rank 52 overall, 49 in games)
           local coins = 12
           local tickets = 0
           tickets += SWING_COST          -- coins added to tickets, nothing said
           CFrame.Angles(0, turn, 0)      -- degrees where radians go, nothing said
  after:   pub type Coins: int
           pub type Tickets: int

           purse.tickets += won           -- Tickets
           purse.tickets += SWING         -- error[kinds]: `+` on Tickets and Coins
  why:     Every open pain above 66 is answered (16, 9 and 11 by PR 112 and Regatta), held by a step
           (64, Actors: an Open Cloud Luau task runs no Script or Actor, platform/sweep/luau-runtime.md),
           or a tool another thread has. 66 was answered only for times, by Clocktower's `Moment`. A
           fair is the kind of game with many counts side by side: coins swept up, coins paid for a
           swing, tickets won, tickets paid for a prize, a dial in degrees and a puck's height in studs.
           Roblox's own ids (place and universe ids, angles in radians) wait for a brief of their own.
  undo:    easy: examples/fairground
