2026-12-24  A server holds a save for as long as something stands on it, and every other server waits for it
  before:  -- a save went as its player left; a ruling waited in a store of its own until they joined
           DataStoreService.GetDataStore("Rulings")
  after:   let person = await Person.hold(user, until: body) ?? return   -- the player, or a user id
           Person.of(user)                                               -- by both too, and `save`
  why:     The other way was to pass the save on as another server asks for it, as ProfileStore does. Then a body is
           nobody's the moment its player joins elsewhere, which is how they would get away. Waiting keeps one truth, and
           the player hears why. `until:` is a value of the call, so `?? return` and `if let` can follow.
  undo:    easy: `hold` and `rivet_held` in `rivet_saved_start`; tests/saving's `bodies` and `edges` hold what must be true
