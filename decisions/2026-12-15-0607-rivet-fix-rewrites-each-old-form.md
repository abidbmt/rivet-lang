2026-12-15  `rivet fix` rewrites each form Rivet changed, from a fix the old form's error carries
  before:  -- a game written before the first condensing pass (PR 154)
           on Garden.loaded |player, garden| {
               print(garden.coins)
           }

           pub asset struct Heavy {
               @id(616168032)
               walk: Animation
           }

           $ rivet check my-game
           main.rivet:7:11: error[save]: a saved struct's handler is `on Garden.added`, as a player or tag struct's is
             help: `on Garden.added |player, garden|` runs once each player's save has loaded
           -- and each line rewritten by hand, from the help
  after:   $ rivet fix my-game
           my-game/main.rivet:7:11: Write `on Garden.added`
           my-game/main.rivet:30:22: Write `coin_pack.buy()`
           my-game/moves.rivet:1:23: Say `asset struct Heavy: Moves`
           my-game/moves.rivet:9:21: Say `struct Countdown: Iterator`
           rewrote 4 old forms in 2 files

           -- in the checker, a changed form keeps its old one as an error with the fix:
           Diagnostic::new(field.span, "a saved struct's handler is `on Garden.added`, ...")
               .old_form(Fix::Replace {
                   title: "Write `on Garden.added`",
                   span: field.span,
                   text: "added",
               })
  why:     Plan step 21, P31: each change to how Rivet looks rewrote the games by hand, and the condensing passes
           (plan.md, "Ideas first, then condensed") will change more. Read beside each other: cargo fix (cargo
           a5b31ce, src/ops/cargo_fix/mod.rs) applies only the suggestions rustc marks MachineApplicable, checks
           again up to 4 times, and backs a change out if the code stops compiling; go fix (go1.27.5, cmd/fix)
           rewrites old language and library features with analyzers that ship with Go; dart fix (dart.dev, page of
           2026-12-01) applies the analyzer's fixes and the data-driven fixes a package's authors write for its API
           changes, previewing with --dry-run and writing with --apply; gleam fix (gleam 59c41b2,
           compiler-cli/src/fix.rs) builds the project, reads its warnings, and today sets only the required Gleam
           version. Rivet takes cargo's shape: the fix lives with the error the old form gives, written by the same
           change that retires it (`Diagnostic::old_form`), so a form can't change without its rewrite, and the
           editor offers the same fix first. Only those fixes are made: a near name for a typo is a guess, which the
           editor offers and the person picks. It writes at once, as cargo fix and go fix do, and prints every rewrite
           by line; a game is in git, and the old forms were errors anyway, so there is nothing to back out to. A
           fix can change the file that declares a struct (`: Moves` goes on `asset struct Heavy`, which another
           file animates). The four forms PR 154 changed carry their fixes; every game, port and starter has none
           left. Markdown pages are not read yet: language.md's and the docs' programs are joined across blocks
           (compiler/tests/docs.rs), and their samples are rewritten by hand until a change needs more.
  undo:    easy: fix.rs, `Diagnostic::old_form`, `Fix::Is`
