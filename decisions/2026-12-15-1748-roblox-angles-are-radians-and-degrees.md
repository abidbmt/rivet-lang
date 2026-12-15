2026-12-15  Roblox's angles are two kinds Rivet has, `Radians` and `Degrees`; `math.rad` and `math.deg` turn one into the other
  before:  pub type Degrees: number

           pub fn radians(turn: Degrees) -> number {
               math.rad(turn)
           }

           let turn = radians(gondola_turn(n, seconds))
           CFrame.Angles(0, 0, radians(needle(seconds) - UP))
           CFrame.Angles(0, needle(seconds), 0)          -- degrees as radians: no word
           hinge.TargetAngle = math.rad(30)              -- radians as degrees: no word
  after:   let turn = math.rad(gondola_turn(n, seconds))
           CFrame.Angles(0, 0, math.rad(needle(seconds) - UP))

           CFrame.Angles(0, needle(seconds), 0)
           -- error[kinds]: expected Radians, and this is Degrees: one would pass for the other
           --    help: `math.rad(needle(seconds))` turns degrees into radians

           hinge.TargetAngle = math.rad(30)
           -- error[kinds]: expected Degrees, and this is Radians: one would pass for the other
           --    help: this takes degrees: give them as they are, `30`
  why:     pain 66's open part. Roblox keeps angles in both units: CFrame's constructors, `math.sin`,
           `cos`, `tan` and a Motor take radians and `ToOrientation`, `atan2` and `Vector3.Angle` give
           them; hinges, cylinders, ball sockets, rods, lights, a camera's field of view, a frame's and a
           gradient's `Rotation` are degrees. A `Radians` kind alone, as the brief had it, would let
           `math.rad(30)` into a hinge's `TargetAngle` with no word, so both are kinds, each on the 72
           members Roblox's docs give a unit for (tools/roblox-api.py's ANGLES, quoting each), and the
           ten the docs leave unsaid checked on a server of 0.751 (compiler/roblox/angles.luau: a value
           of 1000 reads back 180 or 360, and a hinge turned 90 degrees reads 90). A plain number fits
           either and beside one takes its kind, `turn + 0.5`, since Luau's math gives radians as plain
           numbers (`math.pi`) and every game passes plain angles (lobby, arena, gavel, cinder, fray,
           clocktower); a strict kind would break them all for no caught mistake. Kinds of the same
           mechanism as the ids' (`BUILT_IN_KINDS`, whose ids are strict: a plain int is no id). `as`
           between the two is an error naming `math.rad` or `math.deg`. Fairground and Fray drop their
           own `type Degrees`, now an error with help, and Fray's facing is `Radians`.
  undo:    easy: the two rows in BUILT_IN_KINDS and ANGLES, and three lines of the two games
