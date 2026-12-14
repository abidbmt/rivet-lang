# Port: Simple Roblox Game's server

The server of [Simple Roblox Game](https://github.com/thegamerbay/simple-roblox-game) at `4956ffbc30` (MIT, by TheGamerBay, March 2026, [original/LICENSE](original/LICENSE)): a small modern game written the way a careful scripter writes one today. [original/](original/) holds `CoinManager.lua`, `GameLogic.lua`, `GameLogic.server.lua` and `GlobalLeaderboard.server.lua`, unchanged.

**Result, 2026-12-14.** The port, 240 lines of code against 277, prints the original's 181 lines at every level, in the stand-in world. Built into a place with an earlier version, which stood in for the game's two Luau modules, it ran on real Roblox with no error: the baseplate, a coin and the board were there after 8 seconds. It now uses the game's own ShopManager and EnvironmentManager, so a place needs them in `ServerScriptService/Modules`, as the original does.

| File | What it is |
|---|---|
| [coins.rivet](coins.rivet), [logic.rivet](logic.rivet), [board.rivet](board.rivet), [main.rivet](main.rivet) | The port: CoinManager, GameLogic and GlobalLeaderboard, then the two scripts' start |
| [roblox.luau](roblox.luau) | The stand-in world: instances (userdata, as Roblox's), signals run at once, a clock, two data stores that can fail, players, Debris, Trove, and the game's ShopManager and EnvironmentManager, printing what they are asked, which both the original and the port require (the port by `@game/` path) |
| [play.luau](play.luau) | Two minutes of play: four players join (a save that is a number, a save that is a table, a load that fails, no save), coins touched by players and by things that are not, the board failing once and drawn twice, saves each minute and when a player leaves |
| [drive.luau](drive.luau), [stand-in.luau](stand-in.luau) | The original's run and the port's: the world, the code, the play, put together by `compiler/tests/ports.rs` (`--#include`) |
| [expected.out](expected.out) | What the original prints |

The play keeps one bug of the original's, since the port does what the original does: Cy's load fails, so Cy plays with 0 coins, and the save a minute later writes 0 over Cy's 77.

## Where Rivet hurt

- **A save's value couldn't be asked what it is.** The original reads a number from old saves and a table from new ones (`type(savedData) == "number"`). Fixed here: `saved as? int`, `saved as? [string: any]`.
- **Half of Roblox's constructors took the wrong form.** `BrickColor.new("Really red")` was checked against `BrickColor.new(val: number)`. Fixed here: the form the written values fit.
- **No `tonumber`.** The board's key is a user id saved as text; the port read its digits by hand, as decimal's port did. Fixed after: `int.parse(key) ?? 0`.
- **A Luau module of the place couldn't be used.** ShopManager and EnvironmentManager are Luau the port doesn't cover; `outside.rivet` stood in for them. Fixed after: `use "@game/ServerScriptService/Modules/ShopManager" as shop { fn init() ... }`, with what the port uses of each written out.
- **`GetNameFromUserIdAsync` takes a `User` now**, Roblox's domain-scoped id, so the port writes `User.fromId(user_id)` where the original passes a number.

## Where it helped

- **No Trove.** A coin's `on coin.Touched` ends when the coin is destroyed; the original keeps a Trove per coin to disconnect it.
- **The failures are named.** Each data store call is `catch`, and the board's read is `catch await … ?? return`, where the original wraps each in `pcall(function() … end)`.
- **An Instance is made with its properties**, `Parent` last: 15 `Instance.new` blocks of 5 to 8 lines each become one call each.
