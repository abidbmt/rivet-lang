2026-12-15  Anvil does not read roblox-ts packages from npm; their Luau libraries come from Wally
  before:  $ anvil add my-game @rbxts/ripple
           `rbxts/ripple` is not a version requirement like 1.2 or >=1.2, <2
  after:   $ anvil add my-game @rbxts/ripple
           `@rbxts/ripple` is a package from npm, which Anvil doesn't read: most of roblox-ts's wrap a Luau library on Wally, which `anvil add` takes by its `scope/name`

           -- the library that package wraps, from Wally, typed from its Luau
           $ anvil add my-game littensy/ripple
  why:     P23, plan step 21: built, or not with its reason. research/npm-packages.md read the 40 most downloaded
           rows of the scan of every `@rbxts` and `@flamework` package (78% of their 609,121 downloads a month),
           each package's newest tarball from npm. 42.4% of those downloads are Luau libraries with TypeScript types
           beside them whose same library is on Wally (`@rbxts/react` is jsdotlua/react, `@rbxts/ripple`
           littensy/ripple, `@rbxts/vide` centau/vide), which `anvil add` already takes, typed from their Luau.
           23.0% are types of Roblox's API and of the roblox-ts compiler, which Anvil has built in; 7.7% are
           roblox-ts's own tools. 13.0% are small Luau helpers not on Wally, which a game can keep in `place/` and
           use with `use "@game/..."`. The 13.9% left is TypeScript compiled by roblox-ts: each file starts
           `local TS = _G[script]` and loads the next with `TS.import(...)` (`@rbxts/set-timeout` 1.1.2), so it
           needs roblox-ts's runtime and `node_modules` layout in the place, and its types are only in `.d.ts`
           files, whose unions, intersections and mapped types have no Anvil form. Those ten are Flamework, React
           hooks and a React kit, a logger, timers, a command framework, a signal and a test runner: jobs Anvil
           has forms for. Reading npm would cost a registry client, the runtime and a TypeScript declaration
           reader for that 13.9%; the product ranking put P23 32nd of 33, with no DevForum topic asking for it
           (research/product/ranking.md). So `anvil add` names npm's packages for what they are, where it read
           `@` as a version. Revisit when a game needs a package that exists only on npm.
  undo:    easy: packages/mod.rs `Source::parse`'s `@` line
