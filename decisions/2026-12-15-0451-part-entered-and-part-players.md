2026-12-15  `on part.entered |player, stay|` and `part.players`
  before:  local inside = {}
           pad.Touched:Connect(function(hit)
               local player = Players:GetPlayerFromCharacter(hit.Parent)
               if player and not inside[player] then
                   inside[player] = true
                   -- start burning
               end
           end)
           pad.TouchEnded:Connect(function(hit)
               -- often wrong: TouchEnded fires as a walking leg lifts
           end)
  after:   on pad.entered |player, stay| {
               on RunService.Heartbeat until stay |dt| {
                   player.Character!.Humanoid.TakeDamage(10 * dt)
               }
           }

           let holder = crown.players
  why:     pain 47. Read beside each other: QuickZone, SimplerZone, ZonePlus, jheinem1/region, rbxts-volume3 and
           fast-rotated-region3 for zones; ShapecastHitbox, RaycastHitbox, Lunox and DTCS for hitboxes. The zone
           libraries that hold up (QuickZone, SimplerZone) all drop Touched and test where players are each frame;
           QuickZone tests one point, which misses a player standing on a pad. Rivet tests a body box (the root's width
           and depth, half a stud under the feet to the head) against the part's box, an exact separating-axis test
           with a sphere reject first, on Heartbeat, only while some `entered` is connected. `stay` is a Lifetime, so
           a burn or a sparkle ends `until stay` with no table of who is in (45). No physics is used, so tests that move
           players run alike on the stand-in and on a real server, where Luau execution runs no physics and Touched
           never fires (28). A ball or cylinder counts as its box: no game here needs more. The brief "player tests in
           a game that has a Touched handler" is answered the same way: a player's touch moves to `entered`;
           `Touched` stays a gap on the stand-in, since a stand-in Touched would disagree with Roblox's servers.
  undo:    medium: check.rs zone_field, runtime.rs ZONES
