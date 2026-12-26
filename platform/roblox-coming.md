# What Roblox has announced

Read on 2026-11-12: [RDC26: What We Announced](https://devforum.roblox.com/t/4865880) (2026-09-11), the [Creator Roadmap 2026: Fall Update](https://devforum.roblox.com/t/4880208) (2026-09-18, 72 new items), the [Spring Update](https://devforum.roblox.com/t/4625473) (2026-05-08), and the beta announcements named below. The roadmap page itself (`create.roblox.com/updates/roadmap`) was not read; the posts carry the items' short descriptions. How this was read is in [README.md](README.md).

Roblox's dates are its own forecasts. Its Fall post says that of the 130 roadmap features launched since the last RDC, 79% shipped on time, and lists 32 items that slipped, several by a year. Treat a date as "not before".

## Items that touch scripts, the toolchain or compiled code

Chosen from the 72 new items and the RDC post for touching how code is written, structured, run, tested or shipped. Quoted descriptions are Roblox's.

| When (Roblox's estimate) | Item | What Roblox said | Touches |
|---|---|---|---|
| Late 2026 | **Observability platform**, client sessions and logs | "Search your players' sessions by metadata ... view the client logs for each session connected to its server logs. Use Microprofiler and Scene Analysis APIs to capture targeted performance data from your players" | Error locations and logs: what a running game reports back, and how it maps to source lines |
| Late 2026 | **Multiple client views** | "View multiple clients alongside the server in one playtest to compare replicated state and debug multiplayer behavior" | Testing networked code |
| Late 2026 | **Package overrides** | Edit, inspect, diff, revert or publish package overrides | Sharing code across places |
| Late 2026 | **Instance Streaming**: adaptive radius, path pre-fetching | Per-device streaming radius; stream along likely routes | Code that waits for instances to stream in |
| Late 2026 | **Safety Callback API** | "Notify servers when real-time moderation detects violating content so scripts can remove it before shutdown" | The Roblox API |
| Late 2026 | **Developer push notifications** | Notify opted-in players, for example for turn-based play | The Roblox API |
| Early access since 2026-12-18, not on the roadmap | **Headless Studio** | Studio with no window, driven over MCP, on Windows and macOS, by application ([t/5038555](https://devforum.roblox.com/t/5038555), log 2026-12-22). By jest-roblox-cli's docs it needs Studio's channel `zheadlessdaemon`, build `0.752.400.7521754` or later, and tests there run in the Edit DataModel, where the place's scripts don't start (log 2026-12-24) | Running playtests from a tool |
| Late 2026 | **Unified agentic permission** | One control over what Assistant, MCP, plugins and OCALE can access | Tooling that drives Studio from outside |
| Early 2027 | **Compute functions** | "Run event-driven or scheduled serverless Luau without repurposing a game server as the host" | Where code runs: a third place besides server and client |
| Early 2027 | **Player data management improvements** | "Simplify player data management with built-in transactions, session locking, schemas, validation, and error handling" | Saving data: what the engine will do that libraries do today |
| Early 2027 | **Project window** | "Organize game content into navigable folders with readable paths, named asset references, and automatic versioning" | Project layout and asset references in code |
| Early 2027 | **Branch and merge place files** | "Combine work through a guided merge that resolves conflicts at the property and script-line level" | Getting compiled code into a place; version control |
| Early 2027 | **Teleports in Studio** | Teleport between places in Studio. Shipped 2026-11-05 ([t/4977640](https://devforum.roblox.com/t/4977640), read 2026-12-14 by the networking sweep): `TeleportAsync` works in Studio's Test and Team Test modes with no publishing | Testing multi-place games |
| Early 2027 | **On-device testing** | "Test games on real devices and debug them directly from Studio" | Testing; native code differs by device |
| Early 2027 | **Collision summaries** | "Structured per-frame information about contacts between parts" (a beta API was announced 2026-10-06, title only) | The Roblox API, physics on a fixed step |
| Early 2027 | **Queue service** | "Build social, competitive, and backend queue mechanics with QueueService" | The Roblox API, matchmaking |
| Early 2027 | **In-game creation persistence** | "Persist assets created within a game, similar to saving game data to a data store" | Saving data |
| Early 2027 | **Improved physics solver** | "More stable, higher-fidelity physics"; a Studio beta, the "Next Generation Physics Solver" (`Workspace.NextGenerationPhysicsSolver`), was announced 2026-12-02 ([t/5012672](https://devforum.roblox.com/t/5012672), log 2026-12-05) | Physics behaviour that fixed-step code relies on |
| Early 2027 | **Input action label**, improved motion sensors | On-screen binding hints; gyro and accelerometer in the Input Action System | Input code |
| Early 2027 | **OrderedDataStore histograms** | `GetHistogramAsync` for approximate score percentiles | Saving data |
| Mid 2027 | **Offline play** | "Author games that can continue gameplay through intermittent connectivity" | Where code runs; what the client must do alone |
| Mid 2027 | **Animation graph improvements** | "Add State Machine Nodes and Luau Expressions to Animation Graphs" (a Studio beta of both was announced 2026-10-08, title only) | Luau embedded in assets, outside scripts |
| Late 2027 | **Efficient collision pipeline**, **improved navigation** | Collision CPU and memory; a Pathfinding API with "easier primitives". Navigation is in early access in Studio since 2026-12-16, by application ([t/5035446](https://devforum.roblox.com/t/5035446), log 2026-12-22) | The Roblox API |
| Late 2026, delayed from Late 2025 | **DataModel & script API updates** | Named in the list of delayed items only; no description in either post | Unknown; the Spring post's "DataModel isolation and script capabilities - API Updates" may be the same item ([roblox.md](roblox.md)) |

Other RDC items (web play from Chrome, Wallet and Card, scene and texture generation, NPC behaviour from prompts, avatars, terrain, rendering, primitives, 2D cameras and UI, publishing and moderation rules) were read and are left out as not bearing on how code is written or run. They are in the two posts. Pre-roll ads were on this list until they shipped on 2026-12-14 with `Player.Presence`, which bears on when a game starts a joining player ([roblox.md](roblox.md), log 2026-12-15).

## What a game could look, sound or run better with

Until 25 December 2026 the watch asked only what the language can do with an item, and passed these over. Found in the release notes 700 to 751, `https://create.roblox.com/docs/release-notes/release-notes-<number>`. "Pending" is Roblox's word for what players may not have yet. The last column was asked of a real server on 25 December 2026, 0.751.0.7511605, over Open Cloud: that something can be set there doesn't say that players see it.

| What | Notes | Status on 2026-12-25 | On the server |
|---|---|---|---|
| A color table for the whole picture: `ColorCorrectionEffect.ColorLutContent`, 1024 x 32, also from an `EditableImage`, and `ColorLutIntensity` | 748, 750 | Pending | can be set |
| Lamps that fade as real ones do: `Lighting.LightAttenuationMode = Realistic` | 748 | Pending | can be set, `Legacy` unless said |
| `Lighting.AmbientOcclusionIntensity`, 0 to turn it off | 750 | Pending | can be set (asked again on 2026-12-26; the day before it was written here as staying at 1) |
| A clear, glossy coat over a paint, as on a car or a glazed pot: `SurfaceAppearance.CoatWeight`, `CoatRoughness`, `CoatColor`, `CoatDarkening`. And one set of pictures for several finishes: `RoughnessScale`, `MetalnessScale`, `SpecularWeight`. And darker seams: `OcclusionMapContent`, `MicroOcclusionStrength` | [t/5027583](https://devforum.roblox.com/t/5027583) | Early access since 2026-12-11, by application, in Studio alone; a place edited there can't be opened by others | not there (2026-12-26) |
| Decals that glow by a mask: `Decal.EmissiveMaskContent`, `EmissiveStrength`, `EmissiveTint` | 736 | Pending | can be set |
| Few particles are no longer thinned out at low graphics levels | 729 | Pending | |
| Tweens of colors go through linear light, so a color halfway looks different | 746 | Pending | |
| Steadier frames while dense places stream in | 743 | Pending | |
| `AudioReverb` and its like 15 to 40% faster | 736 | Pending | |
| `AudioFader.Volume` up to 10, before 3 | 745 | Live | can be set |
| What is drawn, by kind (opaque, see-through, terrain, grass, particles): `Stats.RenderBreakdown` | 714 | Live | there, 13 kinds |
| Beams and trails behind a wall aren't drawn | 737 | Live | |
| Soldiers and beasts of bones cost less | 702, 733 | Live | |
| `AudioEmitter` and `AudioListener` mixed 15 to 30% faster | 727 | Live | |

## Shipped from the roadmap before RDC 2026

From the Fall post's list of 47 shipped items, the ones that bear on code: Studio Luau file sync; Android native code generation ("near-native execution speeds for local scripts on Android"); Server Authority; structured logging; game server logs; the Studio device simulator API; Assistant skills and docs; Creator Store asset sandboxing; updated Data Stores limits; `OrderedDataStore` `BatchGet`; server lifecycle events (restart notifications); MessagingService insights. Each is described in [roblox.md](roblox.md) where it was read.

## Luau-specific announcements, outside the roadmap

- The new type solver: general release for nocheck and nonstrict on 2025-11-20; the old solver kept "through 2026"; the `UseNewLuauTypeSolver` property kept "for at least one year and until we've entirely sunset the old Luau type inference engine" ([post](https://devforum.roblox.com/t/4084991)). No date for removing the old solver or for moving strict mode by default was found.
- `if local` and `while local`: Studio beta since 2026-10-06, extended 2026-11-11, **fully released on 2026-12-02**, in live games and Studio, "any code you wrote during the beta works as-is"; "these may be supported in the future" for multiple names and compound conditions ([post](https://devforum.roblox.com/t/4918297), retitled "[Full Release]" and updated in place rather than announced anew; found 2026-12-05 on the owner's word).
- Export by value and cyclic requires: a Studio beta, "Luau Modularity", since 2026-11-12 ([post](https://devforum.roblox.com/t/4988432), in the DevForum's Luau category, which the searches made here had not covered). No date for a full release was given.
- Classes and the rest of [luau-coming.md](luau-coming.md): the DevForum searches made here ("Luau", "type solver", "native code" in the announcements category) found no announcement of them coming to Roblox. They appear in the Luau repository and release notes.

## Not read

The roadmap page itself; RDC talk recordings; the replies under each post, where staff often give dates and limits; the other 2026 roadmap posts' full delayed and shipped lists beyond what is quoted.
