2026-12-15  Every error has a code, and `rivet explain <code>` prints its part of docs/errors.md
  before:  main.rivet:2:5: error: `break` needs a loop around it
  after:   main.rivet:2:5: error[flow]: `break` needs a loop around it

           $ rivet explain flow
           ## `flow`: `if`, loops, `break` and `return`

               fn pay(coins: int) {
                   break
               }
           ...
  why:     plan step 17. A code is a word, not a number (`E0308`), so it reads without the page: 36 codes, each a kind of mistake, and a page each with code that gives it, which `cargo test` compiles. The code comes from the message's words (compiler/src/codes.rs), so the checker's hundreds of messages need no change; compiler/tests/explain.rs fails on any message in the compiler's code, or error in the cases, that no code fits, and on any code without a page that shows it. Warnings have no code: they never stop anything, and each names its fix.
  undo:    easy: compiler/src/codes.rs, the `[code]` in diag.rs
