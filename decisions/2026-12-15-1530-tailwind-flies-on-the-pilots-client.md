2026-12-15  Tailwind, the flight game of step 22: the pilot's client flies its aircraft at 240 steps a second; the server checks it against the airframe's limits
  before:  -- no flight game; a vehicle that moves fast is Roblox's physics on whoever owns it
  after:   -- the client, each PreSimulation:
           fly(flight, controls, wind, probe, dt)      -- fixed 1/240 s steps, at most 24 a frame
           shell.Body.CFrame = flight.at
           shell.Body.AssemblyLinearVelocity = flight.speed / METRES_PER_STUD

           -- the server, each Heartbeat:
           if observe(sortie.watch, frame, sample, wind) {
               put_back(player, pilot)
               continue
           }
  why:     pain 46, research/large-games/vehicle-simulation.md (difficulties 1 to 5, 8, 12). The model
           is Rivet's own, in SI units, tuned against each aircraft's numbers and tested off Roblox
           (envelope.rivet). Roblox's aerodynamics was left out: hard to tune, unstable on small parts,
           tuned by staff for under about 400 km/h (DevForum 2023-08-29, 2024-10-01). Server Authority
           was left out: `BindToSimulation` runs at 60 Hz at most, and it allows no client-owned
           parts, so the pilot would fly 2 or more frames behind their own input. The client owns the
           aircraft (`SetNetworkOwner`), sets its parts with collisions, mass and fluid forces off, and
           a `VectorForce` cancels gravity between steps. The server samples each aircraft, keeps a
           leaky bucket of distance and speed past what the airframe allows (30 m/s forgiven, 400 m
           owed puts it back), follows its phases with an enum that lists its moves, and judges
           landings from what it saw, never from what the client says. A client may only say it
           crashed. Speed and bytes per player wait for stage 2's own replication.
  undo:    the game's own: examples/tailwind
