# Real code in Rivet

Six files from the collected projects, rewritten in Rivet to do what the original does: the plan's research way 5. What they showed is in [research/real-code.md](https://github.com/abidbmt/rivet-lang/blob/afc07e2e24/research/real-code.md). They are parser and layout tests (compiler/tests/syntax.rs and format.rs), and five of them build: physics, event-emitter, scheduler-group, virtual-list and throttle, each beside stubs of the files it uses, in [stubs/](stubs/), at every level (compiler/tests/real.rs). treasure-chests stops at a Rivet rule. Each is rewritten with every change to how Rivet looks.

Each original is in [original/](original/), unchanged, at the commit the collection counted, with its license.

| Rivet | Original | Project, commit | License |
|---|---|---|---|
| [treasure-chests.rivet](treasure-chests.rivet) | [treasureChests.client.lua](original/treasureChests.client.lua) | berezaa/vesteria `d99de18cff82` | Apache-2.0, © 2020 Vesteria, Inc. ([license](original/LICENSE-vesteria)) |
| [physics.rivet](physics.rivet) | [Physics.client.lua](original/Physics.client.lua) | berezaa/minershaven `d5c8b41ca8ed` | Apache-2.0, © 2019 Andrew Bereza ([license](original/LICENSE-minershaven)) |
| [throttle.rivet](throttle.rivet) | [Throttle.luau](original/Throttle.luau) | nezuo/lapis `57a8a66ba7d8` | MIT, © 2024 Micah ([license](original/LICENSE-lapis)) |
| [virtual-list.rivet](virtual-list.rivet) | [VirtualList.luau](original/VirtualList.luau) | kotdes/pantheon `e21550962069` | MIT, © 2026 koterahq ([license](original/LICENSE-pantheon)) |
| [event-emitter.rivet](event-emitter.rivet) | [EventEmitter.luau](original/EventEmitter.luau) | TheHackerPuppy/UpsideEngine `ff62f6227bfe` | Apache-2.0 ([license](original/LICENSE-upsideengine)) |
| [scheduler-group.rivet](scheduler-group.rivet) | [group.luau](original/group.luau) | ewd3v/luau_scheduler `8d13b1270231` | MIT, © 2026 EwDev ([license](original/LICENSE-luau-scheduler)) |
