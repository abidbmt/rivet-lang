# roblox-ts packages on npm: what the most used ones publish

For plan step 21's decision on npm (P23). Read 2026-12-15. The 40 most downloaded rows of [scanned-npm.md](../carried/research/real-code/scanned-npm.md), which counts every `@rbxts` and `@flamework` package, hold 475,169 of its 609,121 downloads a month (78%). For each, `scripts/npm_top40.py` downloaded the newest tarball of one package from npm and counted what it publishes; Wally's index was asked for the same library. [npm-top40.tsv](npm-top40.tsv) has each row.

| What the package is | Rows | Downloads a month | Share | Rivet today |
|---|---|---|---|---|
| A Luau library with TypeScript types (`.d.ts`) beside it, the same library on Wally | 17 | 201,413 | 42.4% | `rivet add` takes it from Wally, typed from its Luau |
| Types of Roblox's API and of the roblox-ts compiler: `@rbxts/types`, `@rbxts/compiler-types`, `@rbxts/services` | 3 | 109,424 | 23.0% | Rivet has Roblox's API built in |
| TypeScript that roblox-ts compiled to Luau | 10 | 66,229 | 13.9% | nothing: see below |
| A Luau library with `.d.ts`, not on Wally | 8 | 61,698 | 13.0% | its Luau in the place, `use "@game/..." as name { ... }` |
| roblox-ts's own tools: the compiler and Flamework's transformer | 2 | 36,405 | 7.7% | nothing to take |

What roblox-ts writes needs roblox-ts to run and to be typed. Every Luau file of `@rbxts/set-timeout` 1.1.2 starts `-- Compiled with roblox-ts v2.1.0`, then `local TS = _G[script]`, and loads its neighbours with `TS.import(script, script.Parent, "set-timeout")`: roblox-ts's runtime library must be in the place and must have loaded each module. Its Luau has no type annotations; its types are only in `.d.ts` files, `export declare function setTimeout(callback: () => void, timeout: number): () => void;`. So Rivet would need npm's registry, roblox-ts's runtime and its `node_modules` layout in the place, and a reader for TypeScript's declaration files, whose unions, intersections and mapped types have no Rivet form.

The ten are Flamework (`@flamework/core`, `networking`, `components`), React hooks and a React UI kit, a logger, `set-timeout`, a command framework (`centurion`), a signal (`beacon`) and a test runner (`lunit`). Rivet has a form or a framework part for each job ([language.md](../language.md)): its framework and `client` blocks for Flamework, Screens for React, `after` and `spawn` for timers, `on` for events, `test` for tests.
