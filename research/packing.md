# Packing: every library in the collection that answers pain 13

Read on 2026-12-14 for the brief "Remote values packed into buffers". Pain 13: "Sending less data means packing it into buffers by hand." The census ([census.md](census.md), "13") puts 53 projects under it; every one is here, at the commit or npm version the census read. Libraries that only wrap another (typings, ports, converters) are named with what they add.

Speed comes from two benchmarks on the same libraries:

- **Game 7's round and board** ([bench/packing.luau](bench/packing.luau), run by [bench/packing.sh](bench/packing.sh), output in [bench/packing.out](bench/packing.out)): the values `examples/keep` sends. The round is `RoundView { stage: Stage, wave, heart, left, seconds: int }`, sent four times a second; the board is 8 `Line { rank: int, name: string, kills: int, coins: int }` at a round's end. Each serializer packs both into a buffer and back from its own code, and what comes back must equal what went in. An int is an Anvil int, any whole number to 2^53, so each library holds it in the smallest form it has that keeps every such int: a signed varint where it has one, else an f64. On Roblox each library ran in its own Luau execution task, since together they are more than the 1 MB Roblox takes in one script.
- **Step 11's networking target** ([bench/targets/README.md](../bench/targets/README.md), "Networking: snapshot"): 100 entities to a client 200 times and 2,000 casts back, checked, with eight cheating casts that must be refused. It runs the networking libraries and the IDL compilers (Blink, Zap, NetRay), whose generated code this note's benchmark does not run.

Bytes are weighed as Roblox sends them by RemotePacketSizeCounter's model (PysephWasntAvailable, MIT), ported in [bench/targets/snapshot/remote-stand-in.luau](../bench/targets/snapshot/remote-stand-in.luau); on Roblox a buffer of 100 bytes or more is weighed as Roblox's zstd packs it.

## What Roblox does with a remote's values

- A table goes out whole each call. Squash's packet dumps ([docs/RemoteEvents/binary.md](https://github.com/Data-Oriented-House/Squash/blob/6ce4f1e67ffe2f67aa2757eda558fe3fdd7983f5/docs/RemoteEvents/binary.md)) show a dictionary as a pair count, then each key as a string and each value with a type byte; a number is a type byte and 8 bytes; a string is a type byte, a varint length and its bytes. So every field name of a struct is sent again on every call.
- A buffer is sent as its bytes, and remotes "encode and compress certain object types, such as buffers" ([UnreliableRemoteEvent](https://create.roblox.com/docs/reference/engine/classes/UnreliableRemoteEvent), creator-docs read 2026-12-14). Step 11 measured 1,612 bytes going out as 1,037 to 1,059.
- An `UnreliableRemoteEvent` drops a payload over 1,000 bytes, "997 characters for a single string" (release 656, platform/roblox.md), with no error on the sending side. It keeps no order: "include a timestamp or sequence number in each message and ignore messages older than the latest one you've handled" ([Remote events and callbacks](https://create.roblox.com/docs/scripting/events/remote), read 2026-12-14).

Game 7's two values, weighed on Roblox (a Luau execution task, 2026-12-14), as Anvil sends them today and packed by hand with a varint for each int:

| Value | As a table | Packed | |
|---|---|---|---|
| round | 92 bytes | 17 bytes | 5.4 times less |
| board of 8 | 505 bytes | 89 bytes | 5.7 times less |

Both include the 9 bytes Roblox adds to every call. Of the round's 92, 33 are its field names and the stage's name.

## The libraries, by design

Three kinds answer the pain. **IDL compilers** read a schema file and write the Luau for each side. **Schema libraries** take a schema built at run time from their own type values and walk it on each call. **Networking libraries** add remotes, batching and checks around one of these. The rest pack by hand a bit at a time, compress strings, send changes, or type another library for roblox-ts.

| Library | Kind | Schema from | Ints | Strings | Checks what a client sends | Batching, unreliable |
|---|---|---|---|---|---|---|
| Blink (1axen) | IDL compiler, Luau | a `.blink` file | width picked: u8 to f64, with ranges | length prefix sized by the range | types and ranges | every frame (`Heartbeat`); unreliable fired at once |
| Zap (red-blox) | IDL compiler, Rust | a `.zap` file | width picked: u8 to u32, i8 to i32, f32, f64, with ranges | `string.utf8` checks `utf8.len`; `string.binary` doesn't | types, ranges, UTF-8, when `checks` is on | every frame; `Unreliable` and `OrderedUnreliable` (a u16 order id; older arrivals dropped); stops a build whose smallest unreliable payload is over 998 bytes |
| NetRay-Compile (AstaWasTaken) | IDL compiler, Luau in a Studio plugin | an IDL file | width picked | length prefix | off by default | batches of up to 65,535 messages; reliable and unreliable |
| Lync (Axp3cter) | networking | codecs built at run time | bit-packed, widths picked; `vlq`, `vli` | length prefix | `:validate` on packets and queries | per flush; `unreliable`, and `newest`: only the latest value per recipient, skipped when unchanged, refused at start if its worst case is over 1,000 bytes |
| satset (bookek) | networking | packets and channels | widths picked | length prefix | rate limits (token bucket) | every frame; channels send a keyframe, then changed fields by bitmask, and a keyframe again every 5 s after dropped unreliable updates |
| netweave-ts (Hawakiki) | networking, TS transformer | TS types | widths picked | ranges in the type | every value, like Anvil's checks | per frame; a build error when an unreliable packet can be over its 908-byte ceiling |
| Warp (imezx) | networking | dynamic, schema optional | by the value | length prefix | rate limits | per frame; reliable and unreliable |
| Pact (encodedlux) | networking | declared packets | widths picked | length prefix | types | per frame |
| Lux (coconut-crew) | networking and codegen, unfinished | its own schemas | widths picked | length prefix | "Type Validation" | streams, batched |
| sendbufs (wobotomite) | networking | schemas | widths picked | length prefix | schemas, rate-limit middleware; a client's batch capped at 4,096 bytes | per frame |
| ByteNet (ffrostfall) | networking | structs at run time | widths picked | u16 length | a buffer's type only | per frame; the census's commit is a rewrite left half done that does not load (`writeu16` and `dyn_alloc` are never defined, `src/data_types/buff.luau`) |
| bytenet-fixed (wo-der), ByteNet-Max (Elitriare) | ByteNet forks, networking | the same | the same | the same | the same | per frame; ByteNet-Max adds unreliable packets and queries |
| YetAnotherNet (YetAnotherClown) | networking, deprecated | none: tables | Roblox's | Roblox's | none | per frame; step 11 weighed it at 7,412 bytes a snapshot, more than plain tables |
| tether (R-unic) | networking, roblox-ts | serio's types | serio's | serio's | "type validation", rate-limit middleware | per message |
| Mirror (Synvasive) | table replication over Blink | the table | Blink's | Blink's | server-owned | changes batched each frame; `SetUnreliable` falls back to reliable over 900 bytes |
| Squash (Data-Oriented-House) | serializer | functions per type | `uint(n)`, `int(n)`, `number(n)` bytes picked, `vlq` | vlq length | none | — |
| zucchini (Mark-Marks) | serializer over a vendored Squash | the same | the same | the same | none | — |
| Pack (isoopod) | schema library | `Pack:Define` | Int8 to Int64, UInt8 to UInt64, Float16 to Float64; no varint | String8 to String32, fixed, C strings | none | — |
| Sera (loleris, MadStudioRoblox) | schema library, flat records | `Sera.Schema` | Int8 to Int32, Uint8 to Uint32, Float32, Float64; no varint | String8, String16, String32 | none | — |
| Pancakes (DarkGamerRoblox) | schema and schemaless | `SerializeSchema` or none | `AdaptiveNumber` | length prefix, a cache for strings of 16 bytes or more | none | — |
| msgpack-luau (cipharius) | schemaless MessagePack | none | the smallest MessagePack int | MessagePack str | none | — |
| Scrivener (unityjaeger) | schema library | `struct`, `array`, `literal` | `svlq`, `uvlq`, fixed widths | length prefix | none | — |
| ByteWorks (unityjaeger) | archived for Scrivener | the same | the same | the same | none | — |
| VoidSentryUltimate (Elentium) | schema library | `T.Struct` and the rest | `T.Int`, `T.UInt`: varints written a word at a time with `bit32` | length prefix | none | — |
| VoidSentry2, VoidSentry (Elentium) | schema libraries, VoidSentry discontinued | static schemas | fixed widths, f64; no varint | length prefix | none | — |
| flamework-binary-serializer (Fireboltofdeath) | roblox-ts, schema from the TS type by Flamework's transformer | metadata | u8 to f64 | u32 length | none | — |
| serio (R-unic) | the same idea as flamework-binary-serializer | TS types | widths picked | length prefix | none | — |
| ByteBuf (DarkOnGithub), ser (alihsaas) | roblox-ts serializers; ser writes strings, for saving | schemas | varints (ByteBuf) | length prefix | none | — |
| BufferUtil (Sleitnick, RbxUtil) | writer and reader by hand | none | fixed widths | u32 length | none | — |
| bufferizer (bajsucks) | columns of one schema, for lists | `Schema` of primitives | widths picked, `varint`, `zigzag` | length prefix | none | — |
| luau-struct (AsynchronousAI) | `string.pack`-like formats | a format string | `b` to `L`, `f`, `d` | zero-ended or counted | none | — |
| StructU (TenebrisNoctua) | a struct kept in a buffer, for memory | `struct {}` | widths picked | fixed length | none | — |
| lattice (hugodzibetti) | Instance properties, for saving | the API dump | varints | length prefix | none | — |
| Buffit (red-blox Util), SerDes (Praxis) | a writer; values as strings or JSON | none | — | — | none | — |
| bitbuffer (ArvidSilverlock), BitBuffer (KalaYoScripting), BitField (TumbleWede), `@rbxts/rbx-bitfield` | bits by hand | none | any width in bits | — | none | — |
| rbx-bitbuffer, rbxts-bitbuffer, rbxts-squash (HylianBasement, tacheometry), `@rbxts/sera`, `@rbxts/charm-payload-converter` | roblox-ts typings or converters for a library above | — | — | — | — | — |
| `@rbxts/buffering`, `@rbxts/bufferlayout` | one flat record to one buffer, no lists | a layout | widths picked | — | none | — |
| DeepDelta (SolarScuffle-Bot), delta-compress-ts (NormalDuck) | what changed in a table, to a buffer | none | vlq | length prefix | none | — |
| `@rbxts/zlib`, `@rbxts/lzw` | string compression | — | — | — | — | — |

What the table's claims rest on, at their source:

- Zap's checks: a number's range and a string's length are checked when `checks` is on, and `string.utf8` asserts `utf8.len` is not nil ([des.rs#L227](https://github.com/red-blox/zap/blob/8cd17ab78192217600eec6f688ed8f8aab18d707/zap/src/irgen/des.rs#L227), [mod.rs#L258](https://github.com/red-blox/zap/blob/8cd17ab78192217600eec6f688ed8f8aab18d707/zap/src/irgen/mod.rs#L258)). A string with neither is deprecated: "always use string.utf8 when dealing with data saved in datastores" ([reports.rs#L506](https://github.com/red-blox/zap/blob/8cd17ab78192217600eec6f688ed8f8aab18d707/zap/src/parser/reports.rs#L506)). A CFrame is its position and its axis times its angle, six numbers ([ser.rs#L683](https://github.com/red-blox/zap/blob/8cd17ab78192217600eec6f688ed8f8aab18d707/zap/src/irgen/ser.rs#L683)).
- Zap's `OrderedUnreliable` writes a u16 order id and the client returns early when it is not newer than the last, within half the range ([client.rs#L653](https://github.com/red-blox/zap/blob/8cd17ab78192217600eec6f688ed8f8aab18d707/zap/src/output/luau/client.rs#L653), [grammar.lalrpop#L80](https://github.com/red-blox/zap/blob/8cd17ab78192217600eec6f688ed8f8aab18d707/zap/src/parser/grammar.lalrpop#L80)). The build sums each value's smallest and largest size: an error over `MAX_UNRELIABLE_SIZE`, 998, a warning when the largest may be ([convert.rs#L600](https://github.com/red-blox/zap/blob/8cd17ab78192217600eec6f688ed8f8aab18d707/zap/src/parser/convert.rs#L600), [#L20](https://github.com/red-blox/zap/blob/8cd17ab78192217600eec6f688ed8f8aab18d707/zap/src/parser/convert.rs#L20)). Reliable events are sent on `Heartbeat` ([server.rs#L233](https://github.com/red-blox/zap/blob/8cd17ab78192217600eec6f688ed8f8aab18d707/zap/src/output/luau/server.rs#L233)), Instances beside the buffer in a table ([server.rs#L865](https://github.com/red-blox/zap/blob/8cd17ab78192217600eec6f688ed8f8aab18d707/zap/src/output/luau/server.rs#L865)).
- Blink sends reliable events from `Heartbeat` ([init.luau#L1250](https://github.com/1axen/blink/blob/86b04ef50101fea622f7b701eaf936924040e5cd/src/Generator/init.luau#L1250)) and an unreliable one at once, copied out of the shared send buffer ([init.luau#L69](https://github.com/1axen/blink/blob/86b04ef50101fea622f7b701eaf936924040e5cd/src/Generator/init.luau#L69)).
- Lync: `newest` packets and their limits are in [docs/guide/packets.md](https://github.com/Axp3cter/Lync/blob/3dbcbd31fd95cddda6b7f945e23c3ee18de8de80/docs/guide/packets.md) and [docs/reference/limits.md](https://github.com/Axp3cter/Lync/blob/3dbcbd31fd95cddda6b7f945e23c3ee18de8de80/docs/reference/limits.md): "A value equal to the last one sent to that recipient is skipped"; an arrival 32,768 or more sends away from the last read counts as old. `UNRELIABLE_CAP = 1000`, "the engine's documented threshold, taken at its word with no margin" ([Protocol.luau#L34](https://github.com/Axp3cter/Lync/blob/3dbcbd31fd95cddda6b7f945e23c3ee18de8de80/src/wire/Protocol.luau#L34)). Nothing resends a `newest` value that was lost.
- satset sends "a full keyframe to prevent client-side state drift caused by dropped unreliable packets", every 5 seconds by default ([docs/guide/architecture.md#L200](https://github.com/bookek/satset/blob/41f6894fa2f0ac2f5c5ff609808736a951179dcb/docs/guide/architecture.md#L200)).
- netweave-ts takes 908 bytes as "the documented limit" ([Outbound.luau#L58](https://github.com/Hawakiki/netweave-ts/blob/fd20e1bb572d3e29a5e24fb1e2e1386250177709/packages/netweave/src/transport/Outbound.luau#L58)); Roblox's page and release 656 say 1,000. Its build error names the field and the size that would fit: "text fits up to nw.Str<0, 900>, which makes the packet 908 bytes; or leave unreliable out" ([README.md#L35](https://github.com/Hawakiki/netweave-ts/blob/fd20e1bb572d3e29a5e24fb1e2e1386250177709/README.md#L35)).
- Mirror "falls back to the reliable channel when a change is larger than 900 bytes, uses a key the player hasn't received yet", or shares a frame with a structural change ([README.md#L160](https://github.com/Synvasive/Mirror/blob/b4b4ca0c95948af9e3384bcd90a2cdd9c7263dc6/README.md#L160)).
- VoidSentryUltimate writes a varint of up to four bytes in one `writeu16` or `writeu32` built with `bit32` ([Integers.luau#L227](https://github.com/Elentium/VoidSentryUltimate/blob/5307ff16aa8780d9f36a7c31b4254dfce9519beb/packages/voidsentryultimate/src/Integers.luau#L227)), where the others loop a byte at a time.
- Step 11: "netweave makes Anvil's checks itself; the others check nothing a client sends, or only a buffer's length" ([bench/targets/README.md](../bench/targets/README.md), "Networking").

So: every library that packs well knows the shape before the call, from an IDL file, a TS type or a schema value. The IDL compilers write straight-line code per shape and are the fastest libraries in step 11 after Satset. None but netweave checks what a client sends as fully as Anvil does today, and only Zap checks UTF-8. Ordering unreliable values is a counter the receiver compares (Zap, Lync); only satset heals a lost one, with a periodic keyframe.

## Speed

Game 7's round and board, µs to pack and unpack once, sorted by the time on Roblox; bytes are the buffer's length. From [bench/packing.out](bench/packing.out): Luau 0.750 off Roblox, native and interpreted; on Roblox one Luau execution task per library, the run of 2026-12-14 after the bench stopped slowing every `type` and `typeof` call there ([bench/README.md](bench/README.md#type-and-typeof-on-roblox)). Every row came out slower than the run before, 1.1 to 1.6 times, as Roblox's servers ran that afternoon; msgpack-luau, which calls `type` on every value it packs, the least.

**The round**

| | bytes | on Roblox | native | interpreted |
|---|---|---|---|---|
| by hand, widths picked | 6 | 0.34 | 0.19 | 0.19 |
| by hand, every int kept | 6 | 0.84 | 0.71 | 0.67 |
| Sera | 33 | 1.20 | 1.11 | 0.94 |
| VoidSentryUltimate | 6 | 1.36 | 1.05 | 1.27 |
| flamework-binary-serializer | 33 | 1.64 | 1.17 | 1.22 |
| Scrivener | 6 | 1.85 | 1.30 | 1.33 |
| BufferUtil | 33 | 2.24 | 2.01 | 2.17 |
| ByteWorks | 6 | 2.27 | 1.63 | 1.62 |
| VoidSentry | 33 | 2.40 | 2.09 | 2.13 |
| VoidSentry2 | 33 | 2.42 | 1.49 | 1.98 |
| zucchini | 6 | 3.58 | 2.88 | 2.85 |
| Squash | 6 | 3.70 | 2.82 | 2.75 |
| Pack | 33 | 3.94 | 3.44 | 3.40 |
| msgpack-luau | 46 | 5.15 | 6.02 | 6.04 |
| Pancakes | 11 | 5.17 | 5.46 | 5.20 |

**The board of 8**

| | bytes | on Roblox | native | interpreted |
|---|---|---|---|---|
| by hand, widths picked | 79 | 2.88 | 2.15 | 2.04 |
| VoidSentryUltimate | 87 | 6.50 | 3.42 | 4.65 |
| by hand, every int kept | 78 | 6.79 | 4.89 | 5.08 |
| Sera | 247 | 7.14 | 5.16 | 5.08 |
| flamework-binary-serializer | 266 | 9.07 | 7.47 | 7.49 |
| Scrivener | 78 | 11.31 | 8.94 | 8.97 |
| VoidSentry | 248 | 12.28 | 8.70 | 8.72 |
| VoidSentry2 | 248 | 12.85 | 8.76 | 11.75 |
| BufferUtil | 263 | 12.94 | 10.08 | 10.48 |
| Pack | 248 | 13.60 | 11.67 | 12.03 |
| ByteWorks | 78 | 16.00 | 11.92 | 12.02 |
| Pancakes | 78 | 19.97 | 14.54 | 15.21 |
| Squash | 78 | 23.87 | 20.05 | 19.20 |
| zucchini | 78 | 24.11 | 18.74 | 19.57 |
| msgpack-luau | 257 | 33.71 | 35.65 | 38.82 |

"by hand, widths picked" knows the values' ranges (a u8 wave, a u16 heart): the floor. "by hand, every int kept" writes a zigzag varint a byte at a time, as a compiler that knows only `int` can. Libraries without a varint hold an int as an f64, so their round is 33 bytes. VoidSentryUltimate's word-at-a-time varint beats the byte loop by hand on the board; a compiler can write the same. Step 11's snapshot ranks the networking libraries and IDL compilers: Satset, Blink, VoidSentryUltimate and NetRay first, all two to four times slower than code by hand on Roblox (21.4 µs a snapshot by hand, 43.5 for Satset).

Not run here, and why: Blink, Zap and NetRay need their compilers (step 11 ran their output); the networking libraries pack inside their send path, so step 11 times them whole; ByteNet's commit does not load (step 11 ran its 0.4.6 release); bufferizer and luau-struct ran in step 11, and luau-struct reads bytes back signed; StructU keeps one struct in its own buffer behind a proxy; serio, ByteBuf, ser and tether are TypeScript that needs a roblox-ts transformer; lattice packs Instance properties for saving; the bit buffers and bit fields are packing by hand; DeepDelta, delta-compress-ts and Mirror send changes; zlib and lzw compress strings, which Roblox's zstd already does for buffers; the typings run the libraries timed here.

## Reliability

Read from each repository's history on 2026-12-14 by [scripts/reliability.py](scripts/reliability.py). Lines and tests are Luau lines outside and inside test folders; Zap and NetRay-Compile again in their own languages below. Bug fixes are commits whose message says fix; npm downloads are the last month's.

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | Notice | npm a month |
|---|---|---|---|---|---|---|---|---|---|---|
| [1axen/blink](https://github.com/1axen/blink) | 6,441 | 1,790 | MIT | 2026-09-19 | 13 | 18 | 94 of 470 | yes |  |  |
| [Axp3cter/Lync](https://github.com/Axp3cter/Lync) | 13,060 | 21,507 | MIT | 2026-10-01 | 684 | 3 | 1 of 683 | yes |  |  |
| [bookek/satset](https://github.com/bookek/satset) | 3,384 | 39,080 | MIT | 2026-11-16 | 195 | 6 | 17 of 164 | yes |  |  |
| [imezx/Warp](https://github.com/imezx/Warp) | 3,129 | 1,032 | MIT | 2026-10-10 | 107 | 8 | 35 of 161 | no |  |  |
| [encodedlux/pact](https://github.com/encodedlux/pact) | 3,008 | 379 | MIT | 2026-11-25 | 13 | 1 | 5 of 13 | no |  |  |
| [coconut-crew/lux](https://github.com/coconut-crew/lux) | 4,064 | 0 | MIT | 2026-11-02 | 4 | 1 | 0 of 4 | yes |  |  |
| [Hawakiki/netweave-ts](https://github.com/Hawakiki/netweave-ts) | 18,167 | 31,843 | MIT | 2026-12-05 | 72 | 1 | 1 of 65 | none |  | 1,163 |
| [wobotomite/sendbufs](https://github.com/wobotomite/sendbufs) | 1,547 | 0 | MIT | 2026-09-23 | 46 | 2 | 7 of 45 | none |  |  |
| [ffrostfall/ByteNet](https://github.com/ffrostfall/ByteNet) | 785 | 0 | MIT | 2025-08-01 | 0 | 9 | 15 of 76 | none |  |  |
| [wo-der/bytenet-fixed](https://github.com/wo-der/bytenet-fixed) | 1,123 | 0 | MIT | 2025-03-05 | 0 | 1 | 1 of 17 | none |  | 92 |
| [Elitriare/ByteNet-Max](https://github.com/Elitriare/ByteNet-Max) | 1,862 | 0 | MIT | 2026-06-18 | 16 | 11 | 12 of 68 | no |  |  |
| [YetAnotherClown/YetAnotherNet](https://github.com/YetAnotherClown/YetAnotherNet) | 2,344 | 591 | MIT | 2026-03-27 | 2 | 6 | 41 of 205 | yes | deprecated | 186 |
| [R-unic/tether](https://github.com/R-unic/tether) | 1,216 | 587 | None; package.json says ISC | 2026-05-12 | 30 | 4 | 30 of 161 | yes |  | 869 |
| [Synvasive/Mirror](https://github.com/Synvasive/Mirror) | 1,826 | 0 | MIT | 2026-10-13 | 6 | 1 | 0 of 6 | none |  |  |
| [Data-Oriented-House/Squash](https://github.com/Data-Oriented-House/Squash) | 2,393 | 758 | MIT | 2026-01-03 | 3 | 11 | 24 of 320 | none |  |  |
| [Mark-Marks/zucchini](https://github.com/Mark-Marks/zucchini) | 552 | 859 | MIT | 2025-06-21 | 0 | 2 | 1 of 9 | yes |  |  |
| [isoopod/Pack](https://github.com/isoopod/Pack) | 2,940 | 1,614 | MIT | 2026-11-25 | 26 | 3 | 74 of 301 | yes |  |  |
| [MadStudioRoblox/Sera](https://github.com/MadStudioRoblox/Sera) | 541 | 58 | Apache-2.0 | 2025-03-25 | 0 | 3 | 0 of 23 | none |  |  |
| [DarkGamerRoblox/Pancakes](https://github.com/DarkGamerRoblox/Pancakes) | 8,957 | 0 | MIT | 2026-09-28 | 15 | 2 | 0 of 15 | none |  |  |
| [cipharius/msgpack-luau](https://github.com/cipharius/msgpack-luau) | 702 | 506 | MIT | 2025-07-17 | 0 | 4 | 8 of 75 | none |  |  |
| [unityjaeger/Scrivener](https://github.com/unityjaeger/Scrivener) | 1,405 | 0 | MIT | 2026-04-11 | 5 | 2 | 6 of 65 | no |  |  |
| [unityjaeger/ByteWorks](https://github.com/unityjaeger/ByteWorks) | 947 | 149 | None | 2026-09-24 | 1 | 2 | 12 of 50 | none | archived |  |
| [Elentium/VoidSentryUltimate](https://github.com/Elentium/VoidSentryUltimate) | 11,105 | 1,661 | Apache-2.0 | 2026-10-29 | 9 | 1 | 0 of 9 | none |  |  |
| [Elentium/VoidSentry2](https://github.com/Elentium/VoidSentry2) | 3,842 | 3,305 | Apache-2.0 | 2026-08-26 | 17 | 1 | 1 of 17 | none |  |  |
| [Elentium/VoidSentry](https://github.com/Elentium/VoidSentry) | 1,596 | 688 | Apache-2.0 | 2026-06-11 | 5 | 1 | 0 of 5 | none | discontinued |  |
| [Fireboltofdeath/flamework-binary-serializer](https://github.com/Fireboltofdeath/flamework-binary-serializer) | 964 | 0 | None; package.json says ISC | 2025-10-04 | 0 | 2 | 6 of 48 | none |  | 920 |
| [R-unic/serio](https://github.com/R-unic/serio) | 1,873 | 1,628 | None; package.json says ISC | 2026-09-18 | 55 | 2 | 28 of 146 | yes |  | 1,061 |
| [DarkOnGithub/ByteBuf](https://github.com/DarkOnGithub/ByteBuf) | 708 | 24 | None; package.json says ISC | 2025-08-16 | 0 | 1 | 0 of 1 | none |  | 22 |
| [alihsaas/ser](https://github.com/alihsaas/ser) | 753 | 64 | None; package.json says MIT | 2021-05-25 | 0 | 2 | 0 of 20 | none |  | 78 |
| [BufferUtil (RbxUtil)](https://github.com/Sleitnick/RbxUtil/tree/5437776752/modules/buffer-util) (`modules/buffer-util`) | 650 | 20 | MIT | 2026-11-20 | 1 | 1 | 0 of 1 | yes |  |  |
| [Buffit (red-blox Util)](https://github.com/red-blox/Util/tree/1722554b81/libs/Buffit) (`libs/Buffit`) | 345 | 0 | MIT (the folder's own) | 2024-07-25 | 0 | 1 | 0 of 1 | no |  |  |
| [SerDes (Praxis)](https://github.com/MiaGobble/Praxis/tree/2e1d721e01/src/Packages/SerDes) (`src/Packages/SerDes`) | 149 | 0 | MIT | 2026-11-11 | 1 | 1 | 0 of 1 | no |  |  |
| [bajsucks/bufferizer](https://github.com/bajsucks/bufferizer) | 520 | 301 | MIT | 2026-10-12 | 26 | 2 | 3 of 26 | yes |  |  |
| [AsynchronousAI/luau-struct](https://github.com/AsynchronousAI/luau-struct) | 173 | 0 | None | 2024-04-21 | 0 | 1 | 0 of 3 | none |  |  |
| [TenebrisNoctua/StructU](https://github.com/TenebrisNoctua/StructU) | 310 | 0 | MIT | 2026-02-18 | 5 | 1 | 0 of 5 | none |  |  |
| [hugodzibetti/lattice](https://github.com/hugodzibetti/lattice) | 5,189 | 4,770 | None; pesde.toml says MIT | 2026-07-10 | 135 | 2 | 15 of 102 | none |  |  |
| [ArvidSilverlock/bitbuffer](https://github.com/ArvidSilverlock/bitbuffer) | 6,672 | 452 | MIT | 2024-06-12 | 0 | 3 | 23 of 323 | none |  |  |
| [KalaYoScripting/BitBuffer](https://github.com/KalaYoScripting/BitBuffer) | 416 | 0 | None | 2025-06-24 | 0 | 1 | 2 of 13 | none |  |  |
| [TumbleWede/BitField](https://github.com/TumbleWede/BitField) | 69 | 0 | MIT | 2025-11-24 | 0 | 1 | 0 of 4 | none |  |  |
| [HylianBasement/rbx-bitbuffer](https://github.com/HylianBasement/rbx-bitbuffer) | 613 | 0 | MIT | 2022-05-24 | 0 | 2 | 0 of 4 | none |  | 2,133 |
| [tacheometry/rbxts-bitbuffer](https://github.com/tacheometry/rbxts-bitbuffer) | 2,278 | 3,974 | MIT | 2022-06-28 | 0 | 5 | 5 of 100 | yes |  | 100 |
| [HylianBasement/rbxts-squash](https://github.com/HylianBasement/rbxts-squash) | 2,016 | 0 | MIT | 2025-06-22 | 0 | 2 | 0 of 31 | none |  | 171 |
| [SolarScuffle-Bot/DeepDelta](https://github.com/SolarScuffle-Bot/DeepDelta) | 831 | 0 | MIT | 2026-01-30 | 5 | 2 | 2 of 18 | none |  |  |
| [NormalDuck/delta-compress-ts](https://github.com/NormalDuck/delta-compress-ts) | 785 | 443 | MIT | 2025-07-31 | 0 | 7 | 1 of 14 | none |  | 52 |
| [@rbxts/buffering](https://www.npmjs.com/package/@rbxts/buffering) | npm only | | | 2025-08-30 (1.3.4) | | | | |  | 112 |
| [@rbxts/bufferlayout](https://www.npmjs.com/package/@rbxts/bufferlayout) | npm only | | | 2024-01-28 (1.0.0) | | | | |  | 53 |
| [@rbxts/sera](https://www.npmjs.com/package/@rbxts/sera) | npm only | | | 2026-08-01 (1.0.0) | | | | |  | 30 |
| [@rbxts/rbx-bitfield](https://www.npmjs.com/package/@rbxts/rbx-bitfield) | npm only | | | 2023-07-24 (1.0.1) | | | | |  | 47 |
| [@rbxts/charm-payload-converter](https://www.npmjs.com/package/@rbxts/charm-payload-converter) | npm only | | | 2025-07-25 (1.1.0) | | | | |  | 123 |
| [@rbxts/zlib](https://www.npmjs.com/package/@rbxts/zlib) | npm only | | | 2024-06-23 (1.0.1) | | | | |  | 97 |
| [@rbxts/lzw](https://www.npmjs.com/package/@rbxts/lzw) | npm only | | | 2023-11-13 (1.0.0) | | | | |  | 33 |


| Library | Language | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests |
|---|---|---|---|---|---|---|---|---|---|
| [red-blox/zap](https://github.com/red-blox/zap) | Rust | 8,585 | 18 tests | MIT | 2026-06-23 | 7 | 25 | 13 of 321 | yes |
| [AstaWasTaken/NetRay-Compile](https://github.com/AstaWasTaken/NetRay-Compile) | Luau | 20,115 | 14 tests | MIT | 2026-12-09 | 37 | 2 | 2 of 35 | yes |

Blink has the longest record of fixes (94 of 470 commits, 18 authors) and CI that runs its tests; Zap has the most authors (25). Lync, satset and netweave-ts carry the most test code, all three young and by one to six people. Of the serializers, Pack (74 fixes in 301 commits, CI) and Squash (24 of 320, 11 authors) have the longest records; VoidSentryUltimate, the fastest, has one author and no CI.
