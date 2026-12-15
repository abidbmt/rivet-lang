2026-12-15  A saved struct's handler is `on Garden.added`, as a player struct's and a tag struct's are
  before:  -- examples/workshop/main.rivet, a saved struct
           on Workshop.loaded |player, workshop| {
               if workshop.seen > 0 {
                   var away = os.time() - workshop.seen
                   ...
               }
           }

           -- examples/lanterns/lanterns.rivet, a player struct
           on Wisher.added |player, wisher| {
               match await region_of(player) {
                   ...
               }
           }

           -- examples/orchard/orchard.rivet, a tag struct
           on Tree.added |tree| {
               paint(tree)
           }
  after:   on Workshop.added |player, workshop| {
               if workshop.seen > 0 {
                   var away = os.time() - workshop.seen
                   ...
               }
           }

           on Wisher.added |player, wisher| {
               match await region_of(player) {
                   ...
               }
           }

           on Tree.added |tree| {
               paint(tree)
           }
  why:     plan.md's first condensing pass, question 1: one idea in two words. Each handler runs as each one is
           there, the ones already there first, and from then on `X.of(player)`, or `as? X`, gives it; each gives the
           same values in the same order. `added` is Roblox's own word for that (`PlayerAdded`, `ChildAdded`,
           `GetInstanceAddedSignal`) and was already two of the three kinds'; `loaded` fit only the saved struct. Read
           in each game that wrote `.loaded` (garden, gavel, hedge, workshop) it reads as well: the `saved struct`
           line already says the fields came from a save, and workshop's `seen` reads so. `on Garden.loaded` is an
           error that names `on Garden.added`. The Luau is the same: the runtime's signal keeps its name.
  undo:    easy: check.rs `SavedLoaded` takes `added`; board.rs `signal`
