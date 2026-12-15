# Syncing with Studio: every way in, for pain 33

Read on 2026-12-15. Pain 33: "No official sync tool that fits. Studio Script Sync only covers scripts and folders, not the rest of a place, so most projects use Rojo." Since PR 40, `rivet dev` wrote each build into `build/studio/` for Studio's Script Sync. On 2026-12-15 the owner said Script Sync is "too limited and a hassle to setup and connect to". This note weighs every way a build can reach the place open in Studio, and every sync tool in the collection, on design, speed and reliability. The tools are those of [tooling.md](tooling.md), each at the commit read there, with Rojo 7.7.1 and Roblox's own MCP server for Studio beside them. Rivet's answer is in [decisions.md](../decisions.md), 2026-12-15.

## What Script Sync asked

- **Setup in every place.** The owner right-clicks each of Rivet's two folders in Studio and syncs it with its `build/studio/` folder. A new place, or a place made again by `rivet place`, asks again.
- **Four classes.** `Script`, `LocalScript`, `ModuleScript` and `Folder` ([platform/roblox.md](../platform/roblox.md), "Studio Script Sync"). A package's `.txt` file (a `StringValue`) and its `.rbxm` and `.rbxmx` models never reached Studio: the build skipped them (`Item::sync_files` in `compiler/src/packages/tree.rs` at `d39aef0`), and they came only with a new `rivet place`.
- **Two-way.** A change in Studio is written back to `build/studio/`, which the next build overwrites.

## The ways into Studio

| Way | Setup | What reaches the place | Verdict |
|---|---|---|---|
| Studio Script Sync | each folder of each place, by hand | the four classes | what the owner turned down |
| Studio's MCP server ([docs](https://create.roblox.com/docs/studio/mcp)) | in Studio's Assistant, … ▸ Manage MCP Servers ▸ "Enable Studio as MCP server", once a computer; a client starts `%LOCALAPPDATA%\Roblox\mcp.bat` and speaks over stdio | anything `execute_luau` or `multi_edit` can do | not this: see below |
| Open Cloud's Engine Instances API ([guide](https://create.roblox.com/docs/cloud/guides/instance), beta) | collaborative editing on in the game; a key with the scope | scripts only | not this: see below |
| A Studio plugin on a WebSocket | the plugin, once; "Allow HTTP Requests" in each place, by two tools' account | whatever the plugin makes | not this: the setting is per place |
| A Studio plugin on HTTP | the plugin, once, and maybe one prompt to reach `127.0.0.1` | whatever the plugin makes | **Rivet's** |
| `rivet place`, then open the place again | none | everything | what each change would cost: a reopen |

**Studio's MCP server** is built for AI assistants. Every call names a Studio instance by a `studio_id` that "can get a new ID when its place closes", and "MCP clients can read and modify content in any place you can open in Studio, not only the place you have open" (docs above, read 2026-12-15). Rivet would have to speak MCP, start Studio's `mcp.bat`, find the right Studio and send its builds as Luau to run: three moving parts for what a plugin does alone, and a door to every place the owner can open.

**The Instances API** writes the saved place in the cloud, not the one open in Studio: "You can't update scripts that are currently open in Roblox Studio", it needs "a collaborative session enabled for the game", and request bodies "are limited to 200 KB" (guide above). Beacons' build is 110 KB already. On the test place, the key the environment holds was refused: `403 Scope not authorized.`, in 129 to 764 ms a request (2026-12-15).

**WebSockets.** `HttpService:CreateWebStreamClient` is Studio-only, with "a limit of four total clients allowed at one time" ([HttpService](https://create.roblox.com/docs/reference/engine/classes/HttpService#CreateWebStreamClient), read 2026-12-15). Yeet checks the place's setting before it connects: "WebStreamClient internally requires HTTP requests to be enabled. The setting is per-place" ([Connection.luau#L53-L58](https://github.com/conception-world/Yeet/blob/f29ace60bae4e5bf3277ed5e15e8bc7b8844e89f/yeet-plugin/src/net/Connection.luau#L53-L58)). Tripwire's setup asks for the same in each place ([README.md#L37](https://github.com/aliboIly/Tripwire/blob/a3186ce3b7de96a4de32c2295bf954c93d3dbabd/README.md#L37)). Rojo 7.7's plugin, on WebSockets, doesn't check. Studio does not run on Linux, so this was not tried here; two tools that did say so.

**HTTP from a plugin.** A plugin's requests ignore the place's "Allow HTTP Requests"; Studio may ask the owner once to let the plugin reach `127.0.0.1`, and never again for any place ([platform/roblox.md](../platform/roblox.md), "Studio plugins and a server on the same computer"). Roblox's own MCP plugin for Studio speaks to its server this way, holding each request up to 15 seconds ([rbx_studio_server.rs#L22](https://github.com/Roblox/studio-rust-mcp-server/blob/b0b6474f55eb1772254d98533e40e8f5abc2260b/src/rbx_studio_server.rs#L22)), and so did Rojo until 7.7.0, which "Rebuilt the internal communication between the server and plugin to use websockets instead of long polling" ([CHANGELOG.md#L117](https://github.com/rojo-rbx/rojo/blob/26b6cc6d83ef068d356aac689110ad89f3b05d65/CHANGELOG.md#L117)).

## The sync tools, on design

Each needs Studio open with its plugin.

| Tool | Talks by | Port | Connects | Finds which server | Models |
|---|---|---|---|---|---|
| Rojo 7.7.1 | WebSocket ([ApiContext.lua#L228](https://github.com/rojo-rbx/rojo/blob/26b6cc6d83ef068d356aac689110ad89f3b05d65/plugin/src/ApiContext.lua#L228)) | 34872 ([serve.rs#L17](https://github.com/rojo-rbx/rojo/blob/26b6cc6d83ef068d356aac689110ad89f3b05d65/src/cli/serve.rs#L17)) | the owner presses Connect ([NotConnected.lua#L127-L135](https://github.com/rojo-rbx/rojo/blob/26b6cc6d83ef068d356aac689110ad89f3b05d65/plugin/src/App/StatusPages/NotConnected.lua#L127-L135)) | the port typed | properties it can't encode come as a model, read by `DeserializeInstancesAsync` ([ServeSession.lua#L297](https://github.com/rojo-rbx/rojo/blob/26b6cc6d83ef068d356aac689110ad89f3b05d65/plugin/src/ServeSession.lua#L297)); `rojo plugin install` writes `RojoManagedPlugin.rbxm` into Studio's plugins folder ([plugin.rs#L13](https://github.com/rojo-rbx/rojo/blob/26b6cc6d83ef068d356aac689110ad89f3b05d65/src/cli/plugin.rs#L13), [#L61-L70](https://github.com/rojo-rbx/rojo/blob/26b6cc6d83ef068d356aac689110ad89f3b05d65/src/cli/plugin.rs#L61-L70)) |
| Argon | HTTP ([Http.luau#L32](https://github.com/argon-rbx/argon-roblox/blob/30fd38d354b7bf4135ee8ef7a810e07bce7ed412/src/Client/Http.luau#L32)), the server holding each request up to 60 s ([constants.rs#L23](https://github.com/argon-rbx/argon/blob/3dbed6de89abc66b5b86adb4b9cb0979657f2fb4/src/constants.rs#L23)) | 8000 ([Config.luau#L42](https://github.com/argon-rbx/argon-roblox/blob/30fd38d354b7bf4135ee8ef7a810e07bce7ed412/src/Config.luau#L42)) | by itself, on by default ([Config.luau#L43](https://github.com/argon-rbx/argon-roblox/blob/30fd38d354b7bf4135ee8ef7a810e07bce7ed412/src/Config.luau#L43)) | the one port | two-way, properties included |
| azul | WebSocket ([WebSocketClient.luau#L89](https://github.com/Ransomwave/azul/blob/cbab6da7c610ce6a32ef92feecd6a78ed6892f9f/plugin/sync/ReplicatedFirst/AzulCompanionPlugin/WebSocketClient.luau#L89)) | set by hand | a setting ([AzulCompanionPlugin.server.luau#L50](https://github.com/Ransomwave/azul/blob/cbab6da7c610ce6a32ef92feecd6a78ed6892f9f/plugin/sync/ReplicatedFirst/AzulCompanionPlugin.server.luau#L50)) | the URL typed | Studio is the truth; scripts both ways |
| rbxsync | HTTP ([init.server.luau#L238](https://github.com/devmarissa/rbxsync/blob/46fa4979c973c7c1efe332cfb5905c6b689e2509/plugin/src/init.server.luau#L238)) | set by hand | a setting ([Config.luau#L175-L186](https://github.com/devmarissa/rbxsync/blob/46fa4979c973c7c1efe332cfb5905c6b689e2509/plugin/src/Config.luau#L175-L186)) | the URL typed | every property, as `.rbxjson` |
| Yeet | WebSocket | 34872 to 34881, scanned ([Discovery.luau#L90-L91](https://github.com/conception-world/Yeet/blob/f29ace60bae4e5bf3277ed5e15e8bc7b8844e89f/yeet-plugin/src/net/Discovery.luau#L90-L91)) | by itself | a picker the owner chooses from | scripts and Instances, three-way merges |
| verde (jerr3n) | WebSocket ([Connection.luau#L24](https://github.com/jerr3n/verde/blob/c452c5634d741e957d595f41d52bcbb718f8743f/plugin/src/Verde/Connection.luau#L24)) | 34873 ([Ui/init.luau#L20](https://github.com/jerr3n/verde/blob/c452c5634d741e957d595f41d52bcbb718f8743f/plugin/src/Verde/Ui/init.luau#L20)) | the owner | the URL typed | the whole tree |
| verde (dvitash) | WebSocket ([WebSocketClient.luau#L95](https://github.com/dvitash/verde/blob/e84ac6f295498f3d519f123ffcad5a32723568a4/plugin/src/ServerStorage/Plugin/WebSocketClient.luau#L95)) | set by hand | a setting ([Verde.server.luau#L54](https://github.com/dvitash/verde/blob/e84ac6f295498f3d519f123ffcad5a32723568a4/plugin/src/ServerStorage/Plugin/Verde.server.luau#L54)) | the URL typed | Studio's explorer in VS Code |
| rodeo | WebSocket ([AppContext.luau#L159](https://github.com/revvy02/rodeo/blob/5a4d44768065f4d45800648c7629485d2111cd04/rodeo-plugin/src/app/context/AppContext.luau#L159)) | — | — | — | runs code and tests in Studio, no sync |
| SilkDiff | HTTP | 8080 ([__Source__.luau#L27-L29](https://github.com/Jianbe-03/SilkDiff/blob/dedfe52184916f4f7b92d8905750ad7eab6e7b7e/SilkDiffRBLX/ServerStorage/SilkDiffPlugin/Modules/Settings/__Source__.luau#L27-L29)) | the owner pushes and pulls | the port typed | scripts |
| rogit (Proscled) | HTTP | 34875 to 34879 ([Core.lua#L13](https://github.com/Proscled/rogit/blob/f6c799e4c5f0c7ca70eab1ccdb5cd4c772e0732a/plugin/Core.lua#L13), [#L51](https://github.com/Proscled/rogit/blob/f6c799e4c5f0c7ca70eab1ccdb5cd4c772e0732a/plugin/Core.lua#L51)) | by itself | the ports | whole places, read by `DeserializeInstancesAsync` ([Apply.lua#L201](https://github.com/Proscled/rogit/blob/f6c799e4c5f0c7ca70eab1ccdb5cd4c772e0732a/plugin/Apply.lua#L201)) |
| rojohub | HTTP ([RojoHub.server.lua#L174](https://github.com/qflen/rojohub/blob/d01ed42a95adf724754a103a37b3ab7de0f4f964/plugin/RojoHub.server.lua#L174)) | 34870 ([#L15](https://github.com/qflen/rojohub/blob/d01ed42a95adf724754a103a37b3ab7de0f4f964/plugin/RojoHub.server.lua#L15)) | by itself, through a fork of Rojo | the place's PlaceId, which `rojohub add --place <id>` binds to a project once; "Unpublished places, unknown places, GameId mismatches and ambiguous bindings are shown as blocked" ([README.md#L44](https://github.com/qflen/rojohub/blob/d01ed42a95adf724754a103a37b3ab7de0f4f964/README.md#L44), [#L101](https://github.com/qflen/rojohub/blob/d01ed42a95adf724754a103a37b3ab7de0f4f964/README.md#L101)) | Rojo's |
| Rojo-Manager | HTTP | 34871 ([control.rs#L31-L32](https://github.com/lClayk/Rojo-Manager/blob/50f15d67ee652ce86886d7c0f0c248c31009ab38/crates/core/src/control.rs#L31-L32)) | by itself, per project | the manager's list | Rojo's |
| vake | — | — | the owner clicks the plugin to turn it on ([README.md#L33](https://github.com/murdealtax/vake/blob/93e43a6a464d8239190034cf396f521c6c219ef5/README.md#L33)) | — | scripts |
| Switchy, RoGit, nexus-sync | — | — | — | — | Windows-only script sync; GitHub from inside Studio; Studio's output in VS Code ([tooling.md](tooling.md)) |

What they agree on: a plugin in Studio's plugins folder, a server on 127.0.0.1, and Studio's own model reader for whatever isn't a script. What sets them apart is who connects, and how the plugin knows which server is this place's. Rojo, azul, rbxsync, both verdes and SilkDiff need a press or a typed address in each place. Argon connects by itself to one port, so two games at once share it. Yeet finds servers by itself and then asks the owner to pick. rojohub alone matches a place to its project by itself, by PlaceId, so a place must be published and bound first.

## Speed

Each tool's Studio half needs Studio, which does not run on Linux, so no rival was timed, and neither was Script Sync. Between a server and a plugin on the same computer, the transport is not what a person waits on: the build and the work in the place are.

Rivet's way was timed end to end, but for Studio's editor calls: `python3 tests/roblox/sync.py` (2026-12-15, Roblox 0.751) runs `rivet dev`, saves a file and times how long the build takes to reach a waiting plugin request, then runs the plugin's own code (`compiler/src/sync/plugin.luau`) on a server of the test place with what `rivet dev` sent.

| | Kits (packages, models, text) | Beacons |
|---|---|---|
| A save to the plugin's request answered | 92 and 94 ms, two saves (build 3 ms) | 141 ms (build about 90 ms) |
| Bytes sent for a build | 13,482 to 14,340 | 109,930 |
| Read on Roblox (`Base64Decode` and `DeserializeInstancesAsync`) | 0 ms | 1 ms |
| Put in the place, all new | 1 ms | 6 ms |
| Put in the place, one script changed | 0 ms | — |
| Put in the place, nothing changed | — | 0 ms |

`rivet dev` looks at the files ten times a second and waits 60 ms for an editor to finish writing, then builds and sends the build before running its tests; where in that tenth of a second the save lands decides most of the wait. The check saves 2 seconds after the last build, as a person would. Timed by hand the same way, Hello's build reached the plugin in 93 to 96 ms, Kits' in 141 to 166 ms and Beacons' in 172 to 223 ms. A plugin in Studio adds what Studio's script editor (`UpdateSourceAsync` for a script that is open) and its undo history cost, which a server doesn't have.

## Reliability

From [tooling.md](tooling.md)'s table, printed by `python3 research/scripts/reliability.py --any-language`; Rojo and Roblox's MCP server are not in the census and were counted the same way, with Rojo's whole history fetched.

| Library | Language | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | Notice | npm a month |
|---|---|---|---|---|---|---|---|---|---|---|---|
| [rojo-rbx/rojo](https://github.com/rojo-rbx/rojo) | Rust | 12,466 | 230 | MPL-2.0 | 2026-10-01 | 26 | 64 | 227 of 1525 | yes |  |  |
| [Roblox/studio-rust-mcp-server](https://github.com/Roblox/studio-rust-mcp-server) | Luau | 766 | 0 | MIT | 2026-04-03 | 25 | 5 | 6 of 30 | none |  |  |
| [argon-rbx/argon](https://github.com/argon-rbx/argon) | Rust | 11,683 | 102 | Apache-2.0 | 2026-05-18 | 21 | 10 | 46 of 676 | yes |  |  |
| [murdealtax/vake](https://github.com/murdealtax/vake) | Rust | 1,132 | 0 | MIT | 2025-06-19 | 0 | 1 | 0 of 31 | none |  |  |
| [Ransomwave/azul](https://github.com/Ransomwave/azul) | TypeScript | 6,894 | 81 | GPL | 2026-11-04 | 461 | 12 | 148 of 462 | no |  |  |
| [devmarissa/rbxsync](https://github.com/devmarissa/rbxsync) | Rust | 15,958 | 178 | Its own | 2026-07-25 | 396 | 4 | 73 of 389 | yes |  |  |
| [conception-world/Yeet](https://github.com/conception-world/Yeet) | Rust | 12,750 | 265 | None | 2026-09-17 | 98 | 2 | 31 of 88 | yes |  |  |
| [jerr3n/verde](https://github.com/jerr3n/verde) | Go | 5,986 | 298 | MPL-2.0 | 2026-11-09 | 25 | 1 | 0 of 23 | none |  |  |
| [Jianbe-03/SilkDiff](https://github.com/Jianbe-03/SilkDiff) | Python | 7,490 | 0 | None | 2026-08-28 | 32 | 2 | 7 of 32 | yes |  |  |
| [spomge/Switchy](https://github.com/spomge/Switchy) | Zig | 398 | 0 | None | 2025-10-16 | 0 | 4 | 0 of 14 | none |  |  |
| [Wharkk/RoGit](https://github.com/Wharkk/RoGit) | Luau | 6,314 | 0 | MIT | 2026-11-25 | 26 | 1 | 0 of 26 | none | deprecated |  |
| [Proscled/rogit](https://github.com/Proscled/rogit) | Rust | 5,437 | 54 | MPL-2.0 | 2026-11-02 | 35 | 1 | 2 of 35 | yes |  |  |
| [argon-rbx/argon-roblox](https://github.com/argon-rbx/argon-roblox) | Luau | 7,617 | 0 | Apache-2.0 | 2026-05-21 | 14 | 6 | 44 of 167 | no |  |  |
| [v-champion/nexus-sync](https://github.com/v-champion/nexus-sync) | Luau | 1,187 | 1 | MIT | 2025-05-23 | 0 | 3 | 3 of 37 | none |  |  |
| [lClayk/Rojo-Manager](https://github.com/lClayk/Rojo-Manager) | Rust | 27,079 | 139 | GPL | 2026-12-07 | 65 | 1 | 5 of 63 | yes |  |  |
| [qflen/rojohub](https://github.com/qflen/rojohub) | Rust | 5,413 | 75 | MIT | 2026-10-29 | 3 | 1 | 0 of 3 | yes |  |  |
| [revvy02/rodeo](https://github.com/revvy02/rodeo) | Luau | 37,127 | 627 | MIT | 2026-12-07 | 435 | 2 | 47 of 526 | yes |  |  |
| [aliboIly/Tripwire](https://github.com/aliboIly/Tripwire) | Rust | 5,980 | 29 | MIT | 2026-08-24 | 53 | 1 | 9 of 53 | yes |  |  |
| [Chrrxs/robloxstudio-mcp](https://github.com/Chrrxs/robloxstudio-mcp) | Luau | 103,370 | 4 | MIT | 2026-12-13 | 214 | 14 | 77 of 201 | yes |  |  |
| [dvitash/verde](https://github.com/dvitash/verde) | JavaScript | 6,854 | 0 | None | 2026-07-10 | 158 | 5 | 36 of 145 | no |  |  |

Rojo has by far the most authors, 64, and the longest record of fixes. Of the plugins that connect by themselves, Argon's two halves have 90 fixes of 843 commits and CI that runs tests on one; Yeet has tests and CI but no license; rogit and rojohub have one author each.

## So

- **Rivet has its own plugin, and it speaks HTTP.** One plugin, put in Studio's plugins folder by `rivet setup` and `rivet dev`, as `rojo plugin install` puts Rojo's. HTTP needs nothing in a place; a WebSocket needs a setting in each, by Yeet's and Tripwire's account, and gives nothing one build at a time needs. The plugin holds each request up to 15 seconds, as Roblox's own does.
- **It connects by itself, to the right game.** `rivet place` and `rivet dev` mark the place's Rivet folder with the game's name (the `RivetGame` attribute), and the plugin syncs a place only with the `rivet dev` of the game it holds. The mark is in the place file, so a place never published, as `build/place.rbxl` is, needs no binding, as rojohub's PlaceId does. `rivet dev` listens on the first free port of 34890 to 34894, clear of Rojo's 34872, Yeet's 34872 to 34881, verde's 34873 and rogit's 34875 to 34879. A place holding another game, or none, gets one line in the output and a Sync button.
- **The build is the truth, as with Rojo.** A script changed in Studio is put back and named in the output, telling the owner to change the `.rivet` file; Rivet has no Luau to write back to.
- **Everything Rivet's place holds comes across:** scripts, folders, packages' text as `StringValue`s, and models, read by Roblox's own reader from the same model `rivet place` writes. A script keeps its instance, so an open script stays open; a model is put in again only when it changed.
- **Not Studio's MCP server or the Instances API:** one is a door for AI assistants into every place the owner can open, the other changes the saved place, not the open one, scripts only, under 200 KB.
- **Studio's changes come back for what the game keeps** (plan step 19, decisions.md 2026-12-15): a file each in `place/`, Roblox's XML one property a line, written from Roblox's own serializer, never all of a place.
- **Left:** Rivet code checked against what a kept file holds, terrain, and Studio settings that are not scriptable, such as Server Authority's (the plugin says when a place lacks what `rivet.toml` asks for, and `rivet place` makes one that has it).
