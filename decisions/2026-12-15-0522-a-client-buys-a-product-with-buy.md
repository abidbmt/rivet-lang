2026-12-15  A client buys a developer product with `coin_pack.buy()`, never a bare call
  before:  -- examples/beacons/shop.rivet
           on pack.Activated {
               coin_pack()
           }
  after:   on pack.Activated {
               coin_pack.buy()
           }

           -- a bare call is an error:
           shop.rivet:204:17: error: `coin_pack` is a developer product: it runs once its player pays, so a call doesn't run it
                help: `coin_pack.buy()` opens Roblox's purchase prompt on a client
  why:     plan.md's first condensing pass, question 3: a plain-looking line that does something big. `coin_pack()`
           read as running `coin_pack`, and ran nothing: it opened Roblox's purchase prompt, and the function ran
           later, on the server, only if the player paid. `.buy()` says what happens, as `show_text.all(...)` says
           whom a client remote goes to, and it is the one word a product has, so a typo is an error that names it. The
           declaration stays a `server remote fn`: a client still reaches it, with Robux paid between. Nothing else
           changes: the Luau is the same `PromptProductPurchase`, and a test still calls the function it runs.
  undo:    easy: check.rs `buy`, and the product branch of `remote_call`
