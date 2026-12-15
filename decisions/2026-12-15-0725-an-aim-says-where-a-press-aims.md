2026-12-15  An `Aim` says where a press aims: the mouse, the middle of the screen on a gamepad, the tap on touch
  before:  client input struct Placing {            -- examples/wave-defense/main.rivet
               @keys(.MouseLeftButton, .ButtonR2, touch: "Turret")
               turret: bool

               @keys(.R, .ButtonL2, touch: "Wall")
               wall: bool
           }

           client {
               let mouse = me.GetMouse() ?? return

               on Placing.turret.Pressed {
                   build(.Turret, mouse.Hit.Position)   -- a gamepad: where a mouse last was
               }
           }
  after:   client input struct Placing {
               @keys(.MouseLeftButton, .ButtonR2, touch: "Turret")
               turret: Aim

               @keys(.R, .ButtonL2, touch: "Wall")
               wall: Aim
           }

           client {
               on Placing.turret.Pressed |aim| {
                   build(.Turret, aim.at)
               }
           }

           -- the server can hear it too, with the player first
           input struct Throwing {
               @keys(.MouseLeftButton, .ButtonR2)
               throw: Aim
           }

           on Throwing.throw.Pressed |player, aim| {
               print("{player.Name} throws at {aim.at.X}, {aim.at.Z}")
           }

           -- a test says where
           press(ana, .MouseLeftButton, at: Vector3(0, 0, 20))
           press(ana, .ButtonR2, at: crate)

           let mouse = me.GetMouse() ?? return
           print(mouse.Hit.Position)
           warning: a mouse's `Hit` is where a mouse last was: on a gamepad there is none, and on touch it is the last tap
  why:     eight games aimed with `mouse.Hit` or `mouse.Target` after a press, which on a gamepad is where a mouse that isn't there last was and on touch the last tap, so a touch button aimed where the finger was before it (research/aim.md). No library in the collection gives a gamepad a point in the world or picks the ray by device; all cast 1,000 studs from the camera, as `Mouse.Hit` does. So an `Aim` is a field type of an input struct, a button whose `Pressed` gives a built-in `Aim { at: Vector3, part: BasePart? }`: a ray 1,000 studs from the camera past the player's own character, through the mouse while `PreferredInput` is `KeyboardAndMouse`, through the middle of the screen otherwise, where a small dot shows on a gamepad, and on touch through the tap itself: `TouchTapInWorld`, which a tap on a button doesn't fire, presses the `Aim` through a Scriptable `InputBinding`, so `Enabled` and the rest of Roblox's input actions still hold. A field type over an attribute (`@aim`) because the press's value changes: `Pressed` gives the aim, and code reads `aim.at` the same way on every device. One `Aim` needs no touch button, since the tap is the press, and one would pick nothing, so it is an error; two or more each need one, which picks the one a tap presses. An `Aim` the server hears sends the point and the part with the press, and the server drops one that isn't a finite Vector3 and a BasePart or nil; the code for it is written only into a game that has one. The games keep their `client input struct` and remote, because each remote has its `@limit` and the Error Report names a remote's call and its values; style.md says the server-heard form is the one to write when neither is needed. On real Roblox: the aim case's two tests pass with `--roblox`; research/bench/aim-probe.py runs the client code on a server, where a Scriptable binding's press reaches the game once with the tap's point and part; harbor's and garden's checks pass with the new client code in them, keep's, beacons' and quarry's too (tests/roblox/run.py). A phone and a gamepad wait for the owner's next play.
  undo:    easy: check.rs `aim_struct`, `aims_of`, `action`, `play_input`; typed.rs `ActionKind::Aim`; luau.rs `inputs`; runtime.rs INPUT_AIM, HEARD_AIM, `rivet_play_aim`; lints/older.rs MouseAim; the eight games' `Aim` fields back to `bool` with `mouse.Hit.Position`
