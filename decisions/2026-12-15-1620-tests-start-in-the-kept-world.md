2026-12-15  A test that reaches Roblox starts in the world the game keeps of its place
  before:  -- place/ServerStorage/Maps/Arena.rbxmx, built in Studio

           let arena = (ServerStorage.FindFirstChild("Maps")?.FindFirstChild("Arena")?.Clone() as? Arena)!

           test("the arena is as Studio built it") {
               expect(arena.Floor.Size == Vector3(40, 1, 40))   -- the game stopped as it started: nil
           }
  after:   -- the same game and test: the test passes, on the stand-in and with --roblox

           let arena = (ServerStorage.FindFirstChild("Maps")?.FindFirstChild("Arena")?.Clone() as? Arena)!

           test("the arena is as Studio built it") {
               expect(arena.Floor.Size == Vector3(40, 1, 40))
           }
  why:     Zombie Strike builds its dungeon from rooms made in Studio, so no test of the mission
           could run: neither the stand-in nor a Luau execution task had the place's files. Each
           test's world now holds them where the built place does (project::put_kept): on Roblox
           they come as the task's binary input beside the packages, and on the stand-in as Luau
           that makes each instance with every property a script can set. A test of a game with
           Studio files tests that game, not a world without its map. The mission's tests then
           found a remote sent a list of parts dropped every call (wire.rs counted a byte for each
           part, which goes beside the buffer), a cloned model keeping its PrimaryPart on the
           original (the stand-in's Clone), and a zombie told to wander while wandering.
  undo:    easy: TestPlan::keep, tests::PUT_KEPT, standin::kept_luau, project::input_model
