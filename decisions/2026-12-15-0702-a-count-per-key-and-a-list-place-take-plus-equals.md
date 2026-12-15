2026-12-15  A count kept per key is `counts[k] += 1`, a missing entry 0; a list's place takes `+=` too
  before:  miner.bag[rock.ore] = (miner.bag[rock.ore] ?? 0) + 1

           laps[2] = laps[2] + 1               -- `laps[2] += 1` was "planned, not built yet"
  after:   miner.bag[rock.ore] += 1

           laps[2] += 1

           -- Luau Rivet writes
           miner.bag[rock.ore] = (miner.bag[rock.ore] or 0) + 1
           if laps[2] == nil then rivet_past_end(laps, 2) end
           laps[2] += 1
  why:     the games kept seven counts per key by hand, each naming the map and key twice (quarry, gavel,
           garden twice, harbor, cove, and Vesteria's port). Weighed on that code: Swift's
           `counts[k, default: 0] += 1` says the start but takes `[k, x]`, the spot a grid's `grid[x, y]` will
           want; Rust's `*counts.entry(k).or_insert(0) += 1` is three ideas for one; a map with a default
           changes what every read of it gives, saves included; a method, `counts.add(k, 1)`, is a second
           word for `+=` and `add` already puts a value in a set. `+=` and `-=` starting a missing entry at 0
           is Go's `counts[k]++` and Python's `Counter`, one line, and reads as the count it is. Only those
           two, and only on maps of ints or numbers: `*=` and the rest have no number a missing entry could
           start from, so they are an error whose help writes `m[k] = (m[k] ?? 1) * 2`; where a missing entry
           is a mistake, `m[k] = m[k]! + 1` still stops (research/real-code.md's `in_degree`). A list's
           place had no `+=` only because it wasn't built: it works out the list and index once, tests the
           place once and is Luau's own `list[i] += x`, which Luau reads before `x` as Rivet does
           (Compiler.cpp compileStatCompoundAssign, Luau 0.750); when `x` calls something, the list and
           index are held first and the place tested again before it is set. The `compound` warning names
           both, with a quick fix: `list[i] = list[i] + 1` and `m[k] = (m[k] ?? 0) + 1`.
  undo:    easy: check.rs `assign` and luau.rs `assign_index_compound`; the old lines still check, with a
           warning
