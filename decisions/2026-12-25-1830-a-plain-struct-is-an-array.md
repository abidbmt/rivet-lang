2026-12-25  A plain struct is an array in the Luau
  before:  local mob = {position = at, velocity = speed, health = 20}
           mob.position = mob.position + mob.velocity * dt
  after:   local mob = {at, speed, 20}
           mob[1] = mob[1] + mob[2] * dt
           -- the module's last lines: "-- Mob: position, velocity, health"
  why:     50,000 enemies, each handed to a function, on Roblox's servers: 2.0 ms a step as arrays, 3.2 as tables with names, 4.3 as an `entity struct`; in an order by chance 4.7, tables 11.9.
           Columns with a small table for each thing were slower in the depot and the frontier too: a read by name first has to find its row. An array needs no proof of where a struct goes, only of who else reads its fields (`Program::seen`): a save, a remote, Luau code, an `any`, Rivet's runtime.
           So that a `pub` struct can be one, a game's files are open to Luau only when it has Luau of its own: a script under `place/`, or `[place] luau = true`. A closed file stops the script that requires it, and says that line.
  undo:    easy: `Storage::arrays` stays empty
