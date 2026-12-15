2026-12-15  `every` is the framework's, written in Rivet: a function says what it lasts until, `until life`, and takes lines after its call, a `block`
  before:  every(5) until arena {             -- the compiler's own form
               print("five seconds more")
           }

           fn patrol(stops: [string], at: fn(string), life: Lifetime) {
               spawn until life {
                   loop {
                       for stop in stops {
                           at(stop)            -- a function value: it can't wait
                           await task.wait(5)
                       }
                   }
               }
           }

           patrol(["gate", "tower"], |stop| print(stop), Lifetime(within: arena))
  after:   every(5) until arena {             -- the same line, now rivet/prelude.rivet's
               print("five seconds more")
           }

           pub fn every(seconds: number, turn: block) until life {
               if not (seconds > 0) {
                   error("`every` waits more than 0 seconds from one turn to the next, and this is {seconds}")
               }

               spawn until life {
                   ...
                   await turn()
               }
           }

           fn patrol(stops: [string], at: block(string)) until life {
               spawn until life {
                   loop {
                       for stop in stops {
                           await at(stop)      -- a block: it can wait, and a stop ends that run alone
                           await task.wait(5)
                       }
                   }
               }
           }

           patrol(["gate", "tower"]) until arena |stop| {
               print(stop)
           }

           await twice() |n| {               -- a call given a block that waits
               print(n)
           }
  why:     plan step 23: `every` was the compiler's because only it could check `until` and "can't wait".
           Rust gives a library lifetimes and closures that may do more than `Fn`; Rivet's are `until life`
           after the values, a `Lifetime` only the call's `until` fills (the Instance a method is called
           on, or one that never ends at the top level, when it has none), and `block`, lines a call is
           given that can wait. Inside a function, a call without `until` is the error it was for `every`;
           `life.end()` inside is an error, since the life is the caller's. `every(0)` stays a compile
           error, now through every function's own first lines: `if test { error(...) }` on its values is
           worked out where a call writes them out, so a game's own checks read as the compiler's. The
           prelude is read by every game without `use`, and a single file too. A stop's trace skips the
           framework's lines and names the game's. The optimizer reads a block's run as one of the
           blocks given, and a `spawn` that waits only on `task.wait` as a timer, so every game with
           `every` keeps each shared read it had (counted in all ten). The Luau of a game that used
           `every ... until arena` carries `Lifetime`'s runtime now, about 200 lines, and nothing more
           per turn. language.md, Functions and Game forms; docs/guides/lifetimes.md; docs/style.md.
  undo:    medium: framework/prelude.rivet; `FnDecl.until`, `Ty::Block`, `Passing` and `call_passing` in
           check.rs; `src/opening.rs`; the trace's `framework`; `Effects.given` and `on_the_clock`; and the
           old `TStmt::After.every`, `runtime::EVERY` and luau.rs's arm back
