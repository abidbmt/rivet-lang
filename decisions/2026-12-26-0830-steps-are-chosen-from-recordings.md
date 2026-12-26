2026-12-26  The knight's steps are chosen from recordings as he goes, and no longer worked out
  before:  walk(feet, feet.left, feet.right, goes, points, dt, seconds)    -- where a foot lands, worked out
  after:   treads.go(place, velocity, gains, size, feet, hips, fresh, dt)  -- the recorded picture that fits best, played on
  why:     The user saw both: worked-out steps were "horrible", recorded ones "look significantly better".
           The step of `rivet.act` still says where he is; what is drawn stays within 15 cm of it.
           What it costs: 210 KB of recordings, and a sixth of a millisecond more a frame for each knight (Luau off Roblox).
           Only the knight has them. Foes keep the worked-out steps, which cost half as much and are seen from further off.
  undo:    easy: `treads` in `figure()` of examples/crypt/figure.rivet
