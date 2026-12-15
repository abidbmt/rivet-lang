2026-12-15  A saved struct holds a Set, saved as the map it is in Luau; an old map to bools or list loads as one
  before:  saved struct Fighter {
               powers: [Ability: bool] = [.Dash: true]
           }

           if fighter.powers[ability] == true {
               fighter.ability = ability
           }

           fighter.powers[ability] = true
           let owned = Fighter.mine.powers[ability] == true
  after:   saved struct Fighter {
               powers: Set[Ability] = Set([.Dash])
           }

           if fighter.powers.has(ability) {
               fighter.ability = ability
           }

           fighter.powers.add(ability)
           let owned = Fighter.mine.powers.has(ability)
  why:     A set is "is it in there", in a save as anywhere, and docs/style.md said so with an exception for
           saves. A `Set[T]` is already `{[value] = true}` in Luau, so the data store keeps that table, each
           value a key as a saved map's are (an int by its digits, a case by its name), and the save a game
           writes is the JSON it wrote for the map to bools before, `{"Dash": true, "Shield": true}`: a save
           written before the change loads, and one written after loads in an older build. A set holds what a
           saved map's keys hold, ints, strings and an enum's cases, since those are what JSON can key by. On
           load a key set to `true` is in the set, a key set to `false` is not, as the map to bools meant, and a
           list's items are, so a field changed from a list of unique values keeps them rather than loading as
           its default. The other way, separate shapes with no reading of old ones, loses every saved power on
           the first load after the change. Beacons' powers and lanterns' hues are sets; cove's finds count
           each find (`[Find: int]`), so they stay a map. Checked on real Roblox: tests/roblox/run.py saving
           loads a map to bools and a list written before the change as sets, and lanterns and beacons save
           and load theirs.
  undo:    easy: check.rs `unsavable`, luau.rs `shape`, runtime.rs CODEC and MINE, data.rs
