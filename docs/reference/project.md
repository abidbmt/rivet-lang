# A game's files

A game is a folder. Everything Rivet needs is in it, and everything Rivet writes goes into its `build/`.

```text
my-game/
  main.rivet          the game starts here, and runs last
  rules.rivet         any other .rivet files, in folders too: shared/look.rivet
  rivet.toml          the Rivet it needs, its packages, and settings for its place
  place/              what the game keeps of its place: built in Studio, or its own Luau
  rivet.lock          written by rivet: the exact packages it builds with
  products.lock       written by rivet: each developer product's id on Roblox
  saves.lock          written by rivet: the data store each saved struct keeps saves in
  packages/           written by rivet: the packages' files
  build/              written by rivet: Luau, line maps, scripts and places
```

## .rivet files

Every `.rivet` file in the folder is part of the game, and each is a module with names of its own ([files](../tour/13-files.md)). A file runs after the files it `use`s, depth first, alphabetically where nothing says, and `main.rivet` last. The `build` folder is never read.

## rivet.toml

```toml
# The packages this game uses, by the name its code gives each: `use astar`.
[packages]
astar = "daemon6109/astar-pathfinding@1.1.8"
numbers = "pesde:dancodesrbx/math@0.1.1"
shapes = "../shapes"

[place]
authority = "server"
```

`[packages]` names each package by the name the code gives it; `rivet add` and `rivet remove` write it. `[registry]` `rivet = "..."` names the Rivet registry, a git address or a folder, that `rivet:` packages come from. A Rivet package's own `rivet.toml` has `[package]`, its `name = "scope/name"` and `version`, for `rivet publish`. `[place]` `authority = "server"` runs the game under Roblox's Server Authority ([shipping](../guides/shipping.md#server-authority)). `luau = true` says that Luau which only Studio holds uses the game's files ([Rivet from Luau](../guides/packages.md#rivet-from-luau)); for a script under `place/` Rivet knows it. `[limits]` holds the game to what a phone can draw: `model_triangles` for each model, `view_triangles` for the fullest view of the place and `picture_megabytes` for the pictures together; past one, no build for players is made ([what it costs](../guides/assets.md#whose-it-is-and-what-it-costs)). `[sliders]` names up to ten of the game's numbers in plain words, for whoever plays a place made with `rivet place --sliders` ([change a number while you play](../guides/tuning.md#in-a-place-you-give-someone)). A game with none of these needs no `rivet.toml`. A folder whose `rivet.toml` has `[plugin]`, with nothing in it, is a Studio plugin, not a game ([Studio plugins](../../language.md#studio-plugins)).

## place/

A map, a model or anything else built in Studio that the game keeps is a file here, at the path where it sits in the place: `place/Workspace/Map.rbxmx` is `workspace.Map`. Each is Roblox's own model format as text, one property a line, so a diff shows what moved; one over 2 MB as text is the binary `.rbxm`, as `rivet convert` writes a big world, and Rivet doesn't write it back. A service's own settings are the service with its properties and no children, beside its folder: `place/Workspace.rbxmx` sets `Gravity`, `place/Players.rbxmx` `CharacterAutoLoads`. An instance every place has already, such as `StarterPlayerScripts` or a `TextChatService`'s window, is set, not made again. `rivet place` and `rivet dev` put each in the place whole. While `rivet dev` runs, a change made to one in Studio is written back to its file, and Rivet's Keep button, in Studio's Plugins tab, starts keeping the instance selected. When the file changed in the project since Studio had it, the file wins and goes to Studio. Keep the folder in version control.

Luau the game keeps as Luau sits here the same way, with Rojo's names: `place/ServerScriptService/Shop.luau` is a ModuleScript, `Shop.server.luau` a Script, `Shop.client.luau` a LocalScript, `Shop/init.luau` a ModuleScript with the folder's files as its children, and a folder is a Folder, or the place's own folder of that name. `rivet place` puts each in after the models, in place of any script of the same name there, whose children it takes, and the Rivet uses a module by its path, `use "@game/ServerScriptService/Shop" as shop`, read with the types its Luau writes ([Luau already in the place](../guides/packages.md#luau-already-in-the-place)), or only starts it: `use "@game/ServerScriptService/Shop"`. `rivet convert` puts there what it can't write as Rivet yet. A script is not synced with Studio while `rivet dev` runs, as a model is: edit its file.

## Several places

A game of several places, such as a lobby and its matches, is one folder. Its `rivet.toml` names the places, each a folder with its own `main.rivet`. The game's other `.rivet` files are shared: every place reads them as if they were in its own folder, so `use record.{Record}` is the same line in each.

```text
hill/
  rivet.toml          places = ["lobby", "match"]
  record.rivet        shared
  places.rivet        shared
  lobby/main.rivet
  lobby/place/        what the lobby keeps of its place
  lobby/build/        the lobby's place
  match/main.rivet
  match/build/        the match's place
```

`rivet build`, `place`, `check`, `test` and `dev` given `hill` do each place; given `hill/lobby`, the lobby alone. `rivet publish` and `rivet errors` take a place's folder. Packages, `rivet.toml` and `rivet.lock` are the game's; a place's own `rivet.toml` may hold only its `[place]` settings. A file a place has of its own may not share a name with a shared one. `rivet new hill lobby` makes a game like this one.

## rivet.lock and packages/

`rivet.lock` holds the exact version of each package, and a hash of its files, so the same lock always builds the same game. `packages/` holds the files, so a build needs no network. Keep both beside `rivet.toml`, in version control too.

## credits.toml

Whose each file an asset struct names is: `[[credit]]` tables, each with its `files` (a name that ends in `/` is a folder), its `maker`, `source`, `license` and the day it was `taken`, and a `name` for the credits players read. A file without one stops every build for players and its upload ([whose it is](../guides/assets.md#whose-it-is-and-what-it-costs)).

## assets.lock

`rivet assets` and `rivet publish` write it: each file's hash and its id on Roblox, the triangles of each mesh, and the [texture pack](../guides/assets.md#the-pictures-of-a-material) of each material. Every build reads it. Keep it in version control, and the `.glb.rbxm` beside each model with it. A Rivet package in a folder of its own has its own `assets.lock`, `credits.toml` and `place/MaterialService/`, which every game that uses it reads ([its models, pictures and sounds](../guides/packages.md#its-models-pictures-and-sounds)).

## assets.seen

`rivet assets <project> --seen <word>` writes it: a hash and the name of each picture that somebody looked at, laid flat, before it went up ([look before it goes up](../guides/assets.md#look-before-it-goes-up)). `rivet assets` sends no other. Keep it in version control.

## products.lock

`rivet products` and `rivet publish` write it: the Roblox game the products were made in, and each `@product`'s id there, by the name players see. Every build reads it ([Robux purchases](../guides/saving.md#robux-purchases)). Keep it in version control.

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
| `build/luau/` | the server's and the client's Luau, and each one's line map, `<module>.luau.map`: for each Luau line, its Rivet line; and beside `main.luau`, each file's typed module for [Luau of the game's own](../guides/packages.md#rivet-from-luau), `shop.luau` for `shop.rivet`: closed in a game that has none |
| `build/place.rbxl` | from `rivet place`: a whole place to open in Studio, or your template with Rivet's scripts in it |
| `build/place.rbx` | the same as a Roblox Archive, with `--archive` or an archive template |
| `build/rivet.rbxm` | the `Rivet` folder alone, as a model |
| `build/published/` | from `rivet publish`: each published version's line maps, for `rivet errors` |

In a place, the server's scripts are in `ServerScriptService.Rivet` and the client's in `StarterPlayer.StarterPlayerScripts.Rivet`, each beside its typed modules: `Rivet.shop`, `Rivet.shared.money`. Rivet owns those two folders and nothing else. A build rewrites only the files whose text changed, and removes anything else in `build/` but `published/`.

The Luau begins with `--!nocheck`, `--!nolint` and `--!optimize 2`: Rivet has checked it, and Studio's own checks on Luau nobody wrote only mislead. Edit the Rivet, never the Luau.
