# Remotes: every project in the collection for pains 11, 12 and 16

Read on 2026-12-14. Pain 11: "A client can send a remote anything, and every handler checks it by hand." Pain 12: "Remote names are strings, so renaming one breaks the game quietly." Pain 16: "Rate limits, validation and anti-exploit checks are written again in every game." The census ([census.md](census.md)) puts 119 projects under them. All are here but the 15 runtime type checkers, which [types-and-checks.md](types-and-checks.md) ran on a remote's payload. Of these 104, every rate limiter that runs on its own was run on the same calls and timed (18 of them), and every project was read for how it names a remote, what a wrong name does, and what it checks of what a client sends. Packing into buffers (pain 13) is in [packing.md](packing.md), and the buffer libraries' speed in [bench/targets](../bench/targets/README.md).

The answer first:

- **Rivet's `@limit(per_second: 4)` does every trace right and is among the fastest: 0.129 µs a check on Roblox.** It is a bucket of 4 calls a player that refills at 4 a second, emptied when the player leaves. networking (charliekendle), netweave and omeganet's `rateLimit` do the same, and pass the same traces. So Rivet's form stays.
- **8 of the 18 are a cooldown, which drops the second of two quick calls.** A burst of 10 gets 1 through Replica's full wait, Distracted Games' Remotes, remo, Praxis, create-throttle, ReplicatedRegistry2, omeganet's `throttle` and tether. A player who clicks twice fast loses a click.
- **Three get the limit itself wrong.** tether keeps one limit for the whole server: while one player spams, another calling 4 times a second gets 7 of 12 through. rbx-net counts a minute, so "240 a minute" lets all 48 of a 3-second spam through, and all 10 of a burst. Replica's default holds 3 calls, not 4.
- **Four keep something of every player who left.** ReplicatedRegistry2 keeps the Player itself: 10,000 players who left are all still alive, 699 bytes each. omeganet's `rateLimit` keeps 209 bytes a player, wispr 161, omeganet's `throttle` 97, and rbx-net 52 until its minute is up.
- **The slowest check is 2.7 µs, in networking (charliekendle), because each one copies and freezes the whole config.** rbx-net costs 1.8 µs, omeganet and wispr 0.5 to 0.75. All the rest, Rivet among them, are under 0.37 µs on Roblox. A rate limit's speed never matters beside a remote's own cost.
- **Of 56 remote libraries, 34 catch a wrong name before the game runs, and 22 do not.** 3 generate a module from a schema file (Blink, Zap, NetRay), and 31 declare each name once, in a module or a type both sides use, so a typo is a compile error in TypeScript or a type error under `--!strict`. The 21 that take a string at each call find a typo only in the game: the client waits forever (5 of them), gets nil after a timeout of 5 to 60 s (5), or the call goes nowhere without a word (1); TNet leaves the lookup to the game, and 9 were not traced. SentinelNet numbers its ports, and the server calls a wrong one a violation. In Rivet, `hti(5)` for `hit(5)` does not compile: `no name 'hti' here`.
- **8 of the 56 check every value a client sends, 6 more take checkers a remote, 4 give a hook, and 38 check nothing but, at most, a buffer's length.** netweave, Flamework's networking, net-eventemitter, net-functions, NetworkedSignals, strict-instances, SentinelNet and Schema check each call. remo, rbx-net, netbuilder, omeganet, networking (charliekendle) and the Flamework gateways mod take checkers a remote. Knit, RbxUtil, Tenet and Pigeon give a hook where the game writes its own. Rivet checks every value of a `server remote fn` by its type, as netweave does.

How it was measured. [bench/ratelimits.luau](bench/ratelimits.luau), run by [bench/ratelimits.sh](bench/ratelimits.sh), output in [bench/ratelimits.out](bench/ratelimits.out). Every limiter is set to "4 calls a second per player", by the code a game writes around it, as its docs or its own use show. Off Roblox the clock is virtual, in frames of 1/64 s so every time is exact in binary, and five traces run: **spam**, one player calling 16 times a second for 3 s (48 calls); **burst**, 10 calls in one frame; **fair**, a player calling 4 times a second for 3 s (12 calls, right at the limit); **others**, a second player calling 4 times a second while the first spams; **left**, 10,000 players each calling once and leaving, then the bytes still held per player 2 s later (beside the same loop with no limiter; under ±30 bytes is noise) and how many of those players are kept alive. Then each check is timed with the real clock, 100 players calling in turn as fast as the loop goes, so most calls are dropped, as under spam: the median of 9 rounds of 100,000 checks, off Roblox and as a Luau execution task on the test place. Nothing is saved there. A Luau execution task has no players, so there a table stands for each player, and Distracted Games' limiter, which takes only a real Player, is timed off Roblox only. Rivet's is the function `@limit(per_second: 4)` compiles to ([bench/ratelimits.rivet](bench/ratelimits.rivet) at -O1), taken out of the program. The Roblox times were run again on 2026-12-14, after the bench stopped slowing every `type` and `typeof` call on Roblox too ([bench/README.md](bench/README.md#type-and-typeof-on-roblox)): charliekendle's check, which calls `typeof` as it copies, went from 3.5 to 2.7 µs; the rest moved by under a third, in both directions.

## Rate limits: the same calls through every limiter

| Limiter | What it is | Set up in | Called by | Spam, of 48 | Burst, of 10 | Fair, of 12 | Others, of 12 | Left: bytes a player, players kept | µs a check, Roblox | off Roblox |
|---|---|---|---|---|---|---|---|---|---|---|
| Rivet `@limit` | a bucket of 4, refilled at 4 a second ([limit.luau](../tests/cases/limit.luau)) | 1 line | the compiler | 15 | 4 | 12 | 12 | 0, 0 | 0.129 | 0.160 |
| networking (charliekendle `d001639`) | a bucket, `MaxPacketsPerSecond` plus `BurstAllowance` ([RateLimiter.luau#L42](https://github.com/charliekendle/networking/blob/d0016393347f62f553065ffa4d08daa373b6ab8b/src/Shared/Security/RateLimiter.luau#L42)) | 3 lines | the handler | 15 | 4 | 12 | 12 | 0, 0 | 2.661 | 3.915 |
| netweave Budget (`fd20e1b`) | a bucket a channel declares with `rate` ([Budget.luau#L127](https://github.com/Hawakiki/netweave-ts/blob/fd20e1bb572d3e29a5e24fb1e2e1386250177709/packages/netweave/src/transport/Budget.luau#L127)) | 1 line | the library | 15 | 4 | 12 | 12 | 0, 0 | 0.253 | 0.249 |
| omeganet `rateLimit` (@rbxts 1.0.1) | a bucket, keyed by UserId (`out/middleware/builtins/rateLimit.luau`) | 6 lines | middleware | 15 | 4 | 12 | 12 | 209, 0 | 0.721 | 0.964 |
| Replica RateLimit (MadStudio `9cae236`) | the next allowed time, up to 1 s ahead ([RateLimit.luau#L72](https://github.com/MadStudioRoblox/Replica/blob/9cae236aee840b1f436b6b1a63c76f4384e285b7/src/ReplicatedStorage/ReplicaShared/RateLimit.luau#L72)) | 2 lines | the handler | 15 | 3 | 12 | 12 | 0, 0 | 0.158 | 0.181 |
| ReplicaService RateLimiter (`254f454`) | the same as Replica's, older ([RateLimiter.lua#L66](https://github.com/Mixu78/replicaservice-typings/blob/254f454b219ebf6f75cf47cd294580a6f531fb20/src/shared/RateLimiter.lua#L66)) | 2 lines | the handler | 15 | 3 | 12 | 12 | 0, 0 | 0.154 | 0.166 |
| red-blox Ratelimit (`1722554`) | 4 calls a window of 1 s, opened by the first call, closed by `task.delay` ([Ratelimit.luau#L14](https://github.com/red-blox/Util/blob/1722554b810c39b0a8dffe83243893d342ce40f9/libs/Ratelimit/Ratelimit.luau#L14)) | 1 line | the handler | 12 | 4 | 12 | 12 | 0, 0 | 0.068 | 0.058 |
| Red Ratelimit (synpixel `47e7439`) | red-blox's, with `>=` for `==` ([Ratelimit.lua#L19](https://github.com/synpixel/Red/blob/47e743980f6023d701f78533912ea37e346f2cff/lib/Util/Ratelimit.lua#L19)) | 1 line | the handler | 12 | 4 | 12 | 12 | 0, 0 | 0.056 | 0.061 |
| wispr WisprRateLimiter (@rbxts 1.0.37) | the times of the last 4 calls, a sliding second ([WisprRateLimiter.ts#L38](https://github.com/SawcyD/wispr/blob/0a975586956c3dc56679413fb7898d55f03fafd5/src/WisprRateLimiter.ts#L38)) | 2 lines | the handler | 12 | 4 | 12 | 12 | 161, 0 | 0.751 | 0.970 |
| Replica RateLimit, full wait | a cooldown of 1/4 s | 2 lines | the handler | 12 | 1 | 12 | 12 | 0, 0 | 0.141 | 0.163 |
| Remotes (Distracted Games `4ee6e8e`) | a cooldown ([RateLimit.luau#L30](https://github.com/Distracted-Games/Remotes/blob/4ee6e8eb8a6ffc7d96e143367faf932051d59584/src/Network/Middleware/RateLimit.luau#L30)) | 2 lines | middleware | 12 | 1 | 12 | 12 | 0, 0 | needs a Player | 0.498 |
| remo throttleMiddleware (`da8fe74`) | a cooldown a sender's name, timed on Heartbeat ([throttleMiddleware.luau#L51](https://github.com/littensy/remo/blob/da8fe7469856169028df14c46b38b6edae084f3e/src/middleware/throttleMiddleware.luau#L51)) | 4 lines | middleware | 12 | 1 | 12 | 12 | 0, 0 | 0.361 | 0.832 |
| Praxis RateLimiter (`2e1d721`) | a cooldown, one for everyone: the game keeps one a player ([init.luau#L38](https://github.com/MiaGobble/Praxis/blob/2e1d721e0176264643a462fbfe82a079856a2ff7/src/Packages/RateLimiter/init.luau#L38)) | 11 lines | the handler | 12 | 1 | 12 | 12 | 0, 0 | 0.151 | 0.179 |
| create-throttle (`b64657a`) | a cooldown, one for everyone: the game keeps one a player ([init.luau#L46](https://github.com/sap0bombado/create-utils/blob/b64657a7a77d862ab617c75dd1329abb45aa9bb5/lib/create-throttle/src/init.luau#L46)) | 9 lines | the handler | 12 | 1 | 12 | 12 | 0, 0 | 0.135 | 0.147 |
| ReplicatedRegistry2 `rate_limit` (`bb7864f`) | a cooldown a sender, never forgotten ([init.luau#L206](https://github.com/athar-adv/ReplicatedRegistry2/blob/bb7864f78f2f82eaa0a61bd954955e0494de4ddf/src/init.luau#L206)) | 1 line | the library | 12 | 1 | 12 | 12 | 699, 10,000 | 0.113 | 0.136 |
| omeganet `throttle` (@rbxts 1.0.1) | a cooldown, keyed by UserId (`out/middleware/builtins/throttle.luau`) | 6 lines | middleware | 12 | 1 | 12 | 12 | 97, 0 | 0.489 | 0.766 |
| tether `rateLimit` (@rbxts 1.4.21) | a cooldown for the whole server, not a player ([builtin-middlewares.ts#L49](https://github.com/R-unic/tether/blob/0c861e76eed69450d94cab51cc2446d7cf0e4415/src/builtin-middlewares.ts#L49)) | 2 lines | middleware | 12 | 1 | 12 | **7** | 0, 0 | 0.218 | 0.214 |
| rbx-net RateLimit (@rbxts 3.0.10) | a count a minute, every count cleared each 60 s ([index.ts#L33](https://github.com/roblox-aurora/rbx-net/blob/2bf452561f7050fed486d1aa83766a4a7507788b/src/middleware/RateLimitMiddleware/index.ts#L33)) | 4 lines | middleware | **48** | **10** | 12 | 12 | 52, 0 | 1.775 | 2.109 |

"Set up in" is the lines a game writes to make the limit, from the bench; where the handler calls it, the handler adds one more. charliekendle's 2.7 µs: `Config.Get()` returns a deep copy, frozen, on every call ([init.luau#L139](https://github.com/charliekendle/networking/blob/d0016393347f62f553065ffa4d08daa373b6ab8b/src/Shared/Config/init.luau#L139), [TableUtil.luau#L47](https://github.com/charliekendle/networking/blob/d0016393347f62f553065ffa4d08daa373b6ab8b/src/Shared/Utilities/TableUtil.luau#L47)). Replica holds 3, not 4, because a call is let through only while the next allowed time is under a second ahead (`rate_time - os_clock < 1`): the fourth would be exactly a second ahead. remo is cheaper on Roblox than off it because its cost is a Heartbeat connection a window, which the stand-in makes in Luau. red-blox's check is a table read once a window is full; its `task.delay` a player a window costs nothing per check.

Copies, read and not run: OphidieDev/Replica (`c0f3f4b`), KyleHercegg/replica (`5632ad6`) and 6ixfalls/rbxts-mad-replica (`d9fed41`) carry Replica's RateLimit unchanged; AcurrzDev/rbxts-redblox-ts (`9ba81c2`) carries red-blox's.

Read and not run, since their limit sits inside their own remote and cannot be called alone:

- **SentinelNet** counts calls under a port's `RateLimit` interval and calls a burst past `BurstLimit` a violation, which its README answers with a kick; it runs before the packet is read ([sv_gateway.luau#L101-L122](https://github.com/movloat/SentinelNet/blob/a500cdd467f7c2aef08afd25b093a154e39e36bb/src/server/sv_gateway.luau#L101-L122)).
- **ByteNet Max** gives each player a bucket of 8,192 bytes a second, by size, not count ([server.luau#L49-L64](https://github.com/Elitriare/ByteNet-Max/blob/8a4eb6b89cb667c298bee455e2722912e33ee3e0/src/process/server.luau#L49-L64)).
- **gamestate** gives each player a bucket of 10 broadcasts, refilled at 5 a second ([ServerNode.lua#L77-L83](https://github.com/Venignuss/gamestate/blob/8508d41f603dc948e2bbd8cb5053d3577bd18984/src/Server/ServerNode.lua#L77-L83)).
- **netbuilder** counts requests a window per UserId, timed by `DateTime.now().UnixTimestamp`, which is whole seconds ([RateLimiter.ts#L52](https://github.com/Rimuy/netbuilder/blob/5e507dbff62e09fcdec29e8370568d0c107dceb2/src/Middleware/RateLimiter.ts#L52)).
- **TNet** counts down `RequestsPerMinute` and, when none are left, throws `Rate Limit Reached.` in the handler ([NetSignal.ts#L83](https://github.com/TrizaCorporation/TNet-ts/blob/56201a4acfea12fc4818b643bd749b8ea5cb6ee7/src/Dependencies/NetSignal.ts#L83)); a loop sets every count back ([NetSignal.ts#L24](https://github.com/TrizaCorporation/TNet-ts/blob/56201a4acfea12fc4818b643bd749b8ea5cb6ee7/src/Dependencies/NetSignal.ts#L24)).
- **Schema** limits its handshake to 20 a second ([handshake.luau#L30](https://github.com/TheRealKr3ative/Schema/blob/8c57440ab0d98f138a4879f69fb43c65f30b490c/src/handshake.luau#L30)).
- **RemoteTable-Light** drops a player's events past 8,000 bytes ([init.luau#L278](https://github.com/Brawldude2/RemoteTable-Light/blob/46e96e4f2da1fbdbd902cacd8f92a0300df39314/src/Shared/Packet/init.luau#L278)).
- **Warp** documents `rateLimit = { maxEntrance, interval }` for its 1.0 ([ratelimit.md](https://github.com/imezx/Warp/blob/fb28e9a3b6b714a06d2e9637d2cb813459e8bd55/docs/api/1.0/ratelimit.md)); its code at `fb28e9a` (1.1) has none. **BridgeNet** sets `_rateLimit = nil` when a bridge is destroyed and has no limit ([ServerBridge.lua#L388](https://github.com/ffrostflame/BridgeNet/blob/89d2b26ec1793a79e845127d904964b5dd0c45c5/src/ServerBridge.lua#L388)). Lync, Pigeon and Scribe throttle their own warnings, reports or sweeps, not a client's calls.

## Anti-exploit checks beyond rate limits

- **networking (charliekendle)** counts a strike for each dropped packet and, at 5 in a row, fires a hook; it never kicks on its own ([SecurityMonitor.luau#L1-L25](https://github.com/charliekendle/networking/blob/d0016393347f62f553065ffa4d08daa373b6ab8b/src/Shared/Security/SecurityMonitor.luau#L1-L25)).
- **SentinelNet** checks each port's `ExpectedType` and calls a closed port a violation ([sv_gateway.luau#L97](https://github.com/movloat/SentinelNet/blob/a500cdd467f7c2aef08afd25b093a154e39e36bb/src/server/sv_gateway.luau#L97)).
- **Secure-Cast** (archived) simulates every projectile on the server ([init.lua#L59](https://github.com/1Axen/Secure-Cast/blob/fe3c585d5803edc8b6374ecde88ec6b22d7780b5/src/init.lua#L59)). **meteor** checks flight, teleports and bots ([Anti-Fly.server.luau#L12](https://github.com/quixaq/meteor/blob/e9ea4d178e61b18374e12aa3d2de827f24046b5c/src/server/Meteor/Anti-Fly.server.luau#L12)). **BubbleCAPTCHA** is a picture test ([Client.luau#L13](https://github.com/NATACHIYENSE/BubbleCAPTCHA/blob/7f62547cbcc15c466db013f31c5b2c8402bced29/Client.luau#L13)). **bloxguard** scans a place file for backdoors ([README.md](https://github.com/waltuov/bloxguard/blob/9674239f37992e5e82045cffbfb6ac12246c4d2d/README.md)). **dev-suite** puts admin actions behind an authentication callback ([RemoteEvents.luau#L24](https://github.com/4x8Matrix/dev-suite/blob/3267da36ab753f3a5564047d9251b0073b793dd0/Source/Server/Singletons/RemoteEvents.luau#L24)). **Pigeon** watches each client's heartbeats and reports forged ones ([Heartbeat.luau#L259-L264](https://github.com/thekingofspace/Pigeon/blob/3b00f314d427c3fbd05e6c14bef73f15cee2b053/src/Pigeon/Heartbeat.luau#L259-L264)).
- **aegis** and **encryptednet** encrypt what a remote carries, after a key exchange through a RemoteFunction (`out/server.luau` in each). The client holds its key, so an exploiter on that client reads and sends as it does.

## Names and checks: every project

Roblox's `WaitForChild` with no timeout waits until the child exists, and warns after 5 s that it may wait forever; with a timeout it gives nil ([Instance.yaml](https://github.com/Roblox/creator-docs/blob/f1ece7cb80df667ec3578df1f85fd4581a167278/content/en-us/reference/engine/classes/Instance.yaml#L2148-L2173), 2026-12-12). "Not traced" means the name's lookup was found but what a wrong one does was not followed through the library. "None found" means no check of the values was found in its code.

### Generated from a schema file: 3

| Project | How a remote is named | A wrong name | Checks what a client sends | Where |
|---|---|---|---|---|
| 1axen/blink | a `.blink` file, compiled to a module for each side | a type error in the generated module's types | the buffer's length at most; NaN and out-of-range values pass (bench/targets) | [init.luau#L1217](https://github.com/1axen/blink/blob/86b04ef50101fea622f7b701eaf936924040e5cd/src/Generator/init.luau#L1217) |
| AstaWasTaken/NetRay-Compile | an IDL file, compiled to a module for each side | a type error in the generated module's types | the buffer's length at most; NaN and out-of-range values pass (bench/targets) | [Runtime.luau#L750](https://github.com/AstaWasTaken/NetRay-Compile/blob/bf31a779fe8d24743d611206d092f97a3c0e950d/src/generator/Runtime.luau#L750) |
| red-blox/zap | a `.zap` file, compiled to a module for each side | a type error in the generated module's types | the buffer's length at most; NaN and out-of-range values pass (bench/targets) | [README.md](https://github.com/red-blox/zap/blob/8cd17ab78192217600eec6f688ed8f8aab18d707/README.md) |

### Declared once, in a module or a type both sides use: 31

| Project | How a remote is named | A wrong name | Checks what a client sends | Where |
|---|---|---|---|---|
| @rbxts/aegis | an enum of messages over three fixed remotes | a compile error | none found: a nonce, and encryption | `out/server.luau:48` ([npm 1.0.1](https://www.npmjs.com/package/@rbxts/aegis)) |
| @rbxts/fast-replica | `createReplicas({ ... })`, typed keys; a remote each, by name | a compile error; at run time `WaitForChild(remote, 15)` gives nil after 15 s | none found | `out/remotes/constructor.lua:24` ([npm 3.0.2](https://www.npmjs.com/package/@rbxts/fast-replica)) |
| @rbxts/link | a shared module, each remote named by the line it is made on (`debug.info(3, 'l')`) | nil from the module; moving a line renames a remote | none found | `src/shared.lua:6` ([npm 1.2.3](https://www.npmjs.com/package/@rbxts/link)) |
| @rbxts/rbxts-link | as link: the line a remote is made on | as link | none found | `out/linkClient.lua:9` ([npm 2.0.0](https://www.npmjs.com/package/@rbxts/rbxts-link)) |
| @rbxts/wired | `DeclareRemotes("Remotes", { ... })` | a compile error; the client waits on `WaitForChild(self._Name)` with no timeout | none found | `src/Client/ClientNamespace.luau:33` ([npm 0.2.4](https://www.npmjs.com/package/@rbxts/wired)) |
| Axp3cter/Lync | a schema module both sides require | nil from the schema table; a type error under `--!strict` | the buffer's length at most; NaN and out-of-range values pass (bench/targets) | [Transport.luau#L76](https://github.com/Axp3cter/Lync/blob/3dbcbd31fd95cddda6b7f945e23c3ee18de8de80/src/channel/Transport.luau#L76) |
| Bytebit-Org/roblox-NetworkedSignals | description objects with a name and `t` checks, shared | nil from `FindFirstChild(description.name)` | yes, each call against its description's checks | [ClientSignalListener.ts#L42](https://github.com/Bytebit-Org/roblox-NetworkedSignals/blob/b2b4213a8852eaa09984a6481e76bda6aa964aa2/src/implementation/ClientSignalListener.ts#L42) |
| coconut-crew/lux | messages made in code (`lux.tbl_message`), two remotes under fixed names | nil from the table of messages | the buffer's length at most; NaN and out-of-range values pass (bench/targets) | [init.luau#L832](https://github.com/coconut-crew/lux/blob/aca4248c5ef63e0ef3000b254bce7b0b6e5d4e9e/src/init.luau#L832) |
| Distracted-Games/Remotes | the names in two enum lists, typed by `StrictEnum.FromUnion` | a type error | none: its middleware checks admin, distance and rate | [README.md#L60](https://github.com/Distracted-Games/Remotes/blob/4ee6e8eb8a6ffc7d96e143367faf932051d59584/README.md#L60) |
| Elitriare/ByteNet-Max | as ByteNet, with queries | as ByteNet | the buffer's length at most, and 8,192 bytes a second a player; NaN and out-of-range values pass (bench/targets) | [client.luau#L101](https://github.com/Elitriare/ByteNet-Max/blob/8a4eb6b89cb667c298bee455e2722912e33ee3e0/src/process/client.luau#L101) |
| encodedlux/pact | declared events and functions in a shared module | nil from the module; a type error under the new solver | the buffer's length at most; NaN and out-of-range values pass (bench/targets) | [transport.luau#L97](https://github.com/encodedlux/pact/blob/d6e56ad2fdfd7705208a625df3252d1c32896f8b/src/network/transport.luau#L97) |
| evilbocchi/fletchette | `signal<T>()` in a shared module; a Flamework macro takes the name from the line | a compile error | none found beyond its serializer | [PacketMacro.ts#L45](https://github.com/evilbocchi/fletchette/blob/0e2ede38299be9346650c0f1363c6f6b027045c8/src/PacketMacro.ts#L45) |
| ffrostfall/ByteNet | `defineNamespace` and `definePacket` in a module both sides require | nil from the namespace table; a type error under `--!strict` | the buffer's length at most; NaN and out-of-range values pass (bench/targets) | [client.luau#L48](https://github.com/ffrostfall/ByteNet/blob/fbdb156b6dafdd9ba58741ded20610215de3a39e/src/process/client.luau#L48) |
| Hawakiki/netweave-ts | a namespace of channels in a module both sides load; its TypeScript transformer checks each | a compile error | yes, every value against its declared type before any handler, as Rivet does (bench/targets) | [Link.luau#L162](https://github.com/Hawakiki/netweave-ts/blob/fd20e1bb572d3e29a5e24fb1e2e1386250177709/packages/netweave/src/transport/Link.luau#L162) |
| karikera/rbx-remoteevent | a definitions object; the client finds each by its key | a compile error; at run time `WaitForChild(name)` with no timeout | none found | [main.lua#L63](https://github.com/karikera/rbx-remoteevent/blob/8cc56e32f35fcd8c0bb2c23ce5566cc1d0fb158b/main.lua#L63) |
| KashTheKing/library | a `Packets` module beside each package | nil from the module | none found | [init.luau#L637](https://github.com/KashTheKing/library/blob/32376378c512a26ec0612cacd4d7031dfe33e3d2/packages/src/Stagger/init.luau#L637) |
| littensy/flamework-gateways-mod | gateway types; `emit("clientEvent")` takes only their keys | a compile error | opt-in: guards and pipes on each gateway method | [server-remote.ts#L28](https://github.com/littensy/flamework-gateways-mod/blob/d72dd89c13a2279cf8bc2f1fd15905bce98b22ec/src/create-server/server-remote.ts#L28) |
| littensy/remo | `createRemotes({ ... })`, one key a remote | a type error (TypeScript or `--!strict`); nil at run time | opt-in: a `t` checker a parameter, and a failed one throws in the handler's thread | [createRemote.luau#L108](https://github.com/littensy/remo/blob/da8fe7469856169028df14c46b38b6edae084f3e/src/server/createRemote.luau#L108) |
| Mixu78/net-eventemitter | an object of `t` tuples, its keys the names | a compile error; at run time `FindFirstChild(eventName)` gives nil | yes, each call against its `t` tuple | [server.ts#L93](https://github.com/Mixu78/net-eventemitter/blob/44c3bcab51ce77896421aff22edd6e0c8f6879ad/src/server.ts#L93) |
| Mixu78/net-functions | an object of `t` tuples, its keys the names | a compile error; at run time `FindFirstChild(eventName)` gives nil | yes, the count and each `t` check | [index.ts#L78](https://github.com/Mixu78/net-functions/blob/a8b6498686762fb3212b2a7c7b2b33f78cac4ac6/src/index.ts#L78) |
| R-unic/tether | a `const enum Message` and a typed emitter | a compile error | none found beyond its serializer | [relayer.ts#L17](https://github.com/R-unic/tether/blob/0c861e76eed69450d94cab51cc2446d7cf0e4415/src/relayer.ts#L17) |
| rbxts-flamework/networking | an interface of events, its keys the names | a compile error | yes: Flamework writes a guard for each parameter from its type | [createGenericHandler.ts#L43](https://github.com/rbxts-flamework/networking/blob/3bd58cd0c722f7ebbe839e72395967df0fb9b1ab/src/events/createGenericHandler.ts#L43) |
| rbxts-libraries/rbxts-mutable-fast-replica | as fast-replica, of which it is a fork | as fast-replica | none found | [constructor.lua#L24](https://github.com/rbxts-libraries/rbxts-mutable-fast-replica/blob/f0ac4e3717ae6e068be57873a08877d69fd76200/src/remotes/constructor.lua#L24) |
| Rimuy/netbuilder | `DefinitionBuilder("PrintMessage")` bound into a builder; calls go through `Definitions.Client.PrintMessage` | a compile error | opt-in: `SetArguments(t.string)` | [RemoteResolver.ts#L201](https://github.com/Rimuy/netbuilder/blob/5e507dbff62e09fcdec29e8370568d0c107dceb2/src/Core/RemoteResolver.ts#L201) |
| roblox-aurora/rbx-net | `Net.Definitions.Create({ ... })`, one key a remote | a compile error in TypeScript; nil in Luau | opt-in: the `TypeChecking` middleware with `t` checkers | [index.ts#L71](https://github.com/roblox-aurora/rbx-net/blob/2bf452561f7050fed486d1aa83766a4a7507788b/src/definitions/index.ts#L71) |
| RsMan-Dev/rbxts-bridge | keys of a global `BridgeEventMap` interface | a compile error | none found: JSON messages | [bridge.ts#L24](https://github.com/RsMan-Dev/rbxts-bridge/blob/eec332021e2140d49affa01664a9165a4865d70f/src/bridge.ts#L24) |
| surfdev7/atlas | rbx-net's `Definitions.Create` | as rbx-net | none: rbx-net's checks are not used | [remotes.ts#L3](https://github.com/surfdev7/atlas/blob/038ffb495b4588317f745164a4f3527d7883f15e/src/remotes.ts#L3) |
| wo-der/bytenet-fixed | as ByteNet, of which it is a fork | as ByteNet | the buffer's length at most; NaN and out-of-range values pass (bench/targets) | [client.luau#L48](https://github.com/wo-der/bytenet-fixed/blob/f14a19e72c0b9c449516e731b00b907585308c55/src/process/client.luau#L48) |
| wobotomite/sendbufs | a frozen table of `sendbufs.event(schema)` | nil from the table; a type error under `--!strict` | the buffer's length at most; NaN and out-of-range values pass (bench/targets) | [server.luau#L137](https://github.com/wobotomite/sendbufs/blob/df24a34fe905bf6209f53f9e4ac564e94667096a/src/init-modules/server.luau#L137) |
| xethlyx/dispatcher | keys of operation types shared by both sides | a compile error | none found | [baseClientDispatcher.ts#L64](https://github.com/xethlyx/dispatcher/blob/9b4cb11f0c8596750d3bfed6c6e0480f937011af/src/baseClientDispatcher.ts#L64) |
| YetAnotherClown/YetAnotherNet | `Route.new()` in a shared routes module | nil from the module; a type error under `--!strict` | the buffer's length at most; NaN and out-of-range values pass (bench/targets) | [Bridge.luau#L466](https://github.com/YetAnotherClown/YetAnotherNet/blob/a8f8f7e4669f140578d221d1366d5f1479836ad3/lib/Bridge.luau#L466) |

### Numbered: 1

| Project | How a remote is named | A wrong name | Checks what a client sends | Where |
|---|---|---|---|---|
| movloat/SentinelNet | numbered ports, opened by number on each side | the server calls it a violation, `PORT_NOT_EXIST` (its README kicks) | yes: `ExpectedType` on each port, and a burst limit | [sv_gateway.luau#L97](https://github.com/movloat/SentinelNet/blob/a500cdd467f7c2aef08afd25b093a154e39e36bb/src/server/sv_gateway.luau#L97) |

### A string at each call: 21

| Project | How a remote is named | A wrong name | Checks what a client sends | Where |
|---|---|---|---|---|
| @rbxts/abstractify | a string at each `on` and `emit` | the client waits on `WaitForChild(name)` with no timeout | none found | `out/ipcClient.lua:36` ([npm 1.1.5](https://www.npmjs.com/package/@rbxts/abstractify)) |
| @rbxts/omeganet | a `name` string in `Omega.create` | `WaitForChild(name, 10)`: nil after 10 s | opt-in: its `validate` middleware | `out/remote/RemoteFunction.luau:43` ([npm 1.0.1](https://www.npmjs.com/package/@rbxts/omeganet)) |
| backslashkeys/strict-instances | a string, with its types | `WaitForChild(name)` with no timeout | yes, `typeof` of each argument (no tables) | [TypedRemotes.lua#L16](https://github.com/backslashkeys/strict-instances/blob/a1f3616fcdd4d666fd0262dedff4201b5fb2ae04/src/TypedRemotes.lua#L16) |
| Bytebit-Org/roblox-ServerNetworkedValues | a value object's name | `WaitForChild(name)` with no timeout | server to client only | [ServerNetworkedValuesReader.ts#L135](https://github.com/Bytebit-Org/roblox-ServerNetworkedValues/blob/bdb8d3b7c1d248cac8560a15a79856fc83ba6a10/src/client/classes/ServerNetworkedValuesReader.ts#L135) |
| charliekendle/networking | a channel string and an event string at each call | `WaitForChild(name, timeout)` for the channel; an unknown event finds no handler | opt-in: `Expect` with its validators, before the handler | [RemoteRegistry.luau#L65](https://github.com/charliekendle/networking/blob/d0016393347f62f553065ffa4d08daa373b6ab8b/src/Shared/Core/RemoteRegistry.luau#L65) |
| ffrostflame/BridgeNet | a bridge's string name over one remote | not traced | none found | [ClientBridge.lua#L102](https://github.com/ffrostflame/BridgeNet/blob/89d2b26ec1793a79e845127d904964b5dd0c45c5/src/ClientBridge.lua#L102) |
| ffrostflame/BridgeNet2 | a bridge's string name (`ReferenceBridge`) | not traced | none found | [dataModelTree.luau#L58](https://github.com/ffrostflame/BridgeNet2/blob/d7fd18a9613004c9cab959ec96b62ba3c3f9ac2e/src/dataModelTree.luau#L58) |
| froststarinteractive/hermes | a string | `WaitForChild(name, 5)`: nil after 5 s | none found | [networking.luau#L21](https://github.com/froststarinteractive/hermes/blob/4245e0908b0ac65f10a0f1f25f8a108b70e2fbd8/src/networking.luau#L21) |
| imezx/Warp | a string, turned into an id (`Identifier.get_id`) | not traced | none: a schema packs the buffer; NaN and out-of-range values pass (bench/targets) | [init.luau#L57](https://github.com/imezx/Warp/blob/fb28e9a3b6b714a06d2e9637d2cb813459e8bd55/src/Server/init.luau#L57) |
| Madonox/Commons | a string (`RegisterEvent`) | not traced | none found | [NettyClient.luau#L64](https://github.com/Madonox/Commons/blob/67b4bc1af44c2a255c92916299cd06a306391754/src/Commons/Netty/NettyClient.luau#L64) |
| monotter/netts | a string over one remote | no listener for it: the call is dropped without a word | none found | [NetTS.ts#L41](https://github.com/monotter/netts/blob/e9cf84ebb5b0a70b32f0a9df67b6abc974e33f07/src/NetTS.ts#L41) |
| murmanox/ts-remote | a string, with an interface for its types | `WaitForChild(name)` with no timeout | none found | [NetworkEvent.lua#L26](https://github.com/murmanox/ts-remote/blob/849a0b42f8c5e445e6b204cdf64da71fa97f6799/src/NetworkEvent.lua#L26) |
| raphtalia/Postman | a string | not traced | none found | [init.lua#L61](https://github.com/raphtalia/Postman/blob/8f0860e18fb697e5149d3c659d589d7bd0722e46/src/init.lua#L61) |
| revvy02/Tenet | a network string and a signal string | a promise (`getClientSignalAsync`); not traced further | a hook only: inbound middleware, which the game writes | [ClientNetwork.lua#L170](https://github.com/revvy02/Tenet/blob/2b74c61f84b41ded69094a3867194ead58198039/src/Primitives/Client/ClientNetwork.lua#L170) |
| Sleitnick/Knit | a service's name, `Knit.GetService("MoneyService")` | Comm waits 60 s on `WaitForChild`, then errors | a hook only: middleware the game writes | [KnitClient.luau#L285](https://github.com/Sleitnick/Knit/blob/bb1ecf3dea69ca89147b9abe802a8c14399cb5e5/src/KnitClient.luau#L285) |
| Sleitnick/RbxUtil | a string (`Net:RemoteEvent(name)`, Comm's namespaces) | `WaitForChild(name, 10)`, then an error (Comm: 60 s) | a hook only: Comm's middleware, which the game writes | [init.luau#L36](https://github.com/Sleitnick/RbxUtil/blob/5437776752daaeb2f6e43b23c03be2ee5af71a56/modules/net/init.luau#L36) |
| synpixel/Red | a namespace string and an event string over one remote | not traced | none found | [init.lua#L27](https://github.com/synpixel/Red/blob/47e743980f6023d701f78533912ea37e346f2cff/lib/Net/init.lua#L27) |
| tacheometry/SimpleSignals | a string at each `on` and `fire` | `WaitForChild(name)` with no timeout | none found | [index.ts#L37](https://github.com/tacheometry/SimpleSignals/blob/b49c8add20684b8f5b545e7c3a51fb8b9dbfce60/src/index.ts#L37) |
| thekingofspace/Pigeon | a namespace string and an event string | not traced | a hook only: a stage guard a call, which the game writes | [Network.luau#L298](https://github.com/thekingofspace/Pigeon/blob/3b00f314d427c3fbd05e6c14bef73f15cee2b053/src/Pigeon/Network.luau#L298) |
| TheRealKr3ative/Schema | a string in `define` and `subscribe` | not traced | yes, against the shape given to `define` | [Schema.luau#L156](https://github.com/TheRealKr3ative/Schema/blob/8c57440ab0d98f138a4879f69fb43c65f30b490c/src/Schema.luau#L156) |
| TrizaCorporation/TNet-ts | the game finds the RemoteEvent itself and hands it over | whatever the game's lookup does | none: a count of requests a minute | [NetSignal.ts#L106](https://github.com/TrizaCorporation/TNet-ts/blob/56201a4acfea12fc4818b643bd749b8ea5cb6ee7/src/Dependencies/NetSignal.ts#L106) |

### State replication: a name a kind of state: 34

| Project | How a remote is named | A wrong name | Checks what a client sends | Where |
|---|---|---|---|---|
| 6ixfalls/rbxts-mad-replica | Replica's tokens, typed by a global interface | a compile error | rate limit only | [ReplicaServer.lua#L946](https://github.com/6ixfalls/rbxts-mad-replica/blob/d9fed41bd81142f5606f2c2c4c9b6adfed31d4ac/src/ReplicaServer.lua#L946) |
| @rbxts/flamework-shared-components-react | Flamework components synced | - | none found | `package.json` ([npm 1.1.4](https://www.npmjs.com/package/@rbxts/flamework-shared-components-react)) |
| @rbxts/matter-sync | Matter components; the game sends its payloads on its own remotes | - | none found | `README.md` ([npm 0.4.0](https://www.npmjs.com/package/@rbxts/matter-sync)) |
| @rbxts/rblxsync | RblxState's states replicated | - | none found | `package.json` ([npm 1.1.2](https://www.npmjs.com/package/@rbxts/rblxsync)) |
| @rbxts/replion | a Replion's string name over one remote | not traced | none found | `src/Client.lua:8` ([npm 1.0.21](https://www.npmjs.com/package/@rbxts/replion)) |
| @rbxts/reply | a Rokux store replicated | - | none found | `out/init.lua` ([npm 0.0.4](https://www.npmjs.com/package/@rbxts/reply)) |
| @rbxts/shared-classes-reflex | classes synced through Reflex | - | none found | `out/source/Shared.lua:19` ([npm 2.1.5](https://www.npmjs.com/package/@rbxts/shared-classes-reflex)) |
| anexpia/syncee | tables replicated by name, optionally by schema | not traced | none found | [README.md](https://github.com/anexpia/syncee/blob/6b8fc1e25c0464d85eb074e7afe8df4dbfe597bf/README.md) |
| astroguh01-arch/Vector | variables of an entity by name (`Var = "Health"`) | not traced | none found | [init.luau#L1094](https://github.com/astroguh01-arch/Vector/blob/87257964bb49a13c0153a1f717663b602e8de4b8/Vector/init.luau#L1094) |
| athar-adv/ReplicatedRegistry2 | registry keys | the server tries 5 times to find the key | opt-in: filters (`rate_limit`, `custom`) | [init.luau#L230](https://github.com/athar-adv/ReplicatedRegistry2/blob/bb7864f78f2f82eaa0a61bd954955e0494de4ddf/src/init.luau#L230) |
| Brawldude2/RemoteTable-Light | tables by token | not traced | a cap of 8,000 bytes | [TokenRegistry.luau#L14](https://github.com/Brawldude2/RemoteTable-Light/blob/46e96e4f2da1fbdbd902cacd8f92a0300df39314/src/Shared/TokenRegistry.luau#L14) |
| cuberootmctoasted/covenant | ECS components | - | none found | [README.md](https://github.com/cuberootmctoasted/covenant/blob/f69a7ded55a4bae0206643907588a3f757c758fe/README.md) |
| demi-dog/duplecs | ECS components, matched by `jecs.Name` on both sides | an unmatched name: not traced | none found | [README.md](https://github.com/demi-dog/duplecs/blob/06085a5b7d4014e0e1da251069612a5bda21c12c/README.md) |
| ericplane/Scribe | player data fields, typed | a type error | none found | [Transport.luau#L88](https://github.com/ericplane/Scribe/blob/e9c81f2383fa7bdfa6dbb1b2c0a747f87f5c5e26/src/Internal/Transport.luau#L88) |
| GamingGuy84/Flux | a state's string name (`OnNew("PlayerState")`) | the listener never fires | none found | [README.md](https://github.com/GamingGuy84/Flux/blob/e3993428ff1d05bd44b446032410cd29d9d5ba6c/README.md) |
| Grunionnn/DataService | player data keys | - | none found | [DataServiceServer.luau#L99](https://github.com/Grunionnn/DataService/blob/7ad322305f1011ab8639e10b28ba0324e14ac44f/src/DataServiceServer.luau#L99) |
| headjoe3/rbxts-replica | a registry key a replicant | nil from `FindFirstChild(key)` | none found | [init.lua#L139](https://github.com/headjoe3/rbxts-replica/blob/97c03325ab099c197913b853ccc5efc07336528c/lib/init.lua#L139) |
| KyleHercegg/replica | as Replica, of which it is a copy | as Replica | rate limit only | [server.lua#L946](https://github.com/KyleHercegg/replica/blob/5632ad631fd59239be7b47e4324de175660d4925/src/server.lua#L946) |
| MadStudioRoblox/Replica | a token string a kind of state (`Replica.Token("PlayerData")`) | the client's listener for that token never fires | rate limit only | [Remote.luau#L111](https://github.com/MadStudioRoblox/Replica/blob/9cae236aee840b1f436b6b1a63c76f4384e285b7/src/ReplicatedStorage/ReplicaShared/Remote.luau#L111) |
| MelonBytes-Studio/sweet-charm | Charm atoms | - | none found | [README.md](https://github.com/MelonBytes-Studio/sweet-charm/blob/b00696f8dc83eaabe65323db63cc243d8f640b7f/README.md) |
| MiaGobble/Praxis | a collection; its Replicator replicates state | - | opt-in: its Typer | [Replicator](https://github.com/MiaGobble/Praxis/blob/2e1d721e0176264643a462fbfe82a079856a2ff7/src/Packages/Replicator) |
| Mixu78/replicaservice-typings | ReplicaService's class tokens | the listener never fires | rate limit only | [ReplicaController.lua#L172](https://github.com/Mixu78/replicaservice-typings/blob/254f454b219ebf6f75cf47cd294580a6f531fb20/src/shared/ReplicaController.lua#L172) |
| monotter/storets | value, set and map stores | - | none found | [StoreTS.ts#L39](https://github.com/monotter/storets/blob/7e7d442537bf9fcae64a9f892e29b44997b81513/src/StoreTS.ts#L39) |
| neond00m/feces | ECS components | - | none found | [README.md](https://github.com/neond00m/feces/blob/920f502bfc95fb404f08e4dfaed808f8568363dd/README.md) |
| NormalDuck/feces-ts | ECS components | - | none found | [README.md](https://github.com/NormalDuck/feces-ts/blob/9218be3174d312bd4744f76944cbec27a1480495/README.md) |
| OphidieDev/Replica | as Replica, of which it is a copy | as Replica | rate limit only | [ReplicaServer.luau#L908](https://github.com/OphidieDev/Replica/blob/c0f3f4bc5e909ef326b844724ea6932bb3bbf514/src/ReplicaServer.luau#L908) |
| PepeElToro41/replecs | ECS components | - | none found | [README.md](https://github.com/PepeElToro41/replecs/blob/ef458702d6dfb7af84267b18f74a30169d944aef/README.md) |
| SawcyD/wispr | a token made once, `WisprToken.create("player.stats")` | a token is one constant both sides import; a typo in its string makes another state | rate limit on its first request only | [WisprRemotes.ts#L69](https://github.com/SawcyD/wispr/blob/0a975586956c3dc56679413fb7898d55f03fafd5/src/WisprRemotes.ts#L69) |
| Stratiz/DataStream | a stream's string name (`WaitForStream("GameData")`) | the client waits | none found | [README.md](https://github.com/Stratiz/DataStream/blob/af8eddd8ce4b19ff8e12252563438bcba1622525/README.md) |
| Synvasive/Mirror | a mirror's string name (`Mirror.OnNew("Round")`) | the listener never fires | none found | [Client.luau#L215](https://github.com/Synvasive/Mirror/blob/b4b4ca0c95948af9e3384bcd90a2cdd9c7263dc6/src/Network/Client.luau#L215) |
| Tesmi-Develop/shared-component-flamework | Flamework components synced | - | none found | [README.md](https://github.com/Tesmi-Develop/shared-component-flamework/blob/43c3bd2e176365c5d254a3d6f2d84d7ba9fbe888/README.md) |
| Tesmi-Devlop/shared-class | classes synced by decorators | - | none found | [README.md](https://github.com/Tesmi-Devlop/shared-class/blob/e2c586b60eee8a204f7047f563ca7ea1e4c659d9/README.md) |
| Venignuss/gamestate | paths of one state tree (`GameState.Zones[id].DoorOpen`) | nil at run time | sizes, string lengths and a bucket of 5 a second | [ServerNode.lua#L570](https://github.com/Venignuss/gamestate/blob/8508d41f603dc948e2bbd8cb5053d3577bd18984/src/Server/ServerNode.lua#L570) |
| wrello/Plums | a plum's string name (`PlumReceived("Player")`) | the listener never fires | none found | [init.luau#L118](https://github.com/wrello/Plums/blob/beea06ff5d72c9dfa9f86bc5824a2ed7438d2c69/Plums/PlumsServer/init.luau#L118) |

### No remotes named: tools, anti-exploit and utilities: 14

| Project | How a remote is named | A wrong name | Checks what a client sends | Where |
|---|---|---|---|---|
| 1Axen/Secure-Cast | a projectile system the server checks (archived) | - | the server simulates each shot | [init.lua#L59](https://github.com/1Axen/Secure-Cast/blob/fe3c585d5803edc8b6374ecde88ec6b22d7780b5/src/init.lua#L59) |
| 4x8Matrix/dev-suite | admin actions named by string, behind an authentication callback | - | the action's argument types | [RemoteEvents.luau#L24](https://github.com/4x8Matrix/dev-suite/blob/3267da36ab753f3a5564047d9251b0073b793dd0/Source/Server/Singletons/RemoteEvents.luau#L24) |
| @rbxts/cachefy | a cache that can replicate | - | - | `README.md` ([npm 1.2.4](https://www.npmjs.com/package/@rbxts/cachefy)) |
| @rbxts/encryptednet | one handshake remote; encryption for others | - | none | `out/server.luau:8` ([npm 4.0.1](https://www.npmjs.com/package/@rbxts/encryptednet)) |
| AcurrzDev/rbxts-redblox-ts | typings and a copy of red-blox's Util | - | - | [Ratelimit.lua#L1](https://github.com/AcurrzDev/rbxts-redblox-ts/blob/9ba81c250267effb3c8dfdded7027fa78085ad1e/src/Ratelimit.lua#L1) |
| FireTS/rbxts-flamework | the framework's core; its networking is rbxts-flamework/networking | - | - | [metadata.ts#L37](https://github.com/FireTS/rbxts-flamework/blob/454537d71ecb25f3ec71d5dc54d4fbbe8ec29201/src/metadata.ts#L37) |
| NATACHIYENSE/BubbleCAPTCHA | a CAPTCHA, one relay remote | - | - | [Client.luau#L13](https://github.com/NATACHIYENSE/BubbleCAPTCHA/blob/7f62547cbcc15c466db013f31c5b2c8402bced29/Client.luau#L13) |
| NormalDuck/delta-compress-ts | table differences as a buffer | - | - | [README.md](https://github.com/NormalDuck/delta-compress-ts/blob/4b2d273b693235651c46531962a50c31618e9140/README.md) |
| quixaq/meteor | an anti-cheat: movement, flight, bots | - | - | [Anti-Fly.server.luau#L12](https://github.com/quixaq/meteor/blob/e9ea4d178e61b18374e12aa3d2de827f24046b5c/src/server/Meteor/Anti-Fly.server.luau#L12) |
| R-unic/serio | a serializer | - | - | [README.md](https://github.com/R-unic/serio/blob/3af440770a8d732b2cbdfddb144277fd0bb6c30c/README.md) |
| red-blox/Util | utilities: Ratelimit, Guard and others | - | - | [Ratelimit.luau#L1](https://github.com/red-blox/Util/blob/1722554b810c39b0a8dffe83243893d342ce40f9/libs/Ratelimit/Ratelimit.luau#L1) |
| sap0bombado/create-utils | utilities, one of them a throttle | - | - | [init.luau#L34](https://github.com/sap0bombado/create-utils/blob/b64657a7a77d862ab617c75dd1329abb45aa9bb5/lib/create-throttle/src/init.luau#L34) |
| SolarScuffle-Bot/DeepDelta | table differences as a buffer | - | - | [README.md](https://github.com/SolarScuffle-Bot/DeepDelta/blob/4866e1a50e3ed31f01af5b3b12d155387db40cb7/README.md) |
| waltuov/bloxguard | a scanner for backdoors in place files | - | - | [README.md](https://github.com/waltuov/bloxguard/blob/9674239f37992e5e82045cffbfb6ac12246c4d2d/README.md) |

## Reliability: tests, bug history, upkeep

From `research/scripts/reliability.py` on the clones, at the commit the census read.

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | Notice | npm a month |
|---|---|---|---|---|---|---|---|---|---|---|
| [1axen/blink](https://github.com/1axen/blink) | 6,441 | 1,790 | MIT | 2026-09-19 | 13 | 18 | 94 of 470 | yes |  |  |
| [1Axen/Secure-Cast](https://github.com/1Axen/Secure-Cast) | 1,637 | 109 | MIT | 2024-10-21 | 0 | 7 | 13 of 53 | none | archived |  |
| [4x8Matrix/dev-suite](https://github.com/4x8Matrix/dev-suite) | 10,272 | 0 | MIT | 2025-02-18 | 0 | 4 | 14 of 58 | none |  |  |
| [6ixfalls/rbxts-mad-replica](https://github.com/6ixfalls/rbxts-mad-replica) | 1,746 | 0 | Apache-2.0 | 2025-08-09 | 0 | 5 | 9 of 38 | no |  | 84 |
| [@rbxts/abstractify](https://www.npmjs.com/package/@rbxts/abstractify) | npm only | | | 2022-04-06 (1.1.5) | | | | |  | 76 |
| [@rbxts/aegis](https://www.npmjs.com/package/@rbxts/aegis) | npm only | | | 2026-04-29 (1.0.1) | | | | |  | 33 |
| [@rbxts/cachefy](https://www.npmjs.com/package/@rbxts/cachefy) | npm only | | | 2025-07-30 (1.2.4) | | | | |  | 114 |
| [@rbxts/encryptednet](https://www.npmjs.com/package/@rbxts/encryptednet) | npm only | | | 2023-05-14 (4.0.1) | | | | |  | 70 |
| [@rbxts/fast-replica](https://www.npmjs.com/package/@rbxts/fast-replica) | npm only | | | 2022-04-06 (3.0.2) | | | | |  | 137 |
| [@rbxts/flamework-shared-components-react](https://www.npmjs.com/package/@rbxts/flamework-shared-components-react) | npm only | | | 2024-03-01 (1.1.4) | | | | | deprecated on npm | 68 |
| [@rbxts/link](https://www.npmjs.com/package/@rbxts/link) | npm only | | | 2024-06-16 (1.2.3) | | | | |  | 74 |
| [@rbxts/matter-sync](https://www.npmjs.com/package/@rbxts/matter-sync) | npm only | | | 2024-09-14 (0.4.0) | | | | |  | 250 |
| [@rbxts/omeganet](https://www.npmjs.com/package/@rbxts/omeganet) | npm only | | | 2026-04-21 (1.0.1) | | | | |  | 32 |
| [@rbxts/rblxsync](https://www.npmjs.com/package/@rbxts/rblxsync) | npm only | | | 2024-11-25 (1.1.2) | | | | |  | 75 |
| [@rbxts/rbxts-link](https://www.npmjs.com/package/@rbxts/rbxts-link) | npm only | | | 2026-03-07 (2.0.0) | | | | | deprecated on npm | 32 |
| [@rbxts/replion](https://www.npmjs.com/package/@rbxts/replion) | npm only | | | 2026-02-18 (1.0.21) | | | | |  | 156 |
| [@rbxts/reply](https://www.npmjs.com/package/@rbxts/reply) | npm only | | | 2024-09-09 (0.0.4) | | | | |  | 62 |
| [@rbxts/shared-classes-reflex](https://www.npmjs.com/package/@rbxts/shared-classes-reflex) | npm only | | | 2024-07-15 (2.1.5) | | | | |  | 314 |
| [@rbxts/wired](https://www.npmjs.com/package/@rbxts/wired) | npm only | | | 2025-01-17 (0.2.4) | | | | |  | 185 |
| [AcurrzDev/rbxts-redblox-ts](https://github.com/AcurrzDev/rbxts-redblox-ts) | 105 | 0 | None; package.json says ISC | 2025-02-17 | 0 | 1 | 2 of 9 | none |  | 23 |
| [anexpia/syncee](https://github.com/anexpia/syncee) | 2,091 | 0 | MIT | 2026-08-05 | 23 | 1 | 4 of 23 | none |  |  |
| [AstaWasTaken/NetRay-Compile](https://github.com/AstaWasTaken/NetRay-Compile) | 19,520 | 2,789 | MIT | 2026-12-09 | 37 | 2 | 2 of 35 | yes |  |  |
| [astroguh01-arch/Vector](https://github.com/astroguh01-arch/Vector) | 1,463 | 0 | MIT | 2026-11-14 | 66 | 1 | 19 of 60 | none |  |  |
| [athar-adv/ReplicatedRegistry2](https://github.com/athar-adv/ReplicatedRegistry2) | 1,361 | 0 | MIT | 2026-07-22 | 14 | 2 | 6 of 49 | none |  |  |
| [Axp3cter/Lync](https://github.com/Axp3cter/Lync) | 13,060 | 21,507 | MIT | 2026-10-01 | 684 | 3 | 1 of 683 | yes |  |  |
| [backslashkeys/strict-instances](https://github.com/backslashkeys/strict-instances) | 175 | 0 | None; package.json says ISC | 2022-10-05 | 0 | 1 | 0 of 3 | none |  | 29 |
| [Brawldude2/RemoteTable-Light](https://github.com/Brawldude2/RemoteTable-Light) | 2,259 | 0 | GPL | 2026-07-29 | 12 | 2 | 7 of 12 | none |  |  |
| [Bytebit-Org/roblox-NetworkedSignals](https://github.com/Bytebit-Org/roblox-NetworkedSignals) | 396 | 0 | MIT | 2021-11-05 | 0 | 3 | 4 of 67 | yes |  | 92 |
| [Bytebit-Org/roblox-ServerNetworkedValues](https://github.com/Bytebit-Org/roblox-ServerNetworkedValues) | 736 | 0 | MIT | 2022-03-20 | 0 | 2 | 5 of 38 | yes |  | 127 |
| [charliekendle/networking](https://github.com/charliekendle/networking) | 3,929 | 1,625 | MIT | 2026-07-22 | 10 | 1 | 0 of 10 | yes |  |  |
| [coconut-crew/lux](https://github.com/coconut-crew/lux) | 4,064 | 0 | MIT | 2026-11-02 | 4 | 1 | 0 of 4 | yes |  |  |
| [cuberootmctoasted/covenant](https://github.com/cuberootmctoasted/covenant) | 2,619 | 0 | None; package.json says ISC | 2026-02-16 | 1 | 2 | 5 of 24 | none |  | 397 |
| [demi-dog/duplecs](https://github.com/demi-dog/duplecs) | 7,154 | 21,870 | MIT | 2026-10-02 | 49 | 3 | 0 of 49 | yes |  |  |
| [Distracted-Games/Remotes](https://github.com/Distracted-Games/Remotes) | 359 | 0 | MIT | 2026-11-07 | 12 | 2 | 0 of 9 | none |  |  |
| [Elitriare/ByteNet-Max](https://github.com/Elitriare/ByteNet-Max) | 1,862 | 0 | MIT | 2026-06-18 | 16 | 11 | 12 of 68 | no |  |  |
| [encodedlux/pact](https://github.com/encodedlux/pact) | 3,008 | 379 | MIT | 2026-11-25 | 13 | 1 | 5 of 13 | no |  |  |
| [ericplane/Scribe](https://github.com/ericplane/Scribe) | 34,424 | 82,322 | MIT | 2026-12-05 | 116 | 6 | 9 of 91 | yes |  |  |
| [evilbocchi/fletchette](https://github.com/evilbocchi/fletchette) | 1,756 | 876 | MIT | 2026-02-17 | 1 | 2 | 4 of 63 | no |  | 153 |
| [ffrostfall/ByteNet](https://github.com/ffrostfall/ByteNet) | 785 | 0 | MIT | 2025-08-01 | 0 | 9 | 15 of 76 | none |  |  |
| [ffrostflame/BridgeNet](https://github.com/ffrostflame/BridgeNet) | 1,058 | 436 | MIT | 2022-10-30 | 0 | 11 | 20 of 130 | none |  |  |
| [ffrostflame/BridgeNet2](https://github.com/ffrostflame/BridgeNet2) | 766 | 428 | MIT | 2025-02-19 | 0 | 11 | 12 of 113 | none |  |  |
| [FireTS/rbxts-flamework](https://github.com/FireTS/rbxts-flamework) | 872 | 0 | MIT | 2025-09-03 | 0 | 3 | 10 of 120 | none |  | 11,762 |
| [froststarinteractive/hermes](https://github.com/froststarinteractive/hermes) | 493 | 0 | MIT | 2025-09-18 | 0 | 4 | 1 of 34 | no |  |  |
| [GamingGuy84/Flux](https://github.com/GamingGuy84/Flux) | 564 | 0 | MIT | 2026-08-03 | 13 | 1 | 2 of 13 | none |  |  |
| [Grunionnn/DataService](https://github.com/Grunionnn/DataService) | 1,009 | 0 | None; wally.toml says MIT | 2026-07-15 | 2 | 1 | 0 of 2 | none |  |  |
| [Hawakiki/netweave-ts](https://github.com/Hawakiki/netweave-ts) | 18,167 | 31,843 | MIT | 2026-12-05 | 72 | 1 | 1 of 65 | none |  | 1,163 |
| [headjoe3/rbxts-replica](https://github.com/headjoe3/rbxts-replica) | 1,640 | 0 | MIT | 2020-04-16 | 0 | 2 | 0 of 15 | none |  | 70 |
| [imezx/Warp](https://github.com/imezx/Warp) | 3,129 | 1,032 | MIT | 2026-10-10 | 107 | 8 | 35 of 161 | no |  |  |
| [karikera/rbx-remoteevent](https://github.com/karikera/rbx-remoteevent) | 77 | 0 | None; package.json says ISC | 2019-06-05 | 0 | 1 | 0 of 3 | none |  | 33 |
| [KashTheKing/library](https://github.com/KashTheKing/library) | 18,969 | 3,243 | MIT | 2026-11-14 | 100 | 2 | 1 of 97 | none |  |  |
| [KyleHercegg/replica](https://github.com/KyleHercegg/replica) | 1,280 | 0 | None; package.json says MIT | 2026-04-20 | 2 | 1 | 0 of 2 | none |  | 25 |
| [littensy/flamework-gateways-mod](https://github.com/littensy/flamework-gateways-mod) | 672 | 89 | None; package.json says ISC | 2021-12-16 | 0 | 2 | 2 of 36 | none |  | 109 |
| [littensy/remo](https://github.com/littensy/remo) | 1,337 | 1,283 | MIT | 2025-12-01 | 0 | 7 | 11 of 89 | yes |  |  |
| [Madonox/Commons](https://github.com/Madonox/Commons) | 1,301 | 50 | None | 2025-07-22 | 0 | 1 | 4 of 28 | none |  |  |
| [MadStudioRoblox/Replica](https://github.com/MadStudioRoblox/Replica) | 1,280 | 0 | Apache-2.0 | 2025-08-07 | 0 | 2 | 3 of 11 | no |  |  |
| [MelonBytes-Studio/sweet-charm](https://github.com/MelonBytes-Studio/sweet-charm) | 391 | 475 | MIT | 2025-05-19 | 0 | 1 | 0 of 18 | none |  | 83 |
| [MiaGobble/Praxis](https://github.com/MiaGobble/Praxis) | 487 | 0 | MIT | 2026-11-11 | 194 | 5 | 38 of 171 | no |  |  |
| [Mixu78/net-eventemitter](https://github.com/Mixu78/net-eventemitter) | 287 | 95 | None; package.json says ISC | 2021-03-16 | 0 | 1 | 0 of 4 | none |  | 37 |
| [Mixu78/net-functions](https://github.com/Mixu78/net-functions) | 124 | 57 | None; package.json says ISC | 2021-01-25 | 0 | 1 | 0 of 3 | none |  | 25 |
| [Mixu78/replicaservice-typings](https://github.com/Mixu78/replicaservice-typings) | 2,096 | 0 | Apache-2.0 | 2022-11-07 | 0 | 4 | 0 of 26 | none |  | 79 |
| [monotter/netts](https://github.com/monotter/netts) | 213 | 0 | Apache-2.0 | 2022-08-01 | 0 | 3 | 12 of 34 | none |  | 244 |
| [monotter/storets](https://github.com/monotter/storets) | 480 | 0 | Apache-2.0 | 2023-05-19 | 0 | 1 | 4 of 12 | none |  | 57 |
| [movloat/SentinelNet](https://github.com/movloat/SentinelNet) | 982 | 0 | MIT | 2026-12-11 | 6 | 1 | 1 of 5 | none |  |  |
| [murmanox/ts-remote](https://github.com/murmanox/ts-remote) | 134 | 0 | None; package.json says MIT | 2021-07-11 | 0 | 2 | 0 of 15 | none |  | 57 |
| [NATACHIYENSE/BubbleCAPTCHA](https://github.com/NATACHIYENSE/BubbleCAPTCHA) | 503 | 0 | GPL | 2024-06-29 | 0 | 1 | 0 of 16 | none |  |  |
| [neond00m/feces](https://github.com/neond00m/feces) | 583 | 3,496 | MIT | 2026-02-04 | 4 | 2 | 1 of 77 | none |  |  |
| [NormalDuck/delta-compress-ts](https://github.com/NormalDuck/delta-compress-ts) | 785 | 443 | MIT | 2025-07-31 | 0 | 7 | 1 of 14 | none |  | 52 |
| [NormalDuck/feces-ts](https://github.com/NormalDuck/feces-ts) | 708 | 0 | MIT | 2025-05-14 | 0 | 3 | 13 of 69 | none |  | 77 |
| [OphidieDev/Replica](https://github.com/OphidieDev/Replica) | 1,398 | 0 | Apache-2.0 | 2026-03-04 | 13 | 4 | 0 of 24 | no |  | 94 |
| [PepeElToro41/replecs](https://github.com/PepeElToro41/replecs) | 7,376 | 5,630 | MIT | 2026-10-24 | 64 | 16 | 43 of 216 | yes |  |  |
| [quixaq/meteor](https://github.com/quixaq/meteor) | 1,273 | 0 | GPL | 2026-04-10 | 23 | 1 | 9 of 23 | none |  |  |
| [R-unic/serio](https://github.com/R-unic/serio) | 1,873 | 1,628 | None; package.json says ISC | 2026-09-18 | 55 | 2 | 28 of 146 | yes |  | 1,061 |
| [R-unic/tether](https://github.com/R-unic/tether) | 1,216 | 587 | None; package.json says ISC | 2026-05-12 | 30 | 4 | 30 of 161 | yes |  | 869 |
| [raphtalia/Postman](https://github.com/raphtalia/Postman) | 249 | 0 | MIT | 2022-07-24 | 0 | 1 | 0 of 5 | no |  | 48 |
| [rbxts-flamework/networking](https://github.com/rbxts-flamework/networking) | 894 | 0 | MIT | 2025-09-03 | 0 | 2 | 5 of 68 | none |  | 8,130 |
| [rbxts-libraries/rbxts-mutable-fast-replica](https://github.com/rbxts-libraries/rbxts-mutable-fast-replica) | 341 | 0 | MIT | 2026-06-09 | 11 | 2 | 3 of 21 | none |  | 73 |
| [red-blox/Util](https://github.com/red-blox/Util) | 1,259 | 0 | MIT | 2024-07-25 | 0 | 9 | 9 of 42 | no |  |  |
| [red-blox/zap](https://github.com/red-blox/zap) | 92 | 124 | MIT | 2026-06-23 | 7 | 25 | 13 of 321 | yes |  |  |
| [revvy02/Tenet](https://github.com/revvy02/Tenet) | 1,105 | 2,858 | MIT | 2023-06-23 | 0 | 3 | 6 of 31 | none |  |  |
| [Rimuy/netbuilder](https://github.com/Rimuy/netbuilder) | 1,802 | 0 | MIT | 2022-06-13 | 0 | 2 | 5 of 68 | none |  | 175 |
| [roblox-aurora/rbx-net](https://github.com/roblox-aurora/rbx-net) | 2,379 | 0 | MIT | 2025-01-30 | 0 | 12 | 22 of 165 | no |  | 1,375 |
| [RsMan-Dev/rbxts-bridge](https://github.com/RsMan-Dev/rbxts-bridge) | 336 | 0 | MIT | 2025-05-11 | 0 | 1 | 3 of 13 | none |  | 78 |
| [sap0bombado/create-utils](https://github.com/sap0bombado/create-utils) | 387 | 0 | MIT | 2026-08-10 | 26 | 1 | 5 of 26 | no |  |  |
| [SawcyD/wispr](https://github.com/SawcyD/wispr) | 1,336 | 0 | ISC | 2026-01-06 | 8 | 2 | 0 of 7 | none |  | 111 |
| [Sleitnick/Knit](https://github.com/Sleitnick/Knit) | 387 | 74 | MIT | 2024-07-31 | 0 | 36 | 34 of 413 | no | no longer maintained |  |
| [Sleitnick/RbxUtil](https://github.com/Sleitnick/RbxUtil) | 14,941 | 2,827 | MIT | 2026-11-20 | 13 | 37 | 51 of 433 | yes |  |  |
| [SolarScuffle-Bot/DeepDelta](https://github.com/SolarScuffle-Bot/DeepDelta) | 831 | 0 | MIT | 2026-01-30 | 5 | 2 | 2 of 18 | none |  |  |
| [Stratiz/DataStream](https://github.com/Stratiz/DataStream) | 3,808 | 4,797 | MIT | 2026-12-06 | 18 | 1 | 17 of 49 | none |  |  |
| [surfdev7/atlas](https://github.com/surfdev7/atlas) | 470 | 0 | MIT | 2022-01-09 | 0 | 2 | 7 of 43 | none |  | 139 |
| [synpixel/Red](https://github.com/synpixel/Red) | 795 | 229 | MIT | 2023-07-15 | 0 | 4 | 15 of 59 | none |  | 53 |
| [Synvasive/Mirror](https://github.com/Synvasive/Mirror) | 1,826 | 0 | MIT | 2026-10-13 | 6 | 1 | 0 of 6 | none |  |  |
| [tacheometry/SimpleSignals](https://github.com/tacheometry/SimpleSignals) | 207 | 0 | MIT | 2021-05-29 | 0 | 3 | 2 of 56 | none | no longer being updated | 87 |
| [Tesmi-Develop/shared-component-flamework](https://github.com/Tesmi-Develop/shared-component-flamework) | 1,020 | 156 | MIT | 2025-12-03 | 0 | 2 | 18 of 71 | none |  | 593 |
| [Tesmi-Devlop/shared-class](https://github.com/Tesmi-Devlop/shared-class) | 433 | 0 | MIT | 2024-01-18 | 0 | 1 | 3 of 15 | none |  | 90 |
| [thekingofspace/Pigeon](https://github.com/thekingofspace/Pigeon) | 3,193 | 5,442 | MIT | 2026-11-26 | 15 | 2 | 1 of 14 | none |  |  |
| [TheRealKr3ative/Schema](https://github.com/TheRealKr3ative/Schema) | 1,379 | 0 | MIT | 2026-05-23 | 130 | 1 | 1 of 129 | none |  |  |
| [TrizaCorporation/TNet-ts](https://github.com/TrizaCorporation/TNet-ts) | 239 | 0 | MIT | 2023-02-05 | 0 | 1 | 2 of 13 | none |  | 54 |
| [Venignuss/gamestate](https://github.com/Venignuss/gamestate) | 1,445 | 0 | MIT | 2026-09-26 | 19 | 2 | 5 of 19 | none |  |  |
| [waltuov/bloxguard](https://github.com/waltuov/bloxguard) | 136 | 0 | Apache-2.0 | 2026-10-20 | 6 | 1 | 0 of 6 | yes |  |  |
| [wo-der/bytenet-fixed](https://github.com/wo-der/bytenet-fixed) | 1,123 | 0 | MIT | 2025-03-05 | 0 | 1 | 1 of 17 | none |  | 92 |
| [wobotomite/sendbufs](https://github.com/wobotomite/sendbufs) | 1,547 | 0 | MIT | 2026-09-23 | 46 | 2 | 7 of 45 | none |  |  |
| [wrello/Plums](https://github.com/wrello/Plums) | 4,129 | 0 | None | 2026-11-20 | 187 | 3 | 0 of 179 | none | no longer being maintained |  |
| [xethlyx/dispatcher](https://github.com/xethlyx/dispatcher) | 201 | 0 | ISC | 2021-07-17 | 0 | 1 | 1 of 11 | none |  | 90 |
| [YetAnotherClown/YetAnotherNet](https://github.com/YetAnotherClown/YetAnotherNet) | 2,344 | 591 | MIT | 2026-03-27 | 2 | 6 | 41 of 205 | yes | deprecated | 186 |

## So

- Rivet's `@limit` stays as it is. The bucket is the form that passes every trace; a cooldown loses a fair player's second click, a minute's count lets a burst through, and a limit not keyed by player lets one player starve the rest.
- Remote names stay Rivet's own. A remote is a function, so a wrong name does not compile, as in the 34 libraries that declare or generate their names, and with no module or schema file to keep beside the code.
- Checking every value by its type, which Rivet does, is what 8 of 56 libraries do. A strike count with a hook, as charliekendle's networking has, is the one anti-exploit part a game still writes by hand in Rivet; it waits until a game needs it.
