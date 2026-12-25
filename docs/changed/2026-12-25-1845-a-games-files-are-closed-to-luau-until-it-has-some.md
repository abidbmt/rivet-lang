# A game's files are closed to Luau until it has some

Rivet now writes a plain struct as an array in the Luau, which is faster: 50,000 enemies, each handed to a function, take 2.0 ms a step on Roblox's servers, and took 3.2. Your Rivet stays as it is. But Rivet has to know whether Luau of your own reads those structs. It sees each script under `place/`. For one that only Studio holds, `rivet.toml` says so. Without that line such a script stops where it requires the file, and the error gives the line. [Rivet from Luau](../guides/packages.md#rivet-from-luau)

```luau,before
-- A script that only Studio holds: this worked in every game
local shop = require(game.ServerScriptService.Rivet.shop)
print(shop.price("sword"))
```

```toml
# rivet.toml
[place]
luau = true
```
