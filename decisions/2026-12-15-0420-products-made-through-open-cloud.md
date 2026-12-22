2026-12-15  A developer product is named and priced in code, and Anvil makes it on Roblox
  before:  -- made by hand on Creator Hub, Monetization, Developer Products; its id copied in

               @product(3485522871)
               pub server remote fn coin_pack(player: Player, fighter: Fighter) {
                   fighter.coins += PACK_COINS
               }
  after:   @product("250 coins", robux: 25)
           pub server remote fn coin_pack(player: Player, fighter: Fighter) {
               fighter.coins += PACK_COINS
           }

           $ anvil products examples/beacons 91749230632284
           made "250 coins" for 25 Robux: product 3746135600

           # products.lock
           game = 10787179085

           [products]
           "250 coins" = 3746135600
  why:     plan step 7's purchase needed a product made by hand, and beacons sold a stand-in id that was no product of
           any game. Open Cloud's Developer products v2 (Beta: List, Create, Update; openapi.json in Roblox/creator-docs,
           read 2026-12-15) makes one from outside Studio, now that the key has Developer Products read and write. The
           code says what players see, the name and the price, and `description:` when there is one; a number is an
           error that says so. The id is what Roblox picks, per game, so it lives beside the code, not in it: products.lock,
           one game at a time, read by every build, as assets.lock keeps the ids of uploaded files (written the same
           day by the Studio thread; anvil.lock stays the packages' own). `anvil products <game> <place>` makes each product in the place's game, or changes the one there to
           match the code, and `anvil publish` does it first, so a game is never published selling an id its game lacks.
           A product is found by the id products.lock holds for that game, else by name, so one made by hand is taken up,
           not made twice; names are one a game, an error otherwise, since the lock keys by name and players tell them
           apart by it. One the code stops declaring is taken off sale, never deleted (Open Cloud can't), and nothing
           products.lock doesn't name is touched. A product not yet made builds all the same, its button a `warn` that says
           to run `anvil products`, and nothing waits for its purchases. Checked on Roblox: made, changed to 30 Robux and
           back, taken up by name with products.lock removed, read back through List, and `GetProductInfoAsync(3746135600)`
           on a real server of the test place says "250 coins", 25, for sale; `tests/roblox/run.py beacons` passes with
           it. compiler/tests/cloud.rs runs make, change, take up, nothing-to-do and off sale against a stand-in. Not
           built: game passes, which no game sells and the key can't reach yet ("Scope not authorized." on List,
           2026-12-15); an icon, which is step 19's asset upload.
  undo:    medium: products.rs; check.rs `product`; typed.rs `Product`; lib.rs `checked`
