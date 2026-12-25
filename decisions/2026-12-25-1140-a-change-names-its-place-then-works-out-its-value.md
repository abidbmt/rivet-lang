2026-12-25  `x += v` names its place, works out `v`, waiting where it waits, and then reads and sets `x` in one go
  before:  purse.coins -= await price_of(id)  -- reads the coins, waits, sets them: what came in meanwhile is lost
           stock[next()] += cost()  -- works out stock and next(), reads the place, then cost()
  after:   purse.coins -= await price_of(id)  -- waits, then reads the coins and sets them
           stock[next()] += cost()  -- works out stock and next(), then cost(), then reads the place and sets it
  why:     One rule for a line that waits and one that doesn't, so nothing its value changes is lost either. The other way
           named the place after the wait, too, and then `stock[i] -= await f()` changes another place than the one the
           line began with when `i` moves meanwhile, while `stock[i] = await f()` sets the first.
  undo:    easy: `value_first` in `compiler/src/changes.rs` writes the lines apart, and `read_across` holds the error
