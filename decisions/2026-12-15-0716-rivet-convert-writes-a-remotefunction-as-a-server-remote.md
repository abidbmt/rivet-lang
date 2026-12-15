2026-12-15  `rivet convert` writes a RemoteFunction set up by hand as a `server remote fn`, and a module's later fields as `var`s
  before:  kept place/ServerScriptService/Modules/ShopManager.luau as Luau: shop_manager.rivet:17: `OnServerInvoke` is not a property

           -- 6 of 13 files kept as Luau
  after:   pub server remote fn process_purchase(player: Player, item_id: string) -> (bool, string) {
               let item = SHOP_ITEMS[item_id] ?? return (false, "Item not found!")
               ...
           }

           -- client_shop.rivet
           let (success, message) = await process_purchase(id)

           -- music_player.rivet
           client var current_track_index = 0
           client var sound: Sound? = nil

           -- 1 of 13 files kept as Luau
  why:     the brief "What `rivet convert` still keeps as Luau". convert/remotes.rs finds `X.OnServerInvoke = f` where
           `X` is a RemoteFunction made with `Instance.new` or found by its path, and the clients' `InvokeServer`
           on the same path; `f` becomes a `server remote fn` and each call `await f(...)`, the RemoteFunction and
           its lookups dropped, and the player and values flow into the inference as a call's would. A module
           table's field first set inside a function becomes a `var` with a starting value (`0`, `""`, `false`,
           or `nil` for the rest), with a note where Luau's started as `nil`. `if not M.x then return end`
           becomes `let x = x ?? return`; an optional struct field read in an `if` that tests it becomes
           `if let`; a property of one subclass, `coin.Shape`, is read through `(coin as? Part)!`; a number put
           into an int with `-=` is `math.floor`ed. The one file left, ClientCoinAnimator, casts a part with
           `::`, keeps its connections in a list, and tests a field that is never `nil`; each is under
           "Start now" in the state file.
  undo:    easy: convert/remotes.rs, write.rs `state_vars` and `field_narrowing`
