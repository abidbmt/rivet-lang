# What Roblox offers, and what we do about it

Every find from Roblox stands here once, so that none is read, shrugged at and lost. Until 28 December 2026 that happened: asset drafts, versions of assets and Studio without a window all stood in the [log](log.md) with "Nothing yet" beside them. A find says what it is **for**, and ends in one of four:

- **TRY**, with the piece of work that tries it. It starts nothing by itself: whoever takes that work up reads this list first.
- **WAITS**, for something that a script can see.
- **NO**, for a reason that can turn false, with the search that shows it.
- **DONE**, with the day and what does it now, so that nobody builds it again.

`python3 tools/finds.py` asks every day which of them woke: a date is near, Roblox switched something on, a post was edited, or our own files now hold what a NO said they don't. A row that woke is read again and changed the same day. What the last column may say:

| Words | It wakes when |
|---|---|
| `on 2027-01-12` | that day has come |
| `live "ColorLutContent" "1024x32"` | a line with these words in Roblox's [pending updates](https://create.roblox.com/docs/en-us/updates/pending.md) is no longer pending, or is gone |
| `post 4977769 after 2026-12-28` | the first post of that topic on the DevForum was edited later than that day |
| `api SurfaceAppearance.CoatWeight` | `compiler/roblox/api.txt` knows the name |
| `found ExpandedTerrain in examples framework` | a file there has these words (a pattern, as `git grep -E` reads it) |

What a row says is read, not tried, unless it says tried. "Out" means players have it.

## For the account, the saves and the rules

| Find | For | Ends in | Wakes |
|---|---|---|---|
| **A game made by a stranger may run programs on the Windows PC of whoever joins it.** Reported since 28 December 2026 by players and the press; Roblox has confirmed nothing ([forum](https://devforum.roblox.com/t/5054273), [summary](https://insight.tmcnet.com/insight/unverified-windows-rce-claims-spark-roblox-security-warnings-744acd)). The function named, `AuthService`, is off in Roblox's public settings for the PC and Mac app (`DFFlagEnableAuthService` False, read 30 December); Studio's have no such value. A second way, through `EditableMesh` or `EditableImage`, is only talked of. None of our games uses `AuthService` | account | WAITS for a word from Roblox, and on 1 January there was none. Until then nobody of ours joins a stranger's game or opens a stranger's place file on a PC with an account. The owner knows since 30 December | `on 2027-01-02`, `found AuthService in examples framework kits` |
| **One player's clothing can close Roblox for everybody who sees it.** In one game 2,900 times in an hour and a half on 29 December, until it let no layered clothing in. Roblox is making a fix, and by the report the same has come back with other pieces since 2023 ([post](https://devforum.roblox.com/t/5055179)). Our seven games put no player's own avatar into the world | rules | WAITS for the first game of ours with strangers in it that shows their own avatars: then it takes their layered clothing off, or Roblox's fix has held | `on 2027-01-15`, `found HumanoidDescription in examples/*.rivet framework kits` |
| **Asset drafts.** **A draft loads only in Studio, for its maker and who edits with them. In the game nobody gets it, its maker neither:** so what one puts up by hand plays in every test in Studio and for no friend. By hand it is published in Studio's Asset Manager: filter Status to Draft, right-click, Publish. That can't be taken back. (Asset Privacy is something else and covers images, decals and meshes only.) An upload stays a draft, and a small violation in it brings a warning. Severe ones, and many in a short time, count in full. Open Cloud makes one only with `"published": false` and the account's switch on; with it off the upload is published, and no error says so, so `isPublished` is read. Play or Run in Studio publishes the drafts a place uses, Team Test doesn't. **What a script loads by id isn't published with the place**, and that is how Rivet's ids are used. No call that publishes a draft was found ([page](https://create.roblox.com/docs/projects/assets/draft-status), [post](https://devforum.roblox.com/t/5023769)) | account | WAITS for a way to publish a draft by a call. Every upload of ours now says `"published": true` and reads back whether it is. Tried on 28 December with the switch off, with a picture that no game uses: `false` was passed over without a word, as the page says | `post 5023769 after 2026-12-28`, `on 2027-02-01` |
| **Versions of assets.** From 19 January for pictures and meshes, from 17 February for sounds and films, from 31 March for animations, each "at the earliest". `rbxassetid://1234&version=3` names one. An id without a version stays at version 1, and an old asset at the version of that day. Samples to try with: picture 94950710471595, mesh 95550017627403, sound 82118835858107 ([post](https://devforum.roblox.com/t/4977769)) | account | WAITS: `rivet assets` tries a changed picture or sound as a new version first. On 28 December Roblox answered 400, "Updating Image is not supported yet", and it became a new asset. A server read `&version=1` that day, and refused a version that isn't there. On the day itself: change one picture that no game uses, and look whether `&version=2` shows it | `on 2027-01-18`, `on 2027-02-16`, `post 4977769 after 2026-12-28` |
| **Near-copies and names.** Uploading nearly the same again and again is against the [standards](https://about.roblox.com/community-standards), and an item's name and description are read by a filter | account | DONE on 28 December: an upload's name says its kind and eight letters of its hash, and what was refused stays in `assets.lock`, so the game and its packages never send it again, under any name | |
| **A refusal can come hours after the upload.** `GET /assets/v1/assets/{id}` has `moderationResult`; "Reviewing" isn't good yet ([page](https://create.roblox.com/docs/projects/assets)) | account | DONE on 28 December: `rivet assets` asks again, a refusal stops uploads and builds, and `--check` asks about every file. The day's look runs it. A picture was "Reviewing" when its upload was done, and "Approved" within 40 seconds. All 162 of our files were approved that day | |
| **How many uploads are left**: `GET /cloud/v2/users/{id}/asset-quotas`. Sounds: 100 a month with an ID, 10 without | account | DONE on 28 December: ours may upload 2,000 sounds a month, and 38 went up in December. Nothing needs to count them | |
| **A second account is no wall.** For severe violations Roblox bans linked accounts too ([post](https://devforum.roblox.com/t/4972565)). It limits what a program can touch, not what a ban does. Appeals: 30 days, two tries | account | NO: uploads go over one account | `post 4972565 after 2026-12-28` |
| **Studio's MCP server may upload without a question**: the level "Balanced" holds `asset:write`, "Safe" doesn't ([page](https://create.roblox.com/docs/studio/mcp-open-cloud)) | account | NO: no work of ours goes through it with a right to upload | `found CreatePlatformContentAsync in compiler/src framework tools` |
| **Every save, kept for 30 days by one call**: `POST /cloud/v2/universes/{id}/data-stores:snapshot`, once a day | saves | TRY with the next change to `rivet publish`: call it first | |
| **A server says that its memory runs out**: `DataModel.ServerLowMemoryWarning`, once a minute, out since 2 November ([post](https://devforum.roblox.com/t/4972486)) | saves | TRY with the saves of a game that many play: save, then throw away what can go | |
| **Another number for a player in each game**, without a date ([post](https://devforum.roblox.com/t/4677155)). Saves inside one game are safe; no save and no ban is shared between two games by the number | saves | WAITS | `post 4677155 after 2026-12-28`, `on 2027-04-01` |
| **Ban lists for several games**, 29 January ([post](https://devforum.roblox.com/t/4984348)) | saves | WAITS | `on 2027-01-29` |
| **What a player types and others read changes once in 60 seconds**, asked on the server, or Roblox limits all typed text of the game ([page](https://create.roblox.com/docs/chat/guidelines)). In force since 3 December | rules | TRY with the first game that goes public: `rivet.typed` holds the minute itself. [text.md](../docs/guides/text.md) says it today | |
| **Ready-made words between players**: one in 10 seconds, at most 12 in a game, filtered, no `!`, `?` or full stop at the end, no questions ([page](https://create.roblox.com/docs/chat/preset-system-guidelines)). Our evening breaks three of these | rules | TRY with the first game that goes public | |
| **Chat that no script reads**, for every game in May 2027. `TextChatService.PlatformIntegratedChat = Enabled` turns it on today ([page](https://create.roblox.com/docs/chat/platform-integrated-chat), [post](https://devforum.roblox.com/t/4948433)) | rules | WAITS. Two ported games read chat in their old Luau, miners-haven and traitor; nothing written in Rivet does | `on 2027-04-01`, `found (OnIncomingMessage\|\.Chatted) in examples/*.rivet framework kits` |
| **Blood decides who may play.** Much realistic blood: 18 and over with an ID, also for whoever edits in Studio. Pictures are judged without the game's rating. No real event, party or politician. The store's picture shows no aimed gun ([ratings](https://create.roblox.com/docs/production/promotion/content-ratings)) | rules | TRY with the first game that is opened to strangers: the list "Before strangers play" in [docs/guides/shipping.md](../docs/guides/shipping.md). The farm and the evening throw up dust with dark red at each hit (`wounds` in `rivet.hands`), and fray sprays some. This line said until 28 December that only fray does | |
| **Ten friends test a game that isn't public** ([page](https://create.roblox.com/docs/production/publishing/publish-games-and-places)), out since 12 October | friends | TRY with the first evening with friends | |
| **Joints of 15-part bodies change on 18 February**, no opting out ([post](https://devforum.roblox.com/t/5011479)). Only `examples/zombie-strike` makes a `Motor6D` of its own | rules | WAITS: every game is looked at before | `on 2027-02-04`, `post 5011479 after 2026-12-28` |
| **`RejectCharacterDeletions` can't be turned off** from 12 January ([post](https://devforum.roblox.com/t/2196175)) | rules | NO: no place of ours turns it off, and traitor has it on already | `on 2027-01-12`, `found RejectCharacterDeletions">1 in examples` |

## For looks, sound and bodies

| Find | For | Ends in | Wakes |
|---|---|---|---|
| **Haze that begins at a distance**: `Atmosphere.StartDistance`, live. Its thickness follows one curve, and an `Atmosphere` turns black at night, which is why `framework/daylight.rivet` takes it away | looks | TRY with the next look at a game of one hour, or the F-16's sky | |
| **A picture that says where a surface glows**: `Decal.EmissiveMaskContent`, live | looks | TRY with the next instruments, embers or lit windows, in place of Neon parts | |
| **One picture, many colours**: `SurfaceAppearance.AlphaMode = TintMask`. The picture's threads and grain stay under the colour. Out on `SurfaceAppearance` | looks | TRY with the next uniforms: one cloth in four colours, draw calls counted | |
| **Still pictures of smoke from one upload**: a flipbook with `FlipbookStartRandom` and a rate of 0. An emitter gives 400 particles a second at most, 100 on phones | looks | TRY with the next smoke | |
| **Walls that break**: `GeometryService:FragmentAsync`, live since 7 July. Closed meshes only, made while the game runs | looks | TRY with the piece where a house breaks | |
| **A colour table for the whole picture**: `ColorCorrectionEffect.ColorLutContent` | looks | WAITS | `live "ColorLutContent" "1024x32"` |
| **Lamps that fade as real ones do**: `Lighting.LightAttenuationMode` | looks | WAITS | `live "Realistic Light Attenuation Mode"` |
| **No dark seams, and none of their cost**: `Lighting.AmbientOcclusionIntensity` at 0 | looks | WAITS | `live "AmbientOcclusionIntensity"` |
| **Clear coat, darker seams, one set of pictures for several finishes** ([post](https://devforum.roblox.com/t/5027583)). Early access is paused since 30 December and goes on in the first week of January | looks | WAITS | `api SurfaceAppearance.CoatWeight`, `post 5027583 after 2026-12-28` |
| **Few particles are drawn whole on weak devices too** | looks | WAITS | `live "unnecessarily throttled at lower graphics quality"` |
| **Tweens of colours go through linear light** | looks | WAITS: colours halfway look different then | `live "linear space for colors"` |
| **Smoke with detail, warp and erosion** ([post](https://devforum.roblox.com/t/5016333)), a Studio beta | looks | WAITS | `post 5016333 after 2026-12-28` |
| **Roblox's clips can be read a pose at a time**: `AnimationClipProvider:GetClipEvaluatorAsync(id)`, in the API without a page. Its 150 new steps: 128049921002573 and 86493900273825 ([post](https://devforum.roblox.com/t/5023799)) | bodies | TRY with the next walk of our soldiers: print one pose on a test server | |
| **A movement out of a film**: `AssetService:PromptImportAnimationClipFromVideoAsync` | bodies | TRY with the next movement that needs a recording | |
| **Animation graphs** with states and formulas, full release 19 November ([post](https://devforum.roblox.com/t/4997058)). Drawn by hand in Studio, 16 numbers at most | bodies | WAITS for Motion Matching in it to leave its beta | `post 5023799 after 2026-12-28` |
| **Walls that muffle sound**: acoustic simulation, out for `AudioEmitter` since 22 September ([post](https://devforum.roblox.com/t/4307121)). `rivet.sound` turns it off and works out walls itself | sound | TRY with the ear that hears as people do: voices first, both ways timed | |
| **A voice through a radio**: Roblox's sample Boneheads has the chain of effects, MIT | sound | TRY with the next spoken lines: `say_aloud` first | |
| **`AudioTextToSpeech.AutoLocalize` is on unless said**, so a player with another language hears other words than the screen shows | sound | TRY with the next change to `rivet.sound`: set it in `say_aloud` | |
| **A sound planned ahead can be taken back**: `AudioPlayer:Cancel()` | sound | WAITS: today it can start at once instead | `live "AudioPlayer:Cancel()"` |
| **A shake with a curve of our own**: `HapticEffect`, on phones, pads and Quest | feel | TRY with the next change to the rifle | |

## For speed

| Find | For | Ends in | Wakes |
|---|---|---|---|
| **Native code comes back**, with the release of 5 January by Roblox's word ([post](https://devforum.roblox.com/t/5023237)). Off since 8 December, so servers run everything as bytecode, and `@native` wins nothing. Here the farm's fight of 200 soldiers takes a third less with it. The report of `tools/app.py` says whether it is on | speed | WAITS: then the farm with 200 soldiers is measured again, and which functions get the room | `on 2027-01-06` |
| **Expanded Terrain**, out since 22 October: smaller files and less memory in Roblox's own test ([post](https://devforum.roblox.com/t/4950620)). The part that sped up players' machines was taken back and returns in "early January" | speed | TRY with the farm's ground, once that part is back | `on 2027-01-15`, `post 4950620 after 2026-12-28` |
| **Terrain from height pictures, craters, grass by the thousand** ([post](https://devforum.roblox.com/t/5012799)), by application. An account in the programme can't join public games, and a place edited there can't be published | speed, looks | WAITS. Whoever writes a large ground does it in one function | `post 5012799 after 2026-12-28` |
| **What leaks, and what is drawn**: `SceneAnalysisService:GetUnparentedInstancesAsync()` and `GetTriangleCompositionAsync()`, full release 10 July. One report says that its script memory call fails | speed, tests | TRY with the next test of a long evening, beside `tools/heap.py` and `tools/weigh.py` | |
| **SLIM, Roblox's far copies**: needs streaming, Team Create and a place saved at Roblox, and leaves out what is made while the game runs and whatever moves | speed | TRY with the trees, beside ours | `post 5025583 after 2026-12-28` |
| **Twice the server for each player**: the first 100,000 hours a month are free, then $0.001 an hour ([page](https://create.roblox.com/docs/cloud-services/extended-services)) | speed | WAITS for a measured game that needs it | `on 2027-06-01` |
| **How often and how much a server sends**: `Workspace.ReplicationFrequency`, only with the new replication | speed | WAITS: for Server Authority's games, ours send their own bytes | `live "Workspace.ReplicationFrequency"` |
| **Steadier frames while a dense place streams in** | speed | NO: six games' places don't stream. Those of the depot and the flight don't say so, and stream when they are built into a template that does; nobody has tested a player there | `found "StreamingEnabled">true in examples` |
| **The weakest graphics level sees 500 studs, before 200**; levels 2 to 4 see 800, 1,200 and 1,600 ([post](https://devforum.roblox.com/t/4977292)) | speed, looks | TRY with the next film at a low level: count what is drawn, and look whether level 4 has shadows. [traps.md](../docs/guides/traps.md) saw none, Roblox's page says none below 4 | |

## For testing and making

| Find | For | Ends in | Wakes |
|---|---|---|---|
| **Real keys, mouse and touch from a script**: `UserInputService:CreateVirtualInput()`, in Studio, from a plugin | tests | TRY with the next work on `rivet play`: a dead key or a button under a thumb shows | |
| **A playtest with up to eight real players**: `StudioTestService:ExecuteMultiplayerTestAsync` | tests | TRY with the next test of joining late and leaving | |
| **Studio runs a script and closes**: `--task RunScript --quitAfterExecution` ([page](https://create.roblox.com/docs/studio/cli)) | tests | TRY with the next work on the play machine | |
| **Studio keeps its full frame rate behind other windows** since 16 December ([post](https://devforum.roblox.com/t/5035671)). What was measured behind windows before may be too low | tests | TRY with the next number from Studio: measure it again | |
| **Studio without a window** ([post](https://devforum.roblox.com/t/5038555)): by application, Windows and Mac, films of 30 seconds. It moves the whole account, which then can't join public games; somebody lost packages by saving in it | tests | WAITS: never on the owner's own account | `post 5038555 after 2026-12-28` |
| **Studio plays the weak device**: graphics level, memory and a bad line, not its speed ([post](https://devforum.roblox.com/t/4979313)) | tests | TRY with the next film at a low level | |
| **A number of a running game changed in a minute**: `ConfigService`, up to 1,000 keys, server only ([page](https://create.roblox.com/docs/production/configs)) | making | WAITS for a game that is public: before that the sliders do it, and the numbers stay in one place | `found ConfigService in examples framework compiler/src/*.rs compiler/src/runtime` |
| **Roblox's own samples as plain files**, MIT: [Roblox/resources](https://github.com/Roblox/resources). Sounds and pictures in it aren't said to be under it. The Weapons Kit, the NPC Kit, `Roblox/gear` and `Roblox/avatar` are not free to copy | making | TRY with a part that Roblox shows too: Server Authority, carrying, voices | |
| **Friends who come as a party**: `Player.PartyId` | friends | TRY with the first game that has squads and strangers | |
| **Matchmaking in the open**: [queue-based-matchmaking](https://github.com/Roblox/queue-based-matchmaking), MIT, version 0 | friends | WAITS for a game with several servers | `on 2027-06-01` |
| **Radio words approved and translated by Roblox**: Quick Words, four groups of 3 to 12, in the chat window ([page](https://create.roblox.com/docs/chat/quick-words)) | friends | TRY with the first evening with friends | |
| **Values to and from a buffer** in a game's own scripts: `SerializationService:SerializeValue`, live | making | NO: `rivet` writes its own bytes, smaller | `found SerializeValue in framework compiler/src` |
| **Neural networks on the player's machine**: `MLService`. How one is uploaded wasn't found | making | WAITS | `on 2027-04-01` |
