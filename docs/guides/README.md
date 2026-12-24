# Guides

Each guide takes one job a Roblox game does, and shows the Rivet for it, start to finish. They assume [the tour](../tour/README.md), or at least its first twelve chapters.

| Guide | The job | Luau's way, which it replaces |
|---|---|---|
| [Players](players.md) | what each player has, keeps and sees: their own state, the leaderboard, messages | tables keyed by player, `leaderstats` folders, a remote per message |
| [Remotes](remotes.md) | the client asks, the server checks and answers | RemoteEvents named by strings, every value checked by hand |
| [Cheaters](cheating.md) | what a changed machine can send and read, what Rivet stops by itself, and the five things you decide | checks by hand in every handler, and an anti-cheat script on the client |
| [State every client sees](synced.md) | a round, a scoreboard, a lot on sale, on every screen | a remote per change, or ReplicaService, Replion |
| [Saving](saving.md) | coins and progress kept between visits; Robux purchases | ProfileStore, DataStore retries, `ProcessReceipt` |
| [Acting at once](at-once.md) | a dash, a blow or a car that shows at once on its player's screen, while the server decides | the same rule written once a side, and the code that undoes a wrong guess |
| [What others move, on your screen](others-move.md) | people, cars and who sits in them, drawn evenly on every screen, however late the messages | interpolation buffers and network ownership, by hand for each kind of thing |
| [A car on a hilly field](cars.md) | springs, tyres, gears and tracks, over parts, meshes and terrain: at once for its driver, and the server decides | springs, hinges and a VehicleSeat tuned by hand, and the car given to the player's machine |
| [A soldier with a rifle](soldier.md) | they walk, climb, lean, aim, fire and fall, at once for their player, and the server decides who was hit | a controller, a gun framework and a lag compensator, made to fit |
| [A sword fight](swords.md) | moves that link, a shield that parries in time on its bearer's screen, stones that fly, and raiders who take turns | a hitbox module, a combat framework and a boss script, each with its own idea of when a blow lands |
| [Bad connections](bad-connections.md) | what breaks for a player far from the server, seen in a test, and what to write instead | playing with a friend abroad, `WaitForChild`, `pcall` around `InvokeServer` |
| [What players build is there tomorrow](worlds.md) | walls, wrecks and crates that stay from one evening to the next, and sandbags that are never there twice | a table a square in a data store, session locks and `UpdateAsync` by hand |
| [Screens](screens.md) | a screen that shows the game's state and keeps up with it | `Instance.new` chains, React or Fusion |
| [Text for players](text.md) | names, prices, counts and places, in rich text that can't break | `gsub` of `<` and `&`, `addCommas`, `if n == 1 then` for plurals |
| [Input](input.md) | controls for keyboard, gamepad and touch, written once | `UserInputService` per device, ContextActionService |
| [The first minutes](first-minutes.md) | the one key a new player doesn't find, shown when they need it and never again | a flag for each hint in the save, a picture of the key for each device, an analytics call at each step |
| [Models, animations and sounds](assets.md) | named once by file or id, used by name | `"rbxassetid://..."` strings, LoadAnimation by hand |
| [Sounds from a place](sounds.md) | a shot, a step or an engine a player can point at with eyes shut, and which of forty sounds play | a `Sound` cloned into a part, `RollOffMode`, a pool and a delay by hand |
| [Tags and attributes](tags.md) | things placed in Studio, with fields of their own | CollectionService, attributes by string |
| [Areas and hits](areas.md) | lava, a hill to hold, a ray or a swing that hits a player | `Touched` and `GetPlayerFromCharacter`, ZonePlus, `RaycastParams` by hand |
| [A hammer hits a stone](hits.md) | what a hit looks, sounds and feels like, said once and shown in one frame | `ParticleEmitter`, `PointLight`, `Sound` and a camera shake, each started and cleaned up by hand |
| [Lifetimes and cleanup](lifetimes.md) | handlers, timers and parts that end with a round | Maid, Janitor, Trove |
| [A number with several causes](causes.md) | harm, speed or health made of things worn, wounds and mud: the fight, the tooltip and the reason somebody fell from one place | `WalkSpeed *= 1.1` and later `/= 1.1`, and a tooltip with a sum of its own |
| [Many things at once](entities.md) | thousands of bullets, motes or enemies | one table per field by hand, pools |
| [A camera](camera.md) | behind the shoulder, through a sight, in a car, from above: ranked rules, no cut between them, and never in a wall | one long `RenderStepped` function of `if`s, or the PlayerModule forked |
| [A crowd that finds its way](crowds.md) | a hundred enemies who come through two doors, round walls, and don't stand in each other | a `Path` of PathfindingService for each enemy, computed again as players move, and bodies that jam |
| [What a hill hides](seeing.md) | each player told only of what they can see, over a large ground | a ray for each pair of players, or every position sent to everyone |
| [Hour, light and weather](sky.md) | dusk, fog and rain that every screen shows at the same moment, and that the rules know when they say who sees whom | a loop that sets `ClockTime`, fog on the client, and guards who see through it |
| [Change a number while you play](tuning.md) | how fast, how far, how hard: tried in the match, and kept in the file | attributes read again everywhere, and copied back by hand |
| [Testing](testing.md) | tests off Roblox, with players, and on real servers | TestEZ, Jest-Lua, playing in Studio |
| [Finding a bug](finding-a-bug.md) | from what a player says to a test that shows it, and the fix | `print`, Studio's debugger, the Error Report |
| [Speed](speed.md) | what a step costs, where the time and the bytes go, and the two changes that help most | the MicroProfiler and `os.clock()`, by hand |
| [A big game's files](big-games.md) | one job a file, the numbers in one place, rules that know little | ModuleScripts, load order, a `Utils` that grows |
| [Several places](places.md) | a lobby and its matches, one folder with shared files | a project for each place, and code copied between them |
| [Working in a team](teams.md) | git, a check on each change, the map in Studio | Team Create, Rojo, Selene and StyLua |
| [Packages and Luau](packages.md) | code by others, and Luau already in the place | Wally, pesde, Rojo |
| [Shipping](shipping.md) | your own place, publishing, live errors, profiling | Studio by hand, the Error Report in Luau lines |
