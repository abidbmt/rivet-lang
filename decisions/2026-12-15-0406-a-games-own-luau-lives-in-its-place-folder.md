2026-12-15  A game's own Luau lives in its `place/` folder, laid out as the place
  before:  -- a Luau module a Rivet game used had to be put in the place by hand, in Studio
           use "@game/ServerScriptService/Modules/ShopManager" as shop {
               fn init()
           }
  after:   my-game/
               main.rivet
               place/ServerScriptService/Modules/ShopManager.luau

           use "@game/ServerScriptService/Modules/ShopManager" as shop {
               fn init()
           }
  why:     `rivet convert` needs somewhere to put the files it keeps, and a game that uses a module by `@game/` had no way to carry it. `place/` already holds what a game keeps that was built in Studio, as `.rbxmx` files at the paths where they sit (decisions/2026-12-15-0450); a script sits beside them the same way. Rojo's names, as every Luau game in the collection uses them (`.server.luau`, `.client.luau`, a folder for each instance), so a file moves from a Rojo game unchanged. `rivet place` puts each in where it sits, in place of any script of the same name. Not yet in `rivet.rbxm`, so not in `rivet dev`'s sync or a run on real Roblox through `tools/roblox-run.py`, which send only Rivet's folders.
  undo:    easy: `tree::place`, `project::place_item`
