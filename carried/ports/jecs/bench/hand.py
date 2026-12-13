"""Writes hand.luau, the pool-key port's hand form: the compiler's Luau of ../query.rivet with each check a careful
writer proves never fires taken out, every other check kept word for word. The same six as the shared-mut port's
hand form (shared-mut/hand.luau, written by hand on 2026-12-13), and a seventh that pool-key's meaning adds:

  1. the `type(entity)` guard around `entity % ENTITY_MASK` written in place, where `entity` is an `int`
  2. `ids[k]` read inside the branch that knows the count of ids (a copy of the query's ids, never changed)
  3. `lastArchetype + 1`, bounded by the test against the list's length below it
  4. `compatible[lastArchetype]` read after that test (a copy of the keys, never changed)
  5. `i - 1` after `i > 0`
  6. `archetype.entities[row]` read at a place from 1 to the list's length, in a list changed only by `add`
     and `swapRemove`
  7. `pool[key]`'s test that the key's record is still in its pool: nothing in the file removes from a pool

    RIVET_LUAU=… python3 tests/ports/jecs/bench/hand.py      # needs the compiler built
"""
import re, subprocess, sys
from pathlib import Path

here = Path(__file__).resolve().parent
root = here.parents[3]
text = subprocess.run([str(root / "compiler/target/release/rivet"), "build", str(here.parent / "query.rivet")],
                      capture_output=True, text=True, check=True).stdout
first, _, rest = text.partition("\n")
counts = {}


def sub(n, pattern, repl, s):
    out, k = re.subn(pattern, repl, s)
    counts[n] = k
    return out


rest = sub(1, r'if type\(entity\) == "number" then (_v\d+) = entity % ENTITY_MASK else \1 = entityId\(entity\) end',
           r'\1 = entity % ENTITY_MASK', rest)
rest = sub(2, r'(local (_v\d+) = ids\[(\d)\]); if \2 == nil then _rivet_past_end\(ids, \3, "ids\[\3\]", "[^"]*"\) end',
           r'\1', rest)
rest = sub(3, r'do local (_v\d+) = lastArchetype \+ 1; if \1 > 4503599627370496 or \1 < -4503599627370496 then '
              r'_rivet_int_stop\(\1, "lastArchetype \+ 1", "[^"]*"\) end; lastArchetype = \1 end', 'lastArchetype += 1', rest)
rest = sub(4, r'(local (_v\d+) = compatible\[lastArchetype\]); if \2 == nil then _rivet_past_end\([^)]*\) end', r'\1', rest)
rest = sub(5, r'do local (_v\d+) = i - 1; if \1 > 4503599627370496 or \1 < -4503599627370496 then '
              r'_rivet_int_stop\(\1, "i - 1", "[^"]*"\) end; i = \1 end', 'i -= 1', rest)
rest = sub(6, r'(local (_v\d+) = (_v\d+)\[row\]); if \2 == nil then _rivet_past_end\(\3, row, "archetype\.entities\[row\]", "[^"]*"\) end',
           r'\1', rest)
rest = sub(7, r'; if (\S+)\._pool ~= (\S+) then _rivet_pool_gone\("[^"]*", "[^"]*"\) end', '', rest)
for n in range(1, 8):
    if counts[n] == 0:
        sys.exit(f"edit {n} found nothing to take out: the compiler's Luau has changed, read it again")
head = ("-- The jecs port's hand form in pool-key's meaning (tests/ports/jecs/bench/): written by hand.py from the compiler's\n"
        "-- Luau of query.rivet, each check a careful writer proves never fires taken out; the others are kept word for word.\n")
(here / "hand.luau").write_text(first + "\n" + head + rest)
print("taken out:", ", ".join(f"{n}: {k}" for n, k in counts.items()))
