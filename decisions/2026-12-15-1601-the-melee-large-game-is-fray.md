2026-12-15  The melee and action large game is Fray: moves as data swept as arcs, 80 fighters as an entity struct
  before:  -- research/melee.md: how Roblox melee games do it
           hitbox = RaycastHitbox.new(sword)       -- rays from the blade, frame to frame
           track:GetMarkerReachedSignal("Hit"):Connect(function() hitbox:HitStart() end)
           local npc = ReplicatedStorage.Knight:Clone()   -- a Humanoid per bot, on the server
  after:   pub let SWORD = Moveset(
               lights: [
                   Move(name: "slash", plane: .Flat, wind: 0.3, swing: 0.18, recover: 0.3, from: 75, to: -75, reach: 6, damage: 22, stamina: 8, stagger: 0.5),
                   ...
               ],
               ...
           )

           if passes(m, before, into, seen_from(f.at, f.face, stood(target, step))) {
               land(f, target, m, now)
           }

           pub entity struct Fighter {
               side: Side
               at: Vector3
               stance: Stance = .Ready
               ...
           }
  why:     plan.md step 22, written: no licensed melee game is in the collection. The study came
           first (research/melee.md, 17 difficulties with sources, 29 features). Markers fail on
           servers (row 3) and frame-to-frame rays miss a 3-frame swing (row 5, hits.md), so a move
           is numbers both sides read: the server sweeps the angle the blade passed since its last
           step, the client draws the same numbers from the swing's Moment. Hundreds of Humanoids
           are slow (row 11), so bots are columns with no Instance on the server, sent as 9 bytes
           each, 20 times a second, `@latest`. A player's swing is judged where its targets stood
           its ping ago, at most 250 ms (rows 1 and 15). Stance is a state machine (row 8); it
           stopped three wrong moves while the game was written. On real Roblox, 80 fighting:
           0.8 ms a step. Two compiler changes came with it: a struct's field bounds are no longer
           lost to a same-named field set on an entity (ranges.rs), so the bot's facing is one
           byte, and the stand-in player has `GetNetworkPing`.
  undo:    easy: examples/fray
