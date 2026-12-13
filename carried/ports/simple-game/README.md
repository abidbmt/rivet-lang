# Port: Simple Roblox Game's server

The server of [Simple Roblox Game](https://github.com/thegamerbay/simple-roblox-game) (MIT, by TheGamerBay, March 2026, commit `4956ffbc30`), a small modern game written the way a careful scripter writes one today, ported to Rivet as main builds it on 2026-12-13. Picked in [../../../research/real-code/](../../../research/real-code/README.md); this is its queue row `port-simple-game`. Nothing here decides anything about Rivet (rule 2): it is evidence of where Rivet hurts on code someone else wrote.

| File | What it is |
|---|---|
| [original/](original/) | `CoinManager.lua`, `GameLogic.lua`, `GameLogic.server.lua` and `GlobalLeaderboard.server.lua`, unchanged, with the project's `LICENSE` |
| [server.rivet](server.rivet) | The port: the four files in one, since Rivet has no modules yet. Each line that is not the original's line for line carries a mark, listed below |
| [roblox.luau](roblox.luau) | A stand-in for the Roblox the server uses: instances, signals, a clock, two data stores that can fail, players, Debris, and the two modules outside the port (ShopManager, EnvironmentManager) and Trove, the package the original requires, each printing what it is asked |
| [play.luau](play.luau) | Two minutes of play: four players join (an old save that is a number, a new save that is a table, a load that fails, no save), coins are touched by players and by things that are not, the board fails once and is drawn twice, saves run each minute and when a player leaves |
| [assemble.py](assemble.py) | Puts the original together on the same stand-in: each file inside a function given its `script` |
| [expected.out](expected.out), [server.luau](server.luau) | What both print, 181 lines, and the Luau the compiler writes |
| [bench.luau](bench.luau), [bench.py](bench.py) | The timed play: 3,000 coins touched, with saves and the board each minute |

## Same output at every level

`python3 tools/test.py ports` plays the port at every level of Luau's (-O0, -O1, -O2, native) and of Rivet's, with the stage switches, and the original at every level of Luau's; each prints `expected.out`. The port printed the original's 181 lines on its first run.

The play shows one real bug of the original, which the port keeps, since it does what the original does: Cy's load fails, so Cy plays with 0 coins, and the save a minute later writes 0 over Cy's 77 (`saved PlayerCoinsStore[3] = {… coins=0}`). Rivet made the writer name the failure, an empty `StoreError(_)` arm, and compiled it. Stage 2's round sends such a player away instead.

## Speed

`python3 tests/ports/simple-game/bench.py 7`, Luau 0.750, seven processes each, taking turns. The share is the original's middle time over the port's, with a 95% interval by resampling the processes; above 100% the port is faster.

| | Original | Port | Share |
|---|---|---|---|
| Interpreted (-O2) | 157.5 ms | 157.2 ms | 100.2% [98.6%, 110.5%], level |
| Native (-O2 --codegen) | 147.7 ms | 135.4 ms | 109.1% [106.5%, 112.9%], the port ahead |

The time is mostly the stand-in's (instances made, a box searched, signals), the same in both. The port's lead natively is most likely Trove and the module tables it does without (a table and a connection per coin, `CoinManager.Logic.isRare` through two tables), not a fact the port's Rivet shows: read as a lead is read, it counts nothing for the language. The port carries checks the original does not, each a line that can stop: `player.UserId` and `coins.Value` read as an `int` (an `i64` range test at each read, four a save), the attributes and the saved coins read with `int(…)`, and an `IsA` written twice where the game took a child `as IntValue`. None is in hot code. Where the port is not slower, no careful hand form was written (research/real-code, "How a port runs", step 4).

## Size

277 lines of code in the original's four files, 263 in the port, comments and blank lines left out. 61 of the port's lines carry a mark.

## Where Rivet hurt

Each with the original's line and the port's, the count of lines it touched, and where it went in [../../../sketch/queue.md](../../../sketch/queue.md).

**1. `Instance.new` gives a value of no type** (`[new]`, 15 lines). Every made instance is typed by hand, and nothing checks the type matches the string:

```
local coin = Instance.new("Part")                 -- original
let coin: Part = Instance.new("Part")             -- port
```

Queue: Later, stage 6 (its game makes and cleans up parts).

**2. Roblox's results typed by hand, unchecked** Fixed 2026-12-13 by port-api-gaps ([../../../sketch/roblox-api/](../../../sketch/roblox-api/README.md)): the port's lines are now the original's. (`[api-type]`, 6 lines). `GetPlayerFromCharacter`, `GetPartBoundsInBox`, `Touched.Connect`, `GetSortedAsync`'s value and `GetCurrentPage` come back with no type, so each gets one written that nothing checks (`let player: Player? = Players.GetPlayerFromCharacter(character)`). Roblox's API dump gives each method's result type. Queue: Can run now, `port-api-gaps`.

**3. An ordered data store is typed as a plain one** Fixed 2026-12-13 by port-api-gaps ([../../../sketch/roblox-api/](../../../sketch/roblox-api/README.md)): the port's lines are now the original's. (`[api-type]`, 1 line). `GetOrderedDataStore` gives a `DataStore`, so `GetSortedAsync` is refused as no method. The compiler's help says to write `as OrderedDataStore`, and then refuses that: "a `DataStore` is never an `OrderedDataStore`".

```
local leaderboardStore = DataStoreService:GetOrderedDataStore("GlobalCoinLeaderboard")
let leaderboardStore = (DataStoreService.GetOrderedDataStore("GlobalCoinLeaderboard") as Instance) as OrderedDataStore
```

The port's line writes an `IsA` that runs once, at load. Queue: `port-api-gaps`.

**4. A member Roblox hides, which scripts still use, is refused** Fixed 2026-12-13 by port-api-gaps ([../../../sketch/roblox-api/](../../../sketch/roblox-api/README.md)): the port's lines are now the original's. (`[hidden]`, 2 lines). `TextLabel.Font` is tagged Hidden in Roblox's API dump (read 2026-12-13 from MaximumADHD/Roblox-Client-Tracker), and the member list leaves Hidden out, so `title.Font = …` is "no member". Its replacement, `FontFace`, takes a `Font`, a data type the compiler does not declare. The only line that compiles reads it as a table's key, past every check:

```
title.Font = Enum.Font.GothamBold
title["Font"] = Enum.Font.GothamBold
```

Queue: `port-api-gaps`, which also brings in "Rebuild Roblox's member list each week" (it comes in when a game meets a member the list lacks).

**5. A data type is missing** Fixed 2026-12-13 by port-api-gaps ([../../../sketch/roblox-api/](../../../sketch/roblox-api/README.md)): the port's lines are now the original's. (`[data-type]`, 1 line). `NumberSequenceKeypoint` is not declared, so the particle's size is written with `NumberSequence.new(0.5, 0)`, the same sequence by Roblox's two-number form. Queue: `port-api-gaps`.

**6. Members and children that may be absent read as present** (`[absent]`, 7 lines). `otherPart.Parent` and `FindFirstChild("Humanoid")` are typed never absent, so `let character = otherPart.Parent else return end` and `FindFirstChild("Head") ?? Workspace` are refused ("is never absent"), and the original's test survives only as `if … == nil => return end`, which the compiler reads as telling the lines below nothing:

```
sound.Parent = character:FindFirstChild("Head") or Workspace
let head = character.FindFirstChild("Head")
sound.Parent = if head != nil => head else Workspace end
```

Queue: Later, stage 3, beside its light point on members that may be absent (`member-absent`), which covers `player.Character` and not `FindFirstChild` or `Parent`.

**7. A child's class tested, then taken, checks twice** (`[narrow]`, 2 lines). `coins.IsA("IntValue")` tells the compiler nothing, so `as IntValue` writes the same `IsA` again:

```
if coins and coins:IsA("IntValue") then
if coins != nil and coins.IsA("IntValue")
    let coins = coins as IntValue
```

Queue: evidence on the waiting item "How `as` is spelt … and what a failed `as` gives": an `as` that gives nothing would be one line and one test here.

**8. No modules, and a module's functions are keys** (`[module]`, 7 lines). Three files are one. The two modules outside the port are reached through a shape and called as a table's keys, with no types: `shopManager["init"]()`. Queue: Later, stage 4 (areas 13 and 18), and evidence on the mark "A value from `require` has no type".

**9. A package can't be used** (`[package]`, 3 lines). Trove, the package the original requires to let go of a coin's connection, is replaced by the connection kept in a `mut` local and disconnected by hand. Queue: Later, stage 4 (its game calls one community library).

**10. Two functions that call each other** (`[order]`, 3 lines). `spawnCoin` connects `handleCoinTouched`, which calls `spawnCoin` again. A function is known from its own line down (stage 2's pick, sure), so `spawnCoin` calls through a function value declared above it and set below `handleCoinTouched`, three lines more:

```
let mut handleCoinTouchedRef = fn(otherPart: BasePart, coin: Part, touchConnection: RBXScriptConnection?, stats: CoinStats)
end
…
handleCoinTouchedRef = handleCoinTouched
```

Queue: a mark under "Worth going back?", the second piece of code to show it after stage 2's corner (`light/call-below/corners/mutual-by-value.rivet`).

**11. No loop without an end** (`[loop]`, 3 lines). `while true do … task.wait(60) end` is written `for _ in 1..=FOREVER`, with `const FOREVER = 1000000000`, since Rivet builds no `while` and no `loop`. Queue: Later, stage 6 (its countdowns and match timers wait in loops).

**12. A saved table's keys can't be a struct's fields** (`[saved]`, 7 lines). The save is `{ coins, SpeedPurchases, JumpPurchases }`; a struct's fields are camelCase, so the port saves a map, `["SpeedPurchases" = …]`, to keep every player's save readable. Reading it back, the old-save migration takes an `unknown` apart with `type(saved) == "table"` and then `saved["coins"]`, an index on an `unknown` that compiles with no check at all (on a number it would fail in Luau with no Rivet line). Queue: Later, stage 7 (its game moves an old save to a new shape), with the held item on a field's case from outside (`@key("PlayerId")`), and evidence on "A method called on an `unknown` compiles".

**13. Numbers with no unit meet `Vector3.new`** (`[units]`, 5 lines). The coin's size and its spot count nothing in the original; `Vector3.new` takes studs, so the fields are `number<studs>` and each random spot is multiplied by a `STUD` constant:

```
local testPos = Vector3.new(math.random(-20, 20), startY, math.random(-20, 20))
let testPos = Vector3.new(math.random(-20, 20) * STUD, startY, math.random(-20, 20) * STUD)
```

Queue: evidence on the mark "`Vector3.new` takes studs".

**Where the port reads better.** `"#{rank}  {username}  -  {coins}"` for four `..` and two `tostring`; `if rare => "RareCoin" else "Coin" end` for `isRare and "RareCoin" or "Coin"`; each store call met with a `match` where the original wraps it in a `pcall` of a function made for it; and a value that may fail can't be left unread.

## What was not ported

`ShopManager.lua`, `EnvironmentManager.lua` and the client, which the pick did not name; the stand-in answers for the first two. The original's unit tests (`*.spec.lua`, TestEZ) are not run: they test the modules' tables, which the one-file port has no way to give, and testing is area 23, stage 9. Not run in Roblox Studio.
