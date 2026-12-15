2026-12-15  `every(n) until life { }`: a repeat that keeps its schedule, and whose stop ends that turn alone
  before:  spawn until life {
               loop {
                   await task.wait(0.25)
                   drop_coin()
               }
           }

           -- rivet.round
           while left > 0 {
               shown(left)
               await task.wait(1)
               left -= 1
           }
  after:   every(0.25) until life {
               drop_coin()
           }

           -- rivet.round
           let ends = os.clock() + seconds

           while left > 0 {
               shown(left)
               await task.wait(ends - (left - 1) - os.clock())
               left -= 1
           }

           -- Luau: task.spawn(rivet_until(coroutine.create(rivet_every(0.25, rivet_thread(..., function()
           --     drop_coin()
           -- end))), life)), where rivet_every waits to start + n * 0.25 each turn
  why:     pain 61. A `spawn` whose `loop` waits first loses up to a frame a turn: on Roblox it ran 38 of 40
           in 10 s, the 40th 591 ms late, and `count_down`, the same loop, showed its 0 83 ms late from 5
           (research/clocks.md). A stop in it ended the repeat for good, where a stop in an `on` block ends that
           block alone, so one bad turn stopped a game's coins until the server restarted. `every` waits to n,
           2n, 3n from its start, as careful Luau by hand on `task` does: it costs nothing a frame while it
           waits, where the libraries that keep a schedule (sleitnick's Timer without drift, red-blox's Clock)
           check every Heartbeat. One turn runs at a time, as by hand on `task`: a turn that waits holds up the
           next, where the Heartbeat timers ran 4 at once. The next turn is the first due after a turn ends, so
           a stall or a long turn skips what it missed, as both by hand versions do, where sleitnick's Timer
           without drift and red-blox's Clock ran 3 or 4 at once after a stall of 1 s. Each turn runs as an
           `on` block's does: a stop is shown with its Rivet lines and the next turn runs. `n` is read once
           and must be more than 0, an error when written so. A repeat
           never ends by itself, so one in a function needs `until`, as a handler on a service's event does.
           Checked on Roblox (ONLY="Rivet,by hand: task" ROBLOX=1 sh research/bench/clocks.sh, 10 servers):
           40 of 40, the 40th 16 ms late, as by hand; a block that stops every 0.1 s ran 5 times in 0.55 s
           (1 before); the count down's 0 within a frame. A `spawn` whose `loop` waits first is a warning
           whose help writes the `every`; it stays a form, since a loop that waits on something else is not a
           repeat.
  undo:    easy: runtime.rs EVERY, check.rs `passed`, luau.rs's `every` arm, lints/older.rs `repeat_by_hand`
