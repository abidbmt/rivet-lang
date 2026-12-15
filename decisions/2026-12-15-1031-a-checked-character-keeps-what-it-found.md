2026-12-15  A type with children that a `let` checks keeps the children it found, for the lines after it that read them
  before:  local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

           if body == nil then
               continue
           end

           local distance: number = vector.magnitude(rivet_child_sure(body, "HumanoidRootPart").Position - at)
  after:   local body, _1, _2 = rivet_is_Character(player.Character, false)

           if body == nil then
               continue
           end

           local distance: number = vector.magnitude(_2.Position - at)
  why:     `let body = player.Character ?? continue` finds the Humanoid and the root to check them, and each read after it found them again by name, so `players_near` looked at every body twice. Now the check is a function of the type's own, which gives what it found, and a read uses it while nothing has run since that could move a child: the lines between call nothing, set no property, wait for nothing, start no handler and make no function. From the first line that may, a read finds the child again, as before, and stops naming the line if it is gone (`tests/cases/kept-children.rivet`). The Rivet code doesn't change, and a `let` whose lines after it read no child keeps the shared check. `players_near`, one ask with 50 players on Roblox: 21.7 µs, was 38.5 before and 28.9 with its distance kept for the sort alone; the loop by hand 18.9, the rest Rivet's checks of each child's class.
  undo:    easy: luau.rs `let_checked`, `kids_check`, `quiet_stmt`, `kid_reads` and `kept`
