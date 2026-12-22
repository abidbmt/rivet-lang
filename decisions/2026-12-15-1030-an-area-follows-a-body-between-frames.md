2026-12-15  An area follows a body between two frames: a body that went through it comes in and goes out, one put past it by code does not
  before:  on finish.entered |player, stay| {
               finished(player)
           }

           -- a fall at 120 studs a second through a line a stud thick: never ran,
           -- the body above the line at one frame and under it at the next
  after:   on finish.entered |player, stay| {
               finished(player)
           }

           -- the same fall: runs once, and `stay` ends in that frame
           -- body.PivotTo(CFrame(10, 3, 0)) past the line: never runs, as before
  why:     every area version in the collection, Anvil's included, missed a body that crossed an area between two frames (research/hits.md), so a fall through a finish line, a dash through lava or a car through a checkpoint never counted. Now a body that went farther since the last frame than half its thinnest side (half a stud for a character, 30 studs a second) is tested along the way it went too: its box moved in a line from where it was, by the separating axes of a box and a moved box (the box's 15 and six more, for the move), only after the plain test of where it is missed. `entered` runs and `stay` ends at once, so lava's burn tied to the stay never burns. Only a move the root's speed explains is followed: no farther than its speed, the greater of now and its last move, takes it over the time since it last moved, with half again to spare. A body put somewhere by code moves without that speed (on Roblox an anchored part keeps the speed a game gives it and a move by code leaves it, `tests/standin/probe.roblox`), so a teleport across the map pays no coin on the line and touches no lava, and every test that moves players with `PivotTo` runs as before. A body whose moves come in bursts, as a far player's may, is followed over the whole time since it last moved. On Roblox (`research/bench/hits.sh zones`): the dash comes in and goes out in the frame it crosses, the same move by code never comes in, every other check is as it was.
  undo:    easy: runtime.rs ZONES, `anvil_sweeps` and the moves kept in `anvil_zone_step`; the stand-in's `AssemblyLinearVelocity`
