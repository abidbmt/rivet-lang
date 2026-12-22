# Roblox changes under a live game: every tool in the collection for pain 67

Read on 2026-12-15. Pain 67: "Roblox changes under a live game, and nothing runs its tests on the new Roblox first". It is ranked on fixes alone; its DevForum topics are a physics change that broke obby techniques ([4862195](https://devforum.roblox.com/t/4862195), 1,348 likes), a flag that broke obbies (4509900), a wedge collision fix (4997906), coyote time (4571523) and changed animations (4590964) ([pains/new-pains.md](pains/new-pains.md)). No project in the collection is filed under it, so every project that follows Roblox's changes, tests on Roblox on a schedule, tries Roblox's coming behaviour, or asks Roblox in game code which behaviour it has was found by its files and read: 33 projects, the community's mirror of Roblox's files, and Roblox's own docs.

The answer first:

- **Today a game's server runs a Roblox that no Studio and no player has.** On 2026-12-15, between 11:00 and 11:10 UTC, the test place's server ran 0.751.0.7511587 in every probe ([bench/watch-probe.out](bench/watch-probe.out)), while Roblox's client settings gave 0.750.0.7502041 to Studio and to players, on Windows and on Mac ([bench/watch-clients.out](bench/watch-clients.out)). Roblox first uploaded 0.751 at 21:08 UTC on 2026-12-14. So a new build meets a game first on its live servers, and nothing in the collection, or in Anvil, runs a game's checks there when the build changes.
- **0.751 took away 166 members a game script could call in 0.750, all of `PlaceSettings`, and Anvil still lists every one.** In 0.750 `PlaceSettings` had 184 members open to game scripts; 0.751 has 38, 20 of them new ([bench/watch-diff.out](bench/watch-diff.out)). Anvil's `api.txt` is of 0.750, so `PlaceSettings.GetAvatarType()` compiles, and on today's server it raises "GetAvatarType is not a valid member". `GetEnableJumping`, new in 0.751, raises "PlaceSettings:GetEnableJumping is not yet enabled". No game of ours calls either.
- **The community's mirror is the fastest to follow a new Roblox; Roblox's own docs take two to three days.** Over 0.742 to 0.751, hours from a version's first upload to each tool holding it ([bench/watch-lag.out](bench/watch-lag.out)): the Roblox-Client-Tracker, a median of 4.8 (under 8 since 0.746); roblox-ts's types, 20.8; luau-lsp's types, 31.4, and once 280; Roblox's creator-docs, 58.4; tree-sitter-luau, 258. Anvil's `api.txt` was written once, at 0.750, and has not moved.
- **Only one project tests on the newest Roblox every day, and its last commit is from 2024.** Dionysusnu's Fusion fork installs the newest Studio each morning, runs its tests in it, then publishes; its last commit is 2024-06-26. Nevermore builds the newest Studio into a Linux image each night and runs one `print` in it; its library tests run on Roblox only for a pull request. HyperLogLog's daily run skips its Roblox job. geode runs its benchmark on live servers once a month. 45 projects keep a copy of selene's Roblox library, a median of 1,727 days old, and 6 keep luau-lsp's Roblox types, a median of 86 days old.
- **Roblox's own way to try the next Roblox is a three-phase switch, and one project tests with it.** 23 properties of type `RolloutState` in 0.751 (15 of them `Workspace`'s) let a place opt in early (`Enabled`), keep the engine's phase (`Default`) or opt out (`Disabled`) of a coming change; a script can read 3 of them, and the other 20 only a place file holds. Velover's input-actions runs its tests in six places, each with a different set of switches. A script can read every switch through `PlaceSettings:GetActiveRollouts()`: on the test place, 33.
- **The guards that game code writes are cheap where they work, and four of the five never work in a game's server.** On a server, `UserSettings():IsUserFeatureEnabled` costs 0.31 µs; `game:GetEngineFeature`, `game:GetFastFlag`, `game:DefineFastFlag` and `settings()` raise "lacking capability", each in 7.7 to 10.5 µs, so on a server Foundation's guard takes its old path and `roblox/signals` its new one; a client was not asked, since Open Cloud runs none. Ten projects copy Roblox's player or animation scripts with their 36 user flags; Roblox's own scripts ask only 6 of them now, and 2 are gone, so those two copies run the code Roblox dropped.
- **A game's checks on Roblox take a minute, and say nothing of the Roblox they ran on.** `anvil test examples/orchard --roblox` ran 12 tests, 7 of them on a fresh server each, in 55.5 s, and printed `12 tests: 12 passed, 0 failed`.
- **Anvil takes five asks:** the daily watch runs every game's checks on today's server and turns a check that starts failing into work; `anvil test --roblox` names the server's version and the place's switches; `api.txt` follows the server's version, from the mirror; `anvil test --roblox --next` runs the checks again with each switch the game leaves at `Default` set to `Enabled`; and `UserSettings()`, which works on a server, compiles.

How it was measured. Roblox's versions and their upload times come from `https://setup.rbxcdn.com/DeployHistory.txt`, whose times carry no zone; read as US Pacific time, they put the mirror's commit of the same build 35 to 90 minutes after the upload for 0.747, 0.749, 0.750 and 0.751, so that is how they are read. Each tool's update times come from its git history ([scripts/watch_lag.py](scripts/watch_lag.py)): a tool that names the version it holds (the mirror's commit subjects, creator-docs' `STUDIO_VERSION`, Anvil's `api.txt` header) is timed to the first commit holding it; a tool that copies from another (luau-lsp and roblox-ts's types from the mirror, tree-sitter-luau from creator-docs) is timed to its first update after its source held the version. What changed between 0.750 and 0.751 comes from the mirror's `Full-API-Dump.json` of each ([scripts/watch_diff.py](scripts/watch_diff.py)), counting what a game script may use as `tools/roblox-api.py` does. The guards, the switches and `PlaceSettings` were asked of a server of the test place in a Luau execution task ([bench/watch-probe.luau](bench/watch-probe.luau)), each guard 10,000 times; the user flags the collection's copies ask were asked of the same server ([scripts/watch_flags.py](scripts/watch_flags.py), [bench/watch-flags.out](bench/watch-flags.out)). The copies' ages are from the newest commit that touched them ([scripts/watch_copies.py](scripts/watch_copies.py), [bench/watch-copies.out](bench/watch-copies.out)).

## What changed in one week

Roblox uploads a build a week ([DeployHistory](https://setup.rbxcdn.com/DeployHistory.txt): 0.742 on 2026-10-05 to 0.751 on 2026-12-14, with no build in the week of 2026-11-23). Between 0.750 and 0.751, for a game script:

| | Members | Where |
|---|---|---|
| Added | 169, 54 of them enum items | `BranchService` (16), `NavigationPathFollower` (13), `PlaceSettings` (20), `NavigationGenerator` (9), `PluginService` (8) and others |
| Gone | 166 | all `PlaceSettings`: `GetAvatarType`, `GetCustomFaceId` and the rest of its avatar settings |
| Changed | 2 | `BadgeService.CheckUserBadgesAsync` is now `Deprecated`; `Atmosphere.StartDistance` lost `NotBrowsable` |

On the server:

```
settings | PlaceSettings.GetAvatarType (gone in 0.751) | raises "GetAvatarType is not a valid member of PlaceSettings "PlaceSettings""
settings | PlaceSettings.GetEnableJumping (kept) | raises "PlaceSettings:GetEnableJumping is not yet enabled"
```

Anvil's `api.txt` lists all 184 of 0.750's members of `PlaceSettings` and `CheckUserBadgesAsync` as it was. `tools/roblox-api.py` leaves out what is deprecated, so the next `api.txt` drops `CheckUserBadgesAsync`, and a game that calls it stops compiling on the day `api.txt` moves, not on the day the server did. Roblox's own sources give 0.751's dump only once Studio goes live on it: its client settings still name 0.750, and its deploy history hides the new build's name (`version-hidden`). The mirror had it at 22:05 UTC, an hour after the upload.

## Following Roblox's files

Each reads Roblox's API dump or docs on a schedule and writes what it makes from them.

| Tool | Follows | How often | What it does with a new one | Median hours behind, 0.742 to 0.751 | Most |
|---|---|---|---|---|---|
| [Roblox-Client-Tracker](https://github.com/MaximumADHD/Roblox-Client-Tracker) (MaximumADHD) | Studio's own files, from Roblox's CDN | each build | commits the API dumps, flags' names, scripts and Luau types | 4.8 | 42.8 |
| [roblox-ts/types](https://github.com/roblox-ts/types/blob/94f971449a48be43b0edbe1a4094533b02959e02/.github/workflows/build.yml) | the tracker's branch `roblox` ([src/index.ts#L29](https://github.com/roblox-ts/types/blob/94f971449a48be43b0edbe1a4094533b02959e02/src/index.ts#L29)) | daily, 07:00 UTC | regenerates, typechecks, commits and publishes `@rbxts/types` | 20.8 | 63.9 |
| [luau-lsp](https://github.com/JohnnyMorganz/luau-lsp/blob/af698a2473a0c79217164dc9608a607538aa0d62/.github/workflows/update-types-dump.yml) | the tracker | daily, 00:10 UTC | opens a pull request set to merge itself once its checks pass; the editor downloads the types from `luau-lsp.pages.dev` at start ([roblox.ts#L58-L60](https://github.com/JohnnyMorganz/luau-lsp/blob/af698a2473a0c79217164dc9608a607538aa0d62/editors/code/src/roblox.ts#L58-L60)) | 31.4 | 280.5 |
| [Roblox/creator-docs](https://github.com/Roblox/creator-docs) | Studio's build | each build | Roblox's reference pages; `STUDIO_VERSION` names the build | 58.4 | 84.0 |
| [tree-sitter-luau](https://github.com/0hirume/tree-sitter-luau/blob/192185744209a42b223c2d600ad69f1a03e699b6/scripts/types.nu) (0hirume) | creator-docs | daily | commits "chore: update Roblox types" | 258.0 | 425.9 |
| lunaut (TheExeDEV) | luau-lsp's pages | daily, 05:00 UTC | uploads them to a release named `definitions` | luau-lsp's, plus a day at most | |
| [api-dump-fetcher](https://github.com/Velover/api-dump-fetcher-package-rbxts/blob/b1b8cb4ee6c52455daa5cbf9b3b9d5296f82ce19/src/index.ts#L10-L15) (Velover) | the tracker, by `HttpService:GetAsync` | when called, in a plugin | hands the dump to the plugin | the tracker's | |
| [bedrock](https://github.com/christopher-buss/bedrock/blob/00c21362dd0d000258360366bcdbad5c94209bef/.github/workflows/openapi-drift.yaml) (christopher-buss) | Open Cloud's OpenAPI files in creator-docs | weekly | pushes a branch and opens a pull request set to merge itself when they differ from its own; an issue when the refresh fails | | |
| [flipbook](https://github.com/flipbook-labs/flipbook/blob/66e7973f79f2a5962a8ac47f708f21b7750d5d29/.github/workflows/upgrade-roblox-packages.yml) | Roblox's Luau packages, through `roblox-packages` | weekly | a pull request moving `ROBLOX_PACKAGES_VERSION` | | |
| [roblox-modloader](https://github.com/revolutionxk/roblox-modloader/blob/bd959ca2ab029840f5195a058249e54d9079969a/.github/workflows/luau-layout.yml) (revolutionxk) | Studio's executable | daily | dumps Luau's memory layout in it, which the mod loader needs | | |
| [roblox-engine-emulator](https://github.com/Anime-Vanguards/roblox-engine-emulator/blob/54002160f04903220ef2d2583d7fafb94265b2df/tools/luau-release.mjs#L1-L18) (Anime-Vanguards) | Luau's releases and the live player's version | daily | opens or moves an issue "Update Luau to 0.NNN"; its 380 captures of real Roblox are taken again by hand "after a Roblox update" ([tools/parity/README.md](https://github.com/Anime-Vanguards/roblox-engine-emulator/blob/54002160f04903220ef2d2583d7fafb94265b2df/tools/parity/README.md)) | | |
| Anvil: `compiler/roblox/api.txt` | the dump on Roblox's CDN and creator-docs, of live Studio's build ([compiler/roblox/README.md](../compiler/roblox/README.md)) | by hand | rewritten by `tools/roblox-api.py` | written at 0.750 on 2026-12-14; 0.751 not yet, 14 h on | |

Per version ([bench/watch-lag.out](bench/watch-lag.out)), hours after the first upload:

| Version | First upload (UTC) | Tracker | creator-docs | luau-lsp | roblox-ts/types | tree-sitter-luau |
|---|---|---|---|---|---|---|
| 0.742 | 2026-10-05 22:15 | 42.8 | 83.9 | 55.9 | 63.9 | 425.9 |
| 0.743 | 2026-10-12 22:14 | 41.8 | 84.0 | 54.6 | 62.1 | 258.0 |
| 0.744 | 2026-10-19 22:47 | 26.8 | 59.4 | 30.1 | 37.8 | 89.4 |
| 0.745 | 2026-10-26 22:27 | 11.8 | 23.2 | 31.4 | 14.4 | 330.5 |
| 0.746 | 2026-11-03 17:11 | 1.1 | 41.0 | 13.2 | 21.8 | 143.7 |
| 0.747 | 2026-11-09 23:10 | 1.7 | 35.0 | 8.2 | 16.1 | 266.5 |
| 0.748 | 2026-11-16 23:48 | 7.8 | 58.4 | 8.3 | 16.8 | 97.9 |
| 0.749 | 2026-11-30 23:00 | 1.8 | 35.2 | 280.5 | 28.8 | 331.2 |
| 0.750 | 2026-12-07 23:26 | 0.8 | 58.7 | 112.0 | 19.8 | 162.8 |
| 0.751 | 2026-12-14 21:08 | 1.0 | not yet | not yet | 5.9 | not yet |

- **luau-lsp's 280 hours** are its pull request of 2026-11-17 followed by none until 2026-12-12 ("Update to latest types dump (#1698)"): a pull request that merges itself waits for its checks, and the tracker's 0.749 and 0.750 sat behind it. roblox-ts's types, which commit straight to their branch, never took more than 64 hours.
- **Both type tools follow the tracker, a mirror Roblox does not run**, whose README says it is "not directly associated with, or operated by, Roblox Corporation". Roblox's own CDN names a build's dump only by a hash its deploy history now hides until Studio goes live, so the tracker is how anyone outside Roblox has 0.751's API today.
- **None of them runs anything on Roblox.** Each regenerates text from text. A type that changes is caught; a behaviour that changes, as in every topic of pain 67, is not.

## Testing on Roblox on a schedule

| Project | When | What runs | On the newest Roblox? |
|---|---|---|---|
| [Dionysusnu/Fusion](https://github.com/Dionysusnu/Fusion/blob/2c6b8accdb10e01c6687e097f490a819377e6475/.github/workflows/publish.yml#L8-L48) | daily, 07:00 UTC | installs Studio on a Windows runner, signed in with a cookie, runs the tests in it with `run-in-roblox`, publishes `@next` only if "0 failed" | yes, the newest Studio each morning; its last commit is 2024-06-26, and whether it still runs was not checked |
| [Quenty/NevermoreEngine](https://github.com/Quenty/NevermoreEngine/blob/3e652188c5edb92311bbf2147d1b4fccfc26c317/.github/workflows/studio-linux-ci.yml#L5-L47) `studio-linux-ci` | nightly, 03:00 UTC | builds a Docker image of live Studio under Wine (`clientVersionUpload` of `WindowsStudio64`), then `print("E2E test passed!")` in it ([L286](https://github.com/Quenty/NevermoreEngine/blob/3e652188c5edb92311bbf2147d1b4fccfc26c317/.github/workflows/studio-linux-ci.yml#L286)) | live Studio, which today is a build behind the server; its library tests run on Roblox through Open Cloud for each pull request, not nightly |
| [kohltastrophe/HyperLogLog](https://github.com/kohltastrophe/HyperLogLog/blob/cfb0474b8816abf2fac22684923d9f998a9d276c/.github/workflows/ci.yml#L65) | daily, 04:17 UTC | `sert run --exhaustive`, off Roblox; the job that runs on Roblox through Open Cloud has `if: github.event_name != 'schedule'` | no |
| [qvyra/geode](https://github.com/qvyra/geode/blob/d7a70addf52c111070e4a03eb6bc170e85fbaf88/scripts/bench.luau#L3-L9) `bench` | monthly, on the 1st | builds a place with its checks and a benchmark beside ProfileStore, ProfileService, Lapis and DataStore2, uploads it as a saved version of its test place, and runs the benchmark as Luau execution tasks on live data stores | yes, the server's; it measures speed, and does not write the version it ran on |
| Anvil | never on a schedule | `anvil test <game> --roblox`, `tests/roblox/run.py`, `tests/standin/check.py`, by hand | no |

The Roblox a test should meet is the server's. Studio is the only Roblox Fusion and Nevermore can install, and on 2026-12-15 every live Studio was 0.750 while servers ran 0.751. A run on a server, which Open Cloud's Luau execution gives, is the one that meets what players' servers run.

## Trying the next Roblox

Roblox rolls out a behaviour change in three phases, through a property of type `RolloutState`: "a feature is initially opt-in (`Default` equals disabled), then opt-out (`Default` equals enabled), and finally always on. `Default` always tracks the current engine-wide phase" (creator-docs `enums/RolloutState.yaml`, commit `922ac3d`). 0.751 has 23 such switches a place may set; 20 are `NotScriptable` or need Roblox's own security to read, so only a place file holds them ([bench/watch-diff.out](bench/watch-diff.out)). A script reads them all through `PlaceSettings`:

```
settings | PlaceSettings.GetActiveRollouts | 33: VolumetricAudio = Enum.VolumetricAudio.Enabled, CharacterSoundsUseNewApi = Enum.RolloutState.Enabled, ...
```

On the test place that is 33 settings, `SignalBehavior = Deferred` and `UseFixedSimulation = Enabled` among them, though reading `workspace.SignalBehavior` itself raises "not a valid member" ([bench/watch-probe.out](bench/watch-probe.out)).

| Project | Switches its tests set | How |
|---|---|---|
| [Velover/input-actions](https://github.com/Velover/input-actions/blob/025ed95835dac78d999f3444836b4d4d6b02b1ab/Places/TestingPlace/package.json#L13-L17) | `PlayerScriptsUseInputActionSystem = Enabled`, `SignalBehavior = Immediate`, both, Server Authority (`AuthorityMode`, `NextGenerationReplication`, `UseFixedSimulation`), and a phone | six Rojo projects, one place each; `test:all` runs every one, in Studio |
| [ericplane/Scribe](https://github.com/ericplane/Scribe/blob/e9c81f2383fa7bdfa6dbb1b2c0a747f87f5c5e26/test.project.json#L9) | `UseNewLuauTypeSolver = Enabled` | its test place |
| boatbomber/Highlighter, LDGerrits/QuickZone | `SignalBehavior = Deferred` | the test place |
| alicesaidhi/jabby, wthrblx/archive, welcomestohell/wth-poc | `SignalBehavior = Immediate` | the old behaviour kept, in the game or test place |
| Dekkonot/crossroads-rojo | five switches written as `{"Enum": 0}`, `Default` | its place |
| Anvil | Server Authority's five, with `AuthorityMode = Server` | `anvil place` for a game that asks (`project::server_authority`, [compiler/src/project.rs](../compiler/src/project.rs)); `tests/roblox/run.py <check> --server-authority` |

Only input-actions runs the same tests under each phase it cares about. The others pick one setting and keep it.

## Asking Roblox in game code

Roblox's own player and animation scripts guard each change with a user flag, `UserSettings():IsUserFeatureEnabled("User...")` in a `pcall`, and take the old path when the call fails. Ten projects copy those scripts, flags and all: Skekdog's Traitor (14 flags) and Imperium (4), raphtalia's Luanoid (9), AngleOpera's gravity-controller (5), Velover's input-actions (4), berezaa's Vesteria (3), troIIsmile's admin (3), NotBlackrus's PlayerAnimator, PogoDigitalism's BetterReplication (2 each) and EgoMoose's character-animate (1). Asked of a 0.751 server ([bench/watch-flags.out](bench/watch-flags.out)):

| | Names | On | Off | Gone |
|---|---|---|---|---|
| The ten copies | 36 | 28 | 6 | 2 |
| Roblox's own scripts today (the tracker's `scripts/` and `avatar/scripts/`) | 50 | 39 | 11 | 0 |
| Both | 6 | | | |

A gone flag raises "Flag ... does not exist", so the copy takes the old path for good: gravity-controller stops preloading animations (`UserPreloadAnimations`, [R15.luau#L103-L110](https://github.com/AngleOpera/gravity-controller/blob/35c6fe0e2eb96eabaf307b932d39e044c3dad494/GravityController/Client/Animate/R15.luau#L103-L110)) and troIIsmile's admin stops returning the emote's track (`UserPlayEmoteByIdAnimTrackReturn`), where Roblox's own `humanoidAnimateR15.lua` and `humanoidAnimatePlayEmote` now do both without asking. Roblox itself replaced its Animate script twice in 2026: the tracker keeps `humanoidAnimateR15_DEPRECATED_20260813` and `_DEPRECATED_20261026`.

The guards, on a server, each called 10,000 times ([bench/watch-probe.out](bench/watch-probe.out)):

| Guard | Who writes it | µs a call | What it gives |
|---|---|---|---|
| `UserSettings():IsUserFeatureEnabled(name)` in `pcall` | the ten copies, Roblox's `FlagUtil` | 0.31 | the flag |
| the same, for a name Roblox does not have | a copy, once Roblox drops the flag | 11.7 | raises "Flag ... does not exist" |
| `game:GetEngineFeature(name)` in `pcall` | Foundation's ports ([FusionFoundation](https://github.com/TenebrisNoctua/FusionFoundation/blob/de890f1a4b2898bee7f38ae3a2291160899aeab1/Foundation/Components/BaseMenu/BaseMenuItem.luau#L57-L61), [vide-foundation](https://github.com/kaan650/vide-foundation/blob/0476bb1714c9884a0ffde589180b8e8d6d2c6f2c/src/Utility/withGuiObjectProps.luau#L10)) | 10.1 | raises "lacking capability LocalUser": on a server the feature is never used |
| `game:GetFastFlag(name)` in `pcall` | roblox-ui-renderer's capture, in Studio | 10.1 | raises "lacking capability LocalUser" |
| `game:DefineFastFlag(name, false)` in `xpcall` | [roblox/signals](https://github.com/roblox/signals/blob/2acb310643c3d695a7f78218901231bada4c2047/modules/signals-flags/src/init.lua) | 10.5 | raises "lacking capability RobloxScript"; its handler gives `true`, so a game's server always gets the new code |
| `settings():GetFFlag(name)` in `pcall` | revvy02's rodeo network simulator notes | 7.7 | raises "lacking capability Plugin" |
| a property that may not be there, in `pcall` | | 0.094 | its value |
| a method that may not be there, in `pcall` | | 0.087 | whether it is |
| the answer kept in a local, in `pcall` | `FlagUtil` callers | 0.031 | |
| the answer kept in a local | | 0.005 | |

Anvil refuses the four that never work in a game: `game.GetEngineFeature` is "DataModel has no `GetEngineFeature`" and `settings()` is "no name `settings` here", since `api.txt` keeps only what a game script may call. It refuses the one that works too: `UserSettings().IsUserFeatureEnabled(...)` stops on "Roblox does not let scripts make a `UserSettings`", though `UserSettings()` is a global function in `api.txt` (`global fn UserSettings() -> UserSettings`) and gave `true` on the server.

## Copies that check against an old Roblox

A linter or language server checks code against the Roblox in its copy of the API, until the copy is written again ([bench/watch-copies.out](bench/watch-copies.out)):

| Copy | Projects | Median age | Oldest | Newest | Written in the last 30 days |
|---|---|---|---|---|---|
| selene's Roblox standard library (`roblox.toml`, `roblox.yml`) | 45 | 1,727 days | 2,492 days | 214 days | 0 |
| luau-lsp's Roblox types (`globalTypes*.d.luau`) | 6 | 86 days | 455 days | 51 days | 0 |

Anvil's `api.txt` is one such copy, one day old and one build behind the server.

## How long a check on Roblox takes

`anvil test examples/orchard --roblox` ran its 12 tests, 7 of them on a fresh server of the test place each, in 55.5 s on 2026-12-15 ([bench/watch-clients.out](bench/watch-clients.out)). A probe of one Luau file took 2 s as a task ([bench/watch-probe.out](bench/watch-probe.out)). Neither said which Roblox ran it unless the script printed `version()`.

## What Anvil takes

**1. The daily watch runs every game's checks on today's server, and a check that starts failing becomes work.** The watch already runs each day (platform/watch.md); it reads what Roblox says it changed, and never what a game meets. Add a step: `anvil test <game> --roblox` for each game with checks on Roblox, and `python3 tests/standin/check.py`, with the server's version written in the log entry. A check that passed on the last version and fails on this one is a Breaks item, with both versions and the failing check, under "Start now". The Roblox a game meets first is the server (0.751 while Studio was 0.750), and Anvil already runs checks there; nobody in the collection does it on a schedule but Fusion's fork, which stopped in 2024.

**2. `anvil test --roblox` names the Roblox it ran on.** Before:

```
12 tests: 12 passed, 0 failed
```

After:

```
12 tests: 12 passed, 0 failed, 7 on Roblox 0.751.0.7511587
```

and with `--verbose`, the place's switches as `PlaceSettings:GetActiveRollouts()` gives them. A failure on Roblox then says what moved under it. The task prints `version()` first; nothing else changes.

**3. `api.txt` follows the server's version, from the mirror when Roblox's own sources lag.** compiler/roblox/README.md takes the build from live Studio's client settings; today that is 0.750, while the server runs 0.751 and lacks 166 members `api.txt` still offers. The watch asks a server for `version()` each day; when it is newer than `api.txt`'s, it fetches that build's `API-Dump.json` from the tracker (it had 0.751 an hour after the upload) and creator-docs at the newest `STUDIO_VERSION`, even a build behind, and runs `tools/roblox-api.py`. A member that went away then fails to compile with the Roblox version in the message, before any player meets it. The README names the tracker as the source when Roblox's CDN has not named the build yet.

**4. `anvil test --roblox --next`: the same checks on the coming Roblox.** For each `RolloutState` switch the game's place leaves at `Default`, build the place again with it `Enabled` (Roblox's opt-in phase) and run the checks on Roblox there; a check that passes now and fails under `--next` is run once per switch to name the one that breaks it. `project::server_authority` already writes Server Authority's settings into a place; this writes the rest the same way, read from the dump. It is what input-actions does by hand in six places, and the only test in reach of the next Roblox before it is the default.

**5. `UserSettings()` compiles.** It is a global function in `api.txt` that a server answers, and Anvil takes it for a class it may not make. Before, an error:

```anvil
let quality = UserSettings().GetService("UserGameSettings")
```

```
error: Roblox does not let scripts make a `UserSettings`
```

After, it compiles as written, and so does `UserSettings().IsUserFeatureEnabled("UserNoUpdateOnLoop")`. No game needs a user flag; a client that reads the player's own settings does.

## What stays

- **No guards in Anvil games.** The guards in the collection are for code copied from Roblox, and Anvil games copy none; four of the five refuse to compile already, rightly.
- **Anvil's types come from Roblox's dump, not a copy kept in a game.** `api.txt` is in the compiler, so moving it moves every game at once, unlike 45 projects' selene copies.
- **Real Roblox for checks, not Studio.** Fusion's and Nevermore's Studio runs need a Windows runner signed in with a cookie, or Wine, and meet live Studio's build; a Luau execution task meets the server's, in 2 s.

## Read, not counted as answers

Scheduled workflows that follow something other than Roblox: luau-lsp's Luau and syntax updates and nightly builds, lunaut's Luau updates, lute's weekly Luau update and nightly, Roswaal's weekly watch of Luau, Lune, StyLua, Rojo and Wally releases, Scribe's Wally freshness check, roblox-ts's daily `@next` publish (no tests on Roblox), luumen's and luumenlabs' nightlies, jecs's monthly Studio docs, StyLua's test cases, KeepBlox's mutation tests, bloxguard's fuzzing, huv's CodeQL, quill's and instar's builds, rojo-schema's and luau-lsp-roblox's pages and upstream updates (last commits 2026-10-28 and 2026-10-01), roblox-object-renderer's and roblox-ui-renderer's two-hourly releases. roblox-ui-renderer records the Studio flags each capture depended on, asked through `game:GetFastFlag` in a plugin ([compare.mjs#L1067-L1069](https://github.com/Anime-Vanguards/roblox-ui-renderer/blob/c4d831fbd2b1b8100469934346f17f9a714b0e61/cli/compare.mjs#L1067-L1069)), which a game cannot. Lemur's `GetFFlag` stand-in inside two projects' vendored TestEZ is a test double, not a guard.

## Reliability

From [scripts/reliability.py](scripts/reliability.py) `--any-language`, at the commit read: for the language most of the code is in, its lines, and its tests counted as test functions or `it(`/`test(` calls. studio-bridge is a folder of Nevermore, read without `--any-language`: its Lines and Tests are lines of `.lua`, `.luau` and `.ts`. luau-lsp and the tracker are not in the census and are counted by hand from their full histories: luau-lsp's C++ under `src/` and its `TEST_CASE`s; the tracker is Roblox's own files, mirrored, with no license, so Anvil reads its data and copies none.

| Project | Language | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | npm a month |
|---|---|---|---|---|---|---|---|---|---|---|
| [MaximumADHD/Roblox-Client-Tracker](https://github.com/MaximumADHD/Roblox-Client-Tracker) | data | | | none | 2026-12-14 | 434 | 6 | 5 of 2,078 | none | |
| [JohnnyMorganz/luau-lsp](https://github.com/JohnnyMorganz/luau-lsp) | C++ | 20,426 | 938 | MIT | 2026-12-13 | 312 | 85 | 422 of 1,988 | yes | |
| [roblox-ts/types](https://github.com/roblox-ts/types) | TypeScript | 1,902 | 0 | MIT | 2026-12-08 | 80 | 78 | 192 of 1,973 | yes | 50,277 |
| [0hirume/tree-sitter-luau](https://github.com/0hirume/tree-sitter-luau) | C | 55,753 | 0 | MIT | 2026-12-13 | 93 | 2 | 16 of 93 | yes | |
| [0hirume/luau-lsp-roblox](https://github.com/0hirume/luau-lsp-roblox) | Rust | 3,602 | 38 | MIT | 2026-10-01 | 30 | 1 | 0 of 30 | yes | |
| [0hirume/rojo-schema](https://github.com/0hirume/rojo-schema) | Rust | 4,788 | 5 | None; Cargo.toml says MIT OR Apache-2.0 | 2026-10-28 | 72 | 3 | 9 of 72 | yes | |
| [TheExeDEV/lunaut](https://github.com/TheExeDEV/lunaut) | C++ | 19,867 | 0 | MIT | 2026-12-12 | 84 | 2 | 4 of 84 | yes | |
| [Velover/api-dump-fetcher-package-rbxts](https://github.com/Velover/api-dump-fetcher-package-rbxts) | TypeScript | 605 | 0 | MIT (package.json) | 2025-03-04 | 0 | 3 | 2 of 13 | none | 42 |
| [Anime-Vanguards/roblox-engine-emulator](https://github.com/Anime-Vanguards/roblox-engine-emulator) | Rust | 311,242 | 2,861 | GPL | 2026-12-14 | 1,894 | 11 | 7 of 1,851 | yes | |
| [christopher-buss/bedrock](https://github.com/christopher-buss/bedrock) | TypeScript | 3,206 | 72 | MIT | 2026-12-14 | 717 | 3 | 94 of 767 | yes | |
| [flipbook-labs/flipbook](https://github.com/flipbook-labs/flipbook) | Luau | 14,057 | 206 | MIT | 2026-12-04 | 157 | 11 | 60 of 404 | yes | |
| [neopolitans/Roswaal](https://github.com/neopolitans/Roswaal) | TypeScript | 146,616 | 3,919 | BSD | 2026-11-25 | 955 | 1 | 9 of 955 | yes | |
| [revolutionxk/roblox-modloader](https://github.com/revolutionxk/roblox-modloader) | C++ | 54,785 | 141 | MIT | 2026-10-23 | 522 | 1 | 213 of 613 | yes | |
| [qvyra/geode](https://github.com/qvyra/geode) | Luau | 19,587 | 735 | MIT | 2026-11-25 | 302 | 2 | 36 of 302 | yes | 1,068 |
| [Dionysusnu/Fusion](https://github.com/Dionysusnu/Fusion) | Luau | 3,133 | 137 | MIT | 2024-06-26 | 0 | 25 | 61 of 574 | yes | 642 |
| [studio-bridge](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/tools/studio-bridge) (`tools/studio-bridge`) | TypeScript, Lua | 23,418 | 23,697 lines | MIT | 2026-12-08 | 89 | 3 | 10 of 89 | yes | |
| [kohltastrophe/HyperLogLog](https://github.com/kohltastrophe/HyperLogLog) | Luau | 1,818 | 0 | MIT | 2026-12-08 | 15 | 2 | 1 of 22 | yes | |
| [Velover/input-actions](https://github.com/Velover/input-actions) | TypeScript | 6,415 | 847 | MIT | 2026-10-26 | 67 | 2 | 44 of 177 | none | 331 |
| [ericplane/Scribe](https://github.com/ericplane/Scribe) | Luau | 38,156 | 2,789 | MIT | 2026-12-05 | 116 | 6 | 9 of 91 | yes | |
| [boatbomber/Highlighter](https://github.com/boatbomber/Highlighter) | Luau | 2,718 | 143 | MIT | 2026-07-29 | 3 | 15 | 8 of 75 | yes | |
| [LDGerrits/QuickZone](https://github.com/LDGerrits/QuickZone) | Luau | 7,263 | 0 | MIT | 2026-12-06 | 280 | 6 | 70 of 280 | yes | |
| [Dekkonot/crossroads-rojo](https://github.com/Dekkonot/crossroads-rojo) | Luau | 1,338 | 0 | none | 2026-06-01 | 3 | 2 | 0 of 32 | none | |
| [Skekdog/Traitor](https://github.com/Skekdog/Traitor) | Luau | 39,297 | 0 | MPL-2.0 | 2026-12-02 | 1,086 | 1 | 865 of 4,019 | none | |
| [raphtalia/Luanoid](https://github.com/raphtalia/Luanoid) | Luau | 10,260 | 33 | MIT | 2022-07-16 | 0 | 2 | 7 of 35 | yes | 105 |
| [AngleOpera/gravity-controller](https://github.com/AngleOpera/gravity-controller) | Luau | 2,267 | 0 | MIT (package.json) | 2026-07-03 | 16 | 1 | 2 of 29 | no | 84 |
| [berezaa/vesteria](https://github.com/berezaa/vesteria) | Luau | 61,001 | 0 | Apache-2.0 | 2020-10-28 | 0 | 7 | 48 of 141 | no | |
| [Skekdog/Imperium](https://github.com/Skekdog/Imperium) | Luau | 12,787 | 0 | MPL-2.0 | 2026-10-24 | 8 | 1 | 117 of 664 | none | |
| [troIIsmile/admin](https://github.com/troIIsmile/admin) | TypeScript | 1,187 | 0 | ISC (package.json) | 2021-07-08 | 0 | 3 | 33 of 461 | no | 72 |
| [NotBlackrus/PlayerAnimator](https://github.com/NotBlackrus/PlayerAnimator) | Luau | 2,809 | 0 | MIT | 2026-06-02 | 17 | 1 | 6 of 17 | none | |
| [PogoDigitalism/BetterReplication](https://github.com/PogoDigitalism/BetterReplication) | Luau | 1,463 | 0 | none | 2025-05-12 | 0 | 3 | 0 of 24 | none | |
| [EgoMoose/character-animate](https://github.com/EgoMoose/character-animate) | Luau | 1,402 | 0 | MIT | 2024-01-29 | 0 | 1 | 2 of 23 | none | |
| [TenebrisNoctua/FusionFoundation](https://github.com/TenebrisNoctua/FusionFoundation) | Luau | 34,229 | 0 | MIT | 2026-10-13 | 32 | 1 | 6 of 31 | none | |
| [kaan650/vide-foundation](https://github.com/kaan650/vide-foundation) | Luau | 75,100 | 0 | MIT | 2026-12-13 | 54 | 1 | 5 of 54 | none | |
| [roblox/signals](https://github.com/roblox/signals) | Luau | 1,680 | 104 | MIT | 2026-12-09 | 37 | 8 | 4 of 37 | yes | |

The tools that follow Roblox's files are kept up: roblox-ts's types (78 authors, a commit most days the dump moves), luau-lsp (85 authors, 312 commits in a year), the tracker (each build within 8 hours since 0.746). The projects that test Roblox's coming behaviour are one each and recent. Of the ten that copy Roblox's player or animation scripts, five have not been touched in a year, so their copies stay as Roblox wrote them then.

## So

- **The Roblox a game meets first is the server's, a build ahead of Studio, and nothing tests a game there when it moves.** Anvil already runs checks on a real server in a minute a game; running them each day in the watch, with the version written down, is the one step no project in the collection takes.
- **Following Roblox's files is solved by the community, and Anvil should take their speed, not their way.** The tracker has a build within hours; Roblox's own docs take two to three days. `api.txt` moving with the server's version catches a member that goes away on the day it goes.
- **Roblox's three-phase switches are the only way to run the next Roblox before it is the default.** One project in the collection tests under them by hand; Anvil writes place files itself and can build the place with each coming switch on.
- **Guards in game code are for copies of Roblox's code, and they rot.** Anvil games copy none; Anvil refuses the guards that never work in a game, and should accept `UserSettings()`, which does.
