2026-12-15  `anvil data` reads and changes a player's save from the command line
  before:  -- a Luau script pasted into Studio's command bar, in a place of the game
           local store = game:GetService("DataStoreService"):GetDataStore("Garden")
           local save = store:GetAsync("player_9101")
           print(game:GetService("HttpService"):JSONEncode(save))

           save.coins = 12
           store:SetAsync("player_9101", save)   -- written under a server that saves over it
  after:   $ anvil data examples/garden 126266032320624 Garden 9101
           -- player 9101's Garden, saved 2026-12-15 03:49:27 UTC
           Garden(
               coins: 7
               seeds: [.Pumpkin: 0, .Carrot: 5]
               plants: [Plant(seed: .Pumpkin, spot: Vector3(-8, 0, 0), planted: 1797306545)]
           )

           $ anvil data examples/garden 126266032320624 Garden 9101 coins = 12
  why:     plan step 19, item P30. The save is read and written by a Luau execution task on a server of the game,
           not by Open Cloud's data store API: the task's `UpdateAsync` reads the lock a server holds on a player in
           the game and writes nothing under it, in the same call, as every save of the game's own does, so the
           change can't be lost to a server saving over it. It needs only the Luau execution permission
           `anvil test --roblox` already needs; the data store API needs two more scopes the key doesn't have
           ("The required scope <universe-datastores.objects:read> is missing", 2026-12-15). The save is shown and
           changed in Anvil, by the struct's own types: a value that doesn't fit is refused before any request,
           and a field the save lacks or holds wrongly is marked, as the game would give its default.
           Checked on real Roblox (`python3 tests/roblox/data.py`, 13 checks): the save game 5 wrote read back,
           changed, a held save left alone.
           Left: changing a value inside a field (`plants[0].seed = .Carrot`), and listing every player's save.
  undo:    easy: data.rs, main.rs `data`, cloud.rs `luau_task`
