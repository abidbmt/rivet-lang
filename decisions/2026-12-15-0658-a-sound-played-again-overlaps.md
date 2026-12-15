2026-12-15  A sound played again while it plays is heard twice: `Axe.of(axe).swish.Play()` overlaps
  before:  let copy = Axe.of(axe).swish.Clone()!
           copy.Parent = axe
           copy.Play()

           after(0.65) {
               copy.Destroy()
           }
  after:   Axe.of(axe).swish.Play()
  why:     pain 48 (research/moves.md, PR 168): one `Sound` is one voice, and Roblox's `Play` starts it
           over, so a swish every 0.3 s of a 0.65 s sound cut the last one off; a swing, steps or shots
           want two at once. By hand, Nevermore's `SoundUtils` and Echo copy the `Sound` each play (20.7,
           23.9 and 35.3 µs on Roblox). Rivet copies only when the sound still plays: the copy is the
           sound as it is now (a speed the game set stays), put beside it, and destroyed on its `Ended`,
           which follows a speed changed mid-way where a timer of its length would not. A play after the
           last has ended is Roblox's `Play`, as before. `Axe.of(axe).swish` is still the first voice;
           `Stop()` ends the copies too. A looped sound starts over, since two loops never end. Echo's
           pool of voices made at the start was the other way: cheaper per play once made, but its
           voices stay in the Instance for good and its size is a guess (Echo made 1,024 on a task's
           server). A `Sound` the game makes itself is Roblox's, one voice.
  undo:    easy: `runtime::VOICES` and the `voices` branch of `TExprKind::Method` in luau.rs
