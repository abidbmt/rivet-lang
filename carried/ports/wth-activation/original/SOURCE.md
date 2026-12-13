# Where these files come from

- `activation.luau`, `touch.luau`, `character.luau`, `attributes/`: [welcomestohell/wth-poc](https://github.com/welcomestohell/wth-poc) at `58ad4779ea`, `kit/std/`, unchanged. `LICENSE.md` is the project's (zlib).
- `net/net.luau` and `net/game.blink`: the same commit, `src/game/server/net.luau` (written by Blink 0.17.2) and `game.blink`, unchanged.
- `packages/trove.lua`: `@rbxts/trove` 1.3.0 from npm, `out/init.lua`, unchanged; `packages/trove-LICENSE.md` is its license (MIT).
- `packages/t.lua`: `@rbxts/t` 3.2.1 from npm, `lib/ts.lua`, unchanged; `packages/t-LICENSE` is its license (ISC).

The kit names these two packages in its `package.json` (`^1.3.0` and `^3.2.1`, the versions in its `bun.lock`) and reaches them through `kit/std/packages/trove.luau` and `t.luau`, which only fetch them from ReplicatedStorage.
