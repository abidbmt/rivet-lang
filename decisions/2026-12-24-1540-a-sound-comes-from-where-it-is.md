2026-12-24  `rivet.sound` gives each ear what a head gives it, and works out walls itself
  before:  play("gun", 4, at, volume: 1, speed: 0.55, near: 12, carries: 1200)
           play("echo", 1, at, volume: 0.6, speed: 0.6, near: 40, carries: 1500)
  after:   play_shot(CANNON, at * METRE, way, by: number)
  why:     Recorded on real Roblox, a listener who had only the recordings pointed at 40 of 40 shots with this head,
           at 23 with Roblox's. Its far ear is silent from 45 degrees on, and its simulated walls moved a sound from 50
           degrees to 6. What was recorded is a table, `Recording`; a call with all of it in each line read worse.
  undo:    `head_of` and `walls_between` in framework/sound.rivet, once Roblox does both; no game's line changes
