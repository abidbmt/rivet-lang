2026-12-15  A test stops its server with `crash()` or `crash(after_writes: n)`
  before:  -- a crash between two saves was never tested: a test's server saves on leave, and runs on
  after:   crash(after_writes: 2)
           sell(ana, bo)
           await task.wait(5)
           expect(Purse.of(await join("Ana"))!.gems == 3)
  why:     pains 65 and 29: the one way to show a trade survives a server that stops is to stop it at each of its
           writes. Counting writes, not seconds, names the point exactly and runs the same off Roblox and on it.
           It lives in the saving runtime of a test's build, not in the stand-in, so `--roblox` runs it on a real
           server too: after the count, every save thread of that server hangs, its sessions end without saving and
           their locks stay, so a player who joins again takes the lock over after 30 s, as from a dead server. A
           game's build has none of it.
  undo:    easy: check.rs crash, runtime.rs SAVED's play lines
