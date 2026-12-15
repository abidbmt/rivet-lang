# Screens: every library in the collection that answers pain 40

Read on 2026-12-14 for game 6, the screens, and widened the same day to all 208 projects the census ([census.md](census.md)) puts under pain 40, with speed and reliability. Pain 40: "Interface code is long chains of `Instance.new` and property sets, or a library such as React or Fusion. Keeping the screen in step with the game's state is done by hand." In games it is the first pain by code (37.7 lines in every 1,000) and by fixes (119 of 1,043, [pains/ranking.md](pains/ranking.md)). 46 libraries were run on the same three jobs, on Roblox and off it, and Rivet's own Luau beside them; the other 162 projects are listed at the end with why each was not. The choices it led to are in decisions.md, 2026-12-14, "An Instance's children go in a block after it", "A property follows what its value reads" and the entries after them.

The answer first:

- **Keeping a screen in step is where the libraries differ, by up to 430 times.** On Roblox one price changing in a mounted shop of 50 costs 2.6 µs by hand; 5.5 to 10 µs in katalyst and Vide; 44 to 134 µs in Chance, fluid, Seam, Rivet, miu, Fusion 0.2 and solid; 260 to 311 µs in Iris, react-lua and Fusion 0.3; 630 to 1,120 µs in Plasma, EgooE, yaruil and ink.
- **What a change costs is how much the library looks at for it.** Vide sets the source of the row that changed, and only that row's two text effects run. Fusion 0.3 walks all 50 rows and makes the changed one again. react-lua renders the shop again and compares 50 rows. Immediate mode runs the whole screen. katalyst is fast here only because the bench gives each price its own state, as code by hand does.
- **Rivet's own screens: level with code by hand on building and on one label, 28 times slower on a list.** On Roblox Rivet builds the shop in 1.7 ms (by hand 1.6, fluid 1.7, Vide 2.3) and sets the coins label in 2.6 µs (by hand 2.4, Vide 3.3). A price change costs 74 µs, beside Seam and fluid and seven times Vide, since Rivet walks all 50 rows, compares each item with its copy, and makes the changed row again: the risk plan.md named, now measured ("Rivet's own screens", below).
- **Building is mostly Roblox's own work.** A shop of 50 rows built and taken down costs 1.6 ms by hand and 1.4 to 1.7 ms through the builders (make, make-jsx, neomake, altmake), within the noise of code by hand; 1.7 ms in fluid and Rivet; 2.1 to 2.3 ms in Vide, miu and Seam; 2.5 to 3.6 ms in Fusion, yaruil, Chance, ink, react-lua, katalyst and Min; 4.9 to 9.8 ms in solid, Iris, EgooE and Plasma.
- **One value reaching one label costs 2.5 to 9.5 µs almost everywhere,** the state-only libraries included, against 2.4 by hand. react-lua costs 29 µs, since a set schedules a render; ink 17; Crate 70, since each `update` starts a thread.
- **Immediate mode costs every frame, even when nothing changes.** Off Roblox a frame of the idle shop costs 0.13 to 0.14 ms in miu, 0.25 to 0.33 ms in Iris and 0.9 to 2.3 ms in Plasma and EgooE; the others, Rivet among them, cost nothing that shows.
- **Seven libraries fail a job as their documentation writes it:** Vinum does not load, objecat makes no Instance, Min and katalyst don't bind what they say they bind, hotfusion's lists call a method it removed, jello runs on a client only, and Depot's README names fields its code doesn't read.
- **Few are tested.** react-lua, both Fusions, both Vides, Charm, Reflex, Roblox's signals, value-holders and action-journal have more test lines than code and run them in CI. 14 of the 36 with a repository have no tests at all. react-lua's public repository has had no commit since 2024-12-04.
- **None knows before the game runs what a property reads.** Each finds out at run time, by wrapping values in objects and calling functions. A compiler sees the reads in the code; Rivet uses that for a single label, not yet for a list's rows.

How speed was measured. Three jobs, each written the way the library's own documentation shows ([bench/screens.luau](bench/screens.luau), run by [bench/screens.sh](bench/screens.sh)):

- **shop**: a frame with a title and 50 rows (a frame, the item's name, its price), built from the game's list of items, then taken down.
- **coins**: a mounted label shows "Coins: n"; one job is one change of n reaching the label.
- **price**: the mounted shop; one job is one item's price changing in the game's list and reaching its row.

Each library is checked before it is timed: the labels must show the right text after a frame, and taking the shop down must leave nothing. A library that fails a job is named and not timed on it. Libraries that hold state only do the coins job, with the label set from their own subscription or effect; builders, which make a screen once and keep nothing in step, do the shop job. On Roblox each library runs in its own Luau execution task on a server of the test place, beside the same jobs by hand, so Instances, properties and the task scheduler are Roblox's own; nothing is drawn on a server, so drawing is in no number. A change counts once the deferred work it queued has run: the bench defers itself once after each change. Roblox stops a chain of more than 80 defers in one frame, so a timed run there makes 50 changes and waits a frame before the next. Roblox takes a script of at most 1,048,576 bytes and React alone is 3.6 MB, so each task holds only the modules the library loaded off Roblox, without comments. Off Roblox the same file runs under Luau 0.750 with the stand-in, interpreted and native; there the bench also times a frame with nothing changed, which a script on Roblox cannot time. Three full runs on Roblox on 2026-12-14 differed by up to a fifth on the shop job, a third on the coins job and two fifths on the price job (katalyst, the fastest after by hand); the tables are the last run, the one with Rivet in it. Rivet is [bench/screens.rivet](bench/screens.rivet), written as a game would write it, compiled at -O1 by `screens.sh`: a Rivet program is a module that returns nothing, so the script changes its last line to hand the bench its four functions, and nothing else.

## How each one writes a screen, and keeps it in step

Five families. Read at the commit or npm version named.

**Re-render and diff.** The screen is a function of the state, run again on a change; the new description is compared with the old and what differs is set.

| Library | A tree is written as | A change reaches the screen by | Lists |
|---|---|---|---|
| react-lua (jsdotlua `df4b407`), Roblox's port of React 17 | `e("TextLabel", props, children)`, rebuilt on each render | `useState`'s setter schedules a render; the component runs again, the reconciler diffs and sets what differs | keyed children, diffed; `React.memo` skips rows whose props are equal |
| yaruil (`@rbxts/yaruil` 0.1.2-alpha) | `createElement(class, props, children)` from a component function | a `createSignal` setter runs the component again and writes the new description over the mounted Instances | a table of children |

**Fine-grained, found at run time.** The tree is made once. Each value is an object; a property given a value, or a function that reads values, is bound, and only the bound properties that read a changed value are set again.

| Library | A tree is written as | A change reaches the screen by | Lists |
|---|---|---|---|
| Fusion 0.3 (dphfox `2790f7b`) | `scope:New "TextLabel" { Text = x, [Children] = {...} }` | `scope:Value`, `scope:Computed(function(use) ... end)`; a change marks dependents, and observers set the property again | `ForValues`, `ForPairs`, `ForKeys`; a change walks every row and runs the changed row's function again, so its Instances are made again |
| hotfusion (`@rbxts/hotfusion` 0.3.0-hotfusion.1), a fork of Fusion 0.3 | as Fusion 0.3; `scope:Value` returns a setter beside the value | as Fusion 0.3 | as Fusion 0.3, but its `For` still calls `Value:set`, which the fork removed: the price job fails |
| Fusion 0.2 (Dionysusnu `2c6b8ac`) | `New "TextLabel" { ... }`, no scopes | `Value`, `Computed(function() return x:get() end)`, tracked implicitly | `ForValues` with a cleanup function |
| Vide (centau `62d6750`), and littensy's fork (`92d7cb1`) | `create "TextLabel" { Text = fn, ... }`; a number key is a child | `source(v)`; a function as a property value is an effect that sets the property when a source it read changes | `indexes`, `values`; a change walks every index and sets the source of the one that changed, so only that row's effects run |
| Seam (MiaGobble `bc45faa`) | `New("TextLabel", { ... })` | `Value` (set with `.Value =`), `Computed(function(use) ... end)`; each state's own Changed signal, and a state with no Changed signal is read every frame | `ForPairs`, `ForValues` |
| fluid (ffrostfall `a7136dc`) | `create "TextLabel" { ... }`, as Vide | `source`, as Vide, but effects wait for fluid's own step, which runs on `PreRender`, an event only a client has; a server gets the step with `provide_scheduler` and calls it | `for_values` |
| Min (lettuce-magician `defe526`) | `Make("TextLabel", { ... })` | `State`, `Derive`; each change starts every subscriber with `task.spawn`. A bound property is not set until its state first changes, so a new row shows nothing: the price job fails | a loop when building; no list form |
| katalyst (miukyo `15e894f`) | `New "TextLabel" { ... }`, which returns a proxy of the Instance | a `State` given as a property is bound with `onChange`. A function given as a property runs once, though the README shows one as reactive; the bench gives each changing text its own `State` | `Children` from a `State` or function |
| Stream (TylerAtStarboard `6220318`) | none: "Stream is **not** a UI library" (README); `scope:Bind(instance) { Text = computed }` binds what the game made | `scope:Value`, `scope:Computed` | none |
| Chance (AlexeyLegasov63 `93b6c87`) | none: `fastHydrate(instance, { Text = function() ... end })` binds Instances the game made, with Charm's atoms | a function as a property runs again when an atom it read changes | `setChildren(atom, fn)` makes and destroys rows by key; a new value at a key keeps the row, so the bench's price labels read the list, and all 50 run again on a change |
| solid (`@rbxts/solid`, RsMan-Dev `85a4927`), SolidJS's model | JSX, which its TypeScript transformer writes as `createElement("instTextLabel", mergeProps({ Text = getter }), ...)` | `createSignal`; a getter as a property is an effect | `FastFor`; the bench builds the rows in a loop instead, with each price a getter that reads the list, so all 50 run again on a change |

**Immediate mode.** No state is kept in step: the whole screen's code runs every frame, and the library keeps or makes widgets by where they were called.

| Library | A tree is written as | Widgets are found again by | Lists |
|---|---|---|---|
| Iris (SirMallard `1043909`) | `Iris.Window({ "Shop" }) ... Iris.End()` each frame | the line that called them, and `PushId` | a loop |
| Plasma (Ukendio `f6cf72b`) | `Plasma.window("Shop", function() ... end)` each frame | `file:line`, and `useKey` | a loop |
| EgooE (CapedBojji `4a06c3f`), "iris-plasma" | Plasma's API | as Plasma | a loop |
| jello (ratplier `d8c36ea`) | `jello.window({ title = "Shop" }).with(function() ... end)` each step | the calling lines | a loop; it needs `Players.LocalPlayer` when it starts, so it runs on a client only, and every job fails on the bench's server |
| miu (revvy02 `f20afef`) | `Element("TextLabel", { id = "price", Text = ... })` each frame, over a tree it keeps | the `id`s; elements not visited in a frame are removed | a loop |
| ink (teamfireworks `f734770`) | the view returns text and shapes with their bounds, laid out by plain functions (`v_stack`, `h_stack`) | a renderer writes them to pooled Instances, setting only what changed | a loop |

**State only.** No Instances: a value or a store, and a way to hear that it changed. The bench sets the label from that.

| Library | State is | A change is heard through |
|---|---|---|
| Charm (littensy `af4eb52`); its forks `@rbxts/modded-charm` 1.0.2 (deprecated on npm) and `@rbxts/amulet` 0.3.0 | `atom(v)`, `computed(fn)` | `effect(fn)`, `subscribe` |
| Reflex (littensy `935f3e4`) | a producer: one table, changed by actions | `producer:subscribe(selector, listener)`, after a flush |
| signals (Roblox `2acb310`) | `createSignal`, `createComputed(function(scope) ... end)`; every read passes the scope | `createEffect` |
| luau-signals (maneetoo `9de2663`) | `signal`, `computed` | `effect` |
| Vinum (vinum-team `c51d500`) | `Source`, `Derived` in a scope | `Track`; it does not load (below) |
| ReactiveTable (Elentium `cd2acdd`) | a proxy table | `BindToKeyChanged`, and `Changed` signals |
| Val (TumbleWede `f495dab`) | `Val.new(v)`, `Val.calc(function(get) ... end)` | `:on(fn)` |
| Rotai (piquu `90bf606`) | `atom`, and `store.createStore(atom)` | `store:sub` |
| RoPinia (Faizdzn `32cf7ff`), Vue's Pinia | `defineStore(id, { state, getters, actions })` | each field's changed signal |
| BasicState (tech0tron `bba8345`) | `State.new(table)`, `:Set(key, v)` | `GetChangedSignal(key)` |
| Cascade (`@rbxts/cascade` 0.0.2) | a store with a derive function and actions | `subscribe` |
| Crate (`@rbxts/crate` 1.0.3-rc.1, Neohertz) | `Crate.new(table)`; `update` runs in a new thread | `onUpdate` |
| Depot (`@rbxts/depot` 1.8.1) | `Depot.new({ InitialState, Mutator })`, `dispatch` | `listen` |
| Rokux (`@rbxts/rokux` 0.0.5), rodux-remastered (`@rbxts/rodux-remastered` 1.2.1), Silo (`@rbxts/silo` 0.2.0, Sleitnick) | Redux: a reducer or actions, `dispatch` | `subscribe`, `Changed` |
| observer (`@rbxts/observer` 0.1.4), Android's LiveData | `MutableLiveData`, `setValue` | an `Observer` |
| action-journal (`@rbxts/action-journal` 1.0.2, R-unic) | a table changed by path, `setPath(path, v, reason)`, with a journal of changes | `whenPathChanged` |
| value-holders (`@rbxts/value-holders` 1.0.7, Bytebit) | `ValueHolder.create(v)`, `setValue` | `valueChanged` |

**Builders.** A function that makes an Instance from a table of properties and children, once.

| Library | Written as |
|---|---|
| make (`@rbxts/make` 1.0.6, Validark) | `Make("TextLabel", { Text = x, Children = {...} })` |
| altmake (`@rbxts/altmake` 0.1.5, zyrakia), neomake (`@rbxts/neomake` 1.0.2, Neohertz) | the same, with `Children` or `children` |
| objecat (`@rbxts/objecat` 1.1.1) | lowercased keys and `__children__`; it makes no Instance (below) |
| make-jsx (`@rbxts/make-jsx` 0.3.1) | `createElement(class, props, ...children)`, for JSX |

What each says, at its source:

- react-lua is React's own code: "ROBLOX upstream: https://github.com/facebook/react/..." heads each file. Its scheduler yields every `yieldInterval = 5` ms ([SchedulerHostConfig.default.luau#L65](https://github.com/jsdotlua/react-lua/blob/df4b4072e3aa78fc64850f8ca8b696084f305d75/modules/scheduler/src/forks/SchedulerHostConfig.default.luau#L65)).
- Fusion re-evaluates eager objects in creation order, "If objects are not executed in order of creations, then dynamic graphs may experience 'glitches'" ([Graph/change.luau#L69](https://github.com/dphfox/Fusion/blob/2790f7b6272bdf7cd0bbfee259a2f9d79ea20810/src/Graph/change.luau#L69)). A list change walks every row, reusing a row when its key is the same and invalidating its value when the value differs ([State/For/Disassembly.luau#L152](https://github.com/dphfox/Fusion/blob/2790f7b6272bdf7cd0bbfee259a2f9d79ea20810/src/State/For/Disassembly.luau#L152)).
- Vide: in `create`'s property table a function is an event handler when the property is an event, and otherwise "create implicit effect for property" ([apply.luau#L92](https://github.com/centau/vide/blob/62d6750b2eb59a9e96c9b2be70fe9059656b123a/src/apply.luau#L92)). `indexes` keeps one source per index and sets it only when `scope.value ~= v` ([indexes.luau#L78](https://github.com/centau/vide/blob/62d6750b2eb59a9e96c9b2be70fe9059656b123a/src/indexes.luau#L78)).
- Seam binds a state with a Changed signal to it, and any other to `UpdateSignals.OnFrameUpdate` ([StateManager.luau#L96](https://github.com/MiaGobble/Seam/blob/bc45faa36e2f059ca6fe25f7f7896c16a163abf6/src/Modules/StateManager.luau#L96)), which is `Heartbeat` on a server ([UpdateSignals.luau#L15](https://github.com/MiaGobble/Seam/blob/bc45faa36e2f059ca6fe25f7f7896c16a163abf6/src/Modules/UpdateSignals.luau#L15)).
- fluid steps on `RunService.PreRender:Wait()` ([init.luau#L53](https://github.com/ffrostfall/fluid/blob/a7136dc3c30345ab7bc6e02cd48a0fc686a6d72a/src/init.luau#L53)); `provide_scheduler` stops that and hands the step to the caller ([#L96](https://github.com/ffrostfall/fluid/blob/a7136dc3c30345ab7bc6e02cd48a0fc686a6d72a/src/init.luau#L96)).
- Min: a reactive property only gets a `Watcher` that sets it on the next change, never its value now ([init.lua#L78](https://github.com/lettuce-magician/Min/blob/defe526ef3d86c46bd77d8ad9a93f04aed77df94/src/init.lua#L78)); every change `task.spawn`s each subscriber ([#L114](https://github.com/lettuce-magician/Min/blob/defe526ef3d86c46bd77d8ad9a93f04aed77df94/src/init.lua#L114)), and each binding takes a GUID from `HttpService` ([#L61](https://github.com/lettuce-magician/Min/blob/defe526ef3d86c46bd77d8ad9a93f04aed77df94/src/init.lua#L61)).
- katalyst: a function property is called once, `local result = v()` ([katalyst.luau#L430-L432](https://github.com/miukyo/katalyst/blob/15e894fcaaa4a02db17769b8fdf86270b1339bd8/katalyst.luau#L430-L432)), where the README's first example shows `Text = function() return "Count: " .. count:get() end` with "Change the state, UI updates" ([README.md#L34](https://github.com/miukyo/katalyst/blob/15e894fcaaa4a02db17769b8fdf86270b1339bd8/README.md#L34)).
- Iris keys a widget by the line that called it, read with `debug.info(i, "l")` ([lib/Internal.lua#L807](https://github.com/SirMallard/Iris/blob/1043909/lib/Internal.lua#L807)); Plasma keys state by `file:line` ([src/Runtime.lua#L161](https://github.com/Ukendio/Plasma/blob/f6cf72b/src/Runtime.lua#L161)). Iris is for "visualisation and debugging" tools (README).
- jello reads `Players.LocalPlayer` when it starts ([init.luau#L11](https://github.com/ratplier/jello/blob/d8c36eafe706ead32220224c3433cdeec8802b60/src/init.luau#L11)), which is nil on a server.

## Bugs found by running them

Seven libraries fail a job as their documentation writes it. Each is named in [bench/screens.out](bench/screens.out) and left out of that job's table.

- **Vinum** does not load, off Roblox or on it: six modules `require(Internal.GetState)` ([Operators/Track.luau#L7](https://github.com/vinum-team/Vinum/blob/c51d50053a5422e6880bbc9a9dd3acbd40fe7a0d/src/Operators/Track.luau#L7)), and the file is `Internal/getState.luau`. Rojo names the Instance after the file, so on Roblox the lookup fails too.
- **objecat** makes no Instance: `pcall(Instance.new, Instance, className)` passes the `Instance` table as the class name (`out/init.lua` line 86 of the npm package), so every call ends in "Invalid ClassName". Its children check also tests `type(key) == "table"` where it means the value (line 27).
- **Min** never sets a bound property until its state changes (above): a price row shows nothing until that price changes. Its `Derived:destroy` errors: the table of what a value read holds both a list of states and a map from state to id, and the loop reads every entry as the map's ([init.lua#L151](https://github.com/lettuce-magician/Min/blob/defe526ef3d86c46bd77d8ad9a93f04aed77df94/src/init.lua#L151)).
- **katalyst**: a function property runs once (above). With a `State` per text, every job passes.
- **hotfusion**'s `Value:set` only logs "valueSetWasRemoved" (`out/State/Value.luau` line 34), and its own `For` still calls `inputPair:set` (`out/State/For.luau` line 79), so a list whose items change errors.
- **jello** runs on a client only (above).
- **Depot**: its README shows `initialState` and `mutator`; the code and its types read `InitialState` and `Mutator` (`out/depots/Depot.lua` line 23, `out/Types.d.ts` line 19). Written as the README says, a store has no state. The bench uses the code's names.

Not bugs, but worth knowing: ink does not load under Luau's command line, since it calls `Vector3.zero:Lerp` and the command line's vectors have no methods; on Roblox it loads and passes. modded-charm indexes `script.modules.Promise` on load without requiring it, so its task on Roblox carries its whole package.

## Speed

Every number is the median of 9 runs, in µs, from [bench/screens.out](bench/screens.out) (2026-12-14). A second run on Roblox that afternoon, after the bench stopped slowing every `type` and `typeof` call there, came out 1.1 to 2 times these in every row, task by task, with no pattern that follows those calls ([bench/README.md](bench/README.md#type-and-typeof-on-roblox)), so these stand. Only the Roblox column says what a game pays: there the Instances, properties and scheduler are Roblox's own. Off Roblox they are the stand-in's, so those columns show the library's own code and nothing about Roblox's part. ink loads only on Roblox; Vinum, objecat and jello are in no table, Min and hotfusion are not in the price table. Each library's task on Roblox runs by hand beside it, but the column divides by the task that runs by hand alone; on the shop job that task was slow this run, so make shows 0.9.

**Build and take down a shop of 50 rows**, µs each

| Library | on Roblox | native | interpreted | × by hand, on Roblox |
|---|---:|---:|---:|---:|
| by hand | 1,573 | 948 | 1,532 | 1.0 |
| make (@rbxts) | 1,419 | 960 | 796 | 0.9 |
| neomake (@rbxts) | 1,571 | 1,700 | 1,169 | 1.0 |
| make-jsx (@rbxts) | 1,593 | 935 | 906 | 1.0 |
| fluid | 1,713 | 1,351 | 1,468 | 1.1 |
| **Rivet** | 1,724 | 1,090 | 970 | 1.1 |
| altmake (@rbxts) | 1,737 | 1,097 | 1,139 | 1.1 |
| Vide (littensy) | 2,076 | 1,402 | 1,312 | 1.3 |
| miu | 2,077 | 1,168 | 982 | 1.3 |
| Seam | 2,246 | 1,019 | 960 | 1.4 |
| Vide | 2,306 | 1,584 | 1,395 | 1.5 |
| yaruil (@rbxts) | 2,518 | 2,769 | 3,100 | 1.6 |
| hotfusion (@rbxts) | 2,553 | 2,569 | 2,628 | 1.6 |
| Fusion 0.3 | 2,625 | 1,921 | 3,120 | 1.7 |
| Chance | 2,761 | 2,683 | 2,379 | 1.8 |
| ink | 2,946 |  |  | 1.9 |
| katalyst | 3,252 | 1,997 | 2,124 | 2.1 |
| react-lua | 3,302 | 3,523 | 2,964 | 2.1 |
| Fusion 0.2 (Dionysusnu) | 3,485 | 2,736 | 2,896 | 2.2 |
| Min | 3,638 | 1,921 | 1,512 | 2.3 |
| solid (@rbxts) | 4,903 | 6,342 | 5,772 | 3.1 |
| Iris | 6,273 | 3,162 | 2,971 | 4.0 |
| EgooE (iris-plasma) | 6,528 | 6,878 | 6,857 | 4.2 |
| Plasma | 9,780 | 8,359 | 8,018 | 6.2 |

**One change of coins reaching its label**, µs each

| Library | on Roblox | native | interpreted | × by hand, on Roblox |
|---|---:|---:|---:|---:|
| by hand | 2.44 | 0.59 | 0.56 | 1.0 |
| Val | 2.55 | 0.83 | 0.83 | 1.0 |
| **Rivet** | 2.56 | 0.80 | 0.74 | 1.0 |
| Depot (@rbxts) | 3.05 | 1.12 | 1.21 | 1.2 |
| rodux-remastered (@rbxts) | 3.10 | 1.28 | 1.28 | 1.3 |
| Vide (littensy) | 3.25 | 0.93 | 0.90 | 1.3 |
| Vide | 3.26 | 0.98 | 0.95 | 1.3 |
| Seam | 3.29 | 2.47 | 2.25 | 1.3 |
| ReactiveTable | 3.30 | 1.18 | 1.16 | 1.3 |
| value-holders (@rbxts) | 3.47 | 1.62 | 1.70 | 1.4 |
| Silo (@rbxts) | 3.55 | 0.90 | 0.73 | 1.5 |
| RoPinia | 3.58 | 0.94 | 0.92 | 1.5 |
| Rotai | 3.70 | 1.35 | 1.35 | 1.5 |
| miu | 3.72 | 1.21 | 1.14 | 1.5 |
| action-journal (@rbxts) | 4.01 | 1.55 | 1.50 | 1.6 |
| Charm | 4.02 | 1.68 | 1.66 | 1.6 |
| luau-signals | 4.18 | 1.76 | 1.75 | 1.7 |
| Cascade (@rbxts) | 4.21 | 2.17 | 2.30 | 1.7 |
| Chance | 4.40 | 2.01 | 1.88 | 1.8 |
| signals (Roblox) | 4.54 | 2.43 | 2.45 | 1.9 |
| observer (@rbxts) | 4.88 | 2.19 | 2.07 | 2.0 |
| katalyst | 4.96 | 2.76 | 2.71 | 2.0 |
| Rokux (@rbxts) | 5.23 | 2.48 | 2.25 | 2.1 |
| Reflex | 5.27 | 2.47 | 2.38 | 2.2 |
| solid (@rbxts) | 6.06 | 3.11 | 2.75 | 2.5 |
| Stream | 6.06 | 6.89 | 6.11 | 2.5 |
| Min | 6.11 | 3.23 | 3.01 | 2.5 |
| hotfusion (@rbxts) | 6.13 | 4.40 | 4.33 | 2.5 |
| modded-charm (@rbxts) | 6.67 | 4.90 | 4.77 | 2.7 |
| Fusion 0.2 (Dionysusnu) | 6.96 | 5.30 | 5.89 | 2.8 |
| amulet (@rbxts) | 7.08 | 5.17 | 4.93 | 2.9 |
| Fusion 0.3 | 7.15 | 6.37 | 6.11 | 2.9 |
| fluid | 7.40 | 5.65 | 5.34 | 3.0 |
| Plasma | 7.42 | 6.13 | 5.73 | 3.0 |
| yaruil (@rbxts) | 7.50 | 5.68 | 6.51 | 3.1 |
| BasicState | 7.75 | 4.25 | 4.79 | 3.2 |
| Iris | 8.91 | 6.53 | 6.98 | 3.6 |
| EgooE (iris-plasma) | 9.50 | 8.49 | 8.36 | 3.9 |
| ink | 16.7 |  |  | 6.8 |
| react-lua | 28.7 | 31.2 | 33.6 | 11.7 |
| Crate (@rbxts) | 69.5 | 61.3 | 74.5 | 28.4 |

**One price changing in a mounted shop of 50**, µs each

| Library | on Roblox | native | interpreted | × by hand, on Roblox |
|---|---:|---:|---:|---:|
| by hand | 2.63 | 0.72 | 0.76 | 1.0 |
| katalyst | 5.52 | 3.58 | 2.69 | 2.1 |
| Vide (littensy) | 7.78 | 6.24 | 6.64 | 3.0 |
| Vide | 10.3 | 5.65 | 6.03 | 3.9 |
| Chance | 44.2 | 39.4 | 39.4 | 16.8 |
| fluid | 67.7 | 68.6 | 53.9 | 25.8 |
| Seam | 73.2 | 57.9 | 47.9 | 27.9 |
| **Rivet** | 74.3 | 76.4 | 63.5 | 28.3 |
| miu | 85.1 | 82.3 | 63.3 | 32.4 |
| Fusion 0.2 (Dionysusnu) | 127 | 143 | 121 | 48.4 |
| solid (@rbxts) | 134 | 106 | 78.2 | 51.1 |
| Iris | 261 | 326 | 292 | 99.3 |
| react-lua | 276 | 299 | 259 | 105.0 |
| Fusion 0.3 | 311 | 378 | 265 | 118.4 |
| Plasma | 626 | 1,236 | 976 | 238.4 |
| EgooE (iris-plasma) | 817 | 1,780 | 1,364 | 311.1 |
| yaruil (@rbxts) | 820 | 867 | 746 | 312.2 |
| ink | 1,123 |  |  | 427.6 |

**One frame of the mounted shop with nothing changed (off Roblox only)**, µs each

| Library | native | interpreted |
|---|---:|---:|
| Fusion 0.2 (Dionysusnu) | 6.25 | 7.63 |
| Fusion 0.3 | 7.02 | 8.71 |
| Chance | 15.8 | 27.6 |
| solid (@rbxts) | 15.9 | 22.8 |
| fluid | 23.6 | 9.26 |
| **Rivet** | 24.5 | 10.5 |
| katalyst | 24.6 | 24.4 |
| by hand | 24.7 | 8.67 |
| yaruil (@rbxts) | 24.9 | 24.6 |
| react-lua | 24.9 | 24.4 |
| Seam | 25.2 | 8.51 |
| Vide (littensy) | 26.5 | 8.99 |
| Vide | 28.2 | 8.54 |
| miu | 127 | 139 |
| Iris | 250 | 329 |
| Plasma | 1,290 | 882 |
| EgooE (iris-plasma) | 1,716 | 2,349 |

With nothing changed, every library that keeps the screen costs about the stand-in's own frame, 6 to 28 µs; the spread there is noise from the runs before. The immediate-mode libraries run the whole shop each frame: miu 0.13 to 0.14 ms, Iris 0.25 to 0.33 ms, Plasma and EgooE 0.9 to 2.3 ms.

## Rivet's own screens

Rivet's version of the three jobs ([bench/screens.rivet](bench/screens.rivet)) is the shop as a game writes it: a `var items: [Item]`, a `Frame` whose block has a title and `for item in items { Frame() { ... } }`, and `items[i].price = price`. Rivet passes every check, on Roblox and off.

| Job | Rivet on Roblox | by hand, in the same task | × |
|---|---:|---:|---:|
| shop, built and taken down | 1,729 µs | 1,362 µs | 1.3 |
| coins, one change | 2.47 µs | 2.18 µs | 1.1 |
| price, one change in a shop of 50 | 75.9 µs | 2.24 µs | 34 |

(A run of Rivet and by hand alone, before the full run; the full run gave Rivet 1,724, 2.56 and 74.3.)

- **Coins is code by hand plus one call.** `coins = n` is followed by `rivet_show`, which calls the label's one function, which sets `Text`. Only Val is as close.
- **Building is as cheap as a builder.** Each `TextLabel(...)` is `Instance.new` and its properties, as by hand. What Rivet adds is the row bookkeeping: a copy of each item, a closure per row, and one `GetChildren` of the shop after each new row to learn what the row made (at most 0.76 µs each on Roblox, so at most 38 µs of the 1.7 ms).
- **A price change pays for the whole list.** `items[i].price = price` tells every follower of `items`, and the `for` runs its rows again: it reads the shop's children once, compares each of the 50 items with the copy its row keeps (`rivet_same`), and when one differs looks through every old row for a match before making the row again. Timed on Roblox in one task: the walk alone, with a price set to what it was, costs 22 µs; with a price changed, 63 µs; making and destroying one row's three Instances by hand costs 13 µs. So roughly a third is the walk, a third the search for a match, and a third the new row. A change to many items at once searches once per changed row, so it grows with the square of the list.
- **Since step 12 (2026-12-14), Rivet does what by hand does:** `items[i].price = price` sets the one label that reads `item.price` and keeps the row (decisions.md, "A change to one item's field sets only the properties of its row that read it"). On Roblox: 5.6 to 6.9 µs a change, against 3.4 to 4.7 by hand in the same task.
- **Since 2026-12-15, the screens are a job of `bench/targets/` ([screens](../bench/targets/screens/)),** timed with the target in turns in each Roblox task: on Roblox a label is even with by hand (1.007 of it, faster in 4 of 9 tasks), a price 1.12 times, a shop 1.03 to 1.13 times. A following property's function sets the property itself, a set with one function calls it at once, and a kept row is made by one function that names what it puts in the shop (decisions.md, 2026-12-15). None can be ahead: by hand makes only the Roblox calls each job needs, and Rivet makes the same ones.
- **What by hand did that Rivet didn't, before step 12:** it keeps the price label of each row and sets its `Text`. The compiler sees that `items[i].price = price` changes one field of one item, and that the row reads `item.price` only in one label's `Text`; that is the information Vide gets at run time from a source per index. Using it is the work: a change to one item's field sets the labels that read it and keeps the row, as by hand does. It is under "Start now" in the state file.

## Reliability

Read from each repository's history on 2026-12-14 by [scripts/reliability.py](scripts/reliability.py). Lines and tests are Luau lines outside and inside test folders; bug fixes are commits whose message says fix; npm downloads are the last month's. A package published to npm with no repository in the collection has its npm row only.

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | Notice | npm a month |
|---|---|---|---|---|---|---|---|---|---|---|
| [react-lua](https://github.com/jsdotlua/react-lua) | 36,659 | 43,855 | MIT | 2024-12-04 | 0 | 11 | 58 of 432 | yes |  |  |
| [Fusion 0.3](https://github.com/dphfox/Fusion) | 3,759 | 4,469 | MIT | 2026-02-01 | 3 | 54 | 40 of 825 | yes |  |  |
| [Fusion 0.2 (Dionysusnu)](https://github.com/Dionysusnu/Fusion) | 2,313 | 2,529 | MIT | 2024-06-26 | 0 | 25 | 61 of 574 | yes |  | 642 |
| [hotfusion](https://www.npmjs.com/package/@rbxts/hotfusion) | npm only | | | 2024-07-21 (0.3.0-hotfusion.1) | | | | |  | 61 |
| [Vide](https://github.com/centau/vide) | 1,706 | 3,629 | MIT | 2026-10-26 | 26 | 20 | 41 of 212 | yes |  |  |
| [Vide (littensy)](https://github.com/littensy/vide) | 1,632 | 2,350 | MIT | 2026-02-22 | 26 | 14 | 8 of 244 | yes |  | 10,268 |
| [Seam](https://github.com/MiaGobble/Seam) | 4,116 | 2,683 | MIT | 2026-10-14 | 262 | 7 | 73 of 458 | yes |  |  |
| [fluid](https://github.com/ffrostfall/fluid) | 2,018 | 1,829 | MIT | 2026-09-23 | 52 | 12 | 36 of 197 | yes |  |  |
| [Min](https://github.com/lettuce-magician/Min) | 317 | 0 | MIT | 2024-06-01 | 0 | 1 | 3 of 9 | none |  |  |
| [katalyst](https://github.com/miukyo/katalyst) | 495 | 0 | MIT | 2025-10-06 | 0 | 1 | 0 of 7 | none |  |  |
| [Stream](https://github.com/TylerAtStarboard/Stream) | 2,161 | 0 | MIT | 2026-06-05 | 28 | 1 | 0 of 28 | none |  |  |
| [Iris](https://github.com/SirMallard/Iris) | 1,261 | 0 | MIT | 2026-10-19 | 24 | 30 | 1 of 443 | no |  |  |
| [Plasma](https://github.com/Ukendio/Plasma) | 1,594 | 36 | MIT | 2024-04-27 | 0 | 10 | 12 of 173 | yes |  | 290 |
| [EgooE](https://github.com/CapedBojji/EgooE) | 3,866 | 17 | None; package.json says MIT | 2026-05-17 | 62 | 3 | 19 of 56 | no |  | 65 |
| [jello](https://github.com/ratplier/jello) | 3,912 | 0 | MIT | 2026-09-04 | 1 | 2 | 22 of 104 | none |  |  |
| [miu](https://github.com/revvy02/miu/tree/1e3c784c60/miu) (`miu`) | 672 | 0 | MIT (the folder's own) | 2026-12-05 | 16 | 1 | 0 of 16 | none |  |  |
| [ink](https://github.com/teamfireworks/ink) | 2,797 | 1,648 | MIT | 2026-11-15 | 52 | 1 | 4 of 52 | yes |  |  |
| [solid](https://github.com/RsMan-Dev/rbxts-solid) | 1,158 | 0 | MIT | 2025-05-12 | 0 | 2 | 3 of 24 | none |  | 84 |
| [yaruil](https://github.com/greenbobux/yaruil) | 408 | 0 | MIT | 2022-06-10 | 0 | 1 | 3 of 8 | none |  | 59 |
| [Chance](https://github.com/AlexeyLegasov63/Chance) | 708 | 0 | MIT | 2026-11-06 | 19 | 1 | 2 of 17 | none |  | 58 |
| [Charm](https://github.com/littensy/charm) | 1,536 | 3,607 | MIT | 2026-09-30 | 12 | 8 | 5 of 135 | yes |  |  |
| [modded-charm](https://www.npmjs.com/package/@rbxts/modded-charm) | npm only | | | 2024-07-19 (1.0.2) | | | | | deprecated on npm | 47 |
| [amulet](https://www.npmjs.com/package/@rbxts/amulet) | npm only | | | 2024-09-14 (0.3.0) | | | | |  | 66 |
| [Reflex](https://github.com/littensy/reflex) | 842 | 2,136 | MIT | 2025-12-20 | 1 | 5 | 35 of 200 | yes |  | 4,650 |
| [signals (Roblox)](https://github.com/roblox/signals/tree/2acb310643/modules/signals) (`modules/signals`) | 1,059 | 1,541 | MIT | 2026-12-09 | 11 | 4 | 0 of 11 | yes |  |  |
| [luau-signals](https://github.com/maneetoo/luau-signals) | 1,567 | 1,356 | MIT | 2026-11-15 | 29 | 1 | 3 of 28 | yes |  |  |
| [Vinum](https://github.com/vinum-team/Vinum) | 874 | 591 | MIT | 2024-03-18 | 0 | 3 | 21 of 228 | none |  |  |
| [ReactiveTable](https://github.com/Elentium/ReactiveTable) | 742 | 1,995 | Apache-2.0 | 2026-03-21 | 11 | 1 | 2 of 11 | none |  |  |
| [Val](https://github.com/TumbleWede/Val) | 297 | 392 | MIT | 2026-01-17 | 11 | 2 | 4 of 31 | no |  |  |
| [Rotai](https://github.com/piquu/Rotai/tree/90bf606156/rotai) (`rotai`) | 325 | 0 | MIT | 2023-10-24 | 0 | 1 | 0 of 2 | none |  |  |
| [RoPinia](https://github.com/Faizdzn/ropinia) | 179 | 121 | MIT | 2026-09-02 | 52 | 2 | 0 of 50 | yes |  |  |
| [BasicState](https://github.com/tech0tron/BasicState) | 205 | 175 | None; package.json says ISC | 2022-05-30 | 0 | 4 | 0 of 10 | none |  | 69 |
| [Cascade](https://www.npmjs.com/package/@rbxts/cascade) | npm only | | | 2024-04-02 (0.0.2) | | | | |  | 36 |
| [Crate](https://github.com/Neohertz/crate) | 207 | 0 | ISC | 2024-12-11 | 0 | 4 | 12 of 37 | no |  | 185 |
| [Depot](https://www.npmjs.com/package/@rbxts/depot) | npm only | | | 2023-04-14 (1.8.1) | | | | |  | 171 |
| [Rokux](https://www.npmjs.com/package/@rbxts/rokux) | npm only | | | 2024-09-09 (0.0.5) | | | | |  | 77 |
| [rodux-remastered](https://www.npmjs.com/package/@rbxts/rodux-remastered) | npm only | | | 2023-05-13 (1.2.1) | | | | |  | 81 |
| [Silo](https://github.com/Sleitnick/rbxts-silo) | 163 | 0 | MIT | 2022-11-02 | 0 | 2 | 0 of 8 | none |  | 39 |
| [observer](https://www.npmjs.com/package/@rbxts/observer) | npm only | | | 2023-02-12 (0.1.4) | | | | |  | 29 |
| [action-journal](https://github.com/R-unic/action-journal) | 258 | 370 | None; package.json says ISC | 2026-05-06 | 52 | 1 | 7 of 51 | yes |  | 35 |
| [value-holders](https://github.com/Bytebit-Org/roblox-ValueHolders) | 131 | 396 | MIT | 2022-04-05 | 0 | 1 | 2 of 20 | yes |  | 102 |
| [make](https://github.com/Validark/Roblox-TS-Libraries/tree/7dc35b738d/make) (`make`) | 109 | 0 | ISC | 2021-10-10 | 0 | 4 | 0 of 12 | none |  | 22,327 |
| [altmake](https://github.com/zyrakia/altmake) | 44 | 54 | MIT | 2024-06-07 | 0 | 4 | 0 of 17 | none |  | 300 |
| [neomake](https://github.com/Neohertz/neomake) | 54 | 0 | MIT | 2024-08-19 | 0 | 1 | 2 of 3 | none |  | 51 |
| [objecat](https://www.npmjs.com/package/@rbxts/objecat) | npm only | | | 2023-07-07 (1.1.1) | | | | |  | 52 |
| [make-jsx](https://www.npmjs.com/package/@rbxts/make-jsx) | npm only | | | 2024-10-15 (0.3.1) | | | | |  | 98 |

## Every other project under pain 40, and why it was not run

The census puts 208 projects under pain 40. The 46 above were run. The other 162:

- **Not run** (13):
  - [1ForeverHD/TopbarPlus](https://github.com/1ForeverHD/TopbarPlus): one widget, the icon in Roblox's top bar, with its own Instances; it does not write screens.
  - [@rbxts/ezui-core](https://www.npmjs.com/package/@rbxts/ezui-core): the runtime of a compiler from Svelte-like files, which is not in the collection.
  - [@rbxts/roact](https://www.npmjs.com/package/@rbxts/roact) 3.0.1 and [@rbxts/rodux](https://www.npmjs.com/package/@rbxts/rodux) 3.0.0-ts.3: no license in the package, so only counted. Roact is react-lua's forerunner; Rodux is the Redux the Redux tools below build on.
  - [andrewtdiz/Weave](https://github.com/andrewtdiz/Weave): carries its own copy of Fusion 0.2 (`version = { major = 0, minor = 2 }`); its own part is values replicated from the server to clients, pain 13, read with the remotes.
  - [Venignuss/gamestate](https://github.com/Venignuss/gamestate): state replicated from the server to clients, pains 12 and 13, read with the remotes.
  - [kotdes/clover](https://github.com/kotdes/clover): a UI runtime for Luau outside Roblox, with its own host.
  - [cameronpcampbell/stem](https://github.com/cameronpcampbell/stem): headless components for Fusion and Vide; "This project has now been moved" (README), and what is left is a Rust build.
  - [zayddd666/ShellUI](https://github.com/zayddd666/ShellUI): no Luau source at the commit read.
  - [Fireboltofdeath/rotypeuibolt](https://github.com/Fireboltofdeath/rotypeuibolt): a screen's Instances as TypeScript types, filled in by Flamework's transformer; it makes nothing.
  - [RsMan-Dev/rbxts-signals](https://github.com/RsMan-Dev/rbxts-signals): solid's signals, run above inside solid.
  - [chocolate-bar2410/cinnamon-3D-UI](https://github.com/chocolate-bar2410/cinnamon-3D-UI): puts screens in the 3D world; not the job here.
  - [SatiXXGG/EIS](https://github.com/SatiXXGG/EIS): a manager for UI elements made elsewhere, in roblox-ts.
- **Built on React or Roact** (25): component sets, tooltips, window managers, Studio widgets and app shells. They add components; a change reaches the screen as in react-lua. [@rbxts/flamework-shared-components-react](https://www.npmjs.com/package/@rbxts/flamework-shared-components-react), [@rbxts/horseman](https://www.npmjs.com/package/@rbxts/horseman), [@rbxts/longuint-ui](https://www.npmjs.com/package/@rbxts/longuint-ui), [@rbxts/plugin-components](https://www.npmjs.com/package/@rbxts/plugin-components), [@rbxts/react-gates](https://www.npmjs.com/package/@rbxts/react-gates), [@rbxts/react-lifetime-component](https://www.npmjs.com/package/@rbxts/react-lifetime-component), [@rbxts/tooltip](https://www.npmjs.com/package/@rbxts/tooltip), [@rbxts/ui](https://www.npmjs.com/package/@rbxts/ui), [@rbxts/zenui-core](https://www.npmjs.com/package/@rbxts/zenui-core), [bjlarouche/uiblox-rbxts](https://github.com/bjlarouche/uiblox-rbxts), [brandon-kong/rbxts-react-tooltip](https://github.com/brandon-kong/rbxts-react-tooltip), [Bytebit-Org/roblox-RoactStudioComponents](https://github.com/Bytebit-Org/roblox-RoactStudioComponents), [EgoMoose/rbx-react-studio-properties](https://github.com/EgoMoose/rbx-react-studio-properties), [HylianBasement/roact-wm](https://github.com/HylianBasement/roact-wm), [idkncc/better-react-components](https://github.com/idkncc/better-react-components), [jackTabsCode/roact-spritesheet](https://github.com/jackTabsCode/roact-spritesheet), [KyleHercegg/big-ui](https://github.com/KyleHercegg/big-ui), [NightLapse-Studios/Pumpkin](https://github.com/NightLapse-Studios/Pumpkin), [Rudy-Dev/StudioComponents](https://github.com/Rudy-Dev/StudioComponents), [Shadercloud/rbxts-react-clean-ui](https://github.com/Shadercloud/rbxts-react-clean-ui), [Shadercloud/rbxts-react-pie-chart](https://github.com/Shadercloud/rbxts-react-pie-chart), [SUMER9999dev/React-Tooltips](https://github.com/SUMER9999dev/React-Tooltips), [Velover/tutorial-ui-highlight-rbx-package](https://github.com/Velover/tutorial-ui-highlight-rbx-package), [wad4444/topbar-components](https://github.com/wad4444/topbar-components), [Whimco-Studio/Quirk](https://github.com/Whimco-Studio/Quirk).
- **Built on Fusion** (11): component sets, plugin kits and starters. A change reaches the screen as in Fusion. [7kayoh/Lydie](https://github.com/7kayoh/Lydie), [cameronpcampbell/ignite](https://github.com/cameronpcampbell/ignite), [ImAvafe/OnyxUI](https://github.com/ImAvafe/OnyxUI), [kotdes/iona](https://github.com/kotdes/iona), [kotdes/pantheon](https://github.com/kotdes/pantheon), [lettuce-magician/Stir](https://github.com/lettuce-magician/Stir), [nightcycle/synthetic](https://github.com/nightcycle/synthetic), [teamfireworks/liquid](https://github.com/teamfireworks/liquid), [TenebrisNoctua/FusionFoundation](https://github.com/TenebrisNoctua/FusionFoundation), [TenebrisNoctua/PluginEssentials](https://github.com/TenebrisNoctua/PluginEssentials), [VirtualButFake/fusion-components](https://github.com/VirtualButFake/fusion-components).
- **Built on Vide** (13): component sets, utilities and app frameworks (uzi, chroma, pebble among them). A change reaches the screen as in Vide. [@rbxts/app-forge](https://www.npmjs.com/package/@rbxts/app-forge), [@rbxts/chroma](https://www.npmjs.com/package/@rbxts/chroma), [@rbxts/loners-pretty-vide-utils](https://www.npmjs.com/package/@rbxts/loners-pretty-vide-utils), [@rbxts/pebble](https://www.npmjs.com/package/@rbxts/pebble), [@rbxts/prism](https://www.npmjs.com/package/@rbxts/prism), [@rbxts/prism-kit](https://www.npmjs.com/package/@rbxts/prism-kit), [flowers3176/uzi](https://github.com/flowers3176/uzi), [kaan650/vide-foundation](https://github.com/kaan650/vide-foundation), [kaan650/vide-topbar](https://github.com/kaan650/vide-topbar), [Loner1536/Forge](https://github.com/Loner1536/Forge), [Loner1536/Pebble](https://github.com/Loner1536/Pebble), [PepeElToro41/pretty-vide-utils](https://github.com/PepeElToro41/pretty-vide-utils), [sylrdev/vitre](https://github.com/sylrdev/vitre).
- **Built on Iris** (2): ImPlot, plots for Iris, and Michael-48's fork of Iris. [LinusKat/ImPlot](https://github.com/LinusKat/ImPlot), [Michael-48/Iris](https://github.com/Michael-48/Iris).
- **Built on Charm or Reflex** (7): class stores, components and a fork of Charm. A change is heard as in Charm or Reflex. [@rbxts/observer-charm](https://www.npmjs.com/package/@rbxts/observer-charm), [@rbxts/reflex-class](https://www.npmjs.com/package/@rbxts/reflex-class), [@rbxts/reflex-class-react](https://www.npmjs.com/package/@rbxts/reflex-class-react), [@rbxts/shared-classes-reflex](https://www.npmjs.com/package/@rbxts/shared-classes-reflex), [MelonBytes-Studio/charmed-components](https://github.com/MelonBytes-Studio/charmed-components), [MelonBytes-Studio/sweet-charm](https://github.com/MelonBytes-Studio/sweet-charm), [PepeElToro41/charm](https://github.com/PepeElToro41/charm).
- **Around React: hooks, routers, contexts and store bindings** (27). They live inside React's render; a change reaches the screen as in react-lua. [@rbxts/extended-rblx-hooks](https://www.npmjs.com/package/@rbxts/extended-rblx-hooks), [@rbxts/flamework-react-utils](https://www.npmjs.com/package/@rbxts/flamework-react-utils), [@rbxts/loners-pretty-react-hooks](https://www.npmjs.com/package/@rbxts/loners-pretty-react-hooks), [@rbxts/roact-dnd](https://www.npmjs.com/package/@rbxts/roact-dnd), [AcurrzDev/next-roblox](https://github.com/AcurrzDev/next-roblox), [cool-organization/rbx-hooks](https://github.com/cool-organization/rbx-hooks), [cool-organization/rbx-react-error-boundary](https://github.com/cool-organization/rbx-react-error-boundary), [Finchasaurus/Catppuccin-Roact](https://github.com/Finchasaurus/Catppuccin-Roact), [harihar-nautiyal/rbxts-react-router](https://github.com/harihar-nautiyal/rbxts-react-router), [HowManySmall/context-stack](https://github.com/HowManySmall/context-stack), [howmanysmall/react-hooks](https://github.com/howmanysmall/react-hooks), [howmanysmall/react-tree](https://github.com/howmanysmall/react-tree), [howmanysmall/rodux-hooks](https://github.com/howmanysmall/rodux-hooks), [howmanysmall/use-next-context](https://github.com/howmanysmall/use-next-context), [howmanysmall/use-sync-external-store](https://github.com/howmanysmall/use-sync-external-store), [HylianBasement/rbx-roact-hooks](https://github.com/HylianBasement/rbx-roact-hooks), [jheinem1/better-binding](https://github.com/jheinem1/better-binding), [littensy/pretty-react-hooks](https://github.com/littensy/pretty-react-hooks), [littensy/pretty-roact-hooks](https://github.com/littensy/pretty-roact-hooks), [littensy/rbxts-roact-hooked](https://github.com/littensy/rbxts-roact-hooked), [littensy/react-reflex](https://github.com/littensy/react-reflex), [littensy/roact-hooked-plus](https://github.com/littensy/roact-hooked-plus), [littensy/roact-reflex](https://github.com/littensy/roact-reflex), [littensy/roact-rodux-hooked](https://github.com/littensy/roact-rodux-hooked), [Reselim/roact-router](https://github.com/Reselim/roact-router), [Rimuy/hook-bag](https://github.com/Rimuy/hook-bag), [roblox-ts/rbx-roact-rodux](https://github.com/roblox-ts/rbx-roact-rodux).
- **Redux tools** (8): toolkits, selectors and effects for Rodux, and a port of zustand. A store is changed by actions, as Reflex and Rodux. [@rbxts/rblxstate](https://www.npmjs.com/package/@rbxts/rblxstate), [@rbxts/rodux-tk](https://www.npmjs.com/package/@rbxts/rodux-tk), [@rbxts/rodux-toolkit](https://www.npmjs.com/package/@rbxts/rodux-toolkit), [@rbxts/roduxutils](https://www.npmjs.com/package/@rbxts/roduxutils), [littensy/rodux-effects](https://github.com/littensy/rodux-effects), [murmanox/rodux-tools](https://github.com/murmanox/rodux-tools), [Rimuy/roselect](https://github.com/Rimuy/roselect), [yayashn/zustand](https://github.com/yayashn/zustand).
- **Styles and layout** (11): CSS-like styles, utility classes, layout helpers and a long-list view. They set properties; they keep nothing in step with the game. [@rbxts/rowind-mini](https://www.npmjs.com/package/@rbxts/rowind-mini), [@rbxts/rsml](https://www.npmjs.com/package/@rbxts/rsml), [astra-void/vela-rbxts](https://github.com/astra-void/vela-rbxts), [grilme99/Flow](https://github.com/grilme99/Flow), [ImAvafe/sculpt](https://github.com/ImAvafe/sculpt), [ImAvafe/tilly](https://github.com/ImAvafe/tilly), [jackTabsCode/ultimate-list](https://github.com/jackTabsCode/ultimate-list), [MarcL01/RewindCSS](https://github.com/MarcL01/RewindCSS), [post-ill/stilus](https://github.com/post-ill/stilus), [quamatic/aether](https://github.com/quamatic/aether), [yayashn/RowindCSS](https://github.com/yayashn/RowindCSS).
- **Motion** (11): springs and tweens for screens. They animate a value toward a target; the value still has to reach the screen by one of the ways above. [@rbxts/rbx-react-spring](https://www.npmjs.com/package/@rbxts/rbx-react-spring), [@rbxts/react-spring](https://www.npmjs.com/package/@rbxts/react-spring), [@rbxts/roblox-spr](https://www.npmjs.com/package/@rbxts/roblox-spr), [@rbxts/spr](https://www.npmjs.com/package/@rbxts/spr), [Asmeili/rbxts-roact-flipper](https://github.com/Asmeili/rbxts-roact-flipper), [chriscerie/roact-spring](https://github.com/chriscerie/roact-spring), [Firere/motion](https://github.com/Firere/motion), [littensy/ripple](https://github.com/littensy/ripple), [Reselim/Flipper](https://github.com/Reselim/Flipper), [yayashn/motion](https://github.com/yayashn/motion), [zweird-958/ui-motion](https://github.com/zweird-958/ui-motion).
- **Typings** (22): TypeScript types for a library above, or for Roblox's own CorePackages. Nothing to run apart from what they type. [@rbxts/corepackages-react](https://www.npmjs.com/package/@rbxts/corepackages-react), [@rbxts/corepackages-reactreconciler](https://www.npmjs.com/package/@rbxts/corepackages-reactreconciler), [@rbxts/corepackages-reactroblox](https://www.npmjs.com/package/@rbxts/corepackages-reactroblox), [@rbxts/fusion-0.3-temp](https://www.npmjs.com/package/@rbxts/fusion-0.3-temp), [@rbxts/rbx-gui-library](https://www.npmjs.com/package/@rbxts/rbx-gui-library), [@rbxts/react-debug-tools-internal](https://www.npmjs.com/package/@rbxts/react-debug-tools-internal), [@rbxts/react-internal](https://www.npmjs.com/package/@rbxts/react-internal), [@rbxts/react-reconciler-internal](https://www.npmjs.com/package/@rbxts/react-reconciler-internal), [@rbxts/react-roblox-studio-plugin](https://www.npmjs.com/package/@rbxts/react-roblox-studio-plugin), [@rbxts/roact-compat-internal](https://www.npmjs.com/package/@rbxts/roact-compat-internal), [@rbxts/rovo](https://www.npmjs.com/package/@rbxts/rovo), [@rbxts/scheduler-internal](https://www.npmjs.com/package/@rbxts/scheduler-internal), [@rbxts/shared-internal](https://www.npmjs.com/package/@rbxts/shared-internal), [@rbxts/topbarplus](https://www.npmjs.com/package/@rbxts/topbarplus), [@rbxts/transformer-fusion-types](https://www.npmjs.com/package/@rbxts/transformer-fusion-types), [@rbxts/void](https://www.npmjs.com/package/@rbxts/void), [cool-organization/rbx-generic-screen-gui-provider](https://github.com/cool-organization/rbx-generic-screen-gui-provider), [cool-organization/rbx-iris](https://github.com/cool-organization/rbx-iris), [KyleHercegg/fusion-3.0](https://github.com/KyleHercegg/fusion-3.0), [littensy/rbxts-react](https://github.com/littensy/rbxts-react), [TrippTrapp84/rbxts-iris-plugin](https://github.com/TrippTrapp84/rbxts-iris-plugin), [wad4444/topbarplus-types](https://github.com/wad4444/topbarplus-types).
- **Tools** (9): story viewers (flipbook, UI Labs, storyblox) and compilers from CSS, TSX or XML into Luau. They are read with the tooling pains (28 and after). [@rbxts/ui-labs](https://www.npmjs.com/package/@rbxts/ui-labs), [AlroviOfficial/rbx-css](https://github.com/AlroviOfficial/rbx-css), [AlroviOfficial/rbx-tsx](https://github.com/AlroviOfficial/rbx-tsx), [bjlarouche/storyblox](https://github.com/bjlarouche/storyblox), [ericplane/Luix](https://github.com/ericplane/Luix), [flipbook-labs/flipbook](https://github.com/flipbook-labs/flipbook), [larvae-luau/luaux-worm](https://github.com/larvae-luau/luaux-worm), [luau-xml/luaux](https://github.com/luau-xml/luaux), [PepeElToro41/ui-labs](https://github.com/PepeElToro41/ui-labs).
- **Kits** (3): collections where screens are one module among many: Sleitnick's RbxUtil, OverHash's libraries, Moonlets. [ImAvafe/Moonlets](https://github.com/ImAvafe/Moonlets), [OverHash/Roblox-TS-Libraries](https://github.com/OverHash/Roblox-TS-Libraries), [Sleitnick/RbxUtil](https://github.com/Sleitnick/RbxUtil).

## So

- The fine-grained family is the one that keeps a screen in step cheaply: Vide builds within 1.3 to 1.5 times of code by hand and keeps a price in step within 3 to 4 times, and it is small (1,706 lines) and well tested (3,629 lines of tests). Rivet's screens are in this family (decisions.md, 2026-12-14, "A property follows what its value reads").
- What Vide still pays is finding the reads at run time: every value is a `source` called as a function, every bound property an effect closure, every list a source per index. Rivet's compiler sees which properties read which `var`s (language.md, "A property follows what its value reads"), so a change can set only the labels it reaches, as the by-hand column does. One difference, now timed: a Rivet `for` keeps each row whose item is the same and makes a changed row again, as Fusion 0.3 does (311 µs, where Fusion also runs its graph); Rivet costs 74 µs, and Vide, which keeps a source per index and sets only the changed row's label, 10.
- Building costs what Roblox's Instances cost, whatever the form: builders that add nothing cost about what code by hand costs, and Rivet 1.1 to 1.3 times. So the form of a screen is chosen for reading, not speed ("An Instance's children go in a block after it").
- Immediate mode suits tools and debug screens, which is what Iris says it is for, not game screens: it costs every frame and finds widgets by line number.
- Rivet's own output, timed on the same jobs: as fast as a builder on building, as fast as by hand on one label, and in the middle of the pack on a list, where it walks every row and makes the changed one again while Vide sets one label. The compiler already knows which label a field reaches; the list job is where it should use that next.
