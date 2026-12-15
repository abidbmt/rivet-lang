2026-12-15  `rivet convert` turns a Luau game into Rivet; what Rivet can't write yet stays Luau, used by its place
  before:  -- each port in ports/ was written again by hand, file by hand
           -- CoinManager.lua, from Simple Roblox Game:
           function CoinManager.handleCoinTouched(otherPart: BasePart, coin: BasePart, coinTrove: any, stats: CoinStats)
               local character = otherPart.Parent
               if not character then return end

               local humanoid = character:FindFirstChild("Humanoid")

               if humanoid then
                   local player = Players:GetPlayerFromCharacter(character)
                   if player then
                       coinTrove:Clean()

                       local leaderstats = player:FindFirstChild("leaderstats")
                       if leaderstats then
                           local coins = leaderstats:FindFirstChild("Coins")
                           if coins and coins:IsA("IntValue") then
                               coins.Value += stats.value
                           end
                       end

                       task.wait(1)
                       CoinManager.spawnCoin()
                   end
               end
           end
  after:   $ rivet convert simple-game simple-game-rivet
           wrote coin_manager.rivet, 95 lines
           kept place/ServerScriptService/Modules/ShopManager.luau as Luau: shop_manager.rivet:17: `OnServerInvoke` is not a property

           pub fn handle_coin_touched(other_part: BasePart, coin: BasePart, coin_trove: Lifetime, stats: CoinStats) {
               let character = other_part.Parent as? Model ?? return

               let humanoid = character.FindFirstChild("Humanoid")

               if humanoid != nil {
                   if let player = Players.GetPlayerFromCharacter(character) {
                       coin_trove.end()

                       if let leaderstats = player.FindFirstChild("leaderstats") {
                           if let coins = leaderstats.FindFirstChild("Coins") as? IntValue {
                               coins.Value += stats.value
                           }
                       }

                       await task.wait(1)
                       spawn_coin()
                   }
               }
           }
  why:     P21, plan step 21. Three converters were read for how they meet code they can't translate: Zig's translate-c keeps it as a call of the C it came from ("demotes" it), c2rust writes unsafe Rust that mirrors C, and ts-migrate writes `any` and `@ts-expect-error` comments. Rivet has a way to use Luau that is already in a place (`use "@game/..."`), so a file Rivet refuses stays Luau, whole, and the Rivet around it still checks; nothing is written that Rivet would never write. Types come from the whole game at once (Roblox's API, then what code does with each value), so the Rivet reads as Rivet: struct for a table made with the same fields twice, `if let`, `?? return`, an Instance made with its properties, `Lifetime` for a Trove, `on` for `:Connect`, `as? [string: any] ?? []` where a value really is untyped (a DataStore's). Proof (compiler/tests/convert.rs): Simple Roblox Game (thegamerbay, MIT, 2026-03-13), 13 scripts, gives 6 Rivet files and 7 kept, checks with two warnings left for a person (a Sound made where it plays, a leaderboard made by hand), and its server prints the 193 lines of ports/simple-game/expected.out on that port's stand-in at every level. It found a bug in Rivet: `else if let x = x as? T` read the `x` of the first `if let`, which is `nil` there; fixed in luau.rs, with tests/cases/if-let-else-hides. What was kept names Rivet's gaps: a data type's field can't be set (`OverlapParams.FilterType = ...`), Roblox's callbacks (`OnServerInvoke`), `script`, `WaitForChild` with one value, and `any` in a string.
  undo:    easy: compiler/src/convert/, `rivet convert` in main.rs
