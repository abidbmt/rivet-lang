2026-12-15  `workspace.GetServerTimeNow()` warns, naming `Moment.now()`
  before:  let started = workspace.GetServerTimeNow()     -- a number, which a moment's checks miss

           fn left(ends: number) -> number {
               ends - workspace.GetServerTimeNow()
           }
  after:   let started = Moment.now()

           fn left(ends: Moment) -> number {
               ends - Moment.now()
           }

           -- the old way warns:
           main.rivet:1:15: warning: `GetServerTimeNow()` is the clock every side shares, as a bare number
              help: write `Moment.now()`, the same clock as a moment: seconds added to one give a moment, two compare, and a screen that reads it follows the clock
  why:     plan.md's second condensing pass, question 1: one idea in two words. Game 22's `Moment.now()` is
           Roblox's `workspace:GetServerTimeNow()`, typed: a moment plus a moment is an error, a screen that
           reads it follows the clock, `rivet.time` shows it. Written as Roblox's call it was the same clock as
           a bare number, with none of that and no word, so code from Luau, or `rivet convert`, kept the
           unchecked one. It warns, as `Players.GetPlayers()` does beside `Players.playing`. No fix: the
           rewrite changes the value's type, so the lines that read it may change too. No game, port or test
           wrote it.
  undo:    easy: lints/older.rs, the `GetServerTimeNow` arm
