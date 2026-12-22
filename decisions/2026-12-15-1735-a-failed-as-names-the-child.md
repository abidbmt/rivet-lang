2026-12-15  `(x as? T)!` of a type with children names the child it missed
  before:  let remotes = (folder as? ClientServer)!
           -- stops: main.av:4: `folder as? ClientServer` is nil
  after:   let remotes = (folder as? ClientServer)!
           -- stops: main.av:4: `folder as? ClientServer` is nil: `ClientServer.RotateHead`
           --   is an UnreliableRemoteEvent, not a RemoteEvent (ReplicatedStorage.Remotes.RotateHead)
           -- or: ... `ClientServer.Shoot` is missing from ReplicatedStorage.Remotes
  why:     Traitor!'s port stopped on a real server with the first line alone, and finding the
           one remote of another class took a second run on Roblox. The type already says what
           each child must be, so the stop says which one isn't, by its place in the type and
           in the game. The look is done again only to stop: `anvil_as_kids_sure` calls the
           same `anvil_as_kids`, so a check that passes costs what it did. A child read after
           the check (`anvil_child_sure`) already names the Instance and the child it lost;
           it doesn't look at the class again, which would cost every read.
  undo:    easy: `TExprKind::AsKidsSure` back to `AsKids` with `?? error(...)` in check.rs
