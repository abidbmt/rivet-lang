# The tour

Fifteen short chapters, from a first line to a whole game. ([Rivet in 15 minutes](../in-15-minutes.md) is the short way.) Each needs only the ones before it. Each sample is real Rivet that compiles today; on [Rivet's site](https://claude.ai/artifact/CqYVsvD4rKMn2W1DHUDQG5) every one opens in the playground, where you can change it and see the Luau it becomes.

The tour is for people who already program. It says what Rivet does, not what a variable is. Each form stands beside the Luau it replaces, written as a careful Roblox programmer would, and most chapters show what Rivet says to the usual slip. [Coming from Luau](../from-luau.md) has it all in one table.

**The language**

1. [A first script](01-first-script.md): `print`, names, strings, and running a file.
2. [Values and types](02-values.md): ints and numbers, operators, and writing a type down.
3. [Functions](03-functions.md): the last line is the value, defaults, named values, function values and generics.
4. [Control flow](04-control-flow.md): `if` as a value, loops, ranges.
5. [Structs](05-structs.md): your own types, with fields and methods.
6. [Enums and match](06-enums.md): cases that carry values, and a `match` that must cover them all.
7. [Nil and optional values](07-nil.md): `T?`, `??`, `if let`, `?.` and `as?`. Where Luau's `nil` bugs go to die.
8. [Lists, maps, sets and tuples](08-collections.md).
9. [Results and errors](09-results.md): `Result`, `try` and `catch`, for what can fail.

**Roblox**

10. [Instances](10-instances.md): making parts, setting properties, finding children, typed models.
11. [Events and waiting](11-events.md): `on`, `after`, `spawn`, `await`, and handlers that end.
12. [Server and client](12-server-client.md): which side code runs on, and remotes.
13. [Files and packages](13-files.md): a game in many files, and code by others.
14. [Tests](14-tests.md): tests off Roblox, with time that jumps, and with players.
15. [A whole game](15-a-whole-game.md): a round-based coin game, built in steps from all of the above.

## Running the samples

Make a folder for the tour with `rivet new tour`, and put each sample in `tour/main.rivet`. Then:

- `rivet run tour/main.rivet` runs a sample that only prints, off Roblox.
- `rivet test tour` runs a sample's tests.
- `rivet place tour` builds a place to open in Studio, for the samples that make things in the world.
- `rivet luau tour/main.rivet` prints the Luau Rivet writes.
