2026-12-15  A character's moves are `asset struct Heavy: Moves`, and only such a struct gives them
  before:  -- examples/timber/assets.rivet
           pub asset struct Heavy {
               @id(616168032)
               walk: Animation

               @id(616163682)
               run: Animation

               @id(616158929)
               idle: Animation
           }

           -- examples/timber/round.rivet
           Heavy.animate(body) until carrying
  after:   pub asset struct Heavy: Moves {
               @id(616168032)
               walk: Animation

               @id(616163682)
               run: Animation

               @id(616158929)
               idle: Animation
           }

           Heavy.animate(body) until carrying
  why:     plan.md's first condensing pass, question 6: a name that secretly changes what code does. A field named
           `walk` or `idle` became a character's move only if some line called `Heavy.animate`, and the struct didn't
           say so; a field that was no move was an error at that call, far from the field. Now the struct says it
           after `:`, as a tag struct names its class and a struct its traits, every field of a `Moves` struct is
           checked at the field (an animation named as Roblox's `Animate` names a move, no sound or image), and
           `animate` on any other asset struct is an error that says to add `: Moves`. An asset struct that isn't
           `Moves` may name a field `idle` freely. Timber is the one game that gives moves, and reads as well. The
           Luau is the same.
  undo:    easy: check.rs `moves_named`, `asset_item`, `asset_call`
