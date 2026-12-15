# 13. Files and packages

## A game in many files

A game is a folder of `.rivet` files. Each file has names of its own; `pub` lets other files use one, and `use` brings it in:

```rivet
-- shop.rivet
pub enum Item {
    Sword
    Shield
}

pub fn price(item: Item) -> int {
    match item {
        Sword => 40
        Shield => markup() * 10
    }
}

fn markup() -> int {
    3
}
```

```rivet
use shop.{Item, price}

print(price(.Shield))
```

`markup` has no `pub`, so it stays inside `shop.rivet`. A file in a folder is named by its path: `use shared.look.{GOLD}` reads `shared/look.rivet`.

There is no `require` and no load order to manage. A file runs after the files it uses, every file is part of the game, and `main.rivet` runs last. Functions, structs and enums can be used both ways around a circle of `use`s. Structs, enums and remotes have one name in the whole game.

A big game splits by what each part does: `rules.rivet` for the numbers and the logic its tests check, `round.rivet` for the round, `shop.rivet`, `screens.rivet`. Game 7, [the keep](../../examples/keep), is seven files.

## Rivet's framework

What every game would write again comes with Rivet, written in Rivet: `use rivet.note.{tell}` reads it as `use` reads a file of the game. Only the files a game uses go into its Luau.

| `use` | What it gives |
|---|---|
| `rivet.note.{tell, note}` | `tell(player, text)`, a line on a player's screen for 4 seconds, `tell.all(text)` for everyone; `note`, a client's line now |
| `rivet.round.{count_down, wait_for_players}` | `count_down(seconds, shown)`, a second at a time to 0; `wait_for_players(count)` |

```rivet
use rivet.note.{tell}
use rivet.round.{wait_for_players}

fn start() {
    await wait_for_players(2)
    tell.all("Two players are here: go!")
}
```

So no file or folder of a game is named `rivet`. The framework's files are in [framework/](../../framework/README.md).

## Packages

`rivet add` puts a package in the game with one command: a Luau package from Wally's registry or pesde's, or a Rivet package from a folder or a git address.

```text
$ rivet add my-game sleitnick/signal
sleitnick/signal@2.0.3: `use signal`, then signal.Is(), signal.Wrap(), signal.new()
  types: signal.Signal[T], signal.Connection
```

The game's code then writes `use signal`, and calls it with its types, read from the package's own Luau type annotations, so a wrong call is a compile error:

```rivet,new,kits
use signal

let hits: signal.Signal[int] = signal.new()
let shown = hits.Connect(|n| print(n))
hits.Fire(2)
shown.Disconnect()
```

`rivet.toml` names the game's packages, `rivet.lock` pins each to an exact version and hash, and `packages/` holds their files, so a build needs no network. [Packages and Luau](../guides/packages.md) has the rest: Rivet packages, and using a Luau module that is already in the place.

## Luau already in the place

A game that grows out of a Luau one can call its modules. Its Luau stays in the game's `place/` folder, and Rivet reads the types the Luau writes:

```luau
-- place/ServerScriptService/Modules/ShopManager.luau
local ShopManager = {}

function ShopManager.price(item: string): number
	return if item == "Sword" then 40 else 10
end

return ShopManager
```

```rivet
use "@game/ServerScriptService/Modules/ShopManager" as shop_manager

print(shop_manager.price("Sword"))
```

Each call is checked against those types: `shop_manager.price(5)` is an error, before the game runs. [Packages and Luau](../guides/packages.md) has the rest: methods, `export type`s, and a module built in Studio that the game's folder doesn't hold.

Next: [tests](14-tests.md).
