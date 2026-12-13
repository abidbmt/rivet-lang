# Flamework 1.3.2, by pain

Flamework is a framework for roblox-ts, the compiler from TypeScript to Luau. It is a TypeScript transformer plus three packages: `@flamework/core`, `@flamework/networking` and `@flamework/components`. This file says which of [plan.md](../plan.md)'s 40 pains it answers, and how. It decides nothing. The end of the file puts it beside [Alloy 0.2.1](alloy.md).

Pain 24 names Flamework as one of the frameworks that are "a pain of their own". [What pain 24 says, against the source](#what-pain-24-says-against-the-source) checks each charge.

**Read:** on 2026-12-13, read only: nothing was built or run. Every link goes to the line at the version below.

| Source | Version | How it was read |
|---|---|---|
| [core](https://github.com/rbxts-flamework/core) | tag `v1.3.2`, `454537d`, 2025-09-03 | All of `src/` |
| [networking](https://github.com/rbxts-flamework/networking) | tag `v1.3.2`, `3bd58cd`, 2025-09-03 | All of `src/` |
| [components](https://github.com/rbxts-flamework/components) | tag `v1.3.2`, `e1556fe`, 2025-09-03 | All of `src/` |
| [transformer](https://github.com/rbxts-flamework/transformer) | tag `v1.3.2`, `22d328a`, 2025-09-03 | The guard builder, the class transform, the intrinsics, the diagnostics |
| [documentation](https://github.com/rbxts-flamework/documentation) | `4c26388`, 2025-02-09, the last commit | Every page and the release posts. It is older than 1.3.x |
| `@rbxts/t` | 3.2.1 from npm | `lib/ts.lua`, which the generated guards call |
| [flamework-binary-serializer](https://github.com/Fireboltofdeath/flamework-binary-serializer) | tag `v0.7.0`, `a7af287`, 2025-10-04 | All of `src/`. Same author, not an official package |

1.3.2 is the latest release on npm (2025-09-04). roblox-ts itself was not read. Where a pain is answered by TypeScript or roblox-ts and not by Flamework, this file says so and stops there.

## What Flamework is

- Its own list: it "automatically generates type guards for your networking code and components", has "non-obtrusive lifecycle events", "supports constructor dependency injection", and is "designed to minimize boilerplate" ([introduction][d-intro]).
- At compile time the transformer reads TypeScript types and writes metadata and `t` guards into the output ([class transform][tr-class], [guard builder][tr-guard-object]).
- At run time `Flamework.ignite()` starts every singleton in order and runs its lifecycle events ([ignite][c-ignite]).
- Setup: `experimentalDecorators`, the transformer as a TypeScript plugin, `@flamework` in `typeRoots`, edits to `default.project.json`, and deleting `out` ([installation][d-install]).

## At a glance

"Yes" means the pain is gone for code that uses Flamework. "—" means the pain belongs to the language, which is roblox-ts's.

| # | Pain | Flamework 1.3.2 | How |
|---|---|---|---|
| 1, 2, 4–10 | Writing code | — | TypeScript's, through roblox-ts |
| 3 | Types only in Studio | Partly | Guards from types at remotes and component attributes |
| 11 | Remote validation | Mostly | Generated guards; extra keys, inf and size pass |
| 12 | Remote names are strings | Yes | Keys of one TypeScript interface |
| 13 | Buffers by hand | No | Roblox's table encoding |
| 14 | Server and client mix | Partly | Wrong-side objects are `undefined` at run time |
| 15 | Shared code | Yes | One interface types both sides |
| 16 | Rate limits, anti-exploit | No | A middleware hook, none built in |
| 17 | Hidden yields | Partly | Remote functions are Promises with timeouts |
| 18 | Leaks and cleanup | Partly | Components clean their own connections; user maids removed in 1.0 |
| 19 | `WaitForChild` forever | Partly | Its own waits warn after a timeout |
| 20 | Lost thread errors | Partly | `OnStart` failures stay apart and name the singleton |
| 21–23 | Saving data | No | |
| 24 | Load order and frameworks | Yes, at run time | Singletons, injection, load order |
| 25 | Circular requires | Partly | Injection cycles throw at run time |
| 26 | Untyped attributes and tags | Mostly | Component attributes typed and checked; tags are strings |
| 27 | Risky refactors | — | TypeScript's rename |
| 28, 29 | Testing, multiplayer bugs | No | No tests of its own either |
| 30–35 | Tooling | No | Adds pieces to the kit |
| 36–38 | Speed | No | Adds work per frame and per packet |
| 39 | Slow code invisible | Mostly | Profiler labels per lifecycle call |
| 40 | Interface code | No | |

## By pain

### Writing code

**1, 2, 4–10.** Flamework adds nothing here. Optional types, enums, classes, generics and errors come from TypeScript through roblox-ts, which was not read.

**3. Types are optional and checked only in Studio.** Partly.

- The transformer turns a type into a run-time `t` guard at two places: remote arguments ([guard middleware][n-guard-mw]) and component attributes ([attributes][co-attrs]). `Flamework.createGuard<T>()` makes one anywhere ([flamework.ts][c-createguard]).
- Type errors must be fixed first: with `noSemanticDiagnostics`, "Flamework's behavior is undefined when there are outstanding type errors" ([configuration][d-config]).
- What the guard builder does with hard types:
  - A function type becomes `t.callback`, with no compile error ([guard builder][tr-guard-fn]).
  - An object becomes `t.interface`, which checks the listed keys only, so extra keys pass ([guard builder][tr-guard-object], [t.interface][t-interface]). `t.strictInterface` exists and is not used ([t.strictInterface][t-strict]).
  - A class, or a template literal type, is a compile error ([guard builder][tr-guard-class], [guard builder][tr-guard-template]).
  - A branded type such as `string & { _brand }` checks only the `string` ([guard builder][tr-guard-nominal]).
  - A type parameter checks its constraint ([guard builder][tr-guard-param]).
  - `t.number` rejects NaN and accepts ±inf ([t.number][t-number]).

### Server, client and remotes

**11. A client can send anything.** Mostly.

- Every incoming event and function runs a guard per argument before any other middleware ([events handler][n-events-handler], [functions handler][n-functions-handler]). A bad argument drops the call, warns if `warnOnInvalidGuards` is on (by default only in Studio, [networking configuration][d-net-config]), and fires `onBadRequest` ([guard middleware][n-guard-mw]).
- A remote function's return value is guarded too ([functions handler][n-functions-handler]).
- The docs say not to punish on it: "It is not recommended to use this for moderative action as false positives can happen in many ways." ([global handlers][d-global-handlers])
- Gaps: extra keys pass, `inf` passes, and nothing limits an array's or a string's size ([t.array][t-array], and the list under pain 3).

**12. Remote names are strings.** Yes.

- `Networking.createEvent<ServerToClient, ClientToServer>()` takes two interfaces ([index.ts][n-create-event]). `createServer()` and `createClient()` return a type mapped over their keys, so a misspelled event is a TypeScript error on either side ([types.d.ts][n-handler-types], [types.d.ts][n-create-types]).
- The transformer gives each remote an id, and can shuffle the names ([networking intrinsic][tr-net-obfuscate]).

**13. Packing into buffers by hand.** No.

- Arguments go to one `RemoteEvent` per event as Roblox encodes them ([createEvent][n-create-event-impl], [createRemoteInstance][n-remote-instance]).
- The separate binary serializer packs a type into a buffer, but:
  - "this serializer depends on the order of emit, but this isn't guaranteed to be stable across compiles" ([createBinarySerializer][bs-order]). So it can't hold a save.
  - Its reader takes an array length from the buffer and makes `new Array(length)` with no limit ([createDeserializer][bs-array]), and returns blobs unchecked ([createDeserializer][bs-blob]). So it is no check on client input.

**14. Server and client code mix.** Partly: wrong-side code is `undefined` at run time, not an error at compile time.

- `@Service()` marks a singleton only when `RunService.IsServer()`; `@Controller()` only on the client ([Service][c-service], [Controller][c-controller]). A service imported on the client is a class that never starts.
- `createServer()` on a client returns `undefined!`, typed as the full server object ([createNetworkingEvent][n-undefined]).
- The docs put `createServer` and `createClient` in separate files ([networking introduction][d-net-split]), and the roblox-ts VS Code extension "will hide the server objects on the client and vice-versa" ([networking introduction][d-net-hide]).

**15. Shared code is duplicated or split.** Yes, for remotes.

- One pair of interfaces in a shared file types both sides ([types.d.ts][n-create-types]).
- Components run on both sides: the `Components` singleton is both a `@Service` and a `@Controller` ([components.ts][co-singleton]).

**16. Rate limits, validation and anti-exploit rewritten per game.** No.

- "Flamework does not bundle any middleware by default." ([middleware][d-middleware]) Rate limiting is listed as something to write as middleware ([middleware][d-middleware-rate]).

### Waiting and lifetime

**17. Any call may wait without saying so.** Partly.

- Remote functions return Promises. The default timeout is 30 seconds on the client and 10 on the server ([createNetworkingFunction][n-timeout]). A pending request is cancelled when the player leaves ([createFunctionSender][n-cancel]). The errors are an enum: `Timeout`, `Cancelled`, `BadRequest`, `Unprocessed`, `InvalidResult` ([errors.ts][n-errors]).
- A `Dependency` loaded before ignition warns, with the script and line ([flamework.ts][c-dep-warn]).
- Other yields are roblox-ts code, unmarked.

**18. Leaks unless cleaned by hand.** Partly.

- A component keeps an internal Maid for its own connections and calls `destroy()` when its tag goes ([components.ts][co-setup], [components.ts][co-remove]).
- User maids were removed in 1.0: "the choice of cleanup solution is largely preference" ([1.0 release][d-blog-maid], [migration][d-migration-maid]). A game brings Maid, Janitor or Trove.

**19. `WaitForChild` can wait forever.** Partly: Flamework's own waits warn.

- A client waits for each remote with no end, warning after 5 seconds ([createRemoteInstance][n-wait]).
- A component waiting on its guard warns "Infinite yield possible" and lists what it waits for ([componentTracker][co-infinite]).
- A component's Instance type becomes a guard on its child tree. If it fails, the server throws and the client waits for the missing parts ([component configuration][d-instance-guard]).
- A game's own `WaitForChild` calls are unchanged.

**20. An error in a spawned thread is lost.** Partly.

- `OnStart` runs on its own thread per singleton: "failures, in OnStart won't affect others" ([lifecycle events][d-lifecycle-start], [ignite][c-tick]).
- A component's `OnStart` runs in `safeCall` with a message naming the component and the instance ([components.ts][co-onstart]).
- A failed `OnInit` Promise stops ignition: "OnInit failed for dependency" ([ignite][c-oninit]).

### Saving data

**21–23. Data stores, migration, saving `Vector3`.** No. Flamework has no data module, and the binary serializer can't hold a save (pain 13).

### Structure and scale

**24. `require` paths and load order.** Yes, at run time. This is Flamework's core.

```ts
@Service()
export class MyService {}
```
([introduction][d-intro-code])

- `Flamework.addPaths("src/server/services")` requires every module under a folder ([addPaths][c-addpaths-decl], [_addPaths][c-addpaths]). It needs Rojo's data at compile time: "Could not find Rojo data" ([paths.ts][tr-rojo]).
- `ignite()` resolves every singleton, sorts by `loadOrder` (default 1) and then by the dependency graph, runs `OnInit` one at a time, then `OnStart` on threads ([ignite][c-ignite]).
- Constructor injection: the transformer writes each constructor's parameter ids as metadata ([class transform][tr-class]). They are resolved at run time; a missing one throws "Could not find constructor" ([modding.ts][c-resolve-dep]).

**25. Circular requires.** Partly: at run time.

- An injection cycle throws "Circular dependency detected" when the singleton resolves ([modding.ts][c-circular]). The sort "ignores circular dependency trees" ([flamework.ts][c-toposort]).
- The `Dependency<T>()` macro can get around a cycle; the docs call that "widely considered an anti-pattern" ([dependencies][d-dep-cycle]).
- A component that needs itself while being built errors ([components.ts][co-cyclic]).
- Module-level cycles are roblox-ts's.

**26. Attributes, Instance names and tags are strings.** Mostly, inside components.

- A component's attributes are typed, and each gets a generated guard ([attributes][d-attrs]). An invalid attribute throws unless the config gives a default ([components.ts][co-attrs]). `refreshAttributes` checks again on change ([ComponentConfig][co-config]).
- `instanceGuard` types the child tree ([component configuration][d-instance-guard]).
- The tag is still a string in the config ([ComponentConfig][co-config]).

**27. Refactoring is risky.** — TypeScript's rename covers it. Injection and remotes go by type and key, not by string (pains 12 and 24).

### Testing and tooling

**28. Testing.** No. Flamework has nothing for tests, and none of its four repositories has a test or a CI workflow (their file lists at the tags). Off a running game, a remote is a fresh `Instance` ([createRemoteInstance][n-mock]).

**29. Multiplayer bugs.** No.

**30–35. Tooling.** No. Flamework adds pieces: npm, roblox-ts, the transformer, `flamework.json` ([metadata.ts][c-config]), and `flamework.build`, which is not committed ([frequently asked][d-faq-build]). "Flamework cannot be built in a dirty environment" means deleting `out` ([frequently asked][d-faq-dirty]). Rojo still syncs and builds, and the editor is TypeScript's.

### Speed

**36–38. Fast code, native code, collector pauses.** No. Flamework adds work:

- Each frame, every `OnTick`, `OnPhysics` and `OnRender` listener gets a new closure and a `task.spawn` onto a reused thread ([ignite][c-tick], [reuseThread][c-reuse]). A component with `OnTick` is a listener too ([components.ts][co-listener]). At 50,000 entities that is 50,000 closures and spawns a frame.
- Each incoming packet passes a `BindableEvent` ([createEvent][n-create-event-impl]) and a chain of `async` steps, one per middleware ([middleware processor][n-mw-processor]).
- None of this was measured.

**39. Slow code is invisible.** Mostly.

- With `profiling` on, each lifecycle call runs under `debug.profilebegin` with the singleton's name and its own memory category ([profileYielding][c-profile]). It is on by default in Studio ([metadata.ts][c-profiling-default]).

### Screens

**40. Interface code.** No.

## What pain 24 says, against the source

Pain 24 says frameworks like Knit and Flamework bring "boilerplate, start order you can't see, types lost between server and client, and every game picking a different one". For Flamework:

- **Boilerplate.** Little per class, `@Service() export class MyService {}` ([introduction][d-intro-code]). The setup is long ([installation][d-install]).
- **Start order you can't see.** True. The order is worked out at run time from `loadOrder` and the injection graph ([ignite][c-ignite]). The docs warn that `Dependency` "can also obfuscate the execution order of your singletons" ([dependencies][d-dep-order]).
- **Types lost between server and client.** Not for Flamework's remotes: one interface types both sides and checks the arguments (pains 12 and 15). The charge fits a framework without a shared interface; Knit was not read.
- **Every game picking a different one.** On npm in the month to 2026-12-12: `@flamework/core` 11,624 downloads, `@flamework/networking` 8,130, `@flamework/components` 5,358, `roblox-ts` 28,476, `@rbxts/knit` 189 (npm's download API). These count installs, including CI, not games.

## Reliability

- One author: about 118 of core's 120 commits since 2021-05-15 (`git shortlog`). Networking has 68 commits, components 82, the transformer 183.
- No tests and no CI in any of the four repositories.
- The last release, 1.3.2, is from 2025-09-04; the docs last changed on 2025-02-09.
- ISC license.

## Beside Alloy

Only the pains both answer. "Speed" is what the code does, since neither was measured.

| Pain | Alloy 0.2.1 | Flamework 1.3.2 |
|---|---|---|
| 11 Validation | Every value against type and width, Instance class, lengths; drops bad packets. Floats take NaN and inf | Guard per argument, `t.interface` not strict; drops, warns, `onBadRequest`. inf passes, NaN doesn't |
| 12 Names | A declaration | Interface keys |
| 13 Buffers | Packs from the types; no batching yet | None |
| 14 Sides | `@cfg` raises or skips at run time; file names pick a remote's half | Services start only on the server; wrong-side handler is `undefined` |
| 16 Rate limits | `@ratelimit` per player, before decoding | None built in |
| 17 Yields | `async`/`await` on Futures | Promises on remote functions, with timeouts and cancel |
| 18 Cleanup | `using`, `defer`, `Scope` per function | Components only; users bring a Maid |
| 20 Thread errors | Traceback kept; unawaited Future silent | `OnStart` apart, `safeCall` for components |
| 24 Start order | By hand | `loadOrder` plus injection, at run time |
| 25 Cycles | A lint before running | An error while starting |
| 26 Attributes | Instance children typed; attributes not | Component attributes typed and checked |
| 39 Profiling | None | Labels per lifecycle call |
| Speed | Line-for-line Luau; some forms add a closure; remote decode under `pcall` | A closure and a spawn per listener per frame; Promises per packet |
| Reliability | CI with 2,971 tests; one main author; a release about every four days | No tests or CI; one author; no release since 2025-09 |
| Design | A language: the compiler checks matches, structs and remotes; luau-lsp checks types | A library and a transformer: types become run-time guards; the rest happens at run time |

## Not confirmed

- **Nothing was built or run.** Behaviour comes from the source and the docs.
- **The docs are older than 1.3.x.** Where they and the code differ, this file follows the code: the docs say the default timeout "Defaults to `10`" ([networking configuration][d-net-config]), and the code gives 30 seconds on the client and 10 on the server ([createNetworkingFunction][n-timeout]).
- **The issue trackers were not read.** This session's GitHub API access is limited to Rivet's own repository.
- **roblox-ts was not read,** so pains 1, 2, 4–10 and 27 say nothing about how well TypeScript answers them.
- **Download counts** came from npm's API and were not checked against another source.

[d-intro]: https://github.com/rbxts-flamework/documentation/blob/4c26388/docs/introduction.md#L14-L22
[d-intro-code]: https://github.com/rbxts-flamework/documentation/blob/4c26388/docs/introduction.md#L28-L34
[d-install]: https://github.com/rbxts-flamework/documentation/blob/4c26388/docs/installation.md#L64-L118
[d-config]: https://github.com/rbxts-flamework/documentation/blob/4c26388/docs/guides/configuration.md#L35
[d-lifecycle-start]: https://github.com/rbxts-flamework/documentation/blob/4c26388/docs/guides/lifecycle-events.md#L9
[d-dep-order]: https://github.com/rbxts-flamework/documentation/blob/4c26388/docs/guides/dependencies.md#L27-L33
[d-dep-cycle]: https://github.com/rbxts-flamework/documentation/blob/4c26388/docs/guides/dependencies.md#L45
[d-faq-build]: https://github.com/rbxts-flamework/documentation/blob/4c26388/docs/frequently-asked.mdx#L9-L13
[d-faq-dirty]: https://github.com/rbxts-flamework/documentation/blob/4c26388/docs/frequently-asked.mdx#L15-L16
[d-migration-maid]: https://github.com/rbxts-flamework/documentation/blob/4c26388/docs/migration.md#L62-L79
[d-blog-maid]: https://github.com/rbxts-flamework/documentation/blob/4c26388/blog/2023-12-18-flamework-release.md#L132
[d-net-hide]: https://github.com/rbxts-flamework/documentation/blob/4c26388/docs/additional-modules/networking/introduction.md#L19
[d-net-split]: https://github.com/rbxts-flamework/documentation/blob/4c26388/docs/additional-modules/networking/introduction.md#L29-L34
[d-net-config]: https://github.com/rbxts-flamework/documentation/blob/4c26388/docs/additional-modules/networking/configuration.md#L43-L53
[d-middleware]: https://github.com/rbxts-flamework/documentation/blob/4c26388/docs/additional-modules/networking/middleware.md#L5
[d-middleware-rate]: https://github.com/rbxts-flamework/documentation/blob/4c26388/docs/additional-modules/networking/middleware.md#L9
[d-global-handlers]: https://github.com/rbxts-flamework/documentation/blob/4c26388/docs/additional-modules/networking/global-handlers.md#L47
[d-attrs]: https://github.com/rbxts-flamework/documentation/blob/4c26388/docs/additional-modules/components/attributes.md#L4-L23
[d-instance-guard]: https://github.com/rbxts-flamework/documentation/blob/4c26388/docs/additional-modules/components/configuration.md#L52-L58
[c-dep-warn]: https://github.com/rbxts-flamework/core/blob/v1.3.2/src/flamework.ts#L29-L43
[c-addpaths]: https://github.com/rbxts-flamework/core/blob/v1.3.2/src/flamework.ts#L47-L86
[c-toposort]: https://github.com/rbxts-flamework/core/blob/v1.3.2/src/flamework.ts#L111-L112
[c-reuse]: https://github.com/rbxts-flamework/core/blob/v1.3.2/src/flamework.ts#L138-L178
[c-profile]: https://github.com/rbxts-flamework/core/blob/v1.3.2/src/flamework.ts#L158-L170
[c-ignite]: https://github.com/rbxts-flamework/core/blob/v1.3.2/src/flamework.ts#L196-L285
[c-oninit]: https://github.com/rbxts-flamework/core/blob/v1.3.2/src/flamework.ts#L246-L256
[c-tick]: https://github.com/rbxts-flamework/core/blob/v1.3.2/src/flamework.ts#L261-L284
[c-addpaths-decl]: https://github.com/rbxts-flamework/core/blob/v1.3.2/src/flamework.ts#L292-L302
[c-createguard]: https://github.com/rbxts-flamework/core/blob/v1.3.2/src/flamework.ts#L340
[c-service]: https://github.com/rbxts-flamework/core/blob/v1.3.2/src/flamework.ts#L368-L373
[c-controller]: https://github.com/rbxts-flamework/core/blob/v1.3.2/src/flamework.ts#L381-L386
[c-circular]: https://github.com/rbxts-flamework/core/blob/v1.3.2/src/modding.ts#L376-L379
[c-resolve-dep]: https://github.com/rbxts-flamework/core/blob/v1.3.2/src/modding.ts#L461-L501
[c-config]: https://github.com/rbxts-flamework/core/blob/v1.3.2/src/metadata.ts#L9-L14
[c-profiling-default]: https://github.com/rbxts-flamework/core/blob/v1.3.2/src/metadata.ts#L68-L72
[n-create-event]: https://github.com/rbxts-flamework/networking/blob/v1.3.2/src/index.ts#L21
[n-handler-types]: https://github.com/rbxts-flamework/networking/blob/v1.3.2/src/events/types.d.ts#L69-L83
[n-create-types]: https://github.com/rbxts-flamework/networking/blob/v1.3.2/src/events/types.d.ts#L110-L117
[n-undefined]: https://github.com/rbxts-flamework/networking/blob/v1.3.2/src/events/createNetworkingEvent.ts#L24-L46
[n-events-handler]: https://github.com/rbxts-flamework/networking/blob/v1.3.2/src/events/createGenericHandler.ts#L42-L43
[n-functions-handler]: https://github.com/rbxts-flamework/networking/blob/v1.3.2/src/functions/createGenericHandler.ts#L45-L85
[n-guard-mw]: https://github.com/rbxts-flamework/networking/blob/v1.3.2/src/middleware/createGuardMiddleware.ts#L8-L43
[n-mw-processor]: https://github.com/rbxts-flamework/networking/blob/v1.3.2/src/middleware/createMiddlewareProcessor.ts#L14-L21
[n-create-event-impl]: https://github.com/rbxts-flamework/networking/blob/v1.3.2/src/event/createEvent.ts#L61-L92
[n-wait]: https://github.com/rbxts-flamework/networking/blob/v1.3.2/src/event/createRemoteInstance.ts#L11-L33
[n-mock]: https://github.com/rbxts-flamework/networking/blob/v1.3.2/src/event/createRemoteInstance.ts#L41-L43
[n-remote-instance]: https://github.com/rbxts-flamework/networking/blob/v1.3.2/src/event/createRemoteInstance.ts#L35-L60
[n-timeout]: https://github.com/rbxts-flamework/networking/blob/v1.3.2/src/functions/createNetworkingFunction.ts#L15
[n-cancel]: https://github.com/rbxts-flamework/networking/blob/v1.3.2/src/function/createFunctionSender.ts#L85-L92
[n-errors]: https://github.com/rbxts-flamework/networking/blob/v1.3.2/src/function/errors.ts#L5-L11
[co-config]: https://github.com/rbxts-flamework/components/blob/v1.3.2/src/components.ts#L68-L133
[co-singleton]: https://github.com/rbxts-flamework/components/blob/v1.3.2/src/components.ts#L148-L154
[co-attrs]: https://github.com/rbxts-flamework/components/blob/v1.3.2/src/components.ts#L319-L339
[co-setup]: https://github.com/rbxts-flamework/components/blob/v1.3.2/src/components.ts#L354-L376
[co-onstart]: https://github.com/rbxts-flamework/components/blob/v1.3.2/src/components.ts#L364-L368
[co-listener]: https://github.com/rbxts-flamework/components/blob/v1.3.2/src/components.ts#L371
[co-cyclic]: https://github.com/rbxts-flamework/components/blob/v1.3.2/src/components.ts#L600-L603
[co-remove]: https://github.com/rbxts-flamework/components/blob/v1.3.2/src/components.ts#L635-L672
[co-infinite]: https://github.com/rbxts-flamework/components/blob/v1.3.2/src/componentTracker.ts#L160-L172
[tr-class]: https://github.com/rbxts-flamework/transformer/blob/v1.3.2/src/transformations/statements/transformClassDeclaration.ts#L106-L133
[tr-guard-param]: https://github.com/rbxts-flamework/transformer/blob/v1.3.2/src/util/functions/buildGuardFromType.ts#L263-L267
[tr-guard-fn]: https://github.com/rbxts-flamework/transformer/blob/v1.3.2/src/util/functions/buildGuardFromType.ts#L288-L290
[tr-guard-template]: https://github.com/rbxts-flamework/transformer/blob/v1.3.2/src/util/functions/buildGuardFromType.ts#L317-L319
[tr-guard-class]: https://github.com/rbxts-flamework/transformer/blob/v1.3.2/src/util/functions/buildGuardFromType.ts#L365-L369
[tr-guard-object]: https://github.com/rbxts-flamework/transformer/blob/v1.3.2/src/util/functions/buildGuardFromType.ts#L377-L393
[tr-guard-nominal]: https://github.com/rbxts-flamework/transformer/blob/v1.3.2/src/util/functions/buildGuardFromType.ts#L426-L432
[tr-net-obfuscate]: https://github.com/rbxts-flamework/transformer/blob/v1.3.2/src/transformations/macros/intrinsics/networking.ts#L10-L40
[tr-rojo]: https://github.com/rbxts-flamework/transformer/blob/v1.3.2/src/transformations/macros/intrinsics/paths.ts#L44
[t-number]: https://unpkg.com/browse/@rbxts/t@3.2.1/lib/ts.lua#L134-L145
[t-array]: https://unpkg.com/browse/@rbxts/t@3.2.1/lib/ts.lua#L958
[t-interface]: https://unpkg.com/browse/@rbxts/t@3.2.1/lib/ts.lua#L1112-L1130
[t-strict]: https://unpkg.com/browse/@rbxts/t@3.2.1/lib/ts.lua#L1138
[bs-order]: https://github.com/Fireboltofdeath/flamework-binary-serializer/blob/v0.7.0/src/createBinarySerializer.ts#L33-L35
[bs-array]: https://github.com/Fireboltofdeath/flamework-binary-serializer/blob/v0.7.0/src/serialization/createDeserializer.ts#L72-L74
[bs-blob]: https://github.com/Fireboltofdeath/flamework-binary-serializer/blob/v0.7.0/src/serialization/createDeserializer.ts#L176-L178
