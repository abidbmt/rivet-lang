# The 40 pains, ranked by real code

Written by `rank.py` from `out/code.json`, `out/fixes.json`, `kinds.tsv` and `precision.tsv`. How each number is made is in [README.md](README.md).

| Group | Projects | Lines of code | Counted for code (≥300 lines) | Bug-fix commits | Counted for fixes (≥10 fixes) |
|---|---|---|---|---|---|
| games (Luau) | 21 | 277,524 | 20 | 1,043 | 9 |
| libraries (Luau) | 523 | 1,360,274 | 378 | 4,432 | 112 |
| frameworks (Luau) | 37 | 227,092 | 29 | 1,986 | 17 |
| tools (Luau) | 189 | 1,005,324 | 112 | 3,287 | 56 |
| roblox-ts (games, libraries and frameworks, TypeScript) | 255 | 331,372 | 115 | 2,349 | 38 |

## The order

Overall is the mean of the four kinds' scores. Each kind's column is its own place for the pain, from its code and fixes together. "Code" is lines per 1,000 lines of code, the mean over projects; "fixes" is the share of bug-fix commits, the mean over projects. Both are after precision.

| Overall | Pain | Games | Libraries | Frameworks | Tools | Games: code | Games: fixes | Libraries: code | Libraries: fixes | roblox-ts: code | roblox-ts: fixes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 35. No official build, test or CI command | 2 | 1 | 1 | 1 | 26.8 | 6.8% | 28.1 | 8.4% | 25.5 | 4.8% |
| 2 | 1. Unexpected nil | 3 | 3 | 6 | 3 | 19.2 | 3.4% | 21.1 | 4.7% | 27.9 | 6.7% |
| 3 | 30. Tooling is a kit put together by hand | 6 | 2 | 3 | 5 | 9.3 | 1.8% | 23.3 | 2.6% | 49.8 | 1.1% |
| 4 | 40. Interface code by hand; screen kept in step by hand | 1 | 6 | 15 | 2 | 37.7 | 9.5% | 15.2 | 4.2% | 11.9 | 6.2% |
| 5 | 3. Types optional and unchecked at run time | 9 | 4 | 4 | 8 | 5.1 | 1.7% | 10.4 | 9.8% | 3.2 | 5.3% |
| 6 | 24. require paths and load order by hand; frameworks | 5 | 8 | 7 | 6 | 25.3 | 1.4% | 21.8 | 1.1% | 1.1 | 0.4% |
| 7 | 4. No real enums or cases with data | 7 | 10 | 10 | 7 | 8.4 | 2.3% | 8.7 | 2.1% | 6.3 | 1.1% |
| 8 | 33. No official sync tool that fits | 8 | 7 | 5 | 13 | 22.7 | 0.7% | 20.0 | 1.9% | 19.9 | 1.5% |
| 9 | 8. Errors are plain text; pcall loses what went wrong | 12 | 13 | 9 | 9 | 5.3 | 0.8% | 9.4 | 1.9% | 7.7 | 1.5% |
| 10 | 34. No official package manager | 31 | 5 | 2 | 12 | 2.6 | 0.0% | 13.0 | 5.6% | 1.5 | 2.5% |
| 11 | 2. Typo reads nil or makes a global | 14 | 9 | 11 | 11 | — | 0.7% | — | 2.0% | — | 2.0% |
| 12 | 28. Testing means opening Studio; stand-ins are hard | 29 | 11 | 12 | 4 | 1.8 | 0.1% | 4.4 | 4.8% | 2.2 | 6.3% |
| 13 | 32. No official language server | 19 | 15 | 14 | 10 | 2.5 | 0.4% | 15.6 | 0.3% | 14.6 | 0.2% |
| 14 | 7. One number type; whole numbers are floats | 10 | 14 | 20 | 15 | 5.3 | 1.2% | 4.5 | 1.1% | 0.8 | 0.2% |
| 15 | 10. Generic code is awkward | 33 | 12 | 8 | 14 | 1.6 | 0.0% | 7.9 | 2.1% | — | 0.2% |
| 16 | 19. WaitForChild waits forever; FindFirstChild chains | 4 | 20 | 23 | 17 | 16.7 | 3.8% | 3.7 | 0.6% | 2.0 | 0.4% |
| 17 | 31. No good runtime off Roblox | 13 | 18 | 19 | 16 | 8.2 | 0.6% | 5.0 | 0.6% | — | 0.0% |
| 18 | 18. Connections, threads and parts leak | 16 | 19 | 16 | 18 | 3.1 | 0.6% | 2.7 | 1.0% | 3.3 | 0.9% |
| 19 | 20. An error in a spawned thread is lost | 23 | 21 | 13 | 22 | 4.0 | 0.0% | 2.6 | 0.6% | 1.1 | 0.0% |
| 20 | 5. Objects are metatable boilerplate; : versus . | 18 | 26 | 17 | 19 | 3.2 | 0.3% | 6.2 | 0.0% | — | 0.0% |
| 21 | 13. Packing data into buffers by hand | 26 | 17 | 27 | 21 | 1.4 | 0.4% | 2.4 | 1.4% | 1.2 | 0.5% |
| 22 | 21. Data stores need retries, budgets and session locks | 20 | 23 | 21 | 24 | 2.2 | 0.4% | 1.6 | 0.5% | 0.7 | 0.2% |
| 23 | 17. A call waits and the world changes | 17 | 25 | 24 | 26 | 0.9 | 1.1% | 0.4 | 0.7% | 0.2 | 0.5% |
| 24 | 36. Fast code means awkward rewrites | 25 | 24 | 29 | 20 | 0.1 | 1.0% | 1.2 | 0.6% | — | 0.6% |
| 25 | 6. One table type; #t lies with holes | 27 | 22 | 25 | 27 | 2.7 | 0.0% | 3.4 | 0.3% | — | 0.0% |
| 26 | 29. Multiplayer bugs are hard to reproduce | 30 | 16 | 26 | 28 | — | 0.2% | — | 0.7% | — | 0.5% |
| 27 | 26. Attributes, names and tags are untyped strings | 15 | 33 | 34 | 23 | 4.7 | 0.4% | 0.7 | 0.1% | 0.5 | 0.1% |
| 28 | 27. Renaming in a big codebase is risky | 24 | 27 | 28 | 29 | — | 0.3% | — | 0.2% | — | 0.2% |
| 29 | 39. Slow code is invisible until profiled | 35 | 29 | 18 | 25 | 0.2 | 0.0% | 1.3 | 0.1% | 0.3 | 0.1% |
| 30 | 14. Server and client code mix | 32 | 28 | 22 | 30 | 0.4 | 0.2% | 0.7 | 0.4% | 1.3 | 0.1% |
| 31 | 9. About 200 locals and 255 registers per function | 11 | 37 | 40 | 38 | — | 0.9% | — | 0.1% | — | 0.0% |
| 32 | 12. Remote names are strings | 21 | 34 | 32 | 36 | 1.3 | 0.7% | 0.3 | 0.1% | 0.2 | 0.0% |
| 33 | 16. Rate limits and anti-exploit checks again in every game | 22 | 36 | 37 | 35 | 0.8 | 0.8% | 0.2 | 0.1% | 0.8 | 0.0% |
| 34 | 38. Many small tables mean collector pauses | 36 | 30 | 31 | 31 | 1.4 | 0.0% | 2.9 | 0.0% | 0.2 | 0.0% |
| 35 | 11. Remote handlers check what the client sends by hand | 28 | 35 | 35 | 40 | 2.2 | 0.1% | 1.6 | 0.0% | 0.6 | 0.0% |
| 36 | 25. Circular requires | 34 | 38 | 30 | 32 | 0.0 | 0.2% | 0.0 | 0.1% | 0.1 | 0.2% |
| 37 | 37. Native code is opted into by hand | 39 | 31 | 33 | 33 | 0.3 | 0.0% | 1.9 | 0.1% | — | 0.0% |
| 38 | 22. Changing a save's shape breaks old saves | 38 | 32 | 36 | 39 | 0.2 | 0.0% | 0.9 | 0.1% | 0.0 | 0.0% |
| 39 | 23. Vector3, CFrame and Instances can't be saved as they are | 37 | 39 | 39 | 34 | 0.2 | 0.0% | 0.2 | 0.0% | 0.0 | 0.0% |
| 40 | 15. Shared code is duplicated or split | 40 | 40 | 38 | 37 | 0.0 | 0.0% | 0.1 | 0.0% | — | 0.0% |

## Games

21 projects, 277,524 lines of Luau (tests left out), 1,043 bug-fix commits. Code is the mean over the 20 projects with at least 300 lines; fixes over the 9 with at least 10 fixes.

| Place | Pain | Code per 1,000 lines | Projects with any | Lines | Code place | Share of fixes | Fixes | Projects with a fix | Fix place |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 40. Interface code by hand; screen kept in step by hand | 37.7 | 100.0% | 10,975 | 1 | 9.5% | 119 | 7 | 1 |
| 2 | 35. No official build, test or CI command | 26.8 | 35.0% | 1,309 | 2 | 6.8% | 9 | 4 | 2 |
| 3 | 1. Unexpected nil | 19.2 | 100.0% | 5,819 | 5 | 3.4% | 41 | 10 | 4 |
| 4 | 19. WaitForChild waits forever; FindFirstChild chains | 16.7 | 95.0% | 4,714 | 6 | 3.8% | 40 | 9 | 3 |
| 5 | 24. require paths and load order by hand; frameworks | 25.3 | 100.0% | 6,095 | 3 | 1.4% | 9 | 5 | 8 |
| 6 | 30. Tooling is a kit put together by hand | 9.3 | 80.0% | 541 | 7 | 1.8% | 6 | 5 | 6 |
| 7 | 4. No real enums or cases with data | 8.4 | 85.0% | 2,525 | 8 | 2.3% | 49 | 4 | 5 |
| 8 | 33. No official sync tool that fits | 22.7 | 90.0% | 1,604 | 4 | 0.7% | 1 | 2 | 15 |
| 9 | 3. Types optional and unchecked at run time | 5.1 | 95.0% | 1,118 | 12 | 1.7% | 43 | 4 | 7 |
| 10 | 7. One number type; whole numbers are floats | 5.3 | 85.0% | 923 | 11 | 1.2% | 4 | 5 | 9 |
| 11 | 9. About 200 locals and 255 registers per function | — | — | — | — | 0.9% | 1 | 1 | 12 |
| 12 | 8. Errors are plain text; pcall loses what went wrong | 5.3 | 100.0% | 1,176 | 10 | 0.8% | 9 | 4 | 13 |
| 13 | 31. No good runtime off Roblox | 8.2 | 25.0% | 320 | 9 | 0.6% | 1 | 1 | 19 |
| 14 | 2. Typo reads nil or makes a global | — | — | — | — | 0.7% | 6 | 3 | 17 |
| 15 | 26. Attributes, names and tags are untyped strings | 4.7 | 80.0% | 1,496 | 13 | 0.4% | 10 | 7 | 20 |
| 16 | 18. Connections, threads and parts leak | 3.1 | 95.0% | 643 | 16 | 0.6% | 8 | 3 | 18 |
| 17 | 17. A call waits and the world changes | 0.9 | 80.0% | 258 | 27 | 1.1% | 27 | 6 | 10 |
| 18 | 5. Objects are metatable boilerplate; : versus . | 3.2 | 85.0% | 654 | 15 | 0.3% | 2 | 2 | 25 |
| 19 | 32. No official language server | 2.5 | 45.0% | 106 | 19 | 0.4% | 0 | 1 | 21 |
| 20 | 21. Data stores need retries, budgets and session locks | 2.2 | 70.0% | 536 | 20 | 0.4% | 5 | 4 | 22 |
| 21 | 12. Remote names are strings | 1.3 | 75.0% | 274 | 26 | 0.7% | 2 | 3 | 16 |
| 22 | 16. Rate limits and anti-exploit checks again in every game | 0.8 | 70.0% | 187 | 28 | 0.8% | 3 | 4 | 14 |
| 23 | 20. An error in a spawned thread is lost | 4.0 | 95.0% | 923 | 14 | 0.0% | 1 | 1 | 32 |
| 24 | 27. Renaming in a big codebase is risky | — | — | — | — | 0.3% | 2 | 3 | 24 |
| 25 | 36. Fast code means awkward rewrites | 0.1 | 30.0% | 43 | 34 | 1.0% | 4 | 3 | 11 |
| 26 | 13. Packing data into buffers by hand | 1.4 | 20.0% | 208 | 24 | 0.4% | 1 | 1 | 23 |
| 27 | 6. One table type; #t lies with holes | 2.7 | 85.0% | 540 | 17 | 0.0% | 0 | 0 | 33 |
| 28 | 11. Remote handlers check what the client sends by hand | 2.2 | 75.0% | 328 | 21 | 0.1% | 1 | 4 | 29 |
| 29 | 28. Testing means opening Studio; stand-ins are hard | 1.8 | 65.0% | 268 | 22 | 0.1% | 3 | 3 | 30 |
| 30 | 29. Multiplayer bugs are hard to reproduce | — | — | — | — | 0.2% | 5 | 3 | 28 |
| 31 | 34. No official package manager | 2.6 | 25.0% | 56 | 18 | 0.0% | 0 | 0 | 38 |
| 32 | 14. Server and client code mix | 0.4 | 50.0% | 167 | 29 | 0.2% | 6 | 2 | 26 |
| 33 | 10. Generic code is awkward | 1.6 | 45.0% | 253 | 23 | 0.0% | 0 | 0 | 34 |
| 34 | 25. Circular requires | 0.0 | 35.0% | 7 | 35 | 0.2% | 2 | 2 | 27 |
| 35 | 39. Slow code is invisible until profiled | 0.2 | 60.0% | 48 | 33 | 0.0% | 0 | 2 | 31 |
| 36 | 38. Many small tables mean collector pauses | 1.4 | 70.0% | 200 | 25 | 0.0% | 0 | 1 | 40 |
| 37 | 23. Vector3, CFrame and Instances can't be saved as they are | 0.2 | 50.0% | 91 | 31 | 0.0% | 0 | 0 | 37 |
| 38 | 22. Changing a save's shape breaks old saves | 0.2 | 40.0% | 61 | 32 | 0.0% | 0 | 1 | 36 |
| 39 | 37. Native code is opted into by hand | 0.3 | 20.0% | 37 | 30 | 0.0% | 0 | 0 | 39 |
| 40 | 15. Shared code is duplicated or split | 0.0 | 10.0% | 8 | 36 | 0.0% | 0 | 0 | 35 |

## Libraries

523 projects, 1,360,274 lines of Luau (tests left out), 4,432 bug-fix commits. Code is the mean over the 378 projects with at least 300 lines; fixes over the 112 with at least 10 fixes.

| Place | Pain | Code per 1,000 lines | Projects with any | Lines | Code place | Share of fixes | Fixes | Projects with a fix | Fix place |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 35. No official build, test or CI command | 28.1 | 45.8% | 19,262 | 1 | 8.4% | 328 | 89 | 2 |
| 2 | 30. Tooling is a kit put together by hand | 23.3 | 84.4% | 12,336 | 2 | 2.6% | 123 | 76 | 7 |
| 3 | 1. Unexpected nil | 21.1 | 98.1% | 27,178 | 4 | 4.7% | 200 | 130 | 5 |
| 4 | 3. Types optional and unchecked at run time | 10.4 | 91.8% | 11,458 | 9 | 9.8% | 424 | 166 | 1 |
| 5 | 34. No official package manager | 13.0 | 68.3% | 7,525 | 8 | 5.6% | 241 | 134 | 3 |
| 6 | 40. Interface code by hand; screen kept in step by hand | 15.2 | 43.7% | 28,894 | 7 | 4.2% | 284 | 63 | 6 |
| 7 | 33. No official sync tool that fits | 20.0 | 75.7% | 12,461 | 5 | 1.9% | 89 | 74 | 11 |
| 8 | 24. require paths and load order by hand; frameworks | 21.8 | 89.4% | 31,309 | 3 | 1.1% | 66 | 80 | 15 |
| 9 | 2. Typo reads nil or makes a global | — | — | — | — | 2.0% | 94 | 96 | 10 |
| 10 | 4. No real enums or cases with data | 8.7 | 78.0% | 15,189 | 11 | 2.1% | 79 | 52 | 8 |
| 11 | 28. Testing means opening Studio; stand-ins are hard | 4.4 | 25.1% | 12,470 | 16 | 4.8% | 227 | 100 | 4 |
| 12 | 10. Generic code is awkward | 7.9 | 59.5% | 7,125 | 12 | 2.1% | 88 | 58 | 9 |
| 13 | 8. Errors are plain text; pcall loses what went wrong | 9.4 | 89.7% | 9,259 | 10 | 1.9% | 75 | 65 | 12 |
| 14 | 7. One number type; whole numbers are floats | 4.5 | 60.3% | 8,041 | 15 | 1.1% | 35 | 44 | 14 |
| 15 | 32. No official language server | 15.6 | 40.7% | 8,744 | 6 | 0.3% | 14 | 24 | 26 |
| 16 | 29. Multiplayer bugs are hard to reproduce | — | — | — | — | 0.7% | 30 | 25 | 18 |
| 17 | 13. Packing data into buffers by hand | 2.4 | 16.4% | 2,896 | 22 | 1.4% | 51 | 29 | 13 |
| 18 | 31. No good runtime off Roblox | 5.0 | 13.0% | 4,231 | 14 | 0.6% | 22 | 26 | 22 |
| 19 | 18. Connections, threads and parts leak | 2.7 | 57.1% | 4,584 | 20 | 1.0% | 40 | 42 | 16 |
| 20 | 19. WaitForChild waits forever; FindFirstChild chains | 3.7 | 51.9% | 4,571 | 17 | 0.6% | 36 | 55 | 21 |
| 21 | 20. An error in a spawned thread is lost | 2.6 | 61.6% | 1,928 | 21 | 0.6% | 24 | 21 | 19 |
| 22 | 6. One table type; #t lies with holes | 3.4 | 77.0% | 3,205 | 18 | 0.3% | 11 | 9 | 25 |
| 23 | 21. Data stores need retries, budgets and session locks | 1.6 | 13.0% | 1,897 | 24 | 0.5% | 22 | 15 | 23 |
| 24 | 36. Fast code means awkward rewrites | 1.2 | 14.6% | 878 | 27 | 0.6% | 24 | 34 | 20 |
| 25 | 17. A call waits and the world changes | 0.4 | 29.9% | 363 | 31 | 0.7% | 34 | 38 | 17 |
| 26 | 5. Objects are metatable boilerplate; : versus . | 6.2 | 79.6% | 4,874 | 13 | 0.0% | 2 | 3 | 39 |
| 27 | 27. Renaming in a big codebase is risky | — | — | — | — | 0.2% | 8 | 52 | 27 |
| 28 | 14. Server and client code mix | 0.7 | 29.9% | 511 | 30 | 0.4% | 19 | 17 | 24 |
| 29 | 39. Slow code is invisible until profiled | 1.3 | 32.0% | 1,342 | 26 | 0.1% | 5 | 12 | 30 |
| 30 | 38. Many small tables mean collector pauses | 2.9 | 63.5% | 3,108 | 19 | 0.0% | 1 | 36 | 38 |
| 31 | 37. Native code is opted into by hand | 1.9 | 30.7% | 2,326 | 23 | 0.1% | 3 | 11 | 34 |
| 32 | 22. Changing a save's shape breaks old saves | 0.9 | 9.5% | 836 | 28 | 0.1% | 4 | 8 | 32 |
| 33 | 26. Attributes, names and tags are untyped strings | 0.7 | 20.4% | 679 | 29 | 0.1% | 5 | 26 | 31 |
| 34 | 12. Remote names are strings | 0.3 | 18.3% | 190 | 32 | 0.1% | 5 | 6 | 28 |
| 35 | 11. Remote handlers check what the client sends by hand | 1.6 | 17.5% | 970 | 25 | 0.0% | 2 | 10 | 36 |
| 36 | 16. Rate limits and anti-exploit checks again in every game | 0.2 | 10.1% | 182 | 33 | 0.1% | 6 | 12 | 29 |
| 37 | 9. About 200 locals and 255 registers per function | — | — | — | — | 0.1% | 1 | 1 | 35 |
| 38 | 25. Circular requires | 0.0 | 9.8% | 90 | 36 | 0.1% | 3 | 6 | 33 |
| 39 | 23. Vector3, CFrame and Instances can't be saved as they are | 0.2 | 21.4% | 190 | 34 | 0.0% | 2 | 5 | 37 |
| 40 | 15. Shared code is duplicated or split | 0.1 | 1.3% | 53 | 35 | 0.0% | 0 | 0 | 40 |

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
| 14 | 32. No official language server | 128.7 | 51.7% | 4,619 | 1 | 0.1% | 7 | 6 | 28 |
| 15 | 40. Interface code by hand; screen kept in step by hand | 4.4 | 27.6% | 2,343 | 16 | 1.3% | 35 | 6 | 13 |
| 16 | 18. Connections, threads and parts leak | 3.7 | 58.6% | 3,052 | 17 | 1.1% | 45 | 8 | 15 |
| 17 | 5. Objects are metatable boilerplate; : versus . | 8.5 | 86.2% | 2,829 | 11 | 0.5% | 5 | 2 | 23 |
| 18 | 39. Slow code is invisible until profiled | 2.6 | 62.1% | 278 | 19 | 0.6% | 3 | 5 | 18 |
| 19 | 31. No good runtime off Roblox | 5.2 | 24.1% | 428 | 13 | 0.3% | 5 | 4 | 25 |
| 20 | 7. One number type; whole numbers are floats | 2.2 | 58.6% | 418 | 21 | 0.5% | 11 | 6 | 22 |
| 21 | 21. Data stores need retries, budgets and session locks | 0.5 | 10.3% | 104 | 26 | 0.7% | 20 | 5 | 17 |
| 22 | 14. Server and client code mix | 1.6 | 65.5% | 156 | 23 | 0.5% | 9 | 6 | 21 |
| 23 | 19. WaitForChild waits forever; FindFirstChild chains | 1.5 | 58.6% | 438 | 24 | 0.5% | 14 | 6 | 20 |
| 24 | 17. A call waits and the world changes | 0.2 | 27.6% | 58 | 30 | 0.7% | 13 | 6 | 16 |
| 25 | 6. One table type; #t lies with holes | 5.0 | 86.2% | 685 | 14 | 0.0% | 0 | 0 | 35 |
| 26 | 29. Multiplayer bugs are hard to reproduce | — | — | — | — | 0.3% | 10 | 3 | 26 |
| 27 | 13. Packing data into buffers by hand | 2.5 | 17.2% | 335 | 20 | 0.1% | 0 | 1 | 30 |
| 28 | 27. Renaming in a big codebase is risky | — | — | — | — | 0.2% | 3 | 8 | 27 |
| 29 | 36. Fast code means awkward rewrites | 0.2 | 20.7% | 41 | 31 | 0.4% | 10 | 4 | 24 |
| 30 | 25. Circular requires | 0.0 | 13.8% | 9 | 36 | 0.5% | 4 | 3 | 19 |
| 31 | 38. Many small tables mean collector pauses | 2.8 | 69.0% | 437 | 18 | 0.0% | 0 | 5 | 40 |
| 32 | 12. Remote names are strings | 0.3 | 34.5% | 40 | 28 | 0.0% | 1 | 1 | 34 |
| 33 | 37. Native code is opted into by hand | 1.3 | 48.3% | 129 | 25 | 0.0% | 0 | 0 | 39 |
| 34 | 26. Attributes, names and tags are untyped strings | 0.1 | 17.2% | 74 | 34 | 0.1% | 2 | 5 | 29 |
| 35 | 11. Remote handlers check what the client sends by hand | 0.4 | 27.6% | 83 | 27 | 0.0% | 0 | 0 | 37 |
| 36 | 22. Changing a save's shape breaks old saves | 0.1 | 10.3% | 9 | 33 | 0.1% | 1 | 2 | 31 |
| 37 | 16. Rate limits and anti-exploit checks again in every game | 0.2 | 20.7% | 105 | 32 | 0.0% | 2 | 2 | 33 |
| 38 | 15. Shared code is duplicated or split | 0.3 | 6.9% | 21 | 29 | 0.0% | 0 | 1 | 38 |
| 39 | 23. Vector3, CFrame and Instances can't be saved as they are | 0.1 | 20.7% | 20 | 35 | 0.0% | 2 | 2 | 32 |
| 40 | 9. About 200 locals and 255 registers per function | — | — | — | — | 0.0% | 0 | 0 | 36 |

## Tools

189 projects, 1,005,324 lines of Luau (tests left out), 3,287 bug-fix commits. Code is the mean over the 112 projects with at least 300 lines; fixes over the 56 with at least 10 fixes.

| Place | Pain | Code per 1,000 lines | Projects with any | Lines | Code place | Share of fixes | Fixes | Projects with a fix | Fix place |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 35. No official build, test or CI command | 85.4 | 70.5% | 36,013 | 1 | 8.7% | 286 | 68 | 1 |
| 2 | 40. Interface code by hand; screen kept in step by hand | 28.2 | 48.2% | 25,094 | 3 | 5.7% | 148 | 38 | 3 |
| 3 | 1. Unexpected nil | 18.5 | 98.2% | 17,805 | 5 | 2.8% | 99 | 49 | 5 |
| 4 | 28. Testing means opening Studio; stand-ins are hard | 9.2 | 27.7% | 8,337 | 9 | 7.0% | 238 | 52 | 2 |
| 5 | 30. Tooling is a kit put together by hand | 15.2 | 79.5% | 3,587 | 6 | 2.2% | 101 | 48 | 6 |
| 6 | 24. require paths and load order by hand; frameworks | 21.3 | 94.6% | 15,049 | 4 | 1.3% | 47 | 35 | 10 |
| 7 | 4. No real enums or cases with data | 13.4 | 93.8% | 14,999 | 7 | 2.0% | 86 | 33 | 7 |
| 8 | 3. Types optional and unchecked at run time | 7.9 | 94.6% | 6,979 | 10 | 4.6% | 208 | 57 | 4 |
| 9 | 8. Errors are plain text; pcall loses what went wrong | 11.9 | 98.2% | 9,106 | 8 | 1.7% | 64 | 39 | 9 |
| 10 | 32. No official language server | 70.2 | 33.9% | 14,916 | 2 | 0.6% | 29 | 22 | 16 |
| 11 | 2. Typo reads nil or makes a global | — | — | — | — | 1.1% | 32 | 32 | 11 |
| 12 | 34. No official package manager | 4.1 | 33.9% | 1,797 | 13 | 1.8% | 88 | 37 | 8 |
| 13 | 33. No official sync tool that fits | 7.8 | 44.6% | 4,646 | 11 | 0.6% | 21 | 20 | 15 |
| 14 | 10. Generic code is awkward | 3.9 | 54.5% | 1,995 | 14 | 0.6% | 27 | 20 | 14 |
| 15 | 7. One number type; whole numbers are floats | 2.6 | 77.7% | 2,843 | 17 | 0.8% | 21 | 20 | 12 |
| 16 | 31. No good runtime off Roblox | 5.9 | 17.9% | 2,080 | 12 | 0.5% | 39 | 14 | 20 |
| 17 | 19. WaitForChild waits forever; FindFirstChild chains | 2.4 | 50.9% | 1,975 | 18 | 0.5% | 11 | 15 | 19 |
| 18 | 18. Connections, threads and parts leak | 2.3 | 55.4% | 1,600 | 19 | 0.5% | 21 | 21 | 18 |
| 19 | 5. Objects are metatable boilerplate; : versus . | 3.6 | 70.5% | 3,475 | 15 | 0.3% | 8 | 9 | 23 |
| 20 | 36. Fast code means awkward rewrites | 0.5 | 17.9% | 947 | 26 | 0.7% | 18 | 20 | 13 |
| 21 | 13. Packing data into buffers by hand | 0.8 | 24.1% | 1,370 | 23 | 0.6% | 19 | 15 | 17 |
| 22 | 20. An error in a spawned thread is lost | 2.1 | 67.9% | 1,889 | 20 | 0.4% | 10 | 14 | 21 |
| 23 | 26. Attributes, names and tags are untyped strings | 1.5 | 35.7% | 1,074 | 21 | 0.2% | 4 | 16 | 27 |
| 24 | 21. Data stores need retries, budgets and session locks | 0.8 | 13.4% | 267 | 24 | 0.3% | 7 | 5 | 24 |
| 25 | 39. Slow code is invisible until profiled | 0.6 | 40.2% | 367 | 25 | 0.2% | 5 | 9 | 26 |
| 26 | 17. A call waits and the world changes | 0.3 | 32.1% | 362 | 29 | 0.4% | 13 | 18 | 22 |
| 27 | 6. One table type; #t lies with holes | 3.5 | 79.5% | 2,729 | 16 | 0.0% | 0 | 0 | 38 |
| 28 | 29. Multiplayer bugs are hard to reproduce | — | — | — | — | 0.1% | 3 | 4 | 30 |
| 29 | 27. Renaming in a big codebase is risky | — | — | — | — | 0.1% | 3 | 18 | 31 |
| 30 | 14. Server and client code mix | 0.2 | 21.4% | 273 | 31 | 0.1% | 3 | 6 | 28 |
| 31 | 38. Many small tables mean collector pauses | 0.9 | 51.8% | 1,329 | 22 | 0.0% | 0 | 12 | 40 |
| 32 | 25. Circular requires | 0.0 | 13.4% | 49 | 36 | 0.2% | 5 | 8 | 25 |
| 33 | 37. Native code is opted into by hand | 0.3 | 25.9% | 131 | 28 | 0.0% | 1 | 2 | 34 |
| 34 | 23. Vector3, CFrame and Instances can't be saved as they are | 0.2 | 29.5% | 290 | 30 | 0.0% | 0 | 1 | 33 |
| 35 | 16. Rate limits and anti-exploit checks again in every game | 0.1 | 18.8% | 151 | 34 | 0.1% | 3 | 6 | 29 |
| 36 | 12. Remote names are strings | 0.1 | 15.2% | 212 | 33 | 0.0% | 1 | 2 | 32 |
| 37 | 15. Shared code is duplicated or split | 0.4 | 0.9% | 19 | 27 | 0.0% | 0 | 1 | 39 |
| 38 | 9. About 200 locals and 255 registers per function | — | — | — | — | 0.0% | 1 | 1 | 35 |
| 39 | 22. Changing a save's shape breaks old saves | 0.2 | 16.1% | 130 | 32 | 0.0% | 0 | 1 | 37 |
| 40 | 11. Remote handlers check what the client sends by hand | 0.1 | 12.5% | 106 | 35 | 0.0% | 0 | 4 | 36 |

## roblox-ts projects

255 projects, 331,372 lines of TypeScript (tests left out), 2,349 bug-fix commits. Code is the mean over the 115 projects with at least 300 lines; fixes over the 38 with at least 10 fixes.

| Place | Pain | Code per 1,000 lines | Projects with any | Lines | Code place | Share of fixes | Fixes | Projects with a fix | Fix place |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1. Unexpected nil | 27.9 | 98.3% | 8,316 | 2 | 6.7% | 132 | 71 | 1 |
| 2 | 35. No official build, test or CI command | 25.5 | 33.9% | 7,012 | 3 | 4.8% | 104 | 40 | 5 |
| 3 | 40. Interface code by hand; screen kept in step by hand | 11.9 | 33.0% | 5,678 | 6 | 6.2% | 128 | 31 | 3 |
| 4 | 30. Tooling is a kit put together by hand | 49.8 | 88.7% | 10,188 | 1 | 1.1% | 30 | 25 | 10 |
| 5 | 2. Typo reads nil or makes a global | — | — | — | — | 2.0% | 34 | 36 | 7 |
| 6 | 33. No official sync tool that fits | 19.9 | 58.3% | 4,573 | 4 | 1.5% | 24 | 19 | 9 |
| 7 | 28. Testing means opening Studio; stand-ins are hard | 2.2 | 18.3% | 1,364 | 11 | 6.3% | 218 | 38 | 2 |
| 8 | 8. Errors are plain text; pcall loses what went wrong | 7.7 | 80.0% | 2,020 | 7 | 1.5% | 22 | 23 | 8 |
| 9 | 3. Types optional and unchecked at run time | 3.2 | 77.4% | 699 | 10 | 5.3% | 249 | 51 | 4 |
| 10 | 4. No real enums or cases with data | 6.3 | 58.3% | 3,098 | 8 | 1.1% | 22 | 18 | 11 |
| 11 | 34. No official package manager | 1.5 | 10.4% | 257 | 13 | 2.5% | 65 | 31 | 6 |
| 12 | 18. Connections, threads and parts leak | 3.3 | 51.3% | 679 | 9 | 0.9% | 18 | 21 | 12 |
| 13 | 36. Fast code means awkward rewrites | — | — | — | — | 0.6% | 7 | 11 | 13 |
| 14 | 29. Multiplayer bugs are hard to reproduce | — | — | — | — | 0.5% | 8 | 6 | 14 |
| 15 | 32. No official language server | 14.6 | 75.7% | 2,737 | 5 | 0.2% | 6 | 9 | 23 |
| 16 | 19. WaitForChild waits forever; FindFirstChild chains | 2.0 | 41.7% | 418 | 12 | 0.4% | 8 | 13 | 18 |
| 17 | 13. Packing data into buffers by hand | 1.2 | 3.5% | 132 | 15 | 0.5% | 6 | 4 | 16 |
| 18 | 10. Generic code is awkward | — | — | — | — | 0.2% | 5 | 9 | 19 |
| 19 | 24. require paths and load order by hand; frameworks | 1.1 | 10.4% | 146 | 16 | 0.4% | 9 | 10 | 17 |
| 20 | 7. One number type; whole numbers are floats | 0.8 | 34.8% | 404 | 18 | 0.2% | 5 | 7 | 20 |
| 21 | 14. Server and client code mix | 1.3 | 29.6% | 139 | 14 | 0.1% | 4 | 5 | 27 |
| 22 | 27. Renaming in a big codebase is risky | — | — | — | — | 0.2% | 4 | 13 | 24 |
| 23 | 21. Data stores need retries, budgets and session locks | 0.7 | 9.6% | 88 | 20 | 0.2% | 3 | 4 | 22 |
| 24 | 17. A call waits and the world changes | 0.2 | 14.8% | 50 | 26 | 0.5% | 8 | 11 | 15 |
| 25 | 20. An error in a spawned thread is lost | 1.1 | 35.7% | 243 | 17 | 0.0% | 1 | 1 | 32 |
| 26 | 16. Rate limits and anti-exploit checks again in every game | 0.8 | 17.4% | 140 | 19 | 0.0% | 2 | 3 | 30 |
| 27 | 26. Attributes, names and tags are untyped strings | 0.5 | 13.9% | 147 | 22 | 0.1% | 1 | 8 | 26 |
| 28 | 39. Slow code is invisible until profiled | 0.3 | 13.9% | 68 | 23 | 0.1% | 2 | 3 | 25 |
| 29 | 11. Remote handlers check what the client sends by hand | 0.6 | 20.0% | 38 | 21 | 0.0% | 1 | 6 | 28 |
| 30 | 5. Objects are metatable boilerplate; : versus . | — | — | — | — | 0.0% | 1 | 1 | 29 |
| 31 | 25. Circular requires | 0.1 | 5.2% | 9 | 27 | 0.2% | 6 | 6 | 21 |
| 32 | 31. No good runtime off Roblox | — | — | — | — | 0.0% | 0 | 2 | 31 |
| 33 | 6. One table type; #t lies with holes | — | — | — | — | 0.0% | 0 | 0 | 33 |
| 34 | 9. About 200 locals and 255 registers per function | — | — | — | — | 0.0% | 0 | 0 | 34 |
| 35 | 12. Remote names are strings | 0.2 | 7.8% | 22 | 25 | 0.0% | 0 | 0 | 35 |
| 36 | 15. Shared code is duplicated or split | — | — | — | — | 0.0% | 0 | 0 | 36 |
| 37 | 38. Many small tables mean collector pauses | 0.2 | 12.2% | 64 | 24 | 0.0% | 0 | 2 | 40 |
| 38 | 22. Changing a save's shape breaks old saves | 0.0 | 3.5% | 10 | 28 | 0.0% | 0 | 0 | 37 |
| 39 | 23. Vector3, CFrame and Instances can't be saved as they are | 0.0 | 10.4% | 2 | 29 | 0.0% | 0 | 1 | 38 |
| 40 | 37. Native code is opted into by hand | — | — | — | — | 0.0% | 0 | 0 | 39 |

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
