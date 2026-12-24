# Luau's pains: what Rivet has to answer

The list every Rivet feature is judged against. Each game should make some of these go away. Luau facts are from the old project's platform notes, which cover Luau 0.750 and Roblox release 750. Add any pain you hit. How much code each pain takes and how many bug fixes it caused, per kind of project, is in [research/pains/ranking.md](https://github.com/abidbmt/rivet-lang/blob/afc07e2e24/research/pains/ranking.md).

**Writing code**

1. A `nil` you didn't expect breaks the game at run time.
2. A typo in a field or variable name reads `nil` with no error, or makes a new global.
3. Types are optional and checked only in Studio, never in the running game. Luau's two type checkers disagree on many programs.
4. No real enums or cases with data. You use strings and tables, and nothing checks that every case is handled.
5. No classes yet, only a prototype behind flags. Objects are metatable boilerplate, and `:` versus `.` is a one-character run-time bug.
6. One table type does everything: list, map and object. `#t` lies when a list has holes.
7. One number type. Luau's 64-bit integer work was removed in November 2026, so whole numbers and money are floats.
8. Errors are plain text. `pcall` loses what went wrong, and a failure is easy to ignore.
9. Hard limits: about 200 locals and 255 registers per function, so big functions stop compiling.
10. Generic code is awkward, such as `f<<T>>()`.

**Server, client and remotes**

11. A client can send a remote anything, and every handler checks it by hand.
12. Remote names are strings, so renaming one breaks the game quietly.
13. Sending less data means packing it into buffers by hand.
14. Server and client code mix, and calling the wrong side fails only at run time.
15. Code shared by server and client is duplicated or split awkwardly.
16. Rate limits, validation and anti-exploit checks are written again in every game.

**Waiting and lifetime**

17. Any call may wait without saying so, such as a data store or `WaitForChild`. After it, the world may have changed: the player left, or the character is gone.
18. Connections, threads and parts leak unless you clean them up by hand, with libraries like Maid, Janitor or Trove.
19. `WaitForChild` can wait forever, and `FindFirstChild` chains need a `nil` check at every step.
20. An error in a spawned thread is easy to lose, and hard to trace.

**Saving data**

21. Data stores need retries, budgets and session locks, often through ProfileStore, and a mistake loses progress.
22. Changing a save's shape breaks old saves unless you migrate them by hand.
23. `Vector3`, `CFrame` and Instances can't be saved without converting them by hand. Release 750 lists `SerializationService:SerializeValue` for game scripts as pending, which may ease this.

**Structure and scale**

24. `require` paths and load order decide how a game starts, by hand. The frameworks that try to fix this, such as Knit and Flamework, are a pain of their own: boilerplate, start order you can't see, types lost between server and client, and every game picking a different one. This is the gap a game-first language fills: the parts frameworks bolt on become part of the language.
25. Circular requires are only in beta.
26. Attributes, Instance names and tags are strings with no types.
27. Changing a big codebase is risky: renaming a field means finding every use by hand.

**Testing and tooling**

28. Testing game logic means opening Studio and playing. Test frameworks are third-party, and standing in for Roblox's services is hard.
29. Multiplayer bugs are hard to reproduce.
30. Tooling is a kit you put together yourself, each piece set up by hand: Rojo, Wally or pesde, Selene, StyLua and luau-lsp.
31. No good official runtime outside Roblox. Lute exists, but it is weak, so running and testing code off Roblox is hard.
32. No official language server. Editor support comes from the community's luau-lsp.
33. No official sync tool that fits. Studio Script Sync only covers scripts and folders, not the rest of a place, so most projects use Rojo.
34. No official package manager. Packages come through Wally or pesde.
35. No official command to build a place file from source, run its tests or check it in CI.

**Speed**

36. Fast code means awkward rewrites: locals cached by hand, one list per field, no closures in hot loops.
37. Native code is opted into script by script, and runs only on servers, Android and Studio.
38. Many small tables mean collector pauses.
39. Slow code is invisible until you profile it.

**Screens**

40. Interface code is long chains of `Instance.new` and property sets, or a library such as React or Fusion. Keeping the screen in step with the game's state is done by hand.

Pains 41 to 67 were found on 14 December, after the first 40, in DevForum's most-liked topics, the projects no pain covered, the fixes no pain matched, Luau's RFCs and our own games. They are ranked with the 40. Where each was found is in `research/pains/new-pains.md` at the same tag.

**Players and devices**

41. Input and screens are fitted to each device by hand: keyboard, gamepad, touch and VR each get their own code, and screens are sized for each.
42. Changing Roblox's camera, controls or character scripts means forking them, and a fork stops getting Roblox's fixes.
43. Text filtering and Roblox's player policies are checked by hand, and filtering does nothing in Studio.
44. A purchase must be granted exactly once, through `ProcessReceipt`, a callback Roblox may call again for the same purchase.

**Characters and the world**

45. What belongs to one life or one round is reset by hand when it ends.
46. The server can't trust where a player is, since each client moves its own character and the parts it owns.
47. Hits and areas: `Touched` misfires, raycasts need filter lists by hand, and hitboxes and zones come from libraries.
48. Animations and sounds are loaded, layered and stopped by hand.
49. Images, sounds, animations and meshes are numbers in strings, such as `"rbxassetid://1234"`.
50. NPCs: Humanoids are slow and odd in numbers, and pathfinding fails and is retried by hand.

**Many servers and places**

51. Teleports fail and are retried by hand, and the places of one game share code and data by hand.
52. Servers share state through `MessagingService` and memory stores, with tight limits, no promise of delivery and no types.
53. Web services are called through `HttpService`: a budget of requests, untyped answers, and keys handled by hand.

**The live game**

54. Tuning a number means editing code and publishing again.
55. A live server is a black box: prints, no view of memory, and admin commands written by hand.
56. Studio's Play is not a live server, so some bugs show only after publishing.
57. Everything a client gets can be read and copied, and nothing checks what ships to it.

**More of writing code**

58. The standard library is thin, so every project writes its own helpers: deep copies, `lerp`, rounding, splitting strings.
59. Events between parts of a game need a signal library.
60. State machines are written by hand, and nothing checks a move from one state to another.
61. Clocks differ between server and client, and timers are synced and formatted by hand.
62. Text for players is put together by hand: rich text, numbers, plurals and translations.

**More of speed**

63. Long work is split across frames by hand, or the game freezes and the script times out.
64. Running on several cores needs Actors, a script for each, and messages between them.

**Trades, ids and Roblox's updates**

65. A trade between two players changes two saves that can't be written together, so a crash between them loses or copies items.
66. Ids, units and amounts are bare numbers and strings, so one passes for another: a user id for a place id, seconds for milliseconds.
67. Roblox changes under a live game, and nothing runs a game's tests on the new Roblox first.

**What the large games' makers struggled with**

Found on 15 December by the large games' studies of their kinds (step 22), each in [research/large-games/](https://github.com/abidbmt/rivet-lang/blob/afc07e2e24/research/large-games/README.md).

68. The server can't see the world as a shooter saw it: Roblox keeps no history to rewind, so hits are judged by hand-tuned distances against where players are now.
69. Code run every frame that forgets the frame's length plays differently at each frame rate.
70. Maps and items made by others run against a game's own code, and a change to it breaks them.
71. A step that must run at a fixed rate is counted by hand: frame events come 30 to 240 times a second, so a physics model keeps its own clock and divides it, and Roblox's fixed step (`BindToSimulation`) is only reached through Luau.
72. A control read from keys is all or nothing, so flying, driving and anything steered ramps it by hand.
73. What each player is sent is picked by hand: a grid of who is near, kept up to date, and each send filtered by it, or every player is sent everything.
74. Only what changed since a player last heard is worth sending, and finding it is written by hand: each player's last copy kept, compared and cleared.
75. A simulation meant to come out the same everywhere, for replays, lockstep and tests, has no help: floats, Roblox's random numbers and a map's order of keys each break it quietly.
