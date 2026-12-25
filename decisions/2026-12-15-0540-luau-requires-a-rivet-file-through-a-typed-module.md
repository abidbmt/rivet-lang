2026-12-15  Luau code requires a Rivet file through a typed module Rivet writes beside `main`
  before:  -- Luau in the place could not reach Rivet's code: `main` gave nil
           local main = require(game.ServerScriptService.Rivet.main)   -- nil
  after:   -- shop.rivet
           pub struct Bag {
               coins: int = 40
               items: [Item] = []

               fn spend(self, n: int) -> bool { ... }
           }

           pub fn buy(bag: Bag, item: Item) -> string { ... }

           -- ServerScriptService.Rivet.shop, which Rivet writes
           --!strict
           export type Bag = {
           	coins: number,
           	items: { Item },
           }

           local shop: {
           	buy: (bag: Bag, item: Item) -> string,
           	Bag: {
           		spend: (self: Bag, n: number) -> boolean,
           	},
           } = (require("./main") :: any)["shop"]

           return shop

           -- Luau that uses it, checked by Studio, luau-analyze and luau-lsp
           --!strict
           local shop = require(game.ServerScriptService.Rivet.shop)
           local bag: shop.Bag = { coins = "forty", items = {} }
           -- TypeError: Expected this to be 'number', but got 'string'
  why:     P22, plan step 21. Luau has no declaration file for a module: a definition file only `declare`s globals (Luau 0.750, Analysis/src/Frontend.cpp, Mode::Definition), so the types must travel in Luau a requirer reads. Gleam, the rival that writes types for another language's code, writes a `.d.mts` beside each `.mjs` with the module's public functions and types (compiler-core/src/javascript/typescript.rs, 59c41b2); this is that shape in the only form Luau has, a module. Requiring `main` alone would not do: Luau infers a `--!nocheck` module's types from its annotations, and `main`'s are for native code, `bag: {any}`, so `main.shop.buy({ coins = "forty" })` passed luau-analyze (checked 2026-12-15). A module a file, at the file's path (`Rivet.shared.money`), matches `use shared.money.{short}` and keeps two files' names apart. It gives `pub` functions, structs' and enums' functions, and the cases of an enum without values, which are numbers; its `pub` structs and enums are `export type`s. A struct that crosses to Luau keeps its cases in tables, as one a remote carries does, so it is the table Luau writes. It costs one table read when required and nothing after. Proof: compiler/tests/requires.rs builds a game at -O0 and -O1, luau-analyze passes `--!strict` Luau that calls every kind of export and `luau` runs it, and it reports all five wrong calls in wrong.luau; tests/requires/roblox.luau printed the same on real Roblox (place 91749230632284, version 19). Left: `pub let` and `pub var`, generic functions, remotes and events, case constructors of an enum with values, and the client's typed modules on disk.
           Since 2026-12-25 only a game with Luau of its own gets them: 2026-12-25-1830-a-plain-struct-is-an-array.md.
  undo:    easy: luau/exports.rs, `check.rs` `exports`, `Program::exports`; `main` gives nil again
