2026-12-15  The games find with `find` and `contains`
  before:  fn jar_of(name: string) -> Glow? {
               for row in board {
                   if row.name == name {
                       return row.jar
                   }
               }

               nil
           }
  after:   fn jar_of(name: string) -> Glow? {
               board.find(|row| row.name == name)?.jar
           }
  why:     the 19 loops the rewrite left for step 20. 16 are `find` or `contains` now, in apiary, cinder (whose own
           `fn has` is gone), fireflies, orchard, regatta and timber; cinder's names are a `map`, hedge's ways a
           `filter`. Three stay loops: they walk a tag struct (`for beacon in Beacon`), which is no list. Every
           game's tests report the same as before.
  undo:    easy: each game's diff
