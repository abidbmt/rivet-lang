2026-12-15  What the first condensing pass kept apart, and why, so the next pass doesn't try again
  before:  Garden.of(player)        Ready.of(player)       Net.of(player).swing       Axe.of(body).chop
           Spinner.add(part)        Spark.add(at: spot)    seen.add("cave")
           names.contains("Bo")     seen.has("cave")       Spark.has(spark)
           names.push("Bo")         seen.add("Bo")
           list.remove(1)           map.remove("Ana")      seen.remove("cave")
           list.retain(|x| ...)     list.filter(|x| ...)
           type Pair[T] = (T, T)    type Chest = Model { Open: Animation }
           type Chest = Model {}    tag struct Lamp: BasePart {}
           x is Model               x as? Model
           x!                       x ?? error("no x")
           expect(ok)               assert(ok)
           try f()                  catch f()
           synced var clock = 0     @latest client remote fn show_clock(seconds: int)
           Net.swing.GetState()     Garden.mine
           saved struct Garden      player struct Ready
           saved, player, tag, entity, input and asset structs    struct Ware: Priced
           loop { }                 while ok { }
  after:   each the same
  why:     `X.of(owner)` is always the X that belongs to this owner: a player's is made as they join, so it may be
           `nil`, and an asset struct's the first time it is read, so it never is, and the type says which.
           `X.add` is always "put one into X", after which `for x in X` visits it and `X.remove(x)` takes it out: a
           tag struct is given the Instance it tags, an entity is nothing but its fields.
           `has` asks about a key, which a set's value and an entity's handle are; a list's key is its place
           (`list.remove(i)`), so `list.has(3)` would read as a place, and `contains` asks about a value among the items.
           `push` says where, last, which a reader of a list needs; a set has no last.
           `remove` takes what the collection is keyed by: a list's place, a map's key, a set's value, as Luau's
           `table.remove(t, i)` does.
           `retain` changes the list, `filter` makes a new one, and games do both.
           `type` names the type on its right in both; `Model { ... }` is a type of its own, a Model holding those children.
           A children type is what an Instance holds, a tag struct what it is tagged and its attributes; only `as?` is shared.
           `is` asks, as a bool; `as?` gives the value.
           `!` stops naming the expression; `?? error(...)` stops with the game's own words.
           `expect` fails a test and goes on to report; `assert` stops the game's line.
           `try` passes an error up; `catch` gives it here, as a value.
           A `synced var` is state screens follow, sent reliably when it changes; an `@latest` remote runs code on
           arrival, sent unreliably, for a value that changes every frame. No game uses `@latest` now; it stays for one.
           `Net.swing` is Roblox's own InputAction, so its state is Roblox's `GetState()`, as `Pressed` is its event;
           `.mine` is Anvil's copy of a server's struct.
           A saved struct isn't there until its save loads; a player struct is there as the player joins. One struct
           with saved fields could be read before its save loaded.
           Each kind of struct keeps its fields somewhere else (a save, a map per player, an Instance's attributes, a
           column each, Roblox's input actions, asset ids), which a trait, a name for methods, can't say; so the kinds
           stay words before `struct`, and `:` after one says what a struct is (a class, traits, `Iterator`, `Moves`).
           `loop` runs until a `break`, and no game writes `while true`.
           Question 4: the "can't"s of a player struct, an entity, a product and a `defer` each follow from what it is
           (one per player, a handle, a purchase given once, cleanup that must finish), and each is an error at its line.
           Question 5: `@latest`, `while let`, `Set`, `client entity struct` and traits are in no game, and
           `entity struct`, `@product`, `defer` and moves in one; each is the one form for its job.
           Question 7: what the compiler holds either catches a mistake (types, sides, `until`, moves) or makes code
           faster (a list's `find` written in place, an entity's columns); `tell`, `count_down` and `clock` are
           already the framework's.
  undo:    nothing to undo
