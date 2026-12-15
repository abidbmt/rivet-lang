2026-12-15  Salient's first stage: vehicles and rounds are the server's data, hits judged at the shooter's moment, no Server Authority yet
  before:  -- a truck as Roblox physics, a hit as the server's raycast now
           local truck = workspace.Trucks.North1
           seat:GetPropertyChangedSignal("Throttle"):Connect(drive)
           local hit = workspace:Raycast(origin, direction, params)
  after:   -- a truck as data the server steps, a hit at the moment the shooter fired
           @limit(per_second: 30)
           pub server remote fn steer(player: Player, drive: Vector2) { ... }

           pub server remote fn fire(player: Player, from: Vector3, way: Vector3, fired: Moment) { ... }

           let seen = seen_at(soldier, when) ?? continue
  why:     the combined-arms study (research/large-games/combined-arms.md): many-assembly vehicles
           rubber-band on Roblox, VehicleSeat input costs 4 to 6 kbps, and a server raycast now misses
           what the shooter hit. A truck is the server's data, drawn by each client and run ahead for
           its driver; a round flies on 1/60 s steps on both sides; the server keeps each body's last
           half second and judges a shot against it as the shooter saw it, up to 0.3 s back.
           Server Authority waits for a later stage, since a run with it on saves a version of the
           owner's test place, which they allowed once.
  undo:    medium: trucks.rivet, guns.rivet and near.rivet are Salient's alone
