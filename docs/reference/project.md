# A game's files

A game is a folder. Everything Anvil needs is in it, and everything Anvil writes goes into its `build/`.

```text
my-game/
  main.av          the game starts here, and runs last
  rules.av         any other .av files, in folders too: shared/look.av
  anvil.toml          the Anvil it needs, its packages, and settings for its place
  place/              what the game keeps of its place: built in Studio, or its own Luau
  anvil.lock          written by anvil: the exact packages it builds with
  products.lock       written by anvil: each developer product's id on Roblox
  saves.lock          written by anvil: the data store each saved struct keeps saves in
  packages/           written by anvil: the packages' files
  build/              written by anvil: Luau, line maps, scripts and places
```

## .av files

Every `.av` file in the folder is part of the game, and each is a module with names of its own ([files](../tour/13-files.md)). A file runs after the files it `use`s, depth first, alphabetically where nothing says, and `main.av` last. The `build` folder is never read.

## anvil.toml

```toml
# The packages this game uses, by the name its code gives each: `use astar`.
[packages]
astar = "daemon6109/astar-pathfinding@1.1.8"
numbers = "pesde:dancodesrbx/math@0.1.1"
shapes = "../shapes"

[place]
authority = "server"
```

`[packages]` names each package by the name the code gives it; `anvil add` and `anvil remove` write it. `[registry]` `anvil = "..."` names the Anvil registry, a git address or a folder, that `anvil:` packages come from. An Anvil package's own `anvil.toml` has `[package]`, its `name = "scope/name"` and `version`, for `anvil publish`. `[place]` `authority = "server"` runs the game under Roblox's Server Authority ([shipping](../guides/shipping.md#server-authority)). A game with neither needs no `anvil.toml`. A folder whose `anvil.toml` has `[plugin]`, with nothing in it, is a Studio plugin, not a game ([Studio plugins](../../language.md#studio-plugins)).

## place/

A map, a model or anything else built in Studio that the game keeps is a file here, at the path where it sits in the place: `place/Workspace/Map.rbxmx` is `workspace.Map`. Each is Roblox's own model format as text, one property a line, so a diff shows what moved; one over 2 MB as text is the binary `.rbxm`, as `anvil convert` writes a big world, and Anvil doesn't write it back. A service's own settings are the service with its properties and no children, beside its folder: `place/Workspace.rbxmx` sets `Gravity`, `place/Players.rbxmx` `CharacterAutoLoads`. An instance every place has already, such as `StarterPlayerScripts` or a `TextChatService`'s window, is set, not made again. `anvil place` and `anvil dev` put each in the place whole. While `anvil dev` runs, a change made to one in Studio is written back to its file, and Anvil's Keep button, in Studio's Plugins tab, starts keeping the instance selected. When the file changed in the project since Studio had it, the file wins and goes to Studio. Keep the folder in version control.

Luau the game keeps as Luau sits here the same way, with Rojo's names: `place/ServerScriptService/Shop.luau` is a ModuleScript, `Shop.server.luau` a Script, `Shop.client.luau` a LocalScript, `Shop/init.luau` a ModuleScript with the folder's files as its children, and a folder is a Folder, or the place's own folder of that name. `anvil place` puts each in after the models, in place of any script of the same name there, whose children it takes, and the Anvil uses a module by its path, `use "@game/ServerScriptService/Shop" as shop`, read with the types its Luau writes ([Luau already in the place](../guides/packages.md#luau-already-in-the-place)), or only starts it: `use "@game/ServerScriptService/Shop"`. `anvil convert` puts there what it can't write as Anvil yet. A script is not synced with Studio while `anvil dev` runs, as a model is: edit its file.

## Several places

A game of several places, such as a lobby and its matches, is one folder. Its `anvil.toml` names the places, each a folder with its own `main.av`. The game's other `.av` files are shared: every place reads them as if they were in its own folder, so `use record.{Record}` is the same line in each.

```text
hill/
  anvil.toml          places = ["lobby", "match"]
  record.av        shared
  places.av        shared
  lobby/main.av
  lobby/place/        what the lobby keeps of its place
  lobby/build/        the lobby's place
  match/main.av
  match/build/        the match's place
```

`anvil build`, `place`, `check`, `test` and `dev` given `hill` do each place; given `hill/lobby`, the lobby alone. `anvil publish` and `anvil errors` take a place's folder. Packages, `anvil.toml` and `anvil.lock` are the game's; a place's own `anvil.toml` may hold only its `[place]` settings. A file a place has of its own may not share a name with a shared one. `anvil new hill lobby` makes a game like this one.

## anvil.lock and packages/

`anvil.lock` holds the exact version of each package, and a hash of its files, so the same lock always builds the same game. `packages/` holds the files, so a build needs no network. Keep both beside `anvil.toml`, in version control too.

## products.lock

`anvil products` and `anvil publish` write it: the Roblox game the products were made in, and each `@product`'s id there, by the name players see. Every build reads it ([Robux purchases](../guides/saving.md#robux-purchases)). Keep it in version control.

```toml
game = 10787179085

[products]
"250 coins" = 3746135600
```

## saves.lock

Every build writes it: each saved struct's data store, by the name players' saves are kept under, and the struct that keeps them there. Every check reads it. A store an earlier build had that no saved struct keeps now is an error, on the saved struct that is new since: one renamed keeps its store with `@was(old)` above it ([changing a save's shape](../guides/saving.md#changing-a-saves-shape)). To let a store's saves go, take its line out. Keep it in version control.

```toml
[saves]
Plot = "Garden"
```

## build

| Path | What it holds |
|---|---|
| `build/luau/` | the server's and the client's Luau, and each one's line map, `<module>.luau.map`: for each Luau line, its Anvil line; and beside `main.luau`, each file's typed module for Luau code, `shop.luau` for `shop.av` |
| `build/place.rbxl` | from `anvil place`: a whole place to open in Studio, or your template with Anvil's scripts in it |
| `build/place.rbx` | the same as a Roblox Archive, with `--archive` or an archive template |
| `build/anvil.rbxm` | the `Anvil` folder alone, as a model |
| `build/published/` | from `anvil publish`: each published version's line maps, for `anvil errors` |

In a place, the server's scripts are in `ServerScriptService.Anvil` and the client's in `StarterPlayer.StarterPlayerScripts.Anvil`, each beside its typed modules: `Anvil.shop`, `Anvil.shared.money`. Anvil owns those two folders and nothing else. A build rewrites only the files whose text changed, and removes anything else in `build/` but `published/`.

The Luau begins with `--!nocheck`, `--!nolint` and `--!optimize 2`: Anvil has checked it, and Studio's own checks on Luau nobody wrote only mislead. Edit the Anvil, never the Luau.
