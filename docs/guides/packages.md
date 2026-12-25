# Packages and Luau

<!-- guide 320
job: code by others, and Luau already in the place
luau: Wally, pesde, Rojo
-->

Code by others comes in three ways: a Luau package from Wally's or pesde's registry, a Rivet package from a folder, a git address or a Rivet registry, and Luau that is already in your place. `rivet` takes each without Rojo, Wally or pesde installed.

## Adding a package

```text
$ rivet add my-game sleitnick/signal
fetching sleitnick/signal@2.0.3
added signal = "sleitnick/signal@2.0.3" to rivet.toml
sleitnick/signal@2.0.3: `use signal`, then signal.Is(), signal.Wrap(), signal.new()
  types: signal.Signal[T], signal.Connection
```

| You write | It adds |
|---|---|
| `rivet add my-game sleitnick/signal` | a Wally package, its newest version |
| `rivet add my-game sleitnick/signal@2.0` | the newest `2.0.x` |
| `rivet add my-game pesde:dancodesrbx/math as numbers` | a pesde package, named `numbers` in the code |
| `rivet add my-game ../shapes` | a Rivet package from a folder |
| `rivet add my-game https://github.com/you/shapes#v1.2` | a Rivet package from git, at a tag |
| `rivet add my-game rivet:you/dice` | a Rivet package from the game's Rivet registry, its newest version |
| `rivet remove my-game numbers` | takes it out |
| `rivet outdated my-game` | lists what has a newer version; `--update` takes it |

Three files keep them:

- `rivet.toml` names each package by the name the code gives it.
- `rivet.lock` holds the exact version and a hash of its files, so the same lock always builds the same game.
- `packages/` holds the files, so a build needs no network.

A package named without a version takes its newest, and any later one in that line. Two packages that need two versions of a third, such as `0.1` and `1.2`, each get their own.

A roblox-ts package from npm, such as `@rbxts/ripple`, isn't read. Most wrap a Luau library that is on Wally, `littensy/ripple` there, and `rivet add` takes that one, typed from its Luau.

## Keeping packages up to date

`rivet outdated` lists each package with a newer version: the version `rivet.lock` holds, the newest its requirement in `rivet.toml` fits, and the latest. A git package's are commits and tags: what its tag or branch names now, and its newest version tag.

```text
$ rivet outdated my-game
fetching the registry https://github.com/you/rivet-packages.git
package  from                    locked  fits   latest
signal   sleitnick/signal@2.0.0  2.0.0   2.0.3  3.0.0
dice     rivet:you/dice@0.1.0    0.1.0   0.1.0  0.2.0

2 of 3 are behind: `rivet outdated my-game --update` takes what each requirement fits, and `--latest` the latest, raising the requirement in rivet.toml
```

`--update` moves each package to what fits, and leaves `rivet.toml` as it is. `--latest` raises a requirement first, so a package moves past its line: from `2.0` to `3.0`, which may change what its code gives. Name packages to move only those.

```text
$ rivet outdated my-game --update
fetching the registry https://github.com/you/rivet-packages.git
fetching sleitnick/signal@2.0.3
removing sleitnick_signal@2.0.0
updated
sleitnick/signal 2.0.0 → 2.0.3
```

```text
$ rivet outdated my-game dice --latest
fetching the registry https://github.com/you/rivet-packages.git
fetching rivet:you/dice@0.2.0
updated
dice = "rivet:you/dice@0.2.0" in rivet.toml, which was "rivet:you/dice@0.1.0"
dice 0.1.0 → 0.2.0
```

## Using a Luau package

A Luau package is used whole: `use signal`, then `signal.name`, in each file that uses it. Its functions, fields, methods and types come from its own Luau type annotations, so a wrong call is a compile error:

```rivet,kits
use signal

var heard: [int] = []
let hits: signal.Signal[int] = signal.new()
let connection = hits.Connect(|n| heard.push(n))
hits.Fire(2)
connection.Disconnect()
```

```luau,beside
-- After wally.toml, `wally install` and a Rojo project that maps Packages
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Packages.Signal)

local heard: { number } = {}
local hits: Signal.Signal<number> = Signal.new()
local connection = hits:Connect(function(n)
	table.insert(heard, n)
end)
hits:Fire(2)
connection:Disconnect()
```

A method is called with `.`, never `:`. A generic Luau function or type is a generic Rivet one: `function Signal.new<T...>(): Signal<T...>` is `fn new[T]() -> signal.Signal[T]`. A function whose one value is a table of fields takes them named. A value with no annotation is `any`, and what Rivet can't read yet, such as a function that gives back several values, is left out; `rivet add` lists what it left out, and why.

A package's other files go in as Rojo makes them: `.json` and `.toml` as a module giving the table, `.txt` as a StringValue, `.rbxm` and `.rbxmx` as the model's one instance.

A wrong value or a misspelt name stops the build. In Luau, a script without `--!strict` runs on, and `hits:Fyre` stops it when a player gets there:

```rivet,fails,kits
use signal

let hits: signal.Signal[int] = signal.new()
hits.Fire("two")
hits.Fyre(2)
```

```text
main.rivet:4:11: error[wrong-type]: expected int, and this is string
  4 | hits.Fire("two")
    |           ^^^^^
main.rivet:5:6: error[no-member]: signal.Signal has no method `Fyre`
  5 | hits.Fyre(2)
    |      ^^^^
   help: did you mean `Fire`?
```

## A Rivet package

A Rivet package is a folder with `lib.rivet`. It is used as the game's own files are: `use shapes.{area}` reads its `lib.rivet`, and `use shapes.geo.{times}` its `geo.rivet`. Inside it, `use` names its own files, `lib` among them, and Rivet's framework as any game does: `use rivet.metre.{METRE}`.

```rivet,new
-- packages/shapes/geo.rivet
pub fn times(a: int, b: int) -> int {
    a * b
}
```

```rivet
-- packages/shapes/lib.rivet
use geo.{times}

pub fn area(w: int, h: int) -> int {
    times(w, h)
}
```

```rivet
use shapes.{area}

print(area(3, 4))
```

A Rivet package may name packages of its own in its own `rivet.toml`. They install beside the game's; one the game names the same way, at the same version, is shared.

### Its models, pictures and sounds

Two games that share a kit of models keep it in a folder beside them. An `@file` in a package is a path in the package's own folder, and so is everything about it:

```rivet,piece
-- kits/valley/lib.rivet
pub asset struct Built {
    @file("art/built.glb")
    kit: Model
}
```

```rivet,piece
-- games/evening/main.rivet, after `rivet add games/evening ../../kits/valley`
use valley.{Built}

let barn = Built.kit.FindFirstChild("BarnWall")
```

```luau,beside
-- Both places hold a copy of the kit, put there by hand
local kit = game:GetService("ReplicatedStorage").ValleyKit

local barn = kit:FindFirstChild("BarnWall")
```

```text
kits/valley/
  lib.rivet
  rivet.toml
  art/built.glb           the model, and built.glb.rbxm, what Roblox made of it
  assets.lock             its id on Roblox
  credits.toml            whose it is
  place/MaterialService/  the materials it wears
```

The files stay in the kit's folder, and every game reads them there. `rivet assets games/evening <place id>` uploads what the kit lacks on Roblox and writes the ids beside the kit, so the next game uploads nothing. Both games need the same owner on Roblox, since a file belongs to whoever uploaded it. The kit's credits are in each game's [`rivet.credits`](assets.md#whose-it-is-and-what-it-costs), and its materials in each place. A material of the same name in the game's own `place/` wins. `[limits]` are the game's.

A package from git or a registry brings the files its code names along, into `packages/`.

## Publishing a Rivet package

A Rivet registry is a git repository, or a folder, that `rivet publish` puts packages in. A package names itself, its version and the registry in its `rivet.toml`:

```toml
[package]
name = "you/dice"
version = "0.2.0"

[registry]
rivet = "https://github.com/you/rivet-packages.git"
```

```text
$ rivet publish dice
fetching the registry https://github.com/you/rivet-packages.git
published you/dice 0.2.0 to https://github.com/you/rivet-packages.git
a game with `[registry] rivet = "https://github.com/you/rivet-packages.git"` adds it: rivet add rivet:you/dice
```

It checks the package first, and a version once published never changes: raise `version` to publish again. A package that names a folder or a git address in its `[packages]` isn't published, since nobody else has that folder; name packages by registry. A git registry is pushed to with your own git sign-in, so a private repository is a private registry.

A game names the same `[registry]` in its `rivet.toml`, then adds from it with `rivet:`:

```text
$ rivet add my-game rivet:you/dice
fetching the registry https://github.com/you/rivet-packages.git
fetching rivet:you/dice@0.2.0
added dice = "rivet:you/dice@0.2.0" to rivet.toml
a Rivet package: `use dice.{name}` reads packages/dice/lib.rivet
```

`rivet.lock` keeps the version and a hash of its files, so the game builds without the registry, and a file changed in the registry is refused.

## Luau already in the place

A game that grows out of a Luau one, or that uses a module someone keeps in the place, names it by its path from `@game/`. When the module's Luau is in the game's `place/` folder, Rivet reads its own types: each function's annotations, what the module gives back, its `export type`s, and the modules it requires.

```luau
-- place/ReplicatedStorage/Pets/Types.luau
export type Mood = "Happy" | "Hungry"

export type Food = {
	Name: string,
	Bites: number,
	Treat: boolean?,
}

export type Spot = BasePart | Model

export type Pet = {
	Name: string,
	Bites: number,
	Home: Spot?,

	GetMood: (Pet) -> Mood,
	Feed: (Pet, food: Food) -> boolean,
}

return nil
```

```luau
-- place/ReplicatedStorage/Pets/init.luau
local Types = require(script.Types)

local Pets = {}

local function GetMood(self: Types.Pet): Types.Mood
	return if self.Bites >= 3 then "Happy" else "Hungry"
end

local function Feed(self: Types.Pet, food: Types.Food): boolean
	self.Bites += if food.Treat then food.Bites * 2 else food.Bites
	return true
end

function Pets.new(name: string): Types.Pet
	return {
		Name = name,
		Bites = 0,
		GetMood = GetMood,
		Feed = Feed,
	}
end

return Pets
```

```rivet,new
use "@game/ReplicatedStorage/Pets" as pets
use "@game/ReplicatedStorage/Pets/Types" as types

fn feed(pet: types.Pet) -> types.Mood {
    pet.Feed(Name: "bone", Bites: 1)
    pet.Feed(types.Food(Name: "biscuit", Bites: 1, Treat: true))
    pet.GetMood()
}

let rex = pets.new("Rex")
print(feed(rex))
```

- `pets.new("Rex")` is checked against `name: string`, and gives a `types.Pet`. A module that gives back one function is called by its name.
- An `export type` is named after the module: `types.Pet`. A table type is read and built by field name, as a struct is: `types.Food(Name: "biscuit", Bites: 1)`. A method that takes one table takes its fields too: `pet.Feed(Name: "bone", Bites: 1)`.
- A function field whose first value is the type itself is a method, called with a dot. Rivet writes Luau's colon: `pet:Feed({ Name = "bone", Bites = 1 })`.
- `"Happy" | "Hungry"` is a string. `BasePart | Model` is the class both are, a `PVInstance`, and `Instance & { Head: Part }` is an `Instance`.
- A type Rivet can't hold is `any`, and `rivet doc` says why. A value the module doesn't type, such as `Pets.Gate = workspace:FindFirstChild("Gate")`, isn't read: using it says so, and its fix is a type in the Luau, `Pets.Gate = workspace:FindFirstChild("Gate") :: Part`.

`rivet doc` shows what Rivet read:

```text
$ rivet doc my-game types.Pet
data type types.Pet, `export type Pet` in place/ReplicatedStorage/Pets/Types.luau
    types.Pet.Bites: number
    types.Pet.Feed(food: types.Food) -> bool
    types.Pet.GetMood() -> string
    types.Pet.Home: PVInstance?
    types.Pet.Name: string
```

A wrong call is an error that names the Luau type: `pet.Fed(...)` is "types.Pet has no method `Fed`", and `Bites: "two"` is "`Bites` of types.Food is number, and this is string". A test that calls a Luau module runs only on Roblox, with `rivet test --roblox`.

A module the place holds and the game's folder doesn't, such as one built in Studio, is named with what the game uses of it written out:

```rivet,new
use "@game/ServerScriptService/Modules/ShopManager" as shop {
    fn init()
    fn applyUpgrades(player: Player, character: Model)
    let VERSION: string
}

shop.init()
print(shop.VERSION)
```

Calls are checked against what you wrote. When the game starts, it stops at once if the module is missing or lacks one of those names, naming the module. It takes and gives Luau's own values, so no struct, enum, set or Result of Rivet's.

A module that starts itself when required, and that the game calls nothing of, is named by its path alone. The server requires each as the game starts, in the order written:

```rivet,new
use "@game/ServerScriptService/RoundHandler"
use "@game/ServerScriptService/Chat/FilterDead"
```

A module that starts itself when required, and that the game calls nothing of, is named by its path alone. The server requires each as the game starts, in the order written:

```rivet,new
use "@game/ServerScriptService/RoundHandler"
use "@game/ServerScriptService/Chat/FilterDead"
```

## Rivet from Luau

Luau that stays, beside a game moving to Rivet, uses the game's files with their types. That is Luau under `place/`, or a script only Studio holds, which `rivet.toml` then says:

```toml
[place]
luau = true
```

Any other game's files are closed, which lets Rivet write its structs the fastest way: a script that requires one stops, and the error gives these two lines. For an open file Rivet writes a typed module beside `main` for each file but `main.rivet`, `ServerScriptService.Rivet.shop` for `shop.rivet`. It gives the file's `pub` functions, its structs' and enums' functions, and an enum's cases when they hold no values. Its `pub` structs and enums are its types:

```luau
--!strict
local shop = require(game.ServerScriptService.Rivet.shop)

local bag: shop.Bag = shop.Bag.full()
print(shop.buy(bag, { "Sword" }))
print(shop.rarity({ "Shield", 20 }) == shop.Rarity.Rare)
```

Studio checks each call as Rivet does, and so do luau-analyze and luau-lsp on `build/luau/`. From [`tests/requires/wrong.luau`](../../tests/requires/wrong.luau):

```luau
--!strict
local shop = require("./shop")
local money = require("./shared/money")

local bag: shop.Bag = {
	coins = "forty",
	items = {},
}
print(shop.buy(bag))
```

```text
wrong.luau(6,10): TypeError: Expected this to be 'number', but got 'string'
wrong.luau(9,7): TypeError: Argument count mismatch. Function expects 2 arguments, but only 1 is specified
```

A struct is a table of its fields by name, an enum whose cases hold no values is a number from 0, and a case with values is a table, its name first: `{ "Shield", 20 }`. A remote, an event, a test and a generic function stay Rivet's, and so do saved, player, tag, entity and generic structs. The game runs once, whichever requires it first.

## Where it is in the reference

[language.md, Packages](../../language.md#packages), and the [commands](../reference/commands.md#rivet-add-project-package-as-name).
