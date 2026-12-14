# The pains, ranked by real code

Written by `rank.py` from `out/code.json`, `out/fixes.json`, `kinds.tsv` and `precision.tsv`. How each number is made is in [README.md](README.md).

| Group | Projects | Lines of code | Counted for code (≥300 lines) | Bug-fix commits | Counted for fixes (≥10 fixes) |
|---|---|---|---|---|---|
| games (Luau) | 21 | 277,524 | 20 | 1,043 | 9 |
| libraries (Luau) | 523 | 1,360,274 | 378 | 4,433 | 112 |
| frameworks (Luau) | 37 | 227,092 | 29 | 1,986 | 17 |
| tools (Luau) | 189 | 1,008,398 | 112 | 3,290 | 56 |
| roblox-ts (games, libraries and frameworks, TypeScript) | 255 | 331,395 | 115 | 2,350 | 38 |

## The order

Overall is the mean of the four kinds' scores. Each kind's column is its own place for the pain, from its code and fixes together. "Code" is lines per 1,000 lines of code, the mean over projects; "fixes" is the share of bug-fix commits, the mean over projects. Both are after precision.

| Overall | Pain | Games | Libraries | Frameworks | Tools | Games: code | Games: fixes | Libraries: code | Libraries: fixes | roblox-ts: code | roblox-ts: fixes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 35. No official build, test or CI command | 2 | 1 | 1 | 1 | 26.8 | 6.8% | 28.1 | 8.4% | 25.5 | 4.8% |
| 2 | 1. Unexpected nil | 3 | 3 | 6 | 3 | 19.2 | 3.4% | 21.1 | 4.7% | 27.9 | 6.7% |
| 3 | 30. Tooling is a kit put together by hand | 7 | 2 | 3 | 5 | 9.3 | 1.8% | 23.3 | 2.6% | 49.8 | 1.1% |
| 4 | 40. Interface code by hand; screen kept in step by hand | 1 | 6 | 14 | 2 | 37.7 | 9.5% | 15.2 | 4.2% | 11.9 | 6.2% |
| 5 | 3. Types optional and unchecked at run time | 10 | 4 | 4 | 8 | 5.1 | 1.7% | 10.4 | 9.8% | 3.2 | 5.3% |
| 6 | 24. require paths and load order by hand; frameworks | 5 | 8 | 7 | 6 | 25.3 | 1.4% | 21.8 | 1.1% | 1.1 | 0.4% |
| 7 | 4. No real enums or cases with data | 6 | 10 | 10 | 7 | 8.4 | 2.3% | 8.7 | 2.1% | 6.3 | 1.1% |
| 8 | 33. No official sync tool that fits | 13 | 7 | 5 | 13 | 22.7 | 0.7% | 20.0 | 1.9% | 19.9 | 1.5% |
| 9 | 8. Errors are plain text; pcall loses what went wrong | 15 | 13 | 9 | 9 | 5.3 | 0.8% | 9.4 | 1.9% | 7.7 | 1.5% |
| 10 | 2. Typo reads nil or makes a global | 20 | 9 | 11 | 11 | — | 0.7% | — | 2.0% | — | 2.0% |
| 11 | 34. No official package manager | 46 | 5 | 2 | 12 | 2.6 | 0.0% | 13.0 | 5.6% | 1.5 | 2.5% |
| 12 | 7. One number type; whole numbers are floats | 14 | 14 | 21 | 15 | 5.3 | 1.2% | 4.5 | 1.1% | 0.8 | 0.2% |
| 13 | 28. Testing means opening Studio; stand-ins are hard | 37 | 12 | 12 | 4 | 1.8 | 0.1% | 4.4 | 4.8% | 2.2 | 6.3% |
| 14 | 19. WaitForChild waits forever; FindFirstChild chains | 4 | 21 | 24 | 17 | 16.7 | 3.8% | 3.7 | 0.6% | 2.0 | 0.4% |
| 15 | 32. No official language server | 21 | 18 | 16 | 10 | 2.5 | 0.4% | 15.6 | 0.3% | 14.6 | 0.2% |
| 16 | 31. No good runtime off Roblox | 17 | 19 | 20 | 16 | 8.2 | 0.6% | 5.0 | 0.6% | — | 0.0% |
| 17 | 18. Connections, threads and parts leak | 19 | 17 | 15 | 18 | 3.1 | 0.6% | 2.7 | 1.0% | 3.3 | 0.9% |
| 18 | 10. Generic code is awkward | 48 | 11 | 8 | 14 | 1.6 | 0.0% | 7.9 | 2.1% | — | 0.2% |
| 19 | 20. An error in a spawned thread is lost | 34 | 23 | 13 | 20 | 4.0 | 0.0% | 2.6 | 0.6% | 1.1 | 0.0% |
| 20 | 41. Input and screens are fitted to each device by hand | 12 | 20 | 37 | 23 | 3.8 | 2.2% | 2.5 | 1.0% | 4.7 | 0.3% |
| 21 | 13. Packing data into buffers by hand | 29 | 16 | 29 | 21 | 1.4 | 0.4% | 2.4 | 1.4% | 1.2 | 0.5% |
| 22 | 5. Objects are metatable boilerplate; : versus . | 22 | 38 | 17 | 19 | 3.2 | 0.3% | 6.2 | 0.0% | — | 0.0% |
| 23 | 21. Data stores need retries, budgets and session locks | 24 | 26 | 25 | 24 | 2.2 | 0.4% | 1.6 | 0.5% | 0.7 | 0.2% |
| 24 | 17. A call waits and the world changes | 23 | 30 | 27 | 29 | 0.9 | 1.1% | 0.4 | 0.7% | 0.2 | 0.5% |
| 25 | 42. Changing Roblox's camera, controls or character scripts means forking them | 8 | 22 | 57 | 38 | 11.2 | 1.3% | 7.7 | 0.4% | 0.0 | 0.3% |
| 26 | 36. Fast code means awkward rewrites | 36 | 27 | 34 | 22 | 0.1 | 1.0% | 1.2 | 0.6% | — | 0.6% |
| 27 | 48. Animations and sounds are loaded, layered and stopped by hand | 11 | 32 | 44 | 39 | 4.1 | 2.1% | 1.2 | 0.3% | 0.7 | 0.4% |
| 28 | 59. Events between parts of a game need a signal library | 40 | 29 | 18 | 34 | 0.9 | 0.2% | 1.1 | 0.5% | 2.0 | 0.2% |
| 29 | 29. Multiplayer bugs are hard to reproduce | 38 | 15 | 28 | 45 | — | 0.2% | — | 0.7% | — | 0.5% |
| 30 | 61. Clocks differ between server and client; timers are synced and formatted by hand | 27 | 36 | 42 | 25 | 1.6 | 0.4% | 0.5 | 0.4% | 1.0 | 0.4% |
| 31 | 26. Attributes, names and tags are untyped strings | 18 | 44 | 49 | 26 | 4.7 | 0.4% | 0.7 | 0.1% | 0.5 | 0.1% |
| 32 | 47. Hits and areas: Touched misfires, raycasts need filters by hand, hitboxes and zones are libraries | 28 | 28 | 30 | 41 | 1.2 | 0.5% | 0.9 | 0.6% | 0.9 | 0.1% |
| 33 | 6. One table type; #t lies with holes | 41 | 25 | 33 | 32 | 2.7 | 0.0% | 3.4 | 0.3% | — | 0.0% |
| 34 | 14. Server and client code mix | 44 | 33 | 23 | 40 | 0.4 | 0.2% | 0.7 | 0.4% | 1.3 | 0.1% |
| 35 | 58. The standard library is thin, so every project writes its own helpers | 50 | 31 | 26 | 30 | 0.5 | 0.0% | 1.0 | 0.4% | 1.1 | 0.2% |
| 36 | 39. Slow code is invisible until profiled | 59 | 35 | 19 | 28 | 0.2 | 0.0% | 1.3 | 0.1% | 0.3 | 0.1% |
| 37 | 67. Roblox changes under a live game, and nothing runs its tests on the new Roblox first | 45 | 39 | 35 | 27 | — | 0.1% | — | 0.1% | — | 0.0% |
| 38 | 27. Renaming in a big codebase is risky | 31 | 34 | 36 | 47 | — | 0.3% | — | 0.2% | — | 0.2% |
| 39 | 56. Studio's Play is not a live server, so some bugs show only after publishing | 42 | 45 | 32 | 36 | 0.4 | 0.3% | 0.2 | 0.3% | 0.4 | 0.1% |
| 40 | 49. Images, sounds, animations and meshes are numbers in strings | 32 | 46 | 48 | 33 | 2.7 | 0.1% | 1.6 | 0.0% | 1.6 | 0.1% |
| 41 | 55. A live server is a black box: prints, no memory view, admin commands by hand | 33 | 50 | 41 | 43 | 0.4 | 0.9% | 0.6 | 0.1% | 0.9 | 0.0% |
| 42 | 45. What belongs to one life or one round is reset by hand when it ends | 30 | 54 | 38 | 46 | 0.7 | 0.7% | 0.2 | 0.1% | 0.1 | 0.0% |
| 43 | 12. Remote names are strings | 25 | 48 | 46 | 54 | 1.3 | 0.7% | 0.3 | 0.1% | 0.2 | 0.0% |
| 44 | 65. A trade between two players changes two saves that can't be written together | 9 | 24 | 67 | 67 | — | 1.5% | — | 0.5% | — | 0.0% |
| 45 | 60. State machines are written by hand, and nothing checks a move between states | 43 | 42 | 31 | 59 | 0.5 | 0.2% | 0.4 | 0.2% | 0.3 | 1.6% |
| 46 | 38. Many small tables mean collector pauses | 52 | 40 | 43 | 42 | 1.4 | 0.0% | 2.9 | 0.0% | 0.2 | 0.0% |
| 47 | 62. Text for players is put together by hand: rich text, numbers, plurals, translations | 57 | 47 | 39 | 35 | 0.2 | 0.0% | 0.4 | 0.2% | 0.1 | 0.0% |
| 48 | 16. Rate limits and anti-exploit checks again in every game | 26 | 51 | 53 | 53 | 0.8 | 0.8% | 0.2 | 0.1% | 0.8 | 0.0% |
| 49 | 9. About 200 locals and 255 registers per function | 16 | 52 | 62 | 58 | — | 0.9% | — | 0.1% | — | 0.0% |
| 50 | 11. Remote handlers check what the client sends by hand | 35 | 41 | 50 | 60 | 2.2 | 0.1% | 1.6 | 0.0% | 0.6 | 0.0% |
| 51 | 64. Running on several cores needs Actors, a script each, and messages between them | 67 | 55 | 22 | 37 | 0.0 | 0.0% | 0.3 | 0.0% | 0.0 | 0.0% |
| 52 | 66. Ids, units and amounts are bare numbers and strings, so one passes for another | 49 | 53 | 45 | 44 | 1.1 | 0.0% | 0.6 | 0.0% | 0.3 | 0.0% |
| 53 | 37. Native code is opted into by hand | 61 | 37 | 47 | 49 | 0.3 | 0.0% | 1.9 | 0.1% | — | 0.0% |
| 54 | 25. Circular requires | 53 | 57 | 40 | 51 | 0.0 | 0.2% | 0.0 | 0.1% | 0.1 | 0.2% |
| 55 | 53. Web services are called through HttpService: a request budget, untyped answers, keys by hand | 65 | 49 | 56 | 31 | 0.0 | 0.0% | 0.3 | 0.1% | 0.2 | 0.0% |
| 56 | 22. Changing a save's shape breaks old saves | 63 | 43 | 51 | 56 | 0.2 | 0.0% | 0.9 | 0.1% | 0.0 | 0.0% |
| 57 | 50. NPCs: Humanoids are slow and odd at scale, and pathfinding fails and is retried by hand | 47 | 58 | 55 | 57 | 0.3 | 0.2% | 0.2 | 0.0% | 0.7 | 0.1% |
| 58 | 52. Servers share state through stores with tight limits, no delivery promise and no types | 54 | 56 | 60 | 48 | 0.3 | 0.1% | 0.2 | 0.0% | 0.4 | 0.3% |
| 59 | 54. Tuning a number means editing code and publishing again | 39 | 59 | 64 | 55 | 1.0 | 0.1% | 0.1 | 0.0% | 0.0 | 0.1% |
| 60 | 23. Vector3, CFrame and Instances can't be saved as they are | 62 | 60 | 54 | 52 | 0.2 | 0.0% | 0.2 | 0.0% | 0.0 | 0.0% |
| 61 | 15. Shared code is duplicated or split | 64 | 63 | 52 | 50 | 0.0 | 0.0% | 0.1 | 0.0% | — | 0.0% |
| 62 | 51. Teleports fail and are retried by hand; places share code and data by hand | 51 | 64 | 58 | 62 | 0.4 | 0.1% | 0.1 | 0.0% | 0.1 | 0.0% |
| 63 | 46. The server can't trust where a player is, since each client moves its own character and the parts it owns | 55 | 61 | 61 | 64 | 0.1 | 0.1% | 0.0 | 0.0% | 0.0 | 0.1% |
| 64 | 44. A purchase must be granted exactly once, through a callback that can be called again | 56 | 62 | 59 | 65 | 0.8 | 0.0% | 0.1 | 0.0% | 0.1 | 0.1% |
| 65 | 63. Long work is split across frames by hand, or the game freezes and the script times out | 58 | 66 | 63 | 61 | 0.0 | 0.1% | 0.0 | 0.0% | 0.0 | 0.0% |
| 66 | 43. Text filtering and Roblox's player policies are checked by hand | 60 | 65 | 65 | 63 | 0.0 | 0.0% | 0.0 | 0.0% | 0.0 | 0.1% |
| 67 | 57. Everything a client gets can be read and copied, and nothing checks what ships to it | 66 | 67 | 66 | 66 | — | 0.0% | — | 0.0% | — | 0.0% |

## Games

21 projects, 277,524 lines of Luau (tests left out), 1,043 bug-fix commits. Code is the mean over the 20 projects with at least 300 lines; fixes over the 9 with at least 10 fixes.

| Place | Pain | Code per 1,000 lines | Projects with any | Lines | Code place | Share of fixes | Fixes | Projects with a fix | Fix place |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 40. Interface code by hand; screen kept in step by hand | 37.7 | 100.0% | 10,975 | 1 | 9.5% | 119 | 7 | 1 |
| 2 | 35. No official build, test or CI command | 26.8 | 35.0% | 1,309 | 2 | 6.8% | 9 | 4 | 2 |
| 3 | 1. Unexpected nil | 19.2 | 100.0% | 5,819 | 5 | 3.4% | 41 | 10 | 4 |
| 4 | 19. WaitForChild waits forever; FindFirstChild chains | 16.7 | 95.0% | 4,714 | 6 | 3.8% | 40 | 9 | 3 |
| 5 | 24. require paths and load order by hand; frameworks | 25.3 | 100.0% | 6,095 | 3 | 1.4% | 9 | 5 | 11 |
| 6 | 4. No real enums or cases with data | 8.4 | 85.0% | 2,525 | 9 | 2.3% | 49 | 4 | 5 |
| 7 | 30. Tooling is a kit put together by hand | 9.3 | 80.0% | 541 | 8 | 1.8% | 6 | 5 | 8 |
| 8 | 42. Changing Roblox's camera, controls or character scripts means forking them | 11.2 | 55.0% | 6,429 | 7 | 1.3% | 20 | 5 | 12 |
| 9 | 65. A trade between two players changes two saves that can't be written together | — | — | — | — | 1.5% | 16 | 2 | 10 |
| 10 | 3. Types optional and unchecked at run time | 5.1 | 95.0% | 1,118 | 13 | 1.7% | 43 | 4 | 9 |
| 11 | 48. Animations and sounds are loaded, layered and stopped by hand | 4.1 | 75.0% | 1,363 | 15 | 2.1% | 36 | 8 | 7 |
| 12 | 41. Input and screens are fitted to each device by hand | 3.8 | 85.0% | 1,307 | 17 | 2.2% | 40 | 4 | 6 |
| 13 | 33. No official sync tool that fits | 22.7 | 90.0% | 1,604 | 4 | 0.7% | 1 | 2 | 21 |
| 14 | 7. One number type; whole numbers are floats | 5.3 | 85.0% | 923 | 12 | 1.2% | 4 | 5 | 13 |
| 15 | 8. Errors are plain text; pcall loses what went wrong | 5.3 | 100.0% | 1,176 | 11 | 0.8% | 9 | 4 | 18 |
| 16 | 9. About 200 locals and 255 registers per function | — | — | — | — | 0.9% | 1 | 1 | 17 |
| 17 | 31. No good runtime off Roblox | 8.2 | 25.0% | 320 | 10 | 0.6% | 1 | 1 | 25 |
| 18 | 26. Attributes, names and tags are untyped strings | 4.7 | 80.0% | 1,496 | 14 | 0.4% | 10 | 7 | 27 |
| 19 | 18. Connections, threads and parts leak | 3.1 | 95.0% | 643 | 19 | 0.6% | 8 | 3 | 24 |
| 20 | 2. Typo reads nil or makes a global | — | — | — | — | 0.7% | 6 | 3 | 23 |
| 21 | 32. No official language server | 2.5 | 45.0% | 106 | 23 | 0.4% | 0 | 1 | 28 |
| 22 | 5. Objects are metatable boilerplate; : versus . | 3.2 | 85.0% | 654 | 18 | 0.3% | 2 | 2 | 34 |
| 23 | 17. A call waits and the world changes | 0.9 | 80.0% | 258 | 36 | 1.1% | 27 | 6 | 14 |
| 24 | 21. Data stores need retries, budgets and session locks | 2.2 | 70.0% | 536 | 24 | 0.4% | 5 | 4 | 29 |
| 25 | 12. Remote names are strings | 1.3 | 75.0% | 274 | 31 | 0.7% | 2 | 3 | 22 |
| 26 | 16. Rate limits and anti-exploit checks again in every game | 0.8 | 70.0% | 187 | 37 | 0.8% | 3 | 4 | 19 |
| 27 | 61. Clocks differ between server and client; timers are synced and formatted by hand | 1.6 | 75.0% | 414 | 27 | 0.4% | 7 | 3 | 31 |
| 28 | 47. Hits and areas: Touched misfires, raycasts need filters by hand, hitboxes and zones are libraries | 1.2 | 80.0% | 325 | 32 | 0.5% | 22 | 3 | 26 |
| 29 | 13. Packing data into buffers by hand | 1.4 | 20.0% | 208 | 29 | 0.4% | 1 | 1 | 30 |
| 30 | 45. What belongs to one life or one round is reset by hand when it ends | 0.7 | 75.0% | 187 | 39 | 0.7% | 22 | 4 | 20 |
| 31 | 27. Renaming in a big codebase is risky | — | — | — | — | 0.3% | 2 | 3 | 32 |
| 32 | 49. Images, sounds, animations and meshes are numbers in strings | 2.7 | 75.0% | 972 | 20 | 0.1% | 3 | 2 | 43 |
| 33 | 55. A live server is a black box: prints, no memory view, admin commands by hand | 0.4 | 50.0% | 78 | 45 | 0.9% | 4 | 4 | 16 |
| 34 | 20. An error in a spawned thread is lost | 4.0 | 95.0% | 923 | 16 | 0.0% | 1 | 1 | 54 |
| 35 | 11. Remote handlers check what the client sends by hand | 2.2 | 75.0% | 328 | 25 | 0.1% | 1 | 4 | 45 |
| 36 | 36. Fast code means awkward rewrites | 0.1 | 30.0% | 43 | 53 | 1.0% | 4 | 3 | 15 |
| 37 | 28. Testing means opening Studio; stand-ins are hard | 1.8 | 65.0% | 268 | 26 | 0.1% | 3 | 3 | 49 |
| 38 | 29. Multiplayer bugs are hard to reproduce | — | — | — | — | 0.2% | 5 | 3 | 39 |
| 39 | 54. Tuning a number means editing code and publishing again | 1.0 | 35.0% | 336 | 34 | 0.1% | 2 | 1 | 41 |
| 40 | 59. Events between parts of a game need a signal library | 0.9 | 65.0% | 365 | 35 | 0.2% | 1 | 2 | 40 |
| 41 | 6. One table type; #t lies with holes | 2.7 | 85.0% | 540 | 21 | 0.0% | 0 | 0 | 56 |
| 42 | 56. Studio's Play is not a live server, so some bugs show only after publishing | 0.4 | 70.0% | 110 | 42 | 0.3% | 2 | 4 | 33 |
| 43 | 60. State machines are written by hand, and nothing checks a move between states | 0.5 | 60.0% | 97 | 40 | 0.2% | 4 | 2 | 38 |
| 44 | 14. Server and client code mix | 0.4 | 50.0% | 167 | 43 | 0.2% | 6 | 2 | 35 |
| 45 | 67. Roblox changes under a live game, and nothing runs its tests on the new Roblox first | — | — | — | — | 0.1% | 4 | 2 | 42 |
| 46 | 34. No official package manager | 2.6 | 25.0% | 56 | 22 | 0.0% | 0 | 0 | 61 |
| 47 | 50. NPCs: Humanoids are slow and odd at scale, and pathfinding fails and is retried by hand | 0.3 | 50.0% | 118 | 46 | 0.2% | 6 | 3 | 36 |
| 48 | 10. Generic code is awkward | 1.6 | 45.0% | 253 | 28 | 0.0% | 0 | 0 | 57 |
| 49 | 66. Ids, units and amounts are bare numbers and strings, so one passes for another | 1.1 | 75.0% | 326 | 33 | 0.0% | 0 | 2 | 55 |
| 50 | 58. The standard library is thin, so every project writes its own helpers | 0.5 | 60.0% | 138 | 41 | 0.0% | 0 | 1 | 50 |
| 51 | 51. Teleports fail and are retried by hand; places share code and data by hand | 0.4 | 35.0% | 185 | 44 | 0.1% | 1 | 4 | 47 |
| 52 | 38. Many small tables mean collector pauses | 1.4 | 70.0% | 200 | 30 | 0.0% | 0 | 1 | 63 |
| 53 | 25. Circular requires | 0.0 | 35.0% | 7 | 57 | 0.2% | 2 | 2 | 37 |
| 54 | 52. Servers share state through stores with tight limits, no delivery promise and no types | 0.3 | 45.0% | 51 | 48 | 0.1% | 1 | 1 | 48 |
| 55 | 46. The server can't trust where a player is, since each client moves its own character and the parts it owns | 0.1 | 50.0% | 29 | 54 | 0.1% | 5 | 1 | 46 |
| 56 | 44. A purchase must be granted exactly once, through a callback that can be called again | 0.8 | 50.0% | 131 | 38 | 0.0% | 0 | 0 | 64 |
| 57 | 62. Text for players is put together by hand: rich text, numbers, plurals, translations | 0.2 | 45.0% | 92 | 50 | 0.0% | 2 | 1 | 51 |
| 58 | 63. Long work is split across frames by hand, or the game freezes and the script times out | 0.0 | 10.0% | 2 | 59 | 0.1% | 2 | 3 | 44 |
| 59 | 39. Slow code is invisible until profiled | 0.2 | 60.0% | 48 | 52 | 0.0% | 0 | 2 | 52 |
| 60 | 43. Text filtering and Roblox's player policies are checked by hand | 0.0 | 20.0% | 30 | 55 | 0.0% | 1 | 1 | 53 |
| 61 | 37. Native code is opted into by hand | 0.3 | 20.0% | 37 | 47 | 0.0% | 0 | 0 | 62 |
| 62 | 23. Vector3, CFrame and Instances can't be saved as they are | 0.2 | 50.0% | 91 | 49 | 0.0% | 0 | 0 | 60 |
| 63 | 22. Changing a save's shape breaks old saves | 0.2 | 40.0% | 61 | 51 | 0.0% | 0 | 1 | 59 |
| 64 | 15. Shared code is duplicated or split | 0.0 | 10.0% | 8 | 58 | 0.0% | 0 | 0 | 58 |
| 65 | 53. Web services are called through HttpService: a request budget, untyped answers, keys by hand | 0.0 | 25.0% | 15 | 56 | 0.0% | 0 | 0 | 65 |
| 66 | 57. Everything a client gets can be read and copied, and nothing checks what ships to it | — | — | — | — | 0.0% | 0 | 0 | 66 |
| 67 | 64. Running on several cores needs Actors, a script each, and messages between them | 0.0 | 0.0% | 0 | 60 | 0.0% | 0 | 0 | 67 |

## Libraries

523 projects, 1,360,274 lines of Luau (tests left out), 4,433 bug-fix commits. Code is the mean over the 378 projects with at least 300 lines; fixes over the 112 with at least 10 fixes.

| Place | Pain | Code per 1,000 lines | Projects with any | Lines | Code place | Share of fixes | Fixes | Projects with a fix | Fix place |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 35. No official build, test or CI command | 28.1 | 45.8% | 19,262 | 1 | 8.4% | 328 | 89 | 2 |
| 2 | 30. Tooling is a kit put together by hand | 23.3 | 84.4% | 12,337 | 2 | 2.6% | 123 | 76 | 7 |
| 3 | 1. Unexpected nil | 21.1 | 98.1% | 27,178 | 4 | 4.7% | 200 | 130 | 5 |
| 4 | 3. Types optional and unchecked at run time | 10.4 | 91.8% | 11,458 | 9 | 9.8% | 424 | 166 | 1 |
| 5 | 34. No official package manager | 13.0 | 68.3% | 7,525 | 8 | 5.6% | 241 | 134 | 3 |
| 6 | 40. Interface code by hand; screen kept in step by hand | 15.2 | 43.7% | 28,894 | 7 | 4.2% | 284 | 63 | 6 |
| 7 | 33. No official sync tool that fits | 20.0 | 75.7% | 12,461 | 5 | 1.9% | 89 | 74 | 11 |
| 8 | 24. require paths and load order by hand; frameworks | 21.8 | 89.4% | 31,309 | 3 | 1.1% | 66 | 80 | 15 |
| 9 | 2. Typo reads nil or makes a global | — | — | — | — | 2.0% | 94 | 96 | 10 |
| 10 | 4. No real enums or cases with data | 8.7 | 78.0% | 15,189 | 11 | 2.1% | 79 | 52 | 8 |
| 11 | 10. Generic code is awkward | 7.9 | 59.5% | 7,125 | 12 | 2.1% | 88 | 58 | 9 |
| 12 | 28. Testing means opening Studio; stand-ins are hard | 4.4 | 25.1% | 12,470 | 17 | 4.8% | 227 | 100 | 4 |
| 13 | 8. Errors are plain text; pcall loses what went wrong | 9.4 | 89.7% | 9,259 | 10 | 1.9% | 76 | 65 | 12 |
| 14 | 7. One number type; whole numbers are floats | 4.5 | 60.3% | 8,041 | 16 | 1.1% | 35 | 44 | 14 |
| 15 | 29. Multiplayer bugs are hard to reproduce | — | — | — | — | 0.7% | 30 | 25 | 19 |
| 16 | 13. Packing data into buffers by hand | 2.4 | 16.4% | 2,896 | 24 | 1.4% | 51 | 29 | 13 |
| 17 | 18. Connections, threads and parts leak | 2.7 | 57.1% | 4,584 | 21 | 1.0% | 40 | 42 | 17 |
| 18 | 32. No official language server | 15.6 | 40.7% | 8,744 | 6 | 0.3% | 14 | 24 | 34 |
| 19 | 31. No good runtime off Roblox | 5.0 | 13.0% | 4,231 | 15 | 0.6% | 22 | 26 | 24 |
| 20 | 41. Input and screens are fitted to each device by hand | 2.5 | 25.4% | 2,778 | 23 | 1.0% | 51 | 24 | 16 |
| 21 | 19. WaitForChild waits forever; FindFirstChild chains | 3.7 | 51.9% | 4,571 | 18 | 0.6% | 36 | 55 | 22 |
| 22 | 42. Changing Roblox's camera, controls or character scripts means forking them | 7.7 | 6.3% | 9,538 | 13 | 0.4% | 18 | 11 | 29 |
| 23 | 20. An error in a spawned thread is lost | 2.6 | 61.6% | 1,928 | 22 | 0.6% | 24 | 21 | 20 |
| 24 | 65. A trade between two players changes two saves that can't be written together | — | — | — | — | 0.5% | 8 | 3 | 26 |
| 25 | 6. One table type; #t lies with holes | 3.4 | 77.0% | 3,205 | 19 | 0.3% | 11 | 9 | 33 |
| 26 | 21. Data stores need retries, budgets and session locks | 1.6 | 13.0% | 1,897 | 27 | 0.5% | 22 | 15 | 25 |
| 27 | 36. Fast code means awkward rewrites | 1.2 | 14.6% | 878 | 31 | 0.6% | 24 | 34 | 21 |
| 28 | 47. Hits and areas: Touched misfires, raycasts need filters by hand, hitboxes and zones are libraries | 0.9 | 17.7% | 590 | 34 | 0.6% | 18 | 14 | 23 |
| 29 | 59. Events between parts of a game need a signal library | 1.1 | 31.7% | 793 | 32 | 0.5% | 22 | 38 | 27 |
| 30 | 17. A call waits and the world changes | 0.4 | 29.9% | 363 | 42 | 0.7% | 34 | 38 | 18 |
| 31 | 58. The standard library is thin, so every project writes its own helpers | 1.0 | 47.9% | 1,332 | 33 | 0.4% | 11 | 17 | 30 |
| 32 | 48. Animations and sounds are loaded, layered and stopped by hand | 1.2 | 9.0% | 913 | 30 | 0.3% | 12 | 14 | 35 |
| 33 | 14. Server and client code mix | 0.7 | 29.9% | 511 | 37 | 0.4% | 19 | 17 | 28 |
| 34 | 27. Renaming in a big codebase is risky | — | — | — | — | 0.2% | 8 | 52 | 36 |
| 35 | 39. Slow code is invisible until profiled | 1.3 | 32.0% | 1,342 | 29 | 0.1% | 5 | 12 | 43 |
| 36 | 61. Clocks differ between server and client; timers are synced and formatted by hand | 0.5 | 32.3% | 440 | 40 | 0.4% | 15 | 23 | 31 |
| 37 | 37. Native code is opted into by hand | 1.9 | 30.7% | 2,326 | 25 | 0.1% | 3 | 11 | 48 |
| 38 | 5. Objects are metatable boilerplate; : versus . | 6.2 | 79.6% | 4,874 | 14 | 0.0% | 2 | 3 | 61 |
| 39 | 67. Roblox changes under a live game, and nothing runs its tests on the new Roblox first | — | — | — | — | 0.1% | 3 | 4 | 41 |
| 40 | 38. Many small tables mean collector pauses | 2.9 | 63.5% | 3,108 | 20 | 0.0% | 1 | 36 | 60 |
| 41 | 11. Remote handlers check what the client sends by hand | 1.6 | 17.5% | 970 | 28 | 0.0% | 2 | 10 | 52 |
| 42 | 60. State machines are written by hand, and nothing checks a move between states | 0.4 | 8.2% | 194 | 41 | 0.2% | 8 | 10 | 38 |
| 43 | 22. Changing a save's shape breaks old saves | 0.9 | 9.5% | 836 | 35 | 0.1% | 4 | 8 | 45 |
| 44 | 26. Attributes, names and tags are untyped strings | 0.7 | 20.4% | 679 | 36 | 0.1% | 5 | 26 | 44 |
| 45 | 56. Studio's Play is not a live server, so some bugs show only after publishing | 0.2 | 18.0% | 243 | 47 | 0.3% | 10 | 18 | 32 |
| 46 | 49. Images, sounds, animations and meshes are numbers in strings | 1.6 | 13.8% | 1,666 | 26 | 0.0% | 2 | 4 | 56 |
| 47 | 62. Text for players is put together by hand: rich text, numbers, plurals, translations | 0.4 | 14.3% | 422 | 43 | 0.2% | 10 | 11 | 37 |
| 48 | 12. Remote names are strings | 0.3 | 18.3% | 190 | 44 | 0.1% | 5 | 6 | 40 |
| 49 | 53. Web services are called through HttpService: a request budget, untyped answers, keys by hand | 0.3 | 7.7% | 91 | 45 | 0.1% | 4 | 5 | 39 |
| 50 | 55. A live server is a black box: prints, no memory view, admin commands by hand | 0.6 | 16.1% | 392 | 39 | 0.1% | 6 | 14 | 49 |
| 51 | 16. Rate limits and anti-exploit checks again in every game | 0.2 | 10.1% | 182 | 49 | 0.1% | 6 | 12 | 42 |
| 52 | 9. About 200 locals and 255 registers per function | — | — | — | — | 0.1% | 1 | 1 | 50 |
| 53 | 66. Ids, units and amounts are bare numbers and strings, so one passes for another | 0.6 | 33.1% | 697 | 38 | 0.0% | 1 | 13 | 59 |
| 54 | 45. What belongs to one life or one round is reset by hand when it ends | 0.2 | 8.7% | 121 | 52 | 0.1% | 8 | 8 | 47 |
| 55 | 64. Running on several cores needs Actors, a script each, and messages between them | 0.3 | 7.1% | 1,014 | 46 | 0.0% | 3 | 5 | 54 |
| 56 | 52. Servers share state through stores with tight limits, no delivery promise and no types | 0.2 | 5.8% | 228 | 50 | 0.0% | 5 | 5 | 53 |
| 57 | 25. Circular requires | 0.0 | 9.8% | 90 | 57 | 0.1% | 3 | 6 | 46 |
| 58 | 50. NPCs: Humanoids are slow and odd at scale, and pathfinding fails and is retried by hand | 0.2 | 10.6% | 176 | 48 | 0.0% | 2 | 1 | 57 |
| 59 | 54. Tuning a number means editing code and publishing again | 0.1 | 6.6% | 161 | 53 | 0.0% | 2 | 6 | 55 |
| 60 | 23. Vector3, CFrame and Instances can't be saved as they are | 0.2 | 21.4% | 190 | 51 | 0.0% | 2 | 5 | 58 |
| 61 | 46. The server can't trust where a player is, since each client moves its own character and the parts it owns | 0.0 | 2.4% | 26 | 60 | 0.0% | 6 | 2 | 51 |
| 62 | 44. A purchase must be granted exactly once, through a callback that can be called again | 0.1 | 3.2% | 131 | 54 | 0.0% | 1 | 1 | 64 |
| 63 | 15. Shared code is duplicated or split | 0.1 | 1.3% | 53 | 56 | 0.0% | 0 | 0 | 62 |
| 64 | 51. Teleports fail and are retried by hand; places share code and data by hand | 0.1 | 4.0% | 71 | 55 | 0.0% | 0 | 1 | 65 |
| 65 | 43. Text filtering and Roblox's player policies are checked by hand | 0.0 | 1.9% | 27 | 59 | 0.0% | 0 | 0 | 63 |
| 66 | 63. Long work is split across frames by hand, or the game freezes and the script times out | 0.0 | 1.6% | 46 | 58 | 0.0% | 1 | 1 | 67 |
| 67 | 57. Everything a client gets can be read and copied, and nothing checks what ships to it | — | — | — | — | 0.0% | 0 | 0 | 66 |

## Frameworks

37 projects, 227,092 lines of Luau (tests left out), 1,986 bug-fix commits. Code is the mean over the 29 projects with at least 300 lines; fixes over the 17 with at least 10 fixes.

| Place | Pain | Code per 1,000 lines | Projects with any | Lines | Code place | Share of fixes | Fixes | Projects with a fix | Fix place |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 35. No official build, test or CI command | 67.8 | 72.4% | 4,215 | 2 | 8.6% | 113 | 16 | 2 |
| 2 | 34. No official package manager | 21.6 | 82.8% | 861 | 5 | 6.9% | 100 | 14 | 3 |
| 3 | 30. Tooling is a kit put together by hand | 21.8 | 96.6% | 925 | 4 | 3.5% | 66 | 12 | 5 |
| 4 | 3. Types optional and unchecked at run time | 15.5 | 100.0% | 5,078 | 9 | 9.1% | 192 | 20 | 1 |
| 5 | 33. No official sync tool that fits | 28.0 | 75.9% | 10,923 | 3 | 2.7% | 39 | 14 | 8 |
| 6 | 1. Unexpected nil | 20.6 | 100.0% | 5,468 | 6 | 3.4% | 66 | 12 | 6 |
| 7 | 24. require paths and load order by hand; frameworks | 20.4 | 82.8% | 7,325 | 7 | 2.9% | 42 | 17 | 7 |
| 8 | 10. Generic code is awkward | 17.6 | 69.0% | 1,682 | 8 | 2.3% | 24 | 10 | 10 |
| 9 | 8. Errors are plain text; pcall loses what went wrong | 8.7 | 96.6% | 1,994 | 10 | 2.4% | 40 | 13 | 9 |
| 10 | 4. No real enums or cases with data | 6.1 | 75.9% | 1,790 | 12 | 2.0% | 21 | 6 | 11 |
| 11 | 2. Typo reads nil or makes a global | — | — | — | — | 1.2% | 32 | 10 | 14 |
| 12 | 28. Testing means opening Studio; stand-ins are hard | 1.9 | 37.9% | 3,387 | 22 | 3.5% | 78 | 14 | 4 |
| 13 | 20. An error in a spawned thread is lost | 4.4 | 79.3% | 428 | 15 | 1.7% | 13 | 8 | 12 |
| 14 | 40. Interface code by hand; screen kept in step by hand | 4.4 | 27.6% | 2,343 | 16 | 1.3% | 35 | 6 | 13 |
| 15 | 18. Connections, threads and parts leak | 3.7 | 58.6% | 3,052 | 17 | 1.1% | 45 | 8 | 15 |
| 16 | 32. No official language server | 128.7 | 51.7% | 4,619 | 1 | 0.1% | 7 | 6 | 39 |
| 17 | 5. Objects are metatable boilerplate; : versus . | 8.5 | 86.2% | 2,829 | 11 | 0.5% | 5 | 2 | 28 |
| 18 | 59. Events between parts of a game need a signal library | 1.7 | 55.2% | 320 | 23 | 1.0% | 11 | 12 | 16 |
| 19 | 39. Slow code is invisible until profiled | 2.6 | 62.1% | 278 | 19 | 0.6% | 3 | 5 | 21 |
| 20 | 31. No good runtime off Roblox | 5.2 | 24.1% | 428 | 13 | 0.3% | 5 | 4 | 31 |
| 21 | 7. One number type; whole numbers are floats | 2.2 | 58.6% | 418 | 21 | 0.5% | 11 | 6 | 25 |
| 22 | 64. Running on several cores needs Actors, a script each, and messages between them | 0.9 | 10.3% | 24 | 29 | 0.8% | 5 | 2 | 17 |
| 23 | 14. Server and client code mix | 1.6 | 65.5% | 156 | 24 | 0.5% | 9 | 6 | 24 |
| 24 | 19. WaitForChild waits forever; FindFirstChild chains | 1.5 | 58.6% | 438 | 25 | 0.5% | 14 | 6 | 23 |
| 25 | 21. Data stores need retries, budgets and session locks | 0.5 | 10.3% | 104 | 31 | 0.7% | 20 | 5 | 20 |
| 26 | 58. The standard library is thin, so every project writes its own helpers | 1.3 | 62.1% | 106 | 26 | 0.5% | 6 | 4 | 26 |
| 27 | 17. A call waits and the world changes | 0.2 | 27.6% | 58 | 38 | 0.7% | 13 | 6 | 19 |
| 28 | 29. Multiplayer bugs are hard to reproduce | — | — | — | — | 0.3% | 10 | 3 | 32 |
| 29 | 13. Packing data into buffers by hand | 2.5 | 17.2% | 335 | 20 | 0.1% | 0 | 1 | 42 |
| 30 | 47. Hits and areas: Touched misfires, raycasts need filters by hand, hitboxes and zones are libraries | 0.3 | 27.6% | 68 | 37 | 0.3% | 7 | 2 | 30 |
| 31 | 60. State machines are written by hand, and nothing checks a move between states | 0.1 | 10.3% | 12 | 48 | 0.8% | 7 | 3 | 18 |
| 32 | 56. Studio's Play is not a live server, so some bugs show only after publishing | 0.2 | 31.0% | 53 | 41 | 0.5% | 5 | 4 | 27 |
| 33 | 6. One table type; #t lies with holes | 5.0 | 86.2% | 685 | 14 | 0.0% | 0 | 0 | 58 |
| 34 | 36. Fast code means awkward rewrites | 0.2 | 20.7% | 41 | 40 | 0.4% | 10 | 4 | 29 |
| 35 | 67. Roblox changes under a live game, and nothing runs its tests on the new Roblox first | — | — | — | — | 0.2% | 3 | 4 | 37 |
| 36 | 27. Renaming in a big codebase is risky | — | — | — | — | 0.2% | 3 | 8 | 38 |
| 37 | 41. Input and screens are fitted to each device by hand | 0.6 | 24.1% | 772 | 30 | 0.1% | 12 | 2 | 45 |
| 38 | 45. What belongs to one life or one round is reset by hand when it ends | 0.4 | 17.2% | 38 | 32 | 0.1% | 2 | 3 | 43 |
| 39 | 62. Text for players is put together by hand: rich text, numbers, plurals, translations | 0.2 | 27.6% | 79 | 42 | 0.3% | 8 | 4 | 34 |
| 40 | 25. Circular requires | 0.0 | 13.8% | 9 | 53 | 0.5% | 4 | 3 | 22 |
| 41 | 55. A live server is a black box: prints, no memory view, admin commands by hand | 0.2 | 24.1% | 44 | 44 | 0.3% | 9 | 4 | 33 |
| 42 | 61. Clocks differ between server and client; timers are synced and formatted by hand | 0.2 | 31.0% | 87 | 43 | 0.2% | 6 | 3 | 35 |
| 43 | 38. Many small tables mean collector pauses | 2.8 | 69.0% | 437 | 18 | 0.0% | 0 | 5 | 63 |
| 44 | 48. Animations and sounds are loaded, layered and stopped by hand | 0.3 | 20.7% | 174 | 36 | 0.1% | 15 | 2 | 44 |
| 45 | 66. Ids, units and amounts are bare numbers and strings, so one passes for another | 1.0 | 37.9% | 130 | 28 | 0.0% | 0 | 1 | 57 |
| 46 | 12. Remote names are strings | 0.3 | 34.5% | 40 | 34 | 0.0% | 1 | 1 | 53 |
| 47 | 37. Native code is opted into by hand | 1.3 | 48.3% | 129 | 27 | 0.0% | 0 | 0 | 62 |
| 48 | 49. Images, sounds, animations and meshes are numbers in strings | 0.2 | 17.2% | 213 | 39 | 0.0% | 3 | 3 | 49 |
| 49 | 26. Attributes, names and tags are untyped strings | 0.1 | 17.2% | 74 | 47 | 0.1% | 2 | 5 | 41 |
| 50 | 11. Remote handlers check what the client sends by hand | 0.4 | 27.6% | 83 | 33 | 0.0% | 0 | 0 | 60 |
| 51 | 22. Changing a save's shape breaks old saves | 0.1 | 10.3% | 9 | 46 | 0.1% | 1 | 2 | 46 |
| 52 | 15. Shared code is duplicated or split | 0.3 | 6.9% | 21 | 35 | 0.0% | 0 | 1 | 61 |
| 53 | 16. Rate limits and anti-exploit checks again in every game | 0.2 | 20.7% | 105 | 45 | 0.0% | 2 | 2 | 50 |
| 54 | 23. Vector3, CFrame and Instances can't be saved as they are | 0.1 | 20.7% | 20 | 49 | 0.0% | 2 | 2 | 48 |
| 55 | 50. NPCs: Humanoids are slow and odd at scale, and pathfinding fails and is retried by hand | 0.1 | 6.9% | 19 | 50 | 0.0% | 8 | 1 | 47 |
| 56 | 53. Web services are called through HttpService: a request budget, untyped answers, keys by hand | 0.0 | 3.4% | 2 | 60 | 0.2% | 3 | 3 | 36 |
| 57 | 42. Changing Roblox's camera, controls or character scripts means forking them | 0.0 | 6.9% | 20 | 58 | 0.1% | 12 | 2 | 40 |
| 58 | 51. Teleports fail and are retried by hand; places share code and data by hand | 0.0 | 6.9% | 64 | 51 | 0.0% | 1 | 1 | 54 |
| 59 | 44. A purchase must be granted exactly once, through a callback that can be called again | 0.0 | 3.4% | 46 | 56 | 0.0% | 3 | 1 | 51 |
| 60 | 52. Servers share state through stores with tight limits, no delivery promise and no types | 0.0 | 6.9% | 23 | 54 | 0.0% | 1 | 1 | 55 |
| 61 | 46. The server can't trust where a player is, since each client moves its own character and the parts it owns | 0.0 | 6.9% | 6 | 57 | 0.0% | 2 | 1 | 52 |
| 62 | 9. About 200 locals and 255 registers per function | — | — | — | — | 0.0% | 0 | 0 | 59 |
| 63 | 63. Long work is split across frames by hand, or the game freezes and the script times out | 0.0 | 3.4% | 9 | 59 | 0.0% | 0 | 1 | 56 |
| 64 | 54. Tuning a number means editing code and publishing again | 0.0 | 6.9% | 1 | 52 | 0.0% | 0 | 0 | 65 |
| 65 | 43. Text filtering and Roblox's player policies are checked by hand | 0.0 | 6.9% | 18 | 55 | 0.0% | 0 | 1 | 64 |
| 66 | 57. Everything a client gets can be read and copied, and nothing checks what ships to it | — | — | — | — | 0.0% | 0 | 0 | 66 |
| 67 | 65. A trade between two players changes two saves that can't be written together | — | — | — | — | 0.0% | 0 | 0 | 67 |

## Tools

189 projects, 1,008,398 lines of Luau (tests left out), 3,290 bug-fix commits. Code is the mean over the 112 projects with at least 300 lines; fixes over the 56 with at least 10 fixes.

| Place | Pain | Code per 1,000 lines | Projects with any | Lines | Code place | Share of fixes | Fixes | Projects with a fix | Fix place |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 35. No official build, test or CI command | 85.4 | 70.5% | 36,025 | 1 | 8.7% | 286 | 68 | 1 |
| 2 | 40. Interface code by hand; screen kept in step by hand | 28.2 | 48.2% | 25,152 | 3 | 5.7% | 148 | 38 | 3 |
| 3 | 1. Unexpected nil | 18.5 | 98.2% | 17,829 | 5 | 2.8% | 99 | 49 | 5 |
| 4 | 28. Testing means opening Studio; stand-ins are hard | 9.2 | 27.7% | 8,337 | 9 | 7.0% | 238 | 52 | 2 |
| 5 | 30. Tooling is a kit put together by hand | 15.2 | 79.5% | 3,587 | 6 | 2.2% | 101 | 48 | 6 |
| 6 | 24. require paths and load order by hand; frameworks | 21.3 | 94.6% | 15,053 | 4 | 1.3% | 47 | 35 | 10 |
| 7 | 4. No real enums or cases with data | 13.4 | 93.8% | 15,030 | 7 | 2.0% | 86 | 33 | 7 |
| 8 | 3. Types optional and unchecked at run time | 7.9 | 94.6% | 7,007 | 10 | 4.6% | 208 | 57 | 4 |
| 9 | 8. Errors are plain text; pcall loses what went wrong | 11.9 | 98.2% | 9,186 | 8 | 1.7% | 64 | 39 | 9 |
| 10 | 32. No official language server | 70.2 | 33.9% | 15,039 | 2 | 0.6% | 29 | 22 | 16 |
| 11 | 2. Typo reads nil or makes a global | — | — | — | — | 1.1% | 32 | 32 | 11 |
| 12 | 34. No official package manager | 4.1 | 33.9% | 1,797 | 13 | 1.8% | 88 | 37 | 8 |
| 13 | 33. No official sync tool that fits | 7.8 | 44.6% | 4,646 | 11 | 0.6% | 21 | 20 | 15 |
| 14 | 10. Generic code is awkward | 3.9 | 54.5% | 1,995 | 14 | 0.6% | 27 | 20 | 14 |
| 15 | 7. One number type; whole numbers are floats | 2.6 | 77.7% | 2,842 | 17 | 0.8% | 21 | 20 | 12 |
| 16 | 31. No good runtime off Roblox | 5.9 | 17.9% | 2,080 | 12 | 0.5% | 39 | 14 | 20 |
| 17 | 19. WaitForChild waits forever; FindFirstChild chains | 2.4 | 50.9% | 2,000 | 18 | 0.5% | 11 | 15 | 19 |
| 18 | 18. Connections, threads and parts leak | 2.3 | 55.4% | 1,609 | 19 | 0.5% | 21 | 21 | 18 |
| 19 | 5. Objects are metatable boilerplate; : versus . | 3.6 | 70.5% | 3,478 | 15 | 0.3% | 8 | 9 | 26 |
| 20 | 20. An error in a spawned thread is lost | 2.1 | 67.9% | 1,894 | 20 | 0.4% | 10 | 14 | 21 |
| 21 | 13. Packing data into buffers by hand | 0.8 | 24.1% | 1,366 | 24 | 0.6% | 19 | 15 | 17 |
| 22 | 36. Fast code means awkward rewrites | 0.5 | 17.9% | 947 | 30 | 0.7% | 18 | 20 | 13 |
| 23 | 41. Input and screens are fitted to each device by hand | 1.1 | 29.5% | 632 | 22 | 0.3% | 6 | 7 | 25 |
| 24 | 21. Data stores need retries, budgets and session locks | 0.8 | 13.4% | 267 | 25 | 0.3% | 7 | 5 | 27 |
| 25 | 61. Clocks differ between server and client; timers are synced and formatted by hand | 0.6 | 42.0% | 267 | 28 | 0.3% | 11 | 15 | 24 |
| 26 | 26. Attributes, names and tags are untyped strings | 1.5 | 35.7% | 1,075 | 21 | 0.2% | 4 | 16 | 34 |
| 27 | 67. Roblox changes under a live game, and nothing runs its tests on the new Roblox first | — | — | — | — | 0.3% | 9 | 5 | 29 |
| 28 | 39. Slow code is invisible until profiled | 0.6 | 40.2% | 367 | 29 | 0.2% | 5 | 9 | 33 |
| 29 | 17. A call waits and the world changes | 0.3 | 33.0% | 365 | 39 | 0.4% | 14 | 18 | 23 |
| 30 | 58. The standard library is thin, so every project writes its own helpers | 0.7 | 50.9% | 983 | 26 | 0.1% | 3 | 4 | 42 |
| 31 | 53. Web services are called through HttpService: a request budget, untyped answers, keys by hand | 0.3 | 17.9% | 118 | 40 | 0.2% | 5 | 5 | 31 |
| 32 | 6. One table type; #t lies with holes | 3.5 | 79.5% | 2,734 | 16 | 0.0% | 0 | 0 | 58 |
| 33 | 49. Images, sounds, animations and meshes are numbers in strings | 0.6 | 35.7% | 311 | 27 | 0.1% | 3 | 5 | 48 |
| 34 | 59. Events between parts of a game need a signal library | 0.3 | 27.7% | 215 | 36 | 0.1% | 7 | 13 | 38 |
| 35 | 62. Text for players is put together by hand: rich text, numbers, plurals, translations | 0.3 | 33.9% | 219 | 38 | 0.1% | 3 | 9 | 36 |
| 36 | 56. Studio's Play is not a live server, so some bugs show only after publishing | 0.1 | 18.8% | 45 | 51 | 0.4% | 9 | 12 | 22 |
| 37 | 64. Running on several cores needs Actors, a script each, and messages between them | 0.3 | 5.4% | 30 | 35 | 0.1% | 3 | 5 | 41 |
| 38 | 42. Changing Roblox's camera, controls or character scripts means forking them | 0.1 | 8.0% | 24 | 46 | 0.2% | 6 | 8 | 30 |
| 39 | 48. Animations and sounds are loaded, layered and stopped by hand | 0.3 | 17.9% | 166 | 33 | 0.1% | 1 | 2 | 47 |
| 40 | 14. Server and client code mix | 0.2 | 21.4% | 276 | 43 | 0.1% | 3 | 6 | 37 |
| 41 | 47. Hits and areas: Touched misfires, raycasts need filters by hand, hitboxes and zones are libraries | 0.2 | 15.2% | 90 | 45 | 0.1% | 4 | 5 | 35 |
| 42 | 38. Many small tables mean collector pauses | 0.9 | 51.8% | 1,332 | 23 | 0.0% | 0 | 12 | 60 |
| 43 | 55. A live server is a black box: prints, no memory view, admin commands by hand | 0.2 | 27.7% | 386 | 42 | 0.1% | 5 | 7 | 39 |
| 44 | 66. Ids, units and amounts are bare numbers and strings, so one passes for another | 0.5 | 46.4% | 272 | 31 | 0.0% | 0 | 8 | 53 |
| 45 | 29. Multiplayer bugs are hard to reproduce | — | — | — | — | 0.1% | 3 | 4 | 44 |
| 46 | 45. What belongs to one life or one round is reset by hand when it ends | 0.1 | 9.8% | 22 | 55 | 0.3% | 4 | 3 | 28 |
| 47 | 27. Renaming in a big codebase is risky | — | — | — | — | 0.1% | 3 | 18 | 45 |
| 48 | 52. Servers share state through stores with tight limits, no delivery promise and no types | 0.1 | 5.4% | 34 | 47 | 0.1% | 3 | 2 | 40 |
| 49 | 37. Native code is opted into by hand | 0.3 | 25.9% | 138 | 37 | 0.0% | 1 | 2 | 52 |
| 50 | 15. Shared code is duplicated or split | 0.4 | 0.9% | 19 | 32 | 0.0% | 0 | 1 | 59 |
| 51 | 25. Circular requires | 0.0 | 13.4% | 49 | 57 | 0.2% | 5 | 8 | 32 |
| 52 | 23. Vector3, CFrame and Instances can't be saved as they are | 0.2 | 29.5% | 292 | 41 | 0.0% | 0 | 1 | 50 |
| 53 | 16. Rate limits and anti-exploit checks again in every game | 0.1 | 18.8% | 151 | 49 | 0.1% | 3 | 6 | 43 |
| 54 | 12. Remote names are strings | 0.1 | 15.2% | 212 | 48 | 0.0% | 1 | 2 | 49 |
| 55 | 54. Tuning a number means editing code and publishing again | 0.3 | 12.5% | 55 | 34 | 0.0% | 0 | 0 | 65 |
| 56 | 22. Changing a save's shape breaks old saves | 0.2 | 16.1% | 130 | 44 | 0.0% | 0 | 1 | 57 |
| 57 | 50. NPCs: Humanoids are slow and odd at scale, and pathfinding fails and is retried by hand | 0.1 | 6.2% | 32 | 54 | 0.1% | 2 | 3 | 46 |
| 58 | 9. About 200 locals and 255 registers per function | — | — | — | — | 0.0% | 1 | 1 | 54 |
| 59 | 60. State machines are written by hand, and nothing checks a move between states | 0.1 | 17.0% | 47 | 52 | 0.0% | 1 | 3 | 51 |
| 60 | 11. Remote handlers check what the client sends by hand | 0.1 | 12.5% | 106 | 50 | 0.0% | 0 | 4 | 56 |
| 61 | 63. Long work is split across frames by hand, or the game freezes and the script times out | 0.1 | 8.0% | 32 | 53 | 0.0% | 0 | 1 | 55 |
| 62 | 51. Teleports fail and are retried by hand; places share code and data by hand | 0.1 | 8.9% | 41 | 56 | 0.0% | 0 | 1 | 64 |
| 63 | 43. Text filtering and Roblox's player policies are checked by hand | 0.0 | 1.8% | 2 | 59 | 0.0% | 0 | 0 | 61 |
| 64 | 46. The server can't trust where a player is, since each client moves its own character and the parts it owns | 0.0 | 1.8% | 5 | 58 | 0.0% | 0 | 0 | 63 |
| 65 | 44. A purchase must be granted exactly once, through a callback that can be called again | 0.0 | 0.9% | 2 | 60 | 0.0% | 0 | 0 | 62 |
| 66 | 57. Everything a client gets can be read and copied, and nothing checks what ships to it | — | — | — | — | 0.0% | 0 | 0 | 66 |
| 67 | 65. A trade between two players changes two saves that can't be written together | — | — | — | — | 0.0% | 0 | 0 | 67 |

## roblox-ts projects

255 projects, 331,395 lines of TypeScript (tests left out), 2,350 bug-fix commits. Code is the mean over the 115 projects with at least 300 lines; fixes over the 38 with at least 10 fixes.

| Place | Pain | Code per 1,000 lines | Projects with any | Lines | Code place | Share of fixes | Fixes | Projects with a fix | Fix place |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1. Unexpected nil | 27.9 | 98.3% | 8,316 | 2 | 6.7% | 132 | 71 | 1 |
| 2 | 35. No official build, test or CI command | 25.5 | 33.9% | 7,012 | 3 | 4.8% | 104 | 40 | 5 |
| 3 | 40. Interface code by hand; screen kept in step by hand | 11.9 | 33.0% | 5,679 | 6 | 6.2% | 129 | 31 | 3 |
| 4 | 30. Tooling is a kit put together by hand | 49.8 | 88.7% | 10,188 | 1 | 1.1% | 30 | 25 | 11 |
| 5 | 2. Typo reads nil or makes a global | — | — | — | — | 2.0% | 34 | 36 | 7 |
| 6 | 33. No official sync tool that fits | 19.9 | 58.3% | 4,573 | 4 | 1.5% | 24 | 19 | 10 |
| 7 | 28. Testing means opening Studio; stand-ins are hard | 2.2 | 18.3% | 1,364 | 12 | 6.3% | 218 | 38 | 2 |
| 8 | 8. Errors are plain text; pcall loses what went wrong | 7.7 | 80.0% | 2,022 | 7 | 1.5% | 22 | 23 | 9 |
| 9 | 3. Types optional and unchecked at run time | 3.2 | 77.4% | 699 | 11 | 5.3% | 249 | 51 | 4 |
| 10 | 4. No real enums or cases with data | 6.3 | 58.3% | 3,098 | 8 | 1.1% | 22 | 18 | 12 |
| 11 | 18. Connections, threads and parts leak | 3.3 | 51.3% | 679 | 10 | 0.9% | 18 | 21 | 13 |
| 12 | 34. No official package manager | 1.5 | 10.4% | 257 | 16 | 2.5% | 65 | 31 | 6 |
| 13 | 36. Fast code means awkward rewrites | — | — | — | — | 0.6% | 7 | 11 | 14 |
| 14 | 29. Multiplayer bugs are hard to reproduce | — | — | — | — | 0.5% | 8 | 6 | 15 |
| 15 | 32. No official language server | 14.6 | 75.7% | 2,737 | 5 | 0.2% | 6 | 9 | 29 |
| 16 | 41. Input and screens are fitted to each device by hand | 4.7 | 21.7% | 1,047 | 9 | 0.3% | 8 | 9 | 24 |
| 17 | 19. WaitForChild waits forever; FindFirstChild chains | 2.0 | 41.7% | 418 | 14 | 0.4% | 8 | 13 | 21 |
| 18 | 13. Packing data into buffers by hand | 1.2 | 3.5% | 132 | 18 | 0.5% | 6 | 4 | 17 |
| 19 | 24. require paths and load order by hand; frameworks | 1.1 | 10.4% | 146 | 20 | 0.4% | 9 | 10 | 20 |
| 20 | 59. Events between parts of a game need a signal library | 2.0 | 32.2% | 296 | 13 | 0.2% | 6 | 11 | 30 |
| 21 | 61. Clocks differ between server and client; timers are synced and formatted by hand | 1.0 | 37.4% | 186 | 22 | 0.4% | 5 | 7 | 19 |
| 22 | 10. Generic code is awkward | — | — | — | — | 0.2% | 5 | 9 | 25 |
| 23 | 60. State machines are written by hand, and nothing checks a move between states | 0.3 | 7.8% | 155 | 34 | 1.6% | 58 | 10 | 8 |
| 24 | 48. Animations and sounds are loaded, layered and stopped by hand | 0.7 | 7.8% | 169 | 29 | 0.4% | 8 | 9 | 18 |
| 25 | 58. The standard library is thin, so every project writes its own helpers | 1.1 | 23.5% | 269 | 19 | 0.2% | 10 | 6 | 31 |
| 26 | 7. One number type; whole numbers are floats | 0.8 | 34.8% | 404 | 25 | 0.2% | 5 | 7 | 26 |
| 27 | 14. Server and client code mix | 1.3 | 29.6% | 139 | 17 | 0.1% | 4 | 5 | 39 |
| 28 | 49. Images, sounds, animations and meshes are numbers in strings | 1.6 | 11.3% | 1,162 | 15 | 0.1% | 1 | 3 | 42 |
| 29 | 21. Data stores need retries, budgets and session locks | 0.7 | 9.6% | 88 | 27 | 0.2% | 3 | 4 | 28 |
| 30 | 27. Renaming in a big codebase is risky | — | — | — | — | 0.2% | 4 | 13 | 32 |
| 31 | 47. Hits and areas: Touched misfires, raycasts need filters by hand, hitboxes and zones are libraries | 0.9 | 15.7% | 127 | 24 | 0.1% | 5 | 5 | 34 |
| 32 | 52. Servers share state through stores with tight limits, no delivery promise and no types | 0.4 | 4.3% | 34 | 33 | 0.3% | 3 | 3 | 23 |
| 33 | 17. A call waits and the world changes | 0.2 | 14.8% | 50 | 40 | 0.5% | 8 | 11 | 16 |
| 34 | 50. NPCs: Humanoids are slow and odd at scale, and pathfinding fails and is retried by hand | 0.7 | 7.0% | 70 | 28 | 0.1% | 3 | 4 | 33 |
| 35 | 55. A live server is a black box: prints, no memory view, admin commands by hand | 0.9 | 6.1% | 97 | 23 | 0.0% | 1 | 3 | 45 |
| 36 | 26. Attributes, names and tags are untyped strings | 0.5 | 13.9% | 147 | 31 | 0.1% | 1 | 8 | 37 |
| 37 | 20. An error in a spawned thread is lost | 1.1 | 35.7% | 243 | 21 | 0.0% | 1 | 1 | 50 |
| 38 | 16. Rate limits and anti-exploit checks again in every game | 0.8 | 17.4% | 140 | 26 | 0.0% | 2 | 3 | 47 |
| 39 | 39. Slow code is invisible until profiled | 0.3 | 13.9% | 68 | 36 | 0.1% | 2 | 3 | 35 |
| 40 | 25. Circular requires | 0.1 | 5.2% | 9 | 43 | 0.2% | 6 | 6 | 27 |
| 41 | 42. Changing Roblox's camera, controls or character scripts means forking them | 0.0 | 3.5% | 13 | 47 | 0.3% | 6 | 5 | 22 |
| 42 | 11. Remote handlers check what the client sends by hand | 0.6 | 20.0% | 38 | 30 | 0.0% | 1 | 6 | 44 |
| 43 | 56. Studio's Play is not a live server, so some bugs show only after publishing | 0.4 | 15.7% | 39 | 32 | 0.1% | 1 | 3 | 43 |
| 44 | 5. Objects are metatable boilerplate; : versus . | — | — | — | — | 0.0% | 1 | 1 | 46 |
| 45 | 44. A purchase must be granted exactly once, through a callback that can be called again | 0.1 | 2.6% | 33 | 45 | 0.1% | 1 | 2 | 38 |
| 46 | 66. Ids, units and amounts are bare numbers and strings, so one passes for another | 0.3 | 29.6% | 91 | 35 | 0.0% | 0 | 4 | 52 |
| 47 | 46. The server can't trust where a player is, since each client moves its own character and the parts it owns | 0.0 | 4.3% | 10 | 48 | 0.1% | 2 | 1 | 36 |
| 48 | 31. No good runtime off Roblox | — | — | — | — | 0.0% | 0 | 2 | 49 |
| 49 | 62. Text for players is put together by hand: rich text, numbers, plurals, translations | 0.1 | 6.1% | 65 | 42 | 0.0% | 1 | 2 | 48 |
| 50 | 67. Roblox changes under a live game, and nothing runs its tests on the new Roblox first | — | — | — | — | 0.0% | 1 | 1 | 51 |
| 51 | 43. Text filtering and Roblox's player policies are checked by hand | 0.0 | 1.7% | 3 | 50 | 0.1% | 1 | 1 | 41 |
| 52 | 12. Remote names are strings | 0.2 | 7.8% | 22 | 39 | 0.0% | 0 | 0 | 56 |
| 53 | 54. Tuning a number means editing code and publishing again | 0.0 | 0.0% | 0 | 52 | 0.1% | 2 | 1 | 40 |
| 54 | 65. A trade between two players changes two saves that can't be written together | — | — | — | — | 0.0% | 1 | 1 | 53 |
| 55 | 6. One table type; #t lies with holes | — | — | — | — | 0.0% | 0 | 0 | 54 |
| 56 | 38. Many small tables mean collector pauses | 0.2 | 12.2% | 64 | 38 | 0.0% | 0 | 2 | 61 |
| 57 | 9. About 200 locals and 255 registers per function | — | — | — | — | 0.0% | 0 | 0 | 55 |
| 58 | 53. Web services are called through HttpService: a request budget, untyped answers, keys by hand | 0.2 | 7.0% | 24 | 37 | 0.0% | 2 | 2 | 64 |
| 59 | 45. What belongs to one life or one round is reset by hand when it ends | 0.1 | 6.1% | 36 | 41 | 0.0% | 0 | 0 | 62 |
| 60 | 15. Shared code is duplicated or split | — | — | — | — | 0.0% | 0 | 0 | 57 |
| 61 | 51. Teleports fail and are retried by hand; places share code and data by hand | 0.1 | 2.6% | 9 | 44 | 0.0% | 0 | 0 | 63 |
| 62 | 22. Changing a save's shape breaks old saves | 0.0 | 3.5% | 10 | 49 | 0.0% | 0 | 0 | 58 |
| 63 | 37. Native code is opted into by hand | — | — | — | — | 0.0% | 0 | 0 | 60 |
| 64 | 23. Vector3, CFrame and Instances can't be saved as they are | 0.0 | 10.4% | 2 | 51 | 0.0% | 0 | 1 | 59 |
| 65 | 64. Running on several cores needs Actors, a script each, and messages between them | 0.0 | 1.7% | 8 | 46 | 0.0% | 2 | 2 | 67 |
| 66 | 57. Everything a client gets can be read and copied, and nothing checks what ships to it | — | — | — | — | 0.0% | 0 | 0 | 65 |
| 67 | 63. Long work is split across frames by hand, or the game freezes and the script times out | 0.0 | 0.0% | 0 | 53 | 0.0% | 0 | 0 | 66 |

## Precision

Of a random sample of what each detector matched, the share that really is the pain (precision.tsv; the samples and verdicts are in out/precision-samples.json). Every count above is scaled by it. "—" is a detector that does not exist; config counts are exact.

| Pain | Code (Luau) | Code (TypeScript) | Fix: message only | Fix: diff only | Fix: both |
|---|---|---|---|---|---|
| 1. Unexpected nil | 19/20 | 20/20 | 6/10 | 10/20 | 10/10 |
| 2. Typo reads nil or makes a global | — | — | 3/10 | 7/10 | 9/10 |
| 3. Types optional and unchecked at run time | 14/20 | 9/20 | 9/10 | 8/10 | 10/10 |
| 4. No real enums or cases with data | 19/20 | 20/20 | 1/5 | 8/10 | 1/1 |
| 5. Objects are metatable boilerplate; : versus . | 18/20 | — | 7/10 | 9/10 | — |
| 6. One table type; #t lies with holes | 19/20 | — | 7/7 | 4/4 | 1/1 |
| 7. One number type; whole numbers are floats | 18/20 | 20/20 | 10/10 | 2/10 | 10/10 |
| 8. Errors are plain text; pcall loses what went wrong | 20/20 | 20/20 | 8/10 | 5/10 | 10/10 |
| 9. About 200 locals and 255 registers per function | — | — | 3/3 | — | — |
| 10. Generic code is awkward | 20/20 | — | 3/10 | 7/10 | 6/7 |
| 11. Remote handlers check what the client sends by hand | 14/20 | 6/20 | 0/2 | 1/10 | — |
| 12. Remote names are strings | 17/20 | 20/20 | 1/1 | 4/10 | 1/1 |
| 13. Packing data into buffers by hand | 15/20 | 20/20 | 5/10 | 9/10 | 6/6 |
| 14. Server and client code mix | 20/20 | 20/20 | 1/4 | 7/10 | — |
| 15. Shared code is duplicated or split | — | — | 0/3 | — | — |
| 16. Rate limits and anti-exploit checks again in every game | 9/20 | 10/20 | 1/10 | 6/10 | 5/8 |
| 17. A call waits and the world changes | 18/20 | 17/20 | 5/10 | 8/10 | — |
| 18. Connections, threads and parts leak | 20/20 | 20/20 | 5/10 | 3/10 | 10/10 |
| 19. WaitForChild waits forever; FindFirstChild chains | 20/20 | 20/20 | 4/8 | 4/10 | 2/2 |
| 20. An error in a spawned thread is lost | 20/20 | 20/20 | 1/10 | 8/10 | 0/2 |
| 21. Data stores need retries, budgets and session locks | 18/20 | 18/20 | 6/10 | 4/10 | 4/6 |
| 22. Changing a save's shape breaks old saves | 17/20 | 2/4 | 0/1 | 3/10 | — |
| 23. Vector3, CFrame and Instances can't be saved as they are | 12/20 | 1/20 | 2/4 | 3/10 | — |
| 24. require paths and load order by hand; frameworks | 20/20 | 18/20 | 6/10 | 4/10 | 10/10 |
| 25. Circular requires | 12/20 | 9/19 | 5/10 | — | — |
| 26. Attributes, names and tags are untyped strings | 19/20 | 20/20 | 1/10 | 1/10 | 3/4 |
| 27. Renaming in a big codebase is risky | — | — | 2/3 | 1/10 | — |
| 28. Testing means opening Studio; stand-ins are hard | 20/20 | 18/19 | 6/10 | 6/10 | 10/10 |
| 29. Multiplayer bugs are hard to reproduce | — | — | 5/10 | — | — |
| 30. Tooling is a kit put together by hand | — | — | 6/10 | 10/10 | 10/10 |
| 31. No good runtime off Roblox | 6/20 | — | 9/10 | 1/10 | 4/10 |
| 32. No official language server | — | — | 4/10 | 3/10 | 9/9 |
| 33. No official sync tool that fits | — | — | 3/10 | 9/10 | 10/10 |
| 34. No official package manager | — | — | 9/10 | 10/10 | 10/10 |
| 35. No official build, test or CI command | — | — | 7/10 | 10/10 | 10/10 |
| 36. Fast code means awkward rewrites | 20/20 | — | 5/10 | 2/4 | 1/1 |
| 37. Native code is opted into by hand | 20/20 | — | 3/5 | 0/8 | 1/1 |
| 38. Many small tables mean collector pauses | 19/20 | 11/20 | 0/14 | 0/10 | 1/1 |
| 39. Slow code is invisible until profiled | 19/20 | 18/20 | 4/10 | 2/10 | 1/1 |
| 40. Interface code by hand; screen kept in step by hand | 20/20 | 20/20 | 9/10 | 10/10 | 10/10 |
| 41. Input and screens are fitted to each device by hand | 20/20 | 20/20 | 10/10 | 10/20 | 10/10 |
| 42. Changing Roblox's camera, controls or character scripts means forking them | 20/20 | 14/14 | 7/10 | 8/12 | 2/2 |
| 43. Text filtering and Roblox's player policies are checked by hand | 19/20 | 3/3 | 0/1 | 2/2 | — |
| 44. A purchase must be granted exactly once, through a callback that can be called again | 19/20 | 16/20 | 4/10 | 1/1 | 1/1 |
| 45. What belongs to one life or one round is reset by hand when it ends | 18/20 | 20/20 | 9/10 | 10/20 | — |
| 46. The server can't trust where a player is, since each client moves its own character and the parts it owns | 12/20 | 10/20 | 6/10 | 7/9 | 0/1 |
| 47. Hits and areas: Touched misfires, raycasts need filters by hand, hitboxes and zones are libraries | 18/20 | 20/20 | 7/10 | 8/20 | 7/8 |
| 48. Animations and sounds are loaded, layered and stopped by hand | 20/20 | 20/20 | 6/10 | 7/18 | 10/10 |
| 49. Images, sounds, animations and meshes are numbers in strings | 20/20 | 20/20 | 4/10 | 6/16 | 1/1 |
| 50. NPCs: Humanoids are slow and odd at scale, and pathfinding fails and is retried by hand | 15/20 | 20/20 | 5/10 | 10/11 | 1/1 |
| 51. Teleports fail and are retried by hand; places share code and data by hand | 19/20 | 9/11 | 2/2 | 0/7 | — |
| 52. Servers share state through stores with tight limits, no delivery promise and no types | 16/20 | 20/20 | 5/7 | 8/10 | — |
| 53. Web services are called through HttpService: a request budget, untyped answers, keys by hand | 16/20 | 20/20 | 6/10 | 9/12 | — |
| 54. Tuning a number means editing code and publishing again | 8/20 | — | 5/10 | 0/6 | — |
| 55. A live server is a black box: prints, no memory view, admin commands by hand | 11/20 | 19/20 | 5/10 | 2/20 | 0/3 |
| 56. Studio's Play is not a live server, so some bugs show only after publishing | 20/20 | 20/20 | 7/10 | 3/20 | 4/5 |
| 57. Everything a client gets can be read and copied, and nothing checks what ships to it | — | — | — | — | — |
| 58. The standard library is thin, so every project writes its own helpers | 17/20 | 20/20 | 7/10 | 7/20 | 3/4 |
| 59. Events between parts of a game need a signal library | 17/20 | 20/20 | 4/10 | 3/20 | 2/4 |
| 60. State machines are written by hand, and nothing checks a move between states | 12/20 | 17/20 | 6/10 | 3/20 | 3/4 |
| 61. Clocks differ between server and client; timers are synced and formatted by hand | 14/20 | 20/20 | 4/10 | 9/20 | 6/7 |
| 62. Text for players is put together by hand: rich text, numbers, plurals, translations | 16/20 | 19/20 | 3/10 | 4/12 | 4/5 |
| 63. Long work is split across frames by hand, or the game freezes and the script times out | 20/20 | — | 3/7 | 1/1 | — |
| 64. Running on several cores needs Actors, a script each, and messages between them | 19/20 | 11/11 | 6/10 | 2/6 | 2/2 |
| 66. Ids, units and amounts are bare numbers and strings, so one passes for another | 16/20 | 19/20 | 0/6 | 1/20 | — |
| 67. Roblox changes under a live game, and nothing runs its tests on the new Roblox first | — | — | 8/10 | — | — |
| 65. A trade between two players changes two saves that can't be written together | — | — | 7/10 | — | — |
