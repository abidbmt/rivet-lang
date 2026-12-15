# A live server is a black box: every project in the collection for pain 55

Read on 2026-12-15, beside what Rivet has: `rivet errors`, the slow warning, the MicroProfiler names, `rivet profile` and `rivet play`. Pain 55: "A live server is a black box." Its DevForum topics ask to edit a live server ([103025](https://devforum.roblox.com/t/103025)), for colours in the output ([51196](https://devforum.roblox.com/t/51196)), for server memory tools ([2446352](https://devforum.roblox.com/t/2446352)) and how to find memory leaks ([671146](https://devforum.roblox.com/t/671146)) ([pains/new-pains.md](pains/new-pains.md)). The sort of the projects no pain covered puts 23 projects under it: 7 consoles (Centurion twice, once under its old name), 7 debug-draw libraries, 6 analytics libraries and helpers, a permission module and a debug helper. The loggers that pain 8 ran ([cases-errors-threads-classes.md](cases-errors-threads-classes.md#loggers-pain-8)) and the profilers pain 39 ran ([fast-code.md](fast-code.md#profilers-pain-39)) are read again, with the loggers inside Scribe and Lyra and the npm packages for each job.

The answer first:

- **Code in the collection mostly prints.** 11,789 `print` and `warn` calls in 694 of 727 projects, and all 25 games print (1,216 calls). Loggers take 1,783 calls in 53 projects and 6 games. To see a live server, games built their own windows: Zombie Strike's `/sendlogs` posts the server's log to the developer's site; Traitor puts every warning and error in every player's chat outside Studio; Vesteria shows players their own log when loading fails.
- **Roblox now keeps a line's template and its values apart, and almost nothing uses it.** `LogService:Warn("could not buy {item}", {item = item})` writes the same text as `warn` and keeps the values, and the Error Report counts it once by its template, where a plain `warn` with values is a new entry for each set of values. 4 projects call it. One is a game, and it passes finished text, so nothing groups. Scribe passes a template for each code, and its errors still end as plain warnings: `LogService:Error` throws, and Scribe takes that for a missing feature.
- **On a real server it costs 1.3 µs more a line.** `print` of a line with four values is 2.33 µs, `LogService:Output` of the same 3.59; `warn` 2.71, `LogService:Warn` 4.01. Keys can be any text (`{player.Name}`, `{coins + 1}`), numbers come out as Luau writes them, and `LogService:Error` inside `pcall` writes nothing at all.
- **A script can read only totals of memory.** `Stats:GetTotalMemoryUsageMb()` (6.4 µs) and the Luau heap tag, which read 0.00 MB while `gcinfo()` said 511 KB. The breakdown by category is refused (it needs `InternalTest`). The Developer Console's Luau heap names memory by script, or by `debug.setmemorycategory`, which costs 0.09 µs. 34 projects set it, frameworks and libraries: Knit names each service, Nevermore each event handler. No game does.
- **Consoles: by hand 0.34 µs a command, Konsole 3.0, Centurion 6.0, Cmdr 16, zyrakia's command 23 and conch's language 98, on Roblox.** Cmdr refuses everyone but in Studio until the game says who may run commands; Konsole and Centurion trust ranks and roles; zyrakia's lets everyone run anything unless the game overrides it. Two games register commands, one of them a vote to pause. Roblox's Developer Console already runs Luau on a live server for the owner and editors.
- **Debug lines: one `WireframeHandleAdornment` by hand is 0.13 µs a line; the libraries take 0.26 to 3.28 µs.** Two of the eight draw nothing on a server: snarlyzoo's gizmos queue forever (a server never runs a render step), and perceive doesn't load.
- **Rivet takes three asks:** its `print` and `warn` write structured lines on Roblox, with no change to how Rivet looks; each handler names its memory; `rivet logs` reads a live game's lines grouped by template. A `command` form and debug drawing wait until a game needs them.

How it was measured. The counts come from [scripts/live.py](scripts/live.py), run over the collection's clones (output in `research/out/live.tsv`). It reads code that is not a test, a fixture, a type file or a package folder, and skips lines that are comments. What Roblox gives a script was asked of a real server: [bench/live-roblox.luau](bench/live-roblox.luau), run by [bench/live-roblox.sh](bench/live-roblox.sh) as a Luau execution task three times ([bench/live-roblox.out](bench/live-roblox.out)); costs are the middle of five rounds of 200 lines, then the middle of the three tasks. [bench/live-numbers.luau](bench/live-numbers.luau) checks numbers and braces ([bench/live-numbers.out](bench/live-numbers.out)); [scripts/live_cloud_log.py](scripts/live_cloud_log.py) reads back what a task's own log keeps ([bench/live-cloud-log.out](bench/live-cloud-log.out)). The consoles ([bench/live-commands.luau](bench/live-commands.luau), [bench/live-commands.sh](bench/live-commands.sh), [bench/live-commands.out](bench/live-commands.out)) run off Roblox with Luau 0.750 and as a task each on Roblox; the draw libraries ([bench/live-draw.luau](bench/live-draw.luau), [bench/live-draw.sh](bench/live-draw.sh), [bench/live-draw.out](bench/live-draw.out)) run on Roblox only, since the stand-in has no adornments. Each library runs from its own code at the commit or npm version read. Nothing is saved to the test place. Analytics libraries were read, not run: each writes to the owner's data stores or dashboard, or to another company's service.

## What the collection does

| What | Calls | Projects | In the 25 games | Most |
|---|---|---|---|---|
| `print` and `warn` | 11,789 | 694 | 1,216 in 25 | Nevermore 572, rogen 370, lute 343, Vesteria 285 |
| A logger's calls | 1,783 | 53 | 277 in 6 | azul 228, Scribe 215, Lyra 176 (and its roblox-ts fork), eatventure 103 |
| Debug switches (`DEBUG`, `VERBOSE`, `LOG_LEVEL`) | 809 | 86 | 104 in 8 | rogen 47, @rbxts/log 42, Super Nostalgia Zone 41 |
| Log hooks (`MessageOut`, `GetLogHistory`, `ScriptContext.Error`) | 74 | 30 | 6 in 4 | claudio 11, robloxstudio-mcp 6 |
| Logs sent out of the game (webhooks, Sentry, GameAnalytics) | 8 | 6 | 0 | sentry-roblox 3 |
| Memory read (`Stats`, `gcinfo`, `collectgarbage("count")`) | 73 | 26 | 1 in 1 | a state library 14, luau-run 7 |
| `debug.setmemorycategory` | 73 | 34 | 0 | Nevermore 5, Loren 5, Knit and its forks 4 each |
| Commands registered | 141 | 11 | 9 in 2 | Cmdr 58, Nevermore 29, cyclone 21 |
| Admins by hand (id lists, `CreatorId`, group rank) | 87 | 41 | 45 in 5 | Vesteria 18, Treasure Island 13, Miner's Haven 11 |
| Debug drawing | 932 | 33 | 7 in 1 | SmartBone-2's two copies 232 and 228 (they carry ceive-im-gizmo), Nevermore 119, ceive-im-gizmo 77 |
| Analytics events | 31 | 9 | 2 in 1 | luauberries 7, cyclone 5 |
| Structured logging (`LogService:Info`, `Warn`, `Output`, `Log`) | 5 | 3 | 1 in 1 | syncee 3, azul 1, Welcome To Hell's tower kit 1 |

The count of structured logging misses Scribe, which calls it through a local name, `ls:Warn(...)`; read by hand, 4 projects use it.

What games built to see a live server:

- **Zombie Strike** answers `/sendlogs` in chat by posting the server's whole log history to its developer's site, at most once a minute, and tells the player a code to give the developer ([ErrorLogDumper.server.ts#L8-L35](https://github.com/Kampfkarren/zombie-strike/blob/9a3497e49a02a15cc2875f96e85469308792ed9a/src/shared/ServerScriptService/ErrorLogDumper.server.ts#L8-L35)). Any player can send it. Its admins give gold and set levels through Cmdr, behind a list of admin ids ([CmdrInit.server.lua#L7-L11](https://github.com/Kampfkarren/zombie-strike/blob/9a3497e49a02a15cc2875f96e85469308792ed9a/src/shared/ServerScriptService/CmdrInit.server.lua#L7-L11)).
- **Traitor**, outside Studio, posts every warning and every error with its trace into every player's chat, in orange and red ([Logging.luau#L9-L35](https://github.com/Skekdog/Traitor/blob/af1798d8adf577623cd0dd06b52e8d8dd035a6c0/Source/Shared/Logging.luau#L9-L35)).
- **Vesteria** shows a player their own client log on screen when the game fails to load, so they can report it ([save.client.lua#L13-L20](https://github.com/berezaa/vesteria/blob/d99de18cff82fc326fc6778571709a1ead3407d8/src/StarterGui/save.client.lua#L13-L20)). Its hook that sent server errors to its analytics is commented out, as is Miner's Haven's ([init.server.lua#L200-L222](https://github.com/berezaa/minershaven/blob/d5c8b41ca8ed9f1bd91176ec397e8dff9a259130/src/ServerScriptService/Analytics/init.server.lua#L200-L222)).

## What a live server writes, and what reaches the owner

Roblox's structured logging takes a template and a table of values: `LogService:Output`, `Info`, `Warn`, `Error` and `Log`, and `LogService:GetLogger(name)` for a named logger ([LogService.yaml#L15-L35](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/reference/engine/classes/LogService.yaml#L15-L35)). Creator Hub groups errors by template and drops a context over 1 KiB ([platform/roblox.md](../platform/roblox.md)). What a server of the test place did with each, three tasks alike ([bench/live-roblox.out](bench/live-roblox.out)):

| Line | Its text | `MessageOut` and the log history get |
|---|---|---|
| `print` of a string with values | `could not buy sword: 5 coins, needs 9` | the text, an empty context |
| `LogService:Info`, `Warn`, `Output`, `Log` with a template and values | the same text | the text and `{coins = 5, item = "sword", price = 9}` |
| a named logger, `Shop.Buy` | the same text | the same, and `loggerFullPath = "Shop.Buy"`; the `Shop` logger hears it too |
| `LogService:Error` inside `pcall` | nothing | nothing; `pcall` gets a table with `message`, `template`, `context` and `stack` |
| a key the values lack, `{who}` | `{who}` as written | |
| keys that are not names: `{player.Name}`, `{coins + 1}`, `{gems[2]}` | `Ana has 6 and ruby` | each under its own text as the key |
| an Instance, a table, a function | `Workspace table: 0x… function: 0x…` | `"Workspace"`, the table itself, `"<function>"` |
| a number: `0.1 + 0.2`, `1e20`, `-0`, `0/0`, `math.huge` | as `tostring` writes it, each of the ten tried | |
| `{{literal}}` | `{literal}` | |

Roblox's page says `Error` logs the line and throws ([LogService.yaml#L91-L97](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/reference/engine/classes/LogService.yaml#L91-L97)); inside `pcall` it only throws. A logger's name can't hold a dot, the server said, and the number of loggers is bounded ([Logger.yaml#L54-L58](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/reference/engine/classes/Logger.yaml#L54-L58)). The log history keeps the last 512 lines.

Where the lines go. The Developer Console shows a server's output only to the owner and to group members who can edit ([developer-console.md#L30](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/studio/developer-console.md#L30)). Open Cloud's server logs give each line its `messageTemplate`, `context`, `loggerFullPath`, and how many were skipped or rate-limited ([openapi.json#L113949-L113973](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/reference/cloud/openapi.json#L113949-L113973)); `rivet errors` reads them today, for stops. A client's logs reach the owner with Warning and Error lines only ([observability.md#L87](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/production/analytics/observability.md#L87)). A Luau execution task's own log keeps only each line's text, type and time ([bench/live-cloud-log.out](bench/live-cloud-log.out)), so `rivet test --roblox` sees text.

What each line costs on Roblox, the middle of three tasks:

| A line with four values | µs |
|---|---|
| `LogService:Info`, a plain string | 2.13 |
| `print`, as Rivet writes it today | 2.33 |
| `warn`, as Rivet writes it today | 2.71 |
| `LogService:Output`, template and values | 3.59 |
| a `Logger`'s `Warn` | 3.84 |
| `LogService:Info` | 3.91 |
| `LogService:Warn` | 4.01 |
| `pcall(LogService.Warn, ...)`, as Rivet writes a stop | 4.17 |

The values cost 1.3 µs a line: a table made and handed to Roblox. A game that writes 100 lines a second pays 0.13 ms a second.

## Loggers

Pain 8 ran 7 loggers on one error line, and none named the line that logged it but one that also stops the code; on Roblox they cost 0.68 to 109 µs a line ([cases-errors-threads-classes.md](cases-errors-threads-classes.md#loggers-pain-8)). None of them calls Roblox's structured logging. Read again for it, with the loggers inside other libraries:

| Logger | What it hands Roblox |
|---|---|
| Peek, logger, Crecentez's Logger, rLog, sleitnick's Log, ez-log, @rbxts/log | finished text to `print` or `warn`; @rbxts/log and rLog keep a template and values, then render them |
| [Scribe](https://github.com/ericplane/Scribe/blob/e9c81f2383fa7bdfa6dbb1b2c0a747f87f5c5e26/src/Internal/Log.luau#L145-L182)'s log | `Scribe {code}` as the template, so Creator Hub groups by code, with the message and values in the context, capped near 1 KiB. Its `Error` and `Fatal` call `LogService:Error` in a `pcall`, which throws, so Scribe falls back to `warn` of the text |
| Welcome To Hell's tower kit | the finished text as the template, with values beside it ([logger.luau#L42](https://github.com/welcomestohell/towerkit/blob/ec3b4d5daad903d03d437919884140f60c2b9651/workspace/core/shared/logger.luau#L42)): every line its own template |
| syncee, azul's plugin | `LogService:Info(text)`, a print with a level ([Client.luau#L73-L81](https://github.com/anexpia/syncee/blob/6b8fc1e25c0464d85eb074e7afe8df4dbfe597bf/src/Client.luau#L73-L81)) |
| [Lyra](https://github.com/paradoxum-games/lyra/blob/e8927a9daa7c1be24bbafc600e8ed0bf0befe3e5/src/Log.luau#L127-L150)'s log | a message and a context to a function the game gives; nothing by itself |

Scribe's comment says why a template must not be the message: a message "would mint unbounded cardinality". Rivet's slow warning already writes one template a handler, ``slow: the remote `buy` ran {ms} ms in one go (a frame has 16.7 ms)``, and a stop writes `{stop}\n{more}`.

## Memory

| A script asks | On a server of the test place | µs |
|---|---|---|
| `Stats:GetTotalMemoryUsageMb()` | 387 to 394 MB | 6.41 |
| `Stats:GetMemoryUsageMbForTag(LuaHeap)` | `0.00`, as is the `Script` tag | 0.26 |
| `gcinfo()` | 511 KB | 0.02 |
| `Stats:GetMemoryCategoryNames()`, `GetMemoryUsageMbAllCategories()` | refused: "lacking capability InternalTest" | |
| `debug.setmemorycategory(name)` and `debug.resetmemorycategory()` | allowed; the task's category before was `=TaskScript` | 0.09 |

A script can't see where its memory went. The Developer Console can: its Luau heap snapshots show memory by category, and a category is the script's name unless `debug.setmemorycategory` names it ([memory-usage.md#L206](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/studio/optimization/memory-usage.md#L206)). 34 projects name it. Knit names each service's init and start ([KnitServer.luau#L436](https://github.com/Sleitnick/Knit/blob/bb1ecf3dea69ca89147b9abe802a8c14399cb5e5/src/KnitServer.luau#L436)); Nevermore keeps a thread for each category and runs each event handler in its own ([EventHandlerUtils.lua#L29-L35](https://github.com/Quenty/NevermoreEngine/blob/3e652188c5edb92311bbf2147d1b4fccfc26c317/src/signal/src/Shared/EventHandlerUtils.lua#L29-L35)). A Rivet game's code is the few scripts Rivet writes, so their names say little about which handler holds memory.

rbx-gc-tracker (npm; Arseny Kapoulkine's tracker, under its BSD0 header) calls a function when an object it tracks has been collected, so a game can tell which never are. The other memory reads in the collection are totals printed by hand.

## Consoles

The job ([bench/live-commands.luau](bench/live-commands.luau)): an admin types `setscore 3 2` and the server sets the score. Each library is set up as its README sets up one admin command with two number arguments, and the line goes through its server's path: parsed, the typer checked, the arguments made numbers, the command run. Then the same line from a player who is not an admin, and `setscore three 2`.

| On Roblox | µs | A stranger's line | `setscore three 2` | Who may run commands, set up as its README says |
|---|---|---|---|---|
| By hand: `string.split`, a table of commands, a list of admins | 0.34 | not allowed | usage | the list |
| [Konsole](https://github.com/KYRORBLX/Konsole/blob/c7db773b9c8307b3ba76322f59e25e51c47b7701/src/core/shared/dispatch/ranks.luau#L150-L163) | 2.98 | requires rank 100+ | expected a number, got "three" | numbered ranks; the creator of a game a user owns, and everyone in Studio, rank highest; a command of rank 0 or less is open |
| [Centurion](https://github.com/paradoxuum/centurion/blob/2168a37a8b22b9503f0adbcc54d3ef86a5c0333a/pkgs/centurion/src/permission.luau#L273-L284) | 5.97 | ran: see below | 'three' is not a number | roles that inherit; a command with no roles is open to all unless `deny_unrestricted` ([permissions.mdx#L275-L278](https://github.com/paradoxuum/centurion/blob/2168a37a8b22b9503f0adbcc54d3ef86a5c0333a/docs/content/docs/guides/permissions.mdx#L275-L278)) |
| Cmdr (evaera) | 16.14 | refused by the game's hook | #1 home: Invalid value | in a live game nothing but its own utility commands runs until a `BeforeRun` hook decides ([Dispatcher.luau#L268-L278](https://github.com/evaera/Cmdr/blob/ba4f0ffed0c3a0c90932f8e541cd362160bffd81/Cmdr/CmdrClient/Shared/Dispatcher.luau#L268-L278)) |
| Cmdr (sasial-dev, @rbxts/cmdr) | 16.35 | the same | the same | the same |
| command (zyrakia, @rbxts/command) | 23.46 | refused, by the `canExecute` the bench wrote | ran: its parsers are the game's | everyone, unless the game overrides `canExecute` ([Commander.ts#L191-L193](https://github.com/zyrakia/command/blob/a315b2de889333edec676c72bca2f8abc730b589/src/Commander.ts#L191-L193)) |
| conch, its language on the client | 97.54 | ran: the bench ran its language alone | the bench's command stops, `attempt to perform arithmetic (add) on string`: the language passes `three` on as text, and typed arguments belong to conch's server half | roles, checked on the server when a server command is asked, with a rate limit ([init.luau#L142](https://github.com/alicesaidhi/conch/blob/708b3af54d6164f1b73a6a5b27f7398383d44f30/packages/conch/src/init.luau#L142)) |

Off Roblox, interpreted (native): by hand 0.33 (0.27), Konsole 4.39 (4.42), Centurion 9.24 (9.04), zyrakia's 27.42 (24.21), conch 165.11 (152.34). Cmdr builds an Instance for its types as it loads, so it runs on Roblox only.

A Luau execution task is not a running game, `RunService:IsRunning()` is false there, and Centurion lets anyone run anything then; on the stand-in, where it is true, the stranger was told `Unknown command`, which Centurion says for a command one may not run. In a live game it refuses. Konsole reads a player as an Instance or a `UserId`; the bench, with no players, passed the `UserId`.

Every console's cost is its parser and argument types. Commands are typed by an admin a few times a minute, so 98 µs is nothing to a game. What matters is who may run them: Cmdr runs nothing in a live game until the game says who may, while Centurion and zyrakia's command let everyone run a command the game didn't restrict.

Read and not run: [Centurion's UI and its commands package](https://www.npmjs.com/package/@rbxts/centurion-ui) (npm), @rbxts/zircon 1.0.9 (a console and its own language, zirconium; 16 packages beside it), [cyclone](https://github.com/nxtlvlrbx/cyclone/blob/d3aa718185cb6c2a38e441e75189963731c8e448/src/core/server/tasks/CmdrHooks/CustomHooks/Permissions.lua) (Cmdr with a hook from its own permission service, and lists of commands for contractors and moderators), Nevermore's Cmdr service, and [trollsmile](https://github.com/troIIsmile/admin), a chat-prefix admin for script builder games whose README says not to use it. [QueryAuth](https://github.com/PossiblePanda/QueryAuth) builds a permission as functions of the player, `any { UserId(123456), Team("Heroes") }`; it is the list by hand above, made of closures.

## Debug drawing

The job ([bench/live-draw.luau](bench/live-draw.luau)): 100 lines a frame, 60 frames back to back, each library's frame step called by hand; the middle of five runs. Then switched off, where a library has a switch, and 120 real frames on a server.

| On Roblox | µs a frame | µs a line | Instances | Switched off | 120 real frames on a server |
|---|---|---|---|---|---|
| By hand, one `WireframeHandleAdornment`, `AddLine` | 12.8 | 0.13 | 1 | 0.01 | |
| [ceive-im-gizmo](https://github.com/howmanysmall/ceive-im-gizmo/blob/2d4c5f9ef1958dfc2c3eff7f111998987ff1e9ab/src/Gizmos/Ray.lua#L22-L37), `Ray:Draw` | 25.6 | 0.26 | 2 | 5.39 | each `Draw` schedules its own cleaning, so nothing is left |
| [gizmos](https://github.com/snarlyzoo/rbxts-gizmos/blob/42831f1e177ad73555cdeb180ca3bbaa71d72679/src/init.lua#L547-L550) (snarlyzoo, @rbxts), `drawLine` | 31.6 | 0.32 | 1 | 12.16 | nothing drawn: its queue is emptied only by its render step, which a server never runs; the next step called by hand drew all 120 frames' lines at once, in 1.7 ms |
| By hand, 100 `LineHandleAdornment`s | 46.9 | 0.47 | 100 | | |
| better-gizmos (@rbxts), `line:assign` | 130.1 | 1.30 | 102 | | |
| [visualize](https://github.com/FireTS/rbxts-visualize/blob/80a13f3c66155747590c9fa3c07739212efd520a/src/index.ts#L68-L72) (@rbxts) | 134.5 | 1.34 | 100 | 5.08 | steps on Heartbeat on a server |
| [gizmo](https://github.com/christopher-buss/gizmo/blob/ecb195015a4eef327308363563d6cab4dc85c5f6/src/gizmo.luau#L514-L524) (christopher-buss), `line.draw` | 254.7 | 2.55 | 102 | 4.48 | on when the workspace's `GizmosEnabled` attribute is |
| rbx-draw (Quenty's Draw), `updateRay` | 327.8 | 3.28 | 400 | | |
| [perceive](https://github.com/ratplier/perceive/blob/3acee9a6b5f6ebb510945d9de33d68cb1d56e0ec/src/perceive.luau#L101) | doesn't load: it adds to `self.swappables` and makes `self.swappable` ([L208](https://github.com/ratplier/perceive/blob/3acee9a6b5f6ebb510945d9de33d68cb1d56e0ec/src/perceive.luau#L208)) | | | | |

One adornment with many lines is the cheapest, by hand or in ceive-im-gizmo. The libraries that pool one Instance a line pay 1.3 to 3.3 µs. gizmo waits a frame inside its step ([gizmo.luau#L486](https://github.com/christopher-buss/gizmo/blob/ecb195015a4eef327308363563d6cab4dc85c5f6/src/gizmo.luau#L486)); the bench took that wait out to time the step. VectorViz has no license, so it is only counted. Debug (howmanysmall) is not drawing: it formats tables and warnings.

## Analytics and logs sent out, read and not run

| Library | What it does | Why it was not run |
|---|---|---|
| [GameAnalytics' SDK](https://github.com/GameAnalytics/GA-SDK-ROBLOX/blob/ecf9557a17dd5d7450856135ffc2b0a645af34f5/gameanalytics-sdk/GameAnalytics/init.lua#L1033), and its two roblox-ts copies | queues events on its own thread and posts them to GameAnalytics; hooks `ScriptContext.Error` and counts errors in a data store an hour ([L928](https://github.com/GameAnalytics/GA-SDK-ROBLOX/blob/ecf9557a17dd5d7450856135ffc2b0a645af34f5/gameanalytics-sdk/GameAnalytics/init.lua#L928)) | it writes the place's data stores and sends to another company |
| [Analytics Service Wrapper](https://github.com/KhanPython/Analytics-Service-Wrapper) | a token bucket at Roblox's `120 + 20 × CCU` events a minute ([event-types.md#L77-L79](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/production/analytics/event-types.md#L77-L79)), and economy events summed every 5 seconds | `AnalyticsService` needs a real player and writes the owner's dashboard |
| [BatchCollector](https://github.com/Bytebit-Org/roblox-BatchCollector), [DestroyedInstanceLogging](https://github.com/Bytebit-Org/roblox-DestroyedInstanceLogging) | collects lines into batches to post together; formats a line about a destroyed Instance | they only shape lines for a sink the game writes |
| sentry-roblox, @rbxts/logsnag, @rbxts/google-analytics, gameanalytics-ab-service | send errors or events to Sentry, LogSnag, Google, GameAnalytics | each sends to another company |

Only one game sends analytics events, two calls. No game uses a log service; Zombie Strike posts its log to its own site.

## Profilers and inspectors

Read again from pain 39 ([fast-code.md](fast-code.md#profilers-pain-39)): timing a system on Roblox costs 0.09 µs with `debug.profilebegin`, 0.10 with tracy-luau, 0.84 with Lori, 1.8 to 2.7 with jabby, ebba and gorp, which show worlds and systems in a window. Rivet times every handler that can't wait at the first price, names it in the MicroProfiler, warns of a slow one, and `rivet profile` reads a Script Profiler export in Rivet's names. @rbxts/corepackages-console is types for Roblox's own console, not a console.

## What Rivet takes

**1. On Roblox, `print` and `warn` of a string with values write a structured line.** No change to how Rivet looks, and the same text. The Error Report counts warnings too, by their text, so today `could not buy sword` and `could not buy shield` are two entries; a structured warning is counted by its template, once ([decisions.md](../decisions.md), the entry of 2026-12-14 on stops). `rivet errors` and `rivet logs` then get the values. The game's code:

```rivet
fn refuse(item: string, coins: int, price: int) {
    warn("could not buy {item}: {coins} coins, needs {price}")
}
```

The Luau Rivet writes today:

```lua
warn(`could not buy {item}: {coins} coins, needs {price}`)
```

After:

```lua
LogService:Warn("could not buy {item}: {coins} coins, needs {price}", {
	item = item,
	coins = coins,
	price = price,
})
```

`print` writes `LogService:Output`. A value goes in as it is when it is a string or a number, which Roblox writes as Luau does; anything else, a boolean too, goes in as the text Rivet shows for it, so a list still reads `[1, 2]`. A key is the value as written between the braces, `{player.Name}` or `{coins * 2}`, which Roblox takes. A `\{` in Rivet is `{{` in the template. Off Roblox, where the stand-in has no `LogService:Warn`, Rivet's runtime fills the template in itself, so `rivet test`, the stand-in and every `.out` print what they print now. It costs 1.3 µs a line on Roblox; Rivet's games hold 4 `print`s and no `warn`.

**2. Each handler names its memory.** Where `rivet_thread` runs a handler, it sets the memory category to the name it already gives the MicroProfiler and the slow warning, and resets it after. `setcategory` and `resetcategory` are `debug.setmemorycategory` and `debug.resetmemorycategory`, which Luau off Roblox doesn't have:

```lua
local ok, message = xpcall(f, trace, ...)
```

After:

```lua
if setcategory then
	setcategory(started)
end

local ok, message = xpcall(f, trace, ...)

if setcategory then
	resetcategory()
end
```

A snapshot of the Luau heap in the Developer Console then shows each handler by that name, such as ``remote `buy` ``, beside what it allocated. It costs 0.09 µs a run, beside the 0.22 µs Rivet's `on` already costs over a plain connection.

**3. `rivet logs <game>`: the live servers' and clients' lines, grouped by template.** `rivet errors` already reads Open Cloud's logs for the versions published from here, and stops only. `rivet logs` reads every line, groups them by template with a count, shows the latest values, and names the Rivet line each template comes from, from the build's map:

```text
warning   41  could not buy {item}: {coins} coins, needs {price}     shop.rivet:18
              last: item = "sword", coins = 5, price = 9
print      3  round {n} starts                                       main.rivet:40
              last: n = 7
```

Skipped and rate-limited counts, which the log gives, are shown when not zero. A client's prints don't reach the log; its warnings do.

## What waits

- **A `command` form.** Only two games register commands, and Roblox's Developer Console already runs Luau with a script's rights on a live server for the owner and editors ([developer-console.md#L61](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/studio/developer-console.md#L61)). When a game has admins, the measures say: arguments parsed by Rivet's own types, a `TextChatCommand` that fires on the server ([TextChatCommand.yaml#L214-L224](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/reference/engine/classes/TextChatCommand.yaml#L214-L224)), and nobody but the owner in a live game until the game names admins; Cmdr, stricter, runs nothing there until the game decides.
- **Debug drawing.** No game of Rivet's draws debug lines, and one game in the collection does. When one does, Rivet's framework draws on one `WireframeHandleAdornment`, at 0.13 µs a line, off unless switched on.

## What stays

- **No colours in the output** (DevForum 51196). Rivet sets only a line's type, print or warning.
- **No live editing of a server** (DevForum 103025). `rivet dev` puts each build in the place open in Studio; a live server takes a published version, and `rivet publish --restart` moves players to it.
- **No log levels.** Rivet has `print` and `warn`; a line that should not show on a live server is an `if`, which pain 8 priced at 0.02 µs.

## Read, not counted as answers

- @rbxts/corepackages-console is types for Roblox's own console.
- The debug switches, 809 in 86 projects, are booleans and levels read by hand.
- The log hooks outside games are mostly tools that read Studio's output, not a live server's: AI agents in Studio (claudio, Luu Code, Tripwire, robloxstudio-mcp), rbxsync, rodeo (a command line for Studio) and two test runners.

## Reliability

Read from each repository's history on 2026-12-15 by [scripts/reliability.py](scripts/reliability.py). conch's lines and tests are its `packages` folder's; its history is the whole repository's. npm-only packages were read from the registry. The loggers' rows are in [cases-errors-threads-classes.md](cases-errors-threads-classes.md#reliability).

| Console | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | npm a month |
|---|---|---|---|---|---|---|---|---|---|
| [Cmdr (evaera)](https://github.com/evaera/Cmdr) | 5,775 | 0 | MIT | 2026-10-10 | 89 | 58 | 87 of 575 | yes | |
| [Cmdr (sasial-dev)](https://github.com/sasial-dev/Cmdr) | 3,720 | 0 | MIT | 2024-02-09 | 0 | 45 | 69 of 452 | none | 765 |
| [Centurion](https://github.com/paradoxuum/centurion) | 10,313 | 5,063 | MIT | 2026-12-13 | 197 | 7 | 210 of 730 | yes | 6,454 |
| [conch](https://github.com/alicesaidhi/conch) (`packages`) | 10,193 | 1,741 | MIT | 2026-11-07 | 134 | 12 | 84 of 356 | yes | |
| [Konsole](https://github.com/KYRORBLX/Konsole) | 6,918 | 0 | MIT | 2026-08-02 | 28 | 3 | 1 of 28 | none | |
| [command (zyrakia)](https://github.com/zyrakia/command) | 583 | 0 | MIT | 2024-06-07 | 0 | 2 | 2 of 5 | none | 45 |
| [trollsmile](https://github.com/troIIsmile/admin) | 1,338 | 0 | ISC, in package.json | 2021-07-08 | 0 | 3 | 33 of 461 | no | 72 |
| [QueryAuth](https://github.com/PossiblePanda/QueryAuth) | 415 | 0 | MIT | 2026-02-14 | 17 | 8 | 9 of 50 | no | |
| @rbxts/zircon | npm only | | MIT | 2022-05-30 (1.0.9) | | | | | 545 |
| @rbxts/centurion-ui | npm only | | | 2025-04-25 (1.0.8) | | | | | 4,106 |
| @rbxts/centurion-commands | npm only | | ISC | 2025-11-14 (1.0.1) | | | | | 47 |

| Drawing | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | npm a month |
|---|---|---|---|---|---|---|---|---|---|
| [gizmo](https://github.com/christopher-buss/gizmo) | 436 | 0 | MIT | 2026-04-07 | 2 | 6 | 10 of 49 | no | 494 |
| [ceive-im-gizmo](https://github.com/howmanysmall/ceive-im-gizmo) | 1,816 | 0 | ISC, in package.json | 2024-05-28 | 0 | 2 | 0 of 5 | none | 27 |
| [rbx-draw](https://github.com/howmanysmall/rbx-draw) | 549 | 19 | MIT | 2023-08-01 | 0 | 1 | 0 of 2 | none | 42 |
| [gizmos (snarlyzoo)](https://github.com/snarlyzoo/rbxts-gizmos) | 474 | 0 | MIT | 2026-06-20 | 3 | 1 | 0 of 5 | none | 56 |
| [visualize](https://github.com/FireTS/rbxts-visualize) | 140 | 0 | Apache-2.0 | 2021-04-15 | 0 | 1 | 3 of 9 | none | 86 |
| [VectorViz](https://github.com/fxxizan/VectorViz) | 159 | 0 | none | 2025-04-28 | 0 | 2 | 1 of 5 | none | |
| [perceive](https://github.com/ratplier/perceive) | 167 | 0 | Apache-2.0 | 2025-02-10 | 0 | 1 | 0 of 2 | none | |
| [Debug](https://github.com/howmanysmall/Debug) | 434 | 0 | MIT | 2024-09-16 | 0 | 3 | 1 of 3 | none | 2,182 |
| @rbxts/better-gizmos | npm only | | MIT | 2024-10-16 (0.0.4) | | | | | 82 |

| Analytics and sinks | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | npm a month |
|---|---|---|---|---|---|---|---|---|---|
| [GameAnalytics SDK](https://github.com/GameAnalytics/GA-SDK-ROBLOX) | 4,400 | 0 | MIT | 2026-10-07 | 3 | 30 | 21 of 183 | no | |
| [GA SDK for roblox-ts (frrazer)](https://github.com/frrazer/GA-SDK-ROBLOX-TS) | 4,236 | 0 | MIT | 2024-12-17 | 0 | 30 | 20 of 180 | none | 22 |
| [rbxts-gameanalytics](https://github.com/tacheometry/rbxts-gameanalytics) | 4,247 | 0 | MIT | 2025-02-26 | 0 | 33 | 21 of 200 | none | 123 |
| [Analytics Service Wrapper](https://github.com/KhanPython/Analytics-Service-Wrapper) | 480 | 27 | MIT | 2026-04-17 | 1 | 2 | 1 of 50 | no | |
| [BatchCollector](https://github.com/Bytebit-Org/roblox-BatchCollector) | 199 | 349 | MIT | 2022-04-05 | 0 | 1 | 2 of 19 | yes | 92 |
| [DestroyedInstanceLogging](https://github.com/Bytebit-Org/roblox-DestroyedInstanceLogging) | 12 | 57 | MIT | 2022-04-05 | 0 | 1 | 4 of 16 | yes | 94 |
| @rbxts/gameanalytics-ab-service | npm only | | ISC | 2025-02-25 (1.0.6) | | | | | 98 |
| @rbxts/logsnag | npm only | | MIT, in package.json | 2024-01-21 (1.0.0) | | | | | 71 |
| @rbxts/google-analytics | npm only | | MIT, in package.json | 2020-05-26 (1.0.5) | | | | | 72 |
| @rbxts/rbx-gc-tracker | npm only | | ISC | 2023-07-25 (1.0.0) | | | | | 44 |

Centurion and conch are the consoles kept up with tests that CI runs, and Centurion is the most used; Cmdr has the most authors, and the one game with admin commands uses it. The drawing libraries are one or two people's, none with tests that run. The GameAnalytics SDK and its copies share their history.

## So

- **The black box is mostly a reading problem.** Games print plenty; what they lack is a way to read a live server's lines, grouped, with values. Roblox now gives that through structured logging and Open Cloud's logs, and the collection hasn't caught up: 4 projects, and only Scribe uses a template as Roblox means it.
- **Rivet can take it whole without a new form:** its `print` and `warn` become structured lines on Roblox for 1.3 µs, and `rivet logs` reads them back by template and Rivet line.
- **Memory is the Developer Console's job;** Rivet's part is to name each handler's memory there, at 0.09 µs a run, as Knit and Nevermore do.
- **Consoles and debug drawing wait for a game.** When they come, the measures say: a console's cost doesn't matter, who may run it does, and the default is the owner alone; a debug line is one adornment's `AddLine`.
