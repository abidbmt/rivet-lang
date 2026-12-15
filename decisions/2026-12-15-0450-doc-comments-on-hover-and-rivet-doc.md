2026-12-15  Doc comments are the `--` lines right above a declaration; the editor and `rivet doc` show them
  before:  -- What a player keeps between visits.
           saved struct Purse {
               coins: int = 0    -- spent in the shop
           }

           -- hover on `Purse`: the declaration alone; no command lists a game's names
  after:   -- the same code; hover on `Purse` shows the declaration, then
           What a player keeps between visits.

           $ rivet doc my-game
           main.rivet
               saved struct Purse
                   What a player keeps between visits.

           $ rivet doc my-game Part.Touched
           BasePart.Touched: an event giving (otherPart: BasePart)
  why:     plan step 17: hover showed a type and never a comment, and there was no `rivet doc`. Go's rule, the comment right above with no mark of its own, makes every note already written above a function its doc; `---` or `///` would make writers learn a second comment and leave the notes already in the games out. A field's note is usually at the end of its line, so that counts when nothing is above. `rivet doc` with a name looks up the game's names, Rivet's own, then Roblox's API as Rivet types it, so a coding agent can ask before it guesses.
  undo:    easy: compiler/src/doc.rs
