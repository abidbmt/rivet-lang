2026-12-15  A saved or tag struct renamed keeps its data store or tag with `@was(Garden)` above it; saves.lock catches one renamed without
  before:  saved struct Yard {        (was Garden: every player's save, in the data store `Garden`, left behind, with no word)
               coins: int = 40
           }
  after:   @was(Garden)
           saved struct Yard {
               coins: int = 40
           }

           saved struct Yard {        (with saves.lock holding `Garden = "Garden"`)
           main.rivet:1:14: error[save]: `Yard` is a new saved struct, and none keeps the saves `Garden` kept in an earlier build
              help: if `Yard` is `Garden` renamed, write `@was(Garden)` above it, and every player keeps their save;
                    to let them go, take `Garden` out of saves.lock

           @was(Spinner)
           tag struct Wheel: BasePart {
               speed: number = 90
           }
  why:     The same word a renamed field takes, in the same place, above what was renamed: one idea, one form.
           The saves stay in the old store rather than moving to `Yard`: Roblox updates a game's servers one at
           a time, so for a while servers on `Garden` and on `Yard` run together, and a move between two data
           stores can't be one write, so a player could save on an old server after their save moved and lose
           it. Kept in place, every server shares one store, one session lock and one save, and nothing is
           copied. A second rename keeps the same `@was`, since the store's name never changed. A tag struct
           does the same for its tag, so parts tagged in Studio stay its own.
           saves.lock is written by every build, as rivet.lock is, not only by `rivet publish` as products.lock
           is: saves are written wherever the game runs with API access, Studio's playtests included, and a
           game published from Studio never runs `rivet publish`. A store is let go by taking its line out,
           so losing saves is something written down, never a side effect of a rename. The error sits on the
           new saved struct, where a rename is fixed; with none new, at the top of main.rivet.
           Tag structs have no lock: one used only by the game loses nothing when renamed, and an error for it
           would be friction. The editor's rename writes `@was` for both, as it does for a field.
  undo:    easy: `@was` before a struct is new and nothing else changed; saves.lock is deleted by hand.
