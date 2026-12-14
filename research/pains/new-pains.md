# Pains 41 to 67: found after the first 40

Found and measured on 2026-12-14, the same way as the first 40, on the same 1,046 projects. All 27 are kept. They are in [pains.py](pains.py), ranked with the 40 in [ranking.md](ranking.md), and listed in plan.md.

## The answer

- **One enters the overall top 20:** 41, input and screens fitted to each device by hand, at 20. Pain 5 (metatable objects) drops from 20 to 22.
- **In games, four are in the top 12:** 42 (forking Roblox's camera, controls and character scripts) at 8, 65 (trades across two saves) at 9, 48 (animations and sounds by hand) at 11, 41 at 12.
- **The rest sit low overall,** most of them because libraries and tools barely touch them. They are game and live-service pains, and the collection holds 25 games.
- **Rivet already answers parts of five:** 44 (`@product`), 46 (Server Authority), 55 (`rivet errors`, `rivet profile`), 56 (the stand-in server and `rivet test --roblox`), 59 (`Signal[T]` and `on`).

| Pain | Overall | Games | Libraries | Frameworks | Tools | Games: code per 1,000 lines | Games: fixes |
|---|---|---|---|---|---|---|---|
| 41. Input and screens are fitted to each device by hand | 20 | 12 | 20 | 37 | 23 | 3.8 | 2.2% |
| 42. Changing Roblox's camera, controls or character scripts means forking them | 25 | 8 | 22 | 57 | 38 | 11.2 | 1.3% |
| 43. Text filtering and Roblox's player policies are checked by hand | 66 | 60 | 65 | 65 | 63 | 0.0 | 0.0% |
| 44. A purchase must be granted exactly once, through a callback that can be called again | 64 | 56 | 62 | 59 | 65 | 0.8 | 0.0% |
| 45. What belongs to one life or one round is reset by hand when it ends | 42 | 30 | 54 | 38 | 46 | 0.7 | 0.7% |
| 46. The server can't trust where a player is | 63 | 55 | 61 | 61 | 64 | 0.1 | 0.1% |
| 47. Hits and areas: `Touched` misfires, raycasts need filters by hand | 32 | 28 | 28 | 30 | 41 | 1.2 | 0.5% |
| 48. Animations and sounds are loaded, layered and stopped by hand | 27 | 11 | 32 | 44 | 39 | 4.1 | 2.1% |
| 49. Images, sounds, animations and meshes are numbers in strings | 40 | 32 | 46 | 48 | 33 | 2.7 | 0.1% |
| 50. NPCs: Humanoids are slow and odd at scale; pathfinding is retried by hand | 57 | 47 | 58 | 55 | 57 | 0.3 | 0.2% |
| 51. Teleports fail and are retried by hand; places share code and data by hand | 62 | 51 | 64 | 58 | 62 | 0.4 | 0.1% |
| 52. Servers share state through stores with tight limits, no delivery promise, no types | 58 | 54 | 56 | 60 | 48 | 0.3 | 0.1% |
| 53. Web services through `HttpService`: a request budget, untyped answers, keys by hand | 55 | 65 | 49 | 56 | 31 | 0.0 | 0.0% |
| 54. Tuning a number means editing code and publishing again | 59 | 39 | 59 | 64 | 55 | 1.0 | 0.1% |
| 55. A live server is a black box | 41 | 33 | 50 | 41 | 43 | 0.4 | 0.9% |
| 56. Studio's Play is not a live server | 39 | 42 | 45 | 32 | 36 | 0.4 | 0.3% |
| 57. Everything a client gets can be read and copied | 67 | 66 | 67 | 66 | 66 | — | 0.0% |
| 58. The standard library is thin, so every project writes its own helpers | 35 | 50 | 31 | 26 | 30 | 0.5 | 0.0% |
| 59. Events between parts of a game need a signal library | 28 | 40 | 29 | 18 | 34 | 0.9 | 0.2% |
| 60. State machines are written by hand | 45 | 43 | 42 | 31 | 59 | 0.5 | 0.2% |
| 61. Clocks differ between server and client; timers by hand | 30 | 27 | 36 | 42 | 25 | 1.6 | 0.4% |
| 62. Text for players is put together by hand | 47 | 57 | 47 | 39 | 35 | 0.2 | 0.0% |
| 63. Long work is split across frames by hand, or the script times out | 65 | 58 | 66 | 63 | 61 | 0.0 | 0.1% |
| 64. Running on several cores needs Actors and messages | 51 | 67 | 55 | 22 | 37 | 0.0 | 0.0% |
| 65. A trade changes two saves that can't be written together | 44 | 9 | 24 | 67 | 67 | — | 1.5% |
| 66. Ids, units and amounts are bare numbers and strings | 52 | 49 | 53 | 45 | 44 | 1.1 | 0.0% |
| 67. Roblox changes under a live game, and nothing tests the new Roblox first | 37 | 45 | 39 | 35 | 27 | — | 0.1% |

Places are out of 67. The whole table, with libraries, roblox-ts and precision, is in [ranking.md](ranking.md).

## Where they came from

Five sources, read for what hurts and is not one of the 40:

1. **DevForum.** The most-liked topics of all time and of the past year in Engine Features, Studio Features and Scripting Support, and of the past year in Engine Bugs: 3,395 topics, in [new/devforum.tsv](new/devforum.tsv) (fetched by [new/devforum.sh](new/devforum.sh) through the forum's public JSON, no sign-in).
2. **The projects no pain covered.** The census ([../census.tsv](../census.tsv)) lists the 762 projects that answer one of the 40. The 465 cloned projects it lists under none were read for what they are for, and sorted by hand: 213 answer a new pain. The sort is in [new/projects.tsv](new/projects.tsv); the most were 58 (27 helper libraries), 55 (23 admin consoles, loggers and gizmos), 47 (21 hitbox, zone and projectile libraries), 60 (20 state machines and behaviour trees), 41 and 53 (19 each).
3. **The fixes no pain matched.** fixes.py now writes them to `out/unmatched-fixes.json`. Their messages were read by word and by pair of words, games first.
4. **Luau's RFCs.** Distinct, unique and nominal types (66); `math.lerp`, a stable sort and `table.pretty` (58).
5. **Rivet's own games.** lessons.md and the games' check notes: an anchored HumanoidRootPart never dies (45); the stand-in server has no touches, physics, raycasts, tweens or text filtering (56); Cove's sound id (49); step 7's product made by hand (44); the parallel step can't run through Open Cloud (64).

## Each pain

DevForum topics are named by id and likes; `devforum.roblox.com/t/<id>` opens one.

- **41. Input and screens per device.** 26112 (648) and 178533 (363) ask how to tell a phone from a console; 3193197 (322) asks for more mouse buttons; 4337203 (50) billboards over-scaled on consoles; 4335402 (42) the new input actions miss a button. Exposure: every use of `UserInputService`, `ContextActionService`, device checks, key codes and screen insets. 19 projects in the sort.
- **42. Forking Roblox's character scripts.** 2569127 (552) calls the new CoreGui a downgrade; 239206 (324) asks to force shift lock; 235833 (206) asks how to stop a player moving. Counts the lines of forked PlayerModule, camera, control and Animate scripts, and calls into CoreGui and the control module. One game, Skekdog's Traitor, forks the whole PlayerModule: 5,246 of the 6,429 lines games count.
- **43. Filtering and policies.** 233165 (206): filtering does nothing in Studio; 4114557 (496): age groups. Counts filter and PolicyService calls. Almost none in open code, and one fix.
- **44. Purchases granted exactly once.** 249272 (204) asks to decline a product purchase; 2945804 (77) says granting a game pass safely is impossible. Counts `ProcessReceipt` and its answers. Rivet's `@product(id)` grants a purchase exactly once (language.md, plan step 7).
- **45. Resetting what belongs to one life or round.** lessons.md; fixes about state left over after a respawn or a round. Counts `CharacterAdded`, `Died` and `LoadCharacter` code and respawn settings: what runs when a life starts and ends. Rivet's `until` ties a connection's end to a life (language.md).
- **46. The server can't trust where a player is.** 1770356 (3,240) says developers are not equipped to deal with exploiters; 1772729 (279) asks to step physics by hand to roll back; 35654 (261) asks for `GetNetworkOwner` on the client; 4620373, 4544052, 4874402 report ownership lag. Counts network-owner calls and the code of speed, fly and teleport checks, lag compensation and rollback. Rivet's Server Authority opt-in answers part (PR 44 and 73).
- **47. Hits and areas.** 260923 (323): getting the player from `Touched`; 959899 (277): spherecasts. Exposure: `Touched`, raycasts, shapecasts, overlap queries and their filter lists. 21 projects in the sort.
- **48. Animations and sounds.** 1639315 (441) an AnimationClipProvider error; 192406 (306) `Looped` doesn't replicate; 4590964 (102) animations changed with an update. Exposure: loading, playing, weighting and stopping tracks and sounds.
- **49. Asset ids in strings.** 2556354 (249) and 2652038 (171): the sanitized id; 847125 (592): an image id from a decal id. Counts `rbxassetid://` strings and bare asset numbers.
- **50. NPCs.** 1064441 (279) a floor API for Humanoids; 231741 (159) custom pathfinding; 4248678 (52) PathfindingService is inaccurate; 4411947 (25) NPC AI. Exposure: `MoveTo` and state calls on Humanoids, and pathfinding.
- **51. Teleports and places.** 355691 (319) duplicate reserved servers; 477110 (167) teleports into a loading screen; 4312671 (45) TeleportData missing; 1973704 (485) the server's region; 1886796 (354) a full server's queue. Counts teleport calls, their options and results, and comparisons with place ids.
- **52. State shared between servers.** 13890 (252) a key's place in an OrderedDataStore; 4337492 (56) MessagingService sends an empty table. Counts MessagingService, MemoryStore and OrderedDataStore code.
- **53. Web services.** 489442 (710) asked for secrets before SecretService; 239808 (188) and 20769 (178) ask for WebSockets; 4721029 (46) the HTTP limit changed. Counts HttpService calls, webhook hosts, headers and URLs in files that use HttpService. Mostly tools that call Roblox's own web API.
- **54. Tuning means publishing.** ConfigService went live on 2025-11-06 for values a game reads at run time (platform/sweep/networking-data-services.md). Counts ConfigService calls and tables of tuning numbers in config files.
- **55. A live server is a black box.** 103025 (112) live server editing; 51196 (638) colours in the output; 2446352 (381) server memory tools; 671146 (146) finding memory leaks. Counts debug flags, log and memory calls, admin command registries and logger calls. 23 projects in the sort. Rivet's `rivet errors` and `rivet profile` answer part.
- **56. Studio's Play is not a live server.** 2882697 (101) testing on real devices; 1938709 (151) unit testing is impossible; 3311311 (254) asks for bots that play. Counts `IsStudio` and `IsRunMode` checks. Rivet's stand-in server and `rivet test --roblox` answer part.
- **57. A client can read and copy all it gets.** 3050674 (216) games stolen with saveinstance; 208618 (235) private modules. Kept with a reason, not a number: open-source code is public by choice, so the collection can't measure theft, and once its detector was tightened no fix matched it. The part a language can answer, code that must stay on the server, overlaps pain 14.
- **58. A thin standard library.** 2788787 (337) `Vector3:Slerp`; 3254017 (304) `math.lerp`; Luau's RFCs for a stable sort, `lerp` and `table.pretty`. Counts hand-written deep copies, deep compares, lerps, rounding, splits and table helpers. 27 projects in the sort, the most.
- **59. Signal libraries.** Counts signals made and required, and BindableEvents. 14 projects. Rivet's `Signal[T]` and `on` answer it (language.md).
- **60. State machines by hand.** Counts state fields, state changes, state machine names and enter and exit functions. 20 projects.
- **61. Clocks.** 146352 (411) seconds to hours, minutes and seconds; 422677 (232) `tick()`. Counts `tick`, `os.time`, `os.date`, `DateTime` and timer formatting.
- **62. Text for players.** 1011356 (73) `GetTextSize` with rich text; 4525571 (12) automatic localization broken. Counts rich-text tags built in strings, number abbreviation and localization calls.
- **63. Long work across frames.** 533353 (173) the script timeout. Counts yields every so many steps or after a time budget. Few in open code.
- **64. Actors.** Counts Actors made and messaged, `ConnectParallel`, `SharedTable` and `task.desynchronize`. Frameworks place it at 22; games none.
- **65. Trades across two saves.** Fixes only: duplicated or lost items in trades. Two games, Skekdog's Imperium and Zombie Strike, make all of games' 1.5%.
- **66. Bare ids and units.** Luau's RFCs for distinct, unique and nominal types. Counts conversions done by hand: `math.rad` and `math.deg`, times or over 1,000, ids turned into strings and names into numbers. Its fixes were almost never this pain (1 of 26 read).
- **67. Roblox changes under a live game.** 4862195 (1,348) a physics change broke obby techniques; 4509900 (374) a flag breaks obbies; 4997906 (299) a wedge collision fix; 4571523 (114) coyote time; 4590964 (102) animations changed. Fixes only: fixes that say Roblox changed.

## How they were measured

The same pipeline as the 40 (README.md, "How each number is made"), with these changes:

- **Engines are left out of the new detectors.** Six repositories re-implement Roblox's engine or list its whole API (`_ENGINES` in pains.py). Their lines are Roblox's own side of a pain, and before they were left out they made most of 42's, 45's and 46's samples.
- **A forked script is known by what it defines,** not by its name: a file that defines `BaseCamera`, `ControlModule`, `configureAnimationSet` and the like (the `default_script` mark).
- **Two rounds of reading.** Every new detector's sample was read, the noisy ones were tightened (fix messages about unit tests, Discord bots, StyLua and freeze grenades, for example), everything was counted again, and the new items in the samples were read. 1,503 items were read for the new pains; precision.tsv has 3,442 in all.
- **The 40 moved a little.** The clones are fresh, so 285 more commits, 6 more fixes and 3,074 more lines of tools were counted; games are the same. Their order among themselves moved by a place or two in some kinds, because a pain's score in a kind is the mean of its code place and its fix place, and the new pains shift the two by different amounts. Overall, 2 rises to 10 and 34 drops to 11, and 13 now sits ahead of 5.

## Limits

- **Open code hides production pains.** 43, 44, 46, 51, 52 and 57 hurt live games with money and players, and open-source games are few and small. Their low places say the collection doesn't see them, not that they are rare. DevForum likes are the better gauge: 46's top topic has 3,240.
- **Fix-only pains have no code number.** 57, 65 and 67 are ranked on fixes alone; 65's games share comes from two games.
- **Exposure is not cost,** as for the 40: 41, 47, 48, 50 and 54 count every use, not only the ones that go wrong.
- **One fork can decide a pain in games.** 42's 11.2 lines per 1,000 is mostly one game's forked PlayerModule.
- **The census does not list the new pains yet.** projects.tsv sorts only the 465 projects outside the census. A library the census lists under one of the 40 may answer a new pain too, so research on a new pain reads the census again for it.
- **DevForum's top lists favour old topics.** The yearly lists were fetched beside the all-time ones for that reason.
