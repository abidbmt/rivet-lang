# Game 1: Coin field

Players walk around and touch coins, and a leaderboard counts them. A taken coin comes back somewhere else after a few seconds; one coin in five is rare, red and worth 5. A coin taken sparkles and dings where it was, on every screen. About 120 lines of Rivet, in [main.rivet](main.rivet).

```sh
cd compiler
cargo run -- place ../examples/coin-field     # build/place.rbxl: open it in Studio and press Play
```

The pains it removes ([pains.md](../../pains.md)):

1. **A `nil` you didn't expect.** `hit.Parent` is an `Instance?`, `GetPlayerFromCharacter` gives a `Player?`, `Collector.of(player)` a `Collector?`. The compiler will not let the code use one before it handles the `nil`, here with `?? return`.
2. **A typo in a name.** Every property, method, event and enum item is checked against Roblox's API at compile time: `Anchord` is an error that says `did you mean Anchored?`.
3. **Types checked only in Studio.** Every value has a type, checked on every build; `part.Size = 5` does not compile.
5. **`:` against `.`.** Methods are called with a dot; the compiler writes the `:`.
6. **One table type for everything.** `Kind` is a struct: a coin's `value`, `size` and `color`, each with its type.
18. **Leaks.** Each player's `Collector` is made as they join and gone once they leave: no map keyed by players to empty by hand.
40. **Screens kept in step by hand.** `@leaderboard` puts `coins` on Roblox's leaderboard, and the column follows the field.
