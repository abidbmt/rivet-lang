2026-12-15  A Luau module the game only starts is `use` and its path alone
  before:  -- Traitor!'s ServerScriptService.Initialise, a Script Rivet can't write
           require(ServerScriptService.Labs.LabsRequiresPrivateServer)
           require(script.Parent.RoundHandler)
           require(script.Parent.Chat.FilterDead)
           ...                                   -- 38 lines, each a module that starts itself
  after:   use "@game/ServerScriptService/Labs/LabsRequiresPrivateServer"
           use "@game/ServerScriptService/RoundHandler"
           use "@game/ServerScriptService/Chat/FilterDead"
           ...
  why:     plan.md step 22, Traitor!. A Luau game starts its server with a script that requires
           each module in turn, for what it does; `use "@game/..." as x { ... }` needs a name and
           something to call, so the whole server stayed a Script, and a Luau execution task, which
           runs no Script, could not start it. As main.rivet's first lines the server starts from
           Rivet's own module, so `require(ServerScriptService.Rivet.main)` boots all of Traitor! on
           a real server: its map loads and the round waits in Preparing (check place version 31).
           The same `use` with no `as` is the least new syntax: the path is already how a place
           module is named, and a `use` already goes at the top. Server only, as the top level is,
           in the order written, before the game's own lines; tests run without them, as a test
           already can't call a place module. `rivet convert` writes it for a server script's bare
           `require` of a kept module, and drops one of a module it wrote as Rivet, which runs
           with the game. With it, convert keeps four more things Traitor! needed: a module no file
           requires by its path (Traitor! requires each gamemode, item and map prefab in a loop),
           a ModuleScript with children as `init.luau`, an empty folder, and a service's settings.
  undo:    easy: one parser branch, `Program.runs`, and convert's `luau_runs`
