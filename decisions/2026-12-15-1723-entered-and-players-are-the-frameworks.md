2026-12-15  A part's `entered` and `players()` are the framework's, written in Rivet: `impl` adds methods to Roblox's classes
  before:  on pad.entered |player, stay| {    -- the compiler's own event, `rivet_entered(pad)`
               print(player.Name)
           }

           let inside = crown.players         -- the compiler's own member, `rivet_inside(crown)`
  after:   on pad.entered |player, stay| {    -- the same line, now a method of rivet/parts.rivet's
               print(player.Name)
           }

           let inside = crown.players()       -- a call: it works them out each time

           impl BasePart {
               fn players(self) -> [Player] {
                   ...
               }

               fn entered(self, heard: block(Player, Lifetime)) until life {
                   ...
               }
           }

           impl BasePart {                    -- a game's own, the same way
               fn top(self) -> Vector3 {
                   self.Position + Vector3(0, self.Size.Y / 2, 0)
               }
           }

           print(pad.top())
  why:     plan step 23: only the compiler could add to Roblox's classes. `impl BasePart { }` adds methods to
           a class and each class that is one, seen in every file of the game; each takes `self` first and is
           named in lower case, so it never meets Roblox's own, and a name the class has is an error. `on
           pad.entered |p, stay|` is a call of a method whose last value is a `block`, written as a handler,
           and it lasts until the part goes, or the `on`'s `until`. `players` becomes `players()`: a method is
           called, and the call says it works the bodies out each time; `rivet fix` writes it, and the old form
           says so. rivet/parts.rivet is part of a game that hears `.entered` or calls `.players()`, as the
           prelude is; its `var`s are each side's own, as a module's locals are in Luau, so a client hears
           `entered` too. Three things the Luau by hand had and the Rivet didn't, now the compiler's: a loop
           that takes out only the key it is on copies no map; `IsDescendantOf`, `FindFirstChild` and the
           other methods that only look change nothing; and the game's own names keep their Luau names
           before the framework's. The frame reads every part, then ends the stays and runs the comings, so
           no handler runs mid-read. Speed on real Roblox, six runs each, old and new in the same tasks, 24
           bodies: one area 86 us a frame by the old runtime, 94 us now; 100 pads 389 us, 417 us now. The rest
           is a body as a struct of named fields where the runtime kept an array. Every test passes on the
           stand-in and on Roblox, alike.
  undo:    medium: framework/parts.rivet; `Owner::Class` and `Program::class_methods` with `impl_class`,
           `class_method` and `on_method` in check.rs; `project::uses_of`'s parts; `runtime::ZONES` and
           `zone_field` back
