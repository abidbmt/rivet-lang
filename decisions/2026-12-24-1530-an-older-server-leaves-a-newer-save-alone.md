2026-12-24  A server older than a save loads it whole or not at all; any other keeps what it can't read until the game sets it
  before:  -- a server from before `Legend` was added
           Hero.of(player)!.rank         -- .Rookie, and a minute later that was saved over "Legend"
  after:   Hero.of(player)               -- nil: they are asked to join again, unless the game hears
           on Hero.not_loaded |player, why| { ... }
  why:     Playing on with the default and `Legend` kept beside it breaks what `await Hero.save(player)` promises, and
           loses what a purchase gave. The place's version, kept in each save, tells older from newer. Where it can't
           (another place, an update taken back), the value stays until the game sets it, so the game can go on.
  undo:    easy: `rivet_read`'s `all` in `rivet_saved_start`; tests/saving's `builds` and `updates` hold what must stay true
