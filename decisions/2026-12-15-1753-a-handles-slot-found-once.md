2026-12-15  A handle a loop over a list names, or a `let` names, has its slot found once, while nothing can remove one
  before:  for unit in m.buckets[b] {          -- the Rivet stays as it is
               if unit.hp <= 0 {
                   continue
               }

               for other in m.buckets[n] {
                   let dx = unit.x - other.x
                   ...
               }
           }

           -- Luau at -O1: every read through the handle
           for _, unit in m_buckets__[b] do
               if Unit_hp[rivet_slot(Unit, unit)] <= 0 then
                   continue
               end

               for _, other in m_buckets__[n] do
                   local dx = Unit_x[rivet_slot(Unit, unit)] - Unit_x[rivet_slot(Unit, other)]
                   ...
  after:   -- Luau at -O1: the slot found where the handle is named, `nil` if it was removed
           for _, unit in m_buckets__[b] do
               local unit_slot = unit % 16777216

               if Unit[5][unit_slot] ~= unit then
                   unit_slot = nil
               end

               if Unit_hp[unit_slot or rivet_slot(Unit, unit)] <= 0 then    -- the first read checks
                   continue
               end

               for _, other in m_buckets__[n] do
                   local other_slot = other % 16777216

                   if Unit[5][other_slot] ~= other then
                       other_slot = nil
                   end

                   local dx = Unit_x[unit_slot] - Unit_x[other_slot or rivet_slot(Unit, other)]
                   ...

           -- a `let` of one just added needs no check
           local unit = rivet_add_Unit(id, 0, 1)
           local unit_slot = unit % 16777216
           Unit_x[unit_slot] = id * 2
  why:     hard limits 2 and 3, Frontier's step of 1,600 units at war. A handle taken from a list, `for unit in
           m.buckets[b]`, or named by a `let`, `let target = m.unit(id) ?? return`, read every field through
           `rivet_slot`, a call each, about eight a pair in pushing apart; `for unit in Unit` and a function's
           entity parameters already found theirs once. Now such a name gets its slot the same way, wherever
           what follows reads it twice, or in a loop, or passes it on, and `entities.rs` (`fresh_reads_after`)
           keeps the reads that nothing since can have removed one before, by `effects.rs`, which follows
           every function called and every handler Roblox may run inside a call; a read after a call that may
           remove, an `await`, or inside a function value or handler still goes through the handle. The first
           read on each way through checks the slot, so a handle removed before still stops at the line that
           reads it, as at -O0 (hard limit 1, `tests/cases/entity-handles`: a unit killed by a call two
           functions down stops its next turn at the `let` that reads it, after the turn's first line ran). A
           `let` at the top level is left as it was, since it runs once. Slot names are free again where their
           handle's name ends, so `f_slot____` became `f_slot` in Fray's Luau. Frontier's step, off Roblox in
           this container, three runs each in turns, middle run: before 20.8 ms native and 32.0 interpreted;
           now 4.05 and 10.5; the same Luau with every check taken out, `Unit_x[unit % 16777216]`, 3.69 and
           11.3. Within a server frame (16.7 ms) with room to spare. Frontier's 21 tests, Fray's 22 and
           Starfall's 10 pass; every case prints the same at both levels.
  undo:    easy: luau.rs `handle_slot`, `drop_handle`; entities.rs `fresh_reads_after`, `read_in_loop`
