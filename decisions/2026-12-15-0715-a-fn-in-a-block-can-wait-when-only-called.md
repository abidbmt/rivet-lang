2026-12-15  A `fn` inside a block can wait when it is only ever called, as a file's `fn` can
  before:  client {
               fn on_leaderstats_added(leaderstats: Instance) {
                   let coins = await leaderstats.WaitForChild("Coins") as? IntValue

                   on coins!.Changed |value| {
                       print("Ding! You now have {value} coins")
                   }
               }
           }

           a function value can't wait
  after:   client {
               fn on_leaderstats_added(leaderstats: Instance) {
                   let coins = await leaderstats.WaitForChild("Coins") as? IntValue

                   on coins!.Changed |value| {
                       print("Ding! You now have {value} coins")
                   }
               }

               if let leaderstats = local_player.FindFirstChild("leaderstats") {
                   await on_leaderstats_added(leaderstats)
               }
           }
  why:     the brief "What `anvil convert` still keeps as Luau": Simple Roblox Game's ClientInit is a `local function`
           that waits, called by its name, and Luau's `local function` is how Luau writes a helper inside a script.
           A function value can't wait because whoever holds it may run it where nothing can; a `fn` only ever
           called by its name has no holder, so it is checked as a file's `fn` is: its calls are written with
           `await`, and `waits.rs` finds which wait in the same pass as the file's. One that waits and is used as
           a value is the error, "`later` can wait, so it is only called: as a value it may run where nothing can",
           with the help to call it or wait outside it.
  undo:    easy: waits.rs `Waits.locals` and the inner `fn` check, typed.rs `inner_fns`
