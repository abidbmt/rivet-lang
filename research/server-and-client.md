# Server and client code: every tool in the collection for pains 14 and 15

Read on 2026-12-14. Pain 14: "Server and client code mix, and calling the wrong side fails only at run time." Pain 15: "Code shared by server and client is duplicated or split awkwardly." The census ([census.md](census.md)) puts three projects under pain 14, Flamework, ProviderService and rogen, and rogen alone under 15. Their rivals are every tool in the collection that splits a game into server and client code: roblox-ts, whose compiler checks imports; Knit, the Luau framework Flamework's users come from; Alloy; Loom; and the other 27 frameworks of [frameworks.md](frameworks.md). Eight ran on the same game, beside Rivet: Luau by hand as the bar, rogen, Knit, roblox-ts by hand, Flamework, ProviderService and Alloy. Loom and the 27 were read; [the rest](#the-rest-read-and-not-run) says why. In the ranking pain 14 is 30th of 40 and pain 15 is 40th, the last: games spend 0.2% of their bug fixes on the wrong side, and none on shared code ([ranking.md](pains/ranking.md)).

The answer first:

- **A client that calls the server's code, and shared code that reads the server's: Rivet, roblox-ts and rogen's lint rule catch both before the game runs. Knit, Flamework, Alloy and Luau by hand catch neither.** The client adds coins it should not:

  ```rivet
  client {
      if let me = Players.LocalPlayer {
          add_coins(me, 1000)
      }
  }
  ```
  ```
  main.rivet:13:9: error: `add_coins` runs on the server, and this runs on the client
  ```
  ```ts
  import { addCoins } from "server/coins";
  addCoins(Players.LocalPlayer, 1000);
  ```
  ```
  src/client/main.client.ts:9:26 - error TS roblox-ts: Cannot import a server file from a shared or client location!
  ```
  rogen's rule says `client code requires server code: ServerScriptService.Shop.Coins`. Flamework compiles the same mistake written through its injection, and fails when the game runs: "Could not find constructor for server/services/coins@CoinsService". ProviderService fails when the game runs too: `getProvider("CoinsService")` on a client raises `ServiceTypeMismatchError`.
- **A Roblox member that only one side has: no tool that ran catches it, Rivet included.** A client that opens a data store, and a server that reads `Players.LocalPlayer`, check clean in all eight:

  ```rivet
  client {
      if let store = DataStoreService.GetDataStore("coins") {   -- only a server may
          print(store.Name)
      }
  }

  on Players.PlayerAdded |player| {
      if let me = Players.LocalPlayer {                          -- nil on a server: skipped without a word
          print(me.Name)
      }
  }
  ```
  On a real server `Players.LocalPlayer` is nil and `.Name` stops the script: `attempt to index nil with 'Name'` ([bench/sides-roblox.out](bench/sides-roblox.out)). Rivet types it `Player?`, so its server skips the block instead. Roblox publishes no side tag for a member; the side is in the docs' prose. Loom, read and not run, keeps a list by hand: 2 classes and 18 members, each checked against the docs, and reports a use from the wrong side.
- **Alloy's `@cfg(server)` does nothing on the wrong side, without a word.** A shared function that grants coins, called on the client, checks clean; its built Luau opens with `if not (__alloy.cfg.server()) then return end`. One that returns a value raises instead. A client importing `@server/coins` is not caught.
- **rogen's rule does not run on today's Lute.** As its docs publish it, on Lute 1.0.1-nightly.20261214 it stops with `require_boundaries.luau:130: table index is nil`: Lute's syntax tree changed under it. Two reads changed, it runs, and catches both A and B.
- **Shared code costs Rivet nothing to place: 4 files and no config, against 5 to 9 files and 12 to 76 lines of config.** A function with neither mark runs on the side that calls it, and the build puts it in each side that does. But a table cannot be shared: a `let` of a map lives on the server, so the prices became a `match`.

  ```rivet
  let PRICES: [string: int] = ["Sword": 50, "Bow": 30]
  ```
  ```
  main.rivet:4:20: error: `PRICES` lives on the server, and this runs on the client
  ```
- **Speed: Rivet checks the shop in 9 ms; the others take 1.0 to 1.7 s.** Each time is the whole check, from starting the tool.
- **Reliability: tests on the side checks are few.** Loom 18, Alloy 10 on `@cfg`, roblox-ts 1, Rivet 3 case files, rogen's rule none. Flamework, its networking and Knit have no tests at all; Knit is no longer maintained.

How it was measured. The game is a shop: shared code holds the prices and `canAfford`; the server keeps each player's coins, a sale factor and the remote that buys; the client asks to buy a bow. It is written eight times, the same in each ([bench/sides/](bench/sides/)): in Luau as a Rojo project, as a rogen feature folder, with Knit, in roblox-ts, with Flamework and its networking, with ProviderService, in Alloy and in Rivet. Four mistakes, each made in a fresh copy as each tool's own docs write the code:

| | Mistake |
|---|---|
| A | the client calls the server's code that adds coins |
| B | shared code reads the server's sale factor |
| C | the client opens a data store, which only a server can |
| D | the server reads `Players.LocalPlayer`, which only a client has |

Each copy was then checked the way its tool checks before the game runs: luau-lsp 1.71.0 `analyze` on a Rojo 7.7.1 sourcemap for Luau and Knit; `rogen check`, its own sourcemap, `analyze`, and its boundary rule on Lute for rogen; `rbxtsc` (roblox-ts 3.0.0, with Flamework's transformer where it is used); `alloy flux`; `rivet build`. Every tool ran with no network. The clean shop's check is the median of 3 runs. Knit's packages came from their clones, where Wally would put them. The driver is [bench/sides.py](bench/sides.py); the numbers are in [bench/sides.out](bench/sides.out).

## The four mistakes

| Tool | A, client calls server | B, shared reads server | C, client opens a data store | D, server reads `LocalPlayer` |
|---|---|---|---|---|
| Luau by hand | not found | not found | not found | not found |
| rogen 2.0.0-rc.3, its rule on Lute | found | found | not found | not found |
| Knit 1.7 | not found | not found | not found | not found |
| roblox-ts 3.0.0 by hand | found | found | not found | not found |
| Flamework 1.3.2 | not found | not found | not found | not found |
| ProviderService 1.0.0 | not found | found, by roblox-ts | not found | not found |
| Alloy 0.3.0-rc.2 at `3e4db56` | not found | not found | not found | not found |
| Rivet | found | found | not found | not found |

What each says when it finds one:

```
rogen      error[require_boundaries]: client code requires server code: ServerScriptService.Shop.Coins
           error[require_boundaries]: shared code requires server code: ServerScriptService.Shop.Sale
roblox-ts  src/client/main.client.ts:9:26 - error TS roblox-ts: Cannot import a server file from a shared or client location!
           src/shared/shop.ts:1:22 - error TS roblox-ts: Cannot import a server file from a shared or client location!
Rivet      main.rivet:13:9: error: `add_coins` runs on the server, and this runs on the client
           shop.rivet:16:28: error: `factor` lives on the server, and this runs on the client
```

**Why roblox-ts catches A and B.** It reads the Rojo project to learn where each file lands, and refuses a value import of a file that lands on the server from one that does not ([createImportExpression.ts#L182-L191](https://github.com/roblox-ts/roblox-ts/blob/68648b0c633ef1016009aec7521b528f648ba656/src/TSTransformer/util/createImportExpression.ts#L182-L191), [diagnostics.ts#L221-L224](https://github.com/roblox-ts/roblox-ts/blob/68648b0c633ef1016009aec7521b528f648ba656/src/Shared/diagnostics.ts#L221-L224)). It skips `import()`, "as the call may be guarded by runtime RunService checks". An import of a type alone is dropped before the check, which is why Flamework's injection passes.

**Why Flamework catches neither.** A `@Service` registers only on the server and a `@Controller` only on the client ([flamework.ts#L368-L386](https://github.com/FireTS/rbxts-flamework/blob/454537d71ecb25f3ec71d5dc54d4fbbe8ec29201/src/flamework.ts#L368-L386)). A controller that asks for a service in its constructor imports only its type, and the transformer writes its name into the controller:

```luau
Reflect.defineMetadata(ShopController, "flamework:parameters", { "server/services/coins@CoinsService" })
```

On the client no service of that name is registered, so the game stops when it starts the controller: "Could not find constructor for ${dependencyId} while constructing ${ctor}" ([modding.ts#L500](https://github.com/FireTS/rbxts-flamework/blob/454537d71ecb25f3ec71d5dc54d4fbbe8ec29201/src/modding.ts#L500)). `Dependency<SaleService>()` in shared code is the same. Flamework's networking gives `undefined` for the server's half on a client, and the client's on a server ([createNetworkingEvent.ts#L24-L27](https://github.com/rbxts-flamework/networking/blob/3bd58cd0c722f7ebbe839e72395967df0fb9b1ab/src/events/createNetworkingEvent.ts#L24-L27), [#L43-L46](https://github.com/rbxts-flamework/networking/blob/3bd58cd0c722f7ebbe839e72395967df0fb9b1ab/src/events/createNetworkingEvent.ts#L43-L46)), typed as if it were there.

**ProviderService** names each provider by a string and its side when it is made, and checks the side when one is asked for, as the game runs ([init.luau#L264-L271](https://unpkg.com/browse/@rbxts/providerservice@1.0.0/out/init.luau#L264-L271)):

```luau
elseif expectedType == ProviderServiceType.Server and RunService:IsClient() then
	error(ServiceTypeMismatchError.new(name, ProviderServiceType.Server, ProviderServiceType.Client))
```

B is found only because its shared file imports the server's file as a value, which roblox-ts refuses.

**Knit** returns its server half or its client half by `RunService` when it is required ([init.luau#L3-L11](https://github.com/Sleitnick/Knit/blob/bb1ecf3dea69ca89147b9abe802a8c14399cb5e5/src/init.luau#L3-L11)). `Knit.GetService` on the client returns `{[any]: any}` ([KnitClient.luau#L61-L63](https://github.com/Sleitnick/Knit/blob/bb1ecf3dea69ca89147b9abe802a8c14399cb5e5/src/KnitClient.luau#L61-L63), [#L285](https://github.com/Sleitnick/Knit/blob/bb1ecf3dea69ca89147b9abe802a8c14399cb5e5/src/KnitClient.luau#L285)), so `ShopService:AddCoins(...)` checks clean on the client and is nil when the game runs: only the service's `Client` table crosses.

**rogen** routes a file by a side's name in its path: a `server/` folder, a `client/` folder, or `@client` at the end of a file's name; the rest goes to `ReplicatedStorage/Shared` ([routing/index.mdx#L6-L19](https://github.com/LDGerrits/rogen/blob/1325cf64f436fb7284015bb1de30b57fc8339e71/docs/content/docs/v2/routing/index.mdx#L6-L19)). So one feature folder holds both sides. Its own `rogen check` checks the config and the project files; the side check is a Lute rule its docs give, to download and run ([linting.mdx#L10](https://github.com/LDGerrits/rogen/blob/1325cf64f436fb7284015bb1de30b57fc8339e71/docs/content/docs/v2/linting.mdx#L10)). The rule reads the sourcemap and lets server and client require shared code and their own side only ([require_boundaries.luau#L25-L29](https://github.com/LDGerrits/rogen/blob/1325cf64f436fb7284015bb1de30b57fc8339e71/docs/public/lint/require_boundaries.luau#L25-L29), [#L146-L147](https://github.com/LDGerrits/rogen/blob/1325cf64f436fb7284015bb1de30b57fc8339e71/docs/public/lint/require_boundaries.luau#L146-L147)). It was written on 2026-10-31 and has no tests, and the docs install Lute unpinned. On Lute 1.0.1-nightly.20261214 it stops at [#L130](https://github.com/LDGerrits/rogen/blob/1325cf64f436fb7284015bb1de30b57fc8339e71/docs/public/lint/require_boundaries.luau#L130): Lute's syntax tree no longer wraps an item of a list in `.node`, and a string's token is now `.value`, not `.token`. The bench ran a copy with those two reads changed and nothing else ([bench/sides/require_boundaries.luau](bench/sides/require_boundaries.luau), MIT). A `require` built from `game:GetService(...)` is followed, so the rule is as good as the sourcemap.

**Alloy** has no check on which side a file imports from: `@server/coins` imported into a client file checks clean. Its `@cfg(server)` marks code for one side, and "A shared module loads on both sides, so the build removes no form for these. Each condition is a read of RunService when the code runs" ([table.rs#L508](https://github.com/alloy-luau/alloy/blob/3e4db567de5d85ca7a237647ac369c215ed29459/crates/alloy/src/docs/table.rs#L508)). A function with nothing to give returns at once on the wrong side; one that gives a value raises ([attributes.rs#L2638-L2653](https://github.com/alloy-luau/alloy/blob/3e4db567de5d85ca7a237647ac369c215ed29459/crates/alloy/src/desugar/attributes.rs#L2638-L2653)). The bench's probe, a shared `@cfg(server)` function that grants coins, called from the client:

```
alloy flux: 0 errors
built:      if not (__alloy.cfg.server()) then return end granted[player] = (granted[player] or 0) + amount
```

The client asks; nothing happens; nothing says so. The function's body still ships to every client.

**C and D.** Roblox says a data store is the server's: "Data stores can only be accessed by game servers, so you can only use `Class.DataStoreService` within a `Class.Script` or a `Class.ModuleScript` that is used by a `Class.Script`" ([DataStoreService.yaml#L12-L15](https://github.com/Roblox/creator-docs/blob/f1ece7cb80df667ec3578df1f85fd4581a167278/content/en-us/reference/engine/classes/DataStoreService.yaml#L12-L15)). `Players.LocalPlayer` is a client's: "For the server, on which `Class.Script` objects run their code, this property is `nil`", yet the same entry types it `Player`, not optional ([Players.yaml#L154-L159](https://github.com/Roblox/creator-docs/blob/f1ece7cb80df667ec3578df1f85fd4581a167278/content/en-us/reference/engine/classes/Players.yaml#L154-L159)). The docs' tags (`NotReplicated`, `Yields`, capabilities such as `DataStore` and the rest) name no side, and neither does the API dump, so every type file built from them leaves both mistakes to the game. Rivet's API types `LocalPlayer` as `Player?` (`compiler/roblox/api.txt`, from Studio 0.750), so its server must write `if let` or `??`, and then skips the code. The real server's answer, from a Luau execution task on the test place:

```
RunService:IsServer() true, IsClient() false
Players.LocalPlayer nil
Players.LocalPlayer.Name: ok false, TaskScript:9: attempt to index nil with 'Name'
```

Open Cloud runs Luau on a server only, so C was not run: no client can be started from here.

## What sharing code costs

The same shop, as each tool lays it out. Lines are lines with code; config is the project files the tool reads (`default.project.json`, `default.rogen.json`, `tsconfig.json`, `alloy.toml`, `package.json`).

| Tool | Files | Lines | Lines of config | Where shared code goes | The remote that buys |
|---|---|---|---|---|---|
| Luau by hand | 5 | 53 | 17 | `src/shared`, mapped to ReplicatedStorage by the project file | made by name on the server, `Instance.new("RemoteEvent")`; found by name on the client, `WaitForChild("Buy")` |
| rogen | 5 | 53 | 12 | anything in the feature folder not under `server/` or `client/` | as by hand |
| Knit | 5 | 56 | 18 | `src/shared`; a service's `Client` table is what crosses | `ShopService.Client:Buy` on the server; on the client, `Knit.GetService("ShopService")` by name, after `Knit.Start()` |
| roblox-ts | 5 | 38 | 54 | `src/shared` | as by hand |
| Flamework | 9 | 63 | 76 | `src/shared`, and a service or controller per side | three files: `shared/network.ts` declares it, `server/network.ts` and `client/network.ts` each make their half |
| ProviderService | 6 | 54 | 54 | `src/shared`, and a registry of providers by name | as by hand |
| Alloy | 7 | 47 | 42 | the `shared` mount in `alloy.toml` | `export remote Buy(item: string) from client`, in `shared/net.aly` |
| Rivet | 4 | 39 | 0 | any file: a `fn` with neither mark runs on the side that calls it | `pub server remote fn buy(player: Player, item: Item)`, beside the coins it changes |

Rivet's build put each name where it is used ([bench/sides.out](bench/sides.out), "lands"): `can_afford` in both the server's script and the client's, `add_coins` and `factor` in the server's alone. Every other tool that ran places code by the folder its file is in, and a function in shared code ships to both sides, whoever calls it.

What Rivet cannot share is a table. A top-level `let` is on both sides only when it is a number, a string, a bool or an enum, built from parts the same on each side ([check.rs#L10645-L10658](../compiler/src/check.rs#L10645-L10658)); a map, a list or a struct is the server's. The other seven share a table as it is:

```luau
Shop.PRICES = { Sword = 50, Bow = 30 } :: { [string]: number }
```
```
export const PRICES: { [string]: number } = { Sword = 50, Bow = 30 }
```

In Rivet the shop wrote the prices as a function of an enum, which works because the items are known:

```rivet
pub fn price(item: Item) -> int {
    match item {
        Sword => 50
        Bow => 30
    }
}
```

A table read by name, such as a shop of 200 items from a file, is written twice, `let` for the server and `client let` for the client, which is pain 15 itself. A `let` map can be changed in place (`PRICES["Bow"] = 30` builds), so each side would hold its own copy and they could part.

## The rest, read and not run

| Project | What it does | Why not run |
|---|---|---|
| Loom (rbx-loom `bb72088`), a language that compiles to Luau | `[realms]` in its config maps folders to `shared`, `client` or `server`, and an import across is an error: "A client module cannot import a server one." ([README.md#L2689-L2690](https://github.com/rbx-loom/loom/blob/bb72088aea2f94140928710ff536daa98a60b197/README.md#L2689-L2690), [ModuleGraph.cs#L244-L256](https://github.com/rbx-loom/loom/blob/bb72088aea2f94140928710ff536daa98a60b197/Loom.Core/Modules/ModuleGraph.cs#L244-L256)). `[server]` and `[client]` narrow one declaration in a shared module ([Resolver.Modules.cs#L507-L522](https://github.com/rbx-loom/loom/blob/bb72088aea2f94140928710ff536daa98a60b197/Loom.Core/Resolving/Resolver.Modules.cs#L507-L522)). Roblox's own one-side members are marked from a list kept by hand: "Roblox publishes nothing that says 'client-only'/'server-only' ... so this is seeded entirely by hand against creator docs" ([realm.toml#L1-L4](https://github.com/rbx-loom/loom/blob/bb72088aea2f94140928710ff536daa98a60b197/Loom.TypeGenerator/Data/realm.toml#L1-L4)): `DataStoreService` and `MessagingService` whole, and 18 members, among them `Players.LocalPlayer`, `RunService.RenderStepped` and each remote's halves. A use from the wrong side: "'{name}' is {side}-only, so {side} code cannot access it." ([TypeChecker.Panics.cs#L95-L114](https://github.com/rbx-loom/loom/blob/bb72088aea2f94140928710ff536daa98a60b197/Loom.Core/TypeChecking/TypeChecker.Panics.cs#L95-L114)). On paper it catches all four mistakes. 18 tests on realms. | It builds with .NET 10, which this machine lacks, and its release page could not be reached from here. |
| 19 frameworks of [frameworks.md](frameworks.md) | Each picks a side when the game runs, by `RunService`: Knit, deknit, Leaf, ModuleLoader, Quill, Hermes, Nuclear, sapphire, Hydrogen, Prvd 'M Wrong, Order, Loren, @rbxts/knit, Proton and TGFramework use the server's half or the client's. Chief, Bootstrapper and Crochet stop with a message on the wrong side: Chief's "BadCall: Lifecycles.Local.{key} is client-only (accessed on the server)" ([init.luau#L327](https://github.com/ryancundiff/chief/blob/9b686782f096eb18149e1dcfe05c63c8d4eee7d3/packages/lifecycles/src/init.luau#L327)), Crochet's "CrochetServer can only be used on the Server!" ([index.ts#L26-L38](https://github.com/TheNickmaster21/crochet/blob/a4c31a4fcf0df4834c838d512515d72426df7d39/src/index.ts#L26-L37)). artwork's client lifecycles return at once on a server ([lifecycles.luau#L7](https://github.com/ratplier/artwork/blob/b7e4a107bae20702a408ef20c58b3739e8683af3/lib/lifecycles.luau#L7)). | All of it happens when the game runs, so the shop's mistakes would check clean in each, as in Knit. Each line is below. |
| 8 frameworks of [frameworks.md](frameworks.md) | RbxUtil's Loader, Lumin, Moonlets' Bootloader, wirebox, Modula, Allure, Nevermore's ServiceBag and @rbxts/loader never read `RunService`: the folder a module is in decides. | Nothing to run for a side. |

Where each of the 19 reads the side: Knit [init.luau#L3](https://github.com/Sleitnick/Knit/blob/bb1ecf3dea69ca89147b9abe802a8c14399cb5e5/src/init.luau#L3); deknit [init.luau#L15](https://github.com/isophes/deknit/blob/77a49662f284c157091ea93ba2f396302b82272d/src/init.luau#L15); Leaf [init.luau#L75](https://github.com/AlexeyLegasov63/leafframeworkrbx/blob/b9d798d1f0d6adde186d24f6f5da6cc97a8b152a/src/init.luau#L75); ModuleLoader [init.luau#L48](https://github.com/Distracted-Games/ModuleLoader/blob/0f10d2042812440a061d16708ce1c73e74c09ebd/src/ModuleLoader/init.luau#L48); Quill [init.luau#L36](https://github.com/featherfall-org/quill/blob/468a0eed8d420300d01c5517c131cd0e5c7ef2f5/crates/rblx_lifecycles/lib/init.luau#L36); Hermes [networking.luau#L4](https://github.com/froststarinteractive/hermes/blob/4245e0908b0ac65f10a0f1f25f8a108b70e2fbd8/src/networking.luau#L4), [loader.luau#L23](https://github.com/froststarinteractive/hermes/blob/4245e0908b0ac65f10a0f1f25f8a108b70e2fbd8/src/loader.luau#L23); Nuclear [init.lua#L27](https://github.com/isophes/Nuclear/blob/775a07ac44847fec3e6f4e7caefe5830e831370e/src/init.lua#L27); Bootstrapper [init.luau#L558](https://github.com/LDGerrits/Bootstrapper/blob/ccc0cb870e7d2951fa13155a5e28f3592cb3e0c5/src/init.luau#L558); sapphire [init.luau#L20](https://github.com/Mark-Marks/sapphire/blob/f042f351f36f2bed69eb83d56dddbd99afda35c9/crates/sapphire-lifecycles/lib/init.luau#L20); Hydrogen [init.luau#L48](https://github.com/teamhydrogen/hydrogen/blob/a9f70c952a908eafbc627811a27e4d7eb9cd0c07/src/Lifecycles/init.luau#L48); Prvd 'M Wrong [init.luau#L34](https://github.com/prvdmwrong/prvdmwrong/blob/a935ae239ab70c6db3b8d131870b752724617086/packages/rbx-lifecycles/init.luau#L34); Order [init.lua#L492](https://github.com/nxtlvlrbx/cyclone/blob/d3aa718185cb6c2a38e441e75189963731c8e448/src/framework/init.lua#L492); Loren [init.luau#L18](https://github.com/fabideveloper/Loren-Framework/blob/650154a286f9235e758002b514ce4170a50de7d6/cli/project/loren/shared/init.luau#L18); @rbxts/knit [init.lua#L5](https://github.com/osyrisrblx/rbxts-knit/blob/2555e7439edf4fd7790d88ea235b9f8bbab80f86/Knit/init.lua#L5); Proton [net.ts#L121](https://github.com/Sleitnick/rbxts-proton/blob/5adb1582a53465254e2da73ad17badebad71a191/src/net.ts#L121); TGFramework [Services.ts#L80](https://github.com/TrizaCorporation/TGFramework-ts/blob/3308dcd580761f49971bc53adf3243ddd6ef36f4/src/Dependencies/Services.ts#L80).

## Reliability

From `scripts/reliability.py --any-language`, at the commit read; ProviderService is on npm only.

| Library | Language | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | Notice | npm a month |
|---|---|---|---|---|---|---|---|---|---|---|---|
| [LDGerrits/rogen](https://github.com/LDGerrits/rogen) | TypeScript | 57,565 | 5,497 | MIT | 2026-12-14 | 3,095 | 4 | 275 of 2451 | yes |  |  |
| [roblox-ts/roblox-ts](https://github.com/roblox-ts/roblox-ts) | TypeScript | 15,919 | 1,141 | MIT | 2026-10-01 | 93 | 47 | 376 of 2530 | yes |  | 28,476 |
| [FireTS/rbxts-flamework](https://github.com/FireTS/rbxts-flamework) | TypeScript | 867 | 0 | MIT | 2025-09-03 | 0 | 3 | 10 of 120 | none |  | 11,762 |
| [FireTS/rbxts-transformer-flamework](https://github.com/FireTS/rbxts-transformer-flamework) | TypeScript | 4,562 | 0 | MIT | 2025-09-03 | 0 | 4 | 42 of 183 | none |  | 7,929 |
| [rbxts-flamework/networking](https://github.com/rbxts-flamework/networking) | TypeScript | 894 | 0 | MIT | 2025-09-03 | 0 | 2 | 5 of 68 | none |  | 8,130 |
| [@rbxts/providerservice](https://www.npmjs.com/package/@rbxts/providerservice) | | npm only | | ISC, in package.json | 2025-12-09 (1.0.0) | | | | |  | 27 |
| [Sleitnick/Knit](https://github.com/Sleitnick/Knit) | Luau | 720 | 0 | MIT | 2024-07-31 | 0 | 36 | 34 of 413 | no | no longer maintained |  |
| [osyrisrblx/rbxts-knit](https://github.com/osyrisrblx/rbxts-knit) | Luau | 2,251 | 0 | None; package.json says MIT | 2021-08-19 | 0 | 5 | 6 of 70 | none |  | 189 |
| [alloy-luau/alloy](https://github.com/alloy-luau/alloy) | Rust | 168,046 | 3,337 | MIT | 2026-12-11 | 977 | 4 | 62 of 962 | yes |  |  |
| [rbx-loom/loom](https://github.com/rbx-loom/loom) | C# | 82,529 | 3,597 | Apache-2.0 | 2026-11-09 | 1,338 | 10 | 88 of 1220 | yes |  |  |

Tests on the side checks, by their names: Loom 18 (4 on imports, 6 on Roblox's members, 8 on the list and the types made from it); Alloy 10 on `@cfg` (`crates/alloy/tests/cfg.rs`); roblox-ts 1, a server-only package imported from shared code ([packageMounts.test.ts#L49-L60](https://github.com/roblox-ts/roblox-ts/blob/68648b0c633ef1016009aec7521b528f648ba656/tests/compiler/projectReference/packageMounts.test.ts#L49-L60)); rogen's rule none. Rivet's are case tests: [tests/cases/sides.rivet](../tests/cases/sides.rivet) makes 8 wrong-side errors, beside `entity-sides` and `made-below`, and 17 cases build a `client { }` block. Loom's list of Roblox members has one commit, 2026-08-31.

## So

1. **Rivet marks Roblox's one-side members, and a use from the wrong side is an error.** Start from Loom's list, Apache-2.0, 2 classes and 18 members, each checked against the creator-docs line it cites, and put the side in `compiler/roblox/api.txt` through `tools/roblox-api.py`. The game here:

   ```rivet
   client {
       if let store = DataStoreService.GetDataStore("coins") {
           print(store.Name)
       }
   }
   ```
   ```
   main.rivet:2:20: error: `DataStoreService` lives on the server, and this runs on the client
   ```
   `Players.LocalPlayer` read on the server becomes an error too, with the help the server needs: a player comes from the event or the remote that names one. It stops being `if let` that skips without a word.
2. **A top-level `let` of a map or list of plain values, that nothing changes, is on both sides, as a number is.** The build copies it into each side that reads it; a write into it keeps it the server's, as now. The shop's prices, today a `match` or written twice:

   ```rivet
   let PRICES: [Item: int] = [.Sword: 50, .Bow: 30]   -- before: the server's; after: both sides
   ```
3. **Keep deciding the side from the code, not the folder.** Every rival that ran decides it from where a file is: a folder, a mount, a Rojo path. Rivet's build placed `can_afford` in both scripts and `add_coins` in one with no config, and kept the remote beside what it changes; Flamework needs three files for one remote.
4. **Keep the side errors at build time, and nothing like `@cfg`.** Alloy's silent return, Knit's nil and Flamework's missing constructor all leave the mistake to a player.
