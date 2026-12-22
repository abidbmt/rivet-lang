2026-12-15  `Moment.now()` moves a microsecond on each read off Roblox, and a comparison that reads it on both sides warns
  before:  let gift: Moment? = nil

           print(Moment.now() < (gift ?? Moment.now()))

           false off Roblox every time; on Roblox false or true
  after:   let gift: Moment? = nil

           let now = Moment.now()
           print(now < (gift ?? now))

           false everywhere; the line before warns: this reads `Moment.now()` on both sides, and on Roblox two
           reads may differ or not
  why:     the brief "`Moment.now()` the same off Roblox as on it" (game 22, PR 133). Asked on the test place
           (Roblox 0.751, 2026-12-15): of 20,000 reads back to back, 3,705 moved on from the one before, by 0.95 µs
           and up, and 16,295 did not; two reads with work between always differ, and no read goes back. The brief
           named two ways and both are needed: the stand-in server, `anvil test` and tests/stand-in.luau now give
           each read a microsecond past the last (never behind the frame), as Roblox does once code runs between
           reads, which caught the moment case's `wound.last(ana)! - Moment.now() == 12`; and since two reads with
           nothing between are a coin toss on Roblox that no fixed clock can match, the lint `two_nows` warns where
           one comparison or `-` reads it on both sides. A `show` still reads the frame's moment once.
  undo:    easy: `anvil_now` in runtime.rs, `GetServerTimeNow` in standin/server.luau and tests/stand-in.luau, and
           `Linter::two_nows` in lints.rs
