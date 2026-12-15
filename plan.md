# Rivet: starting fresh

Agreed with the owner on 13 December 2026, in the planning thread of the old project. Copied here from the doc "Rivet: starting fresh" so that every thread can read it. "You" in this plan is the owner.

**The plan in one line:** a new repository where every week ends with a Rivet game you open and play in Roblox Studio, and the method fits on one page.

## Why it feels stuck

Read from the current repository today:

- One month of work: 325 pull requests, 134 pages, over two million words of notes, a 43,000-line compiler.
- 301 commits today alone. Almost all of it is method: pick notes, reviews, pages, queue rows.
- No game has been played in Roblox Studio yet. Every game runs only in a test stand-in.
- One small choice becomes a project. "Where does `end` sit?" has three branches, a review and a pick note.
- Syntax changes without you seeing it, like `then` being dropped.
- This is the second restart. The 12 November restart began with a 1,700-word method. It is 5,200 words now, plus the files it points to.

So the fix is **less method**, not a better one.

## How the new repository works

The whole method. It stays short and plain. A new rule has to earn its place, and clear wording matters more than a word count.

1. **One goal at a time: the next game you can play.** A small game is a few hundred lines of Rivet, built into a place file you open in Studio. Large games, each the size of a real one and each a different kind of game, grow beside them and take every form whose job they do (step 22).
2. **Claude makes the small choices** and writes each as one entry, a file of its own in `decisions/`. No branches, pages, pick notes, reviews or look-backs.
3. **Two ways only when Claude is truly unsure**, and both fit in an afternoon. The same thread tries both and writes one line on the result.
4. **One cheat sheet, `language.md`.** Every form of Rivet as short code. Any change to how code looks changes this file. Nothing changes the look of Rivet without showing up here.
5. **Speed is checked once per game**, not per choice: the 50,000-enemy step against careful hand-written Luau.
6. **Work never waits for you.** Threads run side by side, with no cap, whenever their work does not touch the same files. They keep going while you are busy or away. Each ends with a merged pull request.
7. **You hear from Claude when a game is done**, and at most once a day otherwise: what you can play, the code changes you would notice, anything to overrule, and any step running longer than expected, with what blocks it.
8. **Questions reach you only when Claude cannot go on without you.** In chat, with code, never on a page.

**Nothing is stable until you say Rivet goes public.** Any form can change at any time. When one does, the games and tests are rewritten with it in the same pull request. Keeping old code working only starts at the public release.

**Every game is checked on real Roblox.** Besides the tests off Roblox, each game runs in a real Roblox place through Open Cloud's Luau execution (in beta), so "it runs on Roblox" is checked without you opening Studio. Its speed is measured there too, since native code runs only on servers and Android.

**Every game names the pains it removes**, by number from the pain list, so progress shows against the list.

**A state file the coordinator can read.** The coordinator can't see the repository, but it can read the project files. So every thread that merges work updates `rivet/state.md` there: the cheat sheet of Rivet's forms, recent decisions with dates, and what is running. The coordinator answers from it and says how old it is. A copy of this plan sits beside it, at `rivet/plan.md`, for the same reason.

### Seeing Rivet and saying what you think

So you can see how Rivet looks and works at any time, without being asked anything:

- **A tour you can comment on.** `language.md` is mirrored into a doc after every change. Comment on any line to say you don't like it. The next thread picks the comment up.
- **What changed, as code.** The daily note shows each change to how Rivet looks as a before and after, so nothing changes quietly.
- **Rivet beside Luau.** Each finished game comes with a short page showing its key lines in Rivet, the Luau Rivet writes, and the hand-written Luau for the same thing.
- **Mistakes and what Rivet says.** Each game adds a few common slips, such as a typo in a field name or a missing case, with the error Rivet gives for each. You see how it feels to get something wrong.
- **A playground.** From game 2 on, a page where you type Rivet and see the Luau it becomes, right in the browser.

**When you push back,** Claude changes it. If Claude thinks the choice really was better, it shows why once, with the two versions of the same code side by side. Then it does what you say.

An entry in `decisions/` looks like this (an example, not a real pick):

```
2026-12-20  A list counts from 1
  before:  enemies[0]
  after:   enemies[1]
  why:     Roblox's own lists count from 1, so values pass through unchanged.
  undo:    easy, until game 3
```

## The sheet

Rewritten from the owner's goals on 13 December 2026. Only the owner changes it.

**What Rivet is.** A language made for Roblox games. The things every game is built from are part of the language, not libraries you wire up by hand: entities and their step, server and client, remotes, saved data, cleanup and tests. Each feature starts from a problem game code has, and takes the best answer from any language. Rust and Alloy are strong sources of ideas, beside other languages and Roblox's own libraries. Neither is the base, and no answer is taken from either without being weighed against its rivals on game code. The syntax is designed for the whole language at once, so no form blocks a later one. It compiles to Luau that is as fast as it gets.

**Why.** The owner's words, 11 November: "Luau is a pain for experienced developers to write easily write great game code, maintain it, test it." Rivet makes all three easy: writing game code, keeping it working as the game grows, and testing it.

**Who it is for.** The owner, for now. Later it goes public, for every Roblox developer who wants it. It is aimed at people who already program well, not at beginners. It may take some learning, but once they know it, Rivet's own forms should never get in their way day to day.

**Hard limits.** A choice that breaks one is out.

1. **Same behaviour at every optimization level.** An optimization may make a game faster or smaller, never different: the same results, the same order of effects, the same mistakes caught. Errors should name the line in the Rivet file, through a line map rather than by keeping the Luau's layout, so this never blocks a big optimization. Where an optimization makes the exact line impossible, the optimization wins and the error names the nearest line it can.
2. **As fast as possible.** Rivet's Luau is never slower than extremely optimized, safe and reliable hand-written Luau doing the same work with the same checks. And the compiler keeps looking for ways past it: everything an expert does by hand, plus what only a compiler can do across a whole game, like specializing generic functions, inlining across files, choosing data layouts and removing checks it proves never fire. Checks that catch real mistakes stay. Where Rivet is only even, that is today's result, never proof that nothing faster exists, and the search comes back to it.
3. **Scales to big games.** 50,000 entities at 60 steps a second, interpreted and native. And a full server: as many players as Roblox lets one server hold, where the server's step and the bytes sent to each player are no more than careful hand-written Luau of the same game needs.

**What makes one option better than another**, in no order. Each choice is judged as a whole, on the same game code, and its reason is written in one line:

- **It reads clearly.** Someone reading the line knows what it does.
- **It catches mistakes early.** A compile error beats a stop at the line, which beats a wrong result.
- **It makes real game code easier to write, change and test.**
- **It is smooth every day.** No fighting the compiler, clear errors, good editor support.
- **It is consistent.** One idea, one form.
- **It leaves room for later forms.** It uses up no symbol, word or grammar spot that a later feature will need, checked against the list of forms Rivet will likely need. Luau's `f<<T>>()` is the warning.
- **It is fast to run**, in time, memory and bytes sent.
- **It is quick to type.**

**Not a reason on its own:** "Rust does it", "Luau does it" or "we did it before". Rust is where the search starts, not a template.

**What changed from the old sheet:**

- The criteria have no ranking and no weights. A ranking is a mechanism, and it would need ever finer rules to work.
- Writing, changing and testing game code is named plainly, because that is your "why". "It leaves room for later forms" is new.
- The two speed criteria became one, since limit 2 already guards speed.
- The readings, the sheet questions and the rule to compare every choice with Alloy are gone.
- **15 December, by you:** limit 3 also counts a full server, its players and what each is sent, for games with very many players in one server.
- **15 December, by you:** limit 2 is "as fast as possible". It said Rivet beats the best hand-written Luau, which can't hold for good: a person can write by hand anything Rivet writes. Now the hand-written Luau is the floor, and the search for more never ends.

## Luau's pains: what Rivet has to answer

The list every Rivet feature is judged against. Each game should make some of these go away. Luau facts are from the old project's platform notes, which cover Luau 0.750 and Roblox release 750. Add any pain you hit. How much code each pain takes and how many bug fixes it caused, per kind of project, is in [research/pains/ranking.md](research/pains/ranking.md).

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

Pains 41 to 67 were found on 14 December, after the first 40, in DevForum's most-liked topics, the projects no pain covered, the fixes no pain matched, Luau's RFCs and our own games. They are ranked with the 40. Where each was found: [research/pains/new-pains.md](research/pains/new-pains.md).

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

Found on 15 December by the large games' studies of their kinds (step 22), each in [research/large-games/](research/large-games/README.md).

68. The server can't see the world as a shooter saw it: Roblox keeps no history to rewind, so hits are judged by hand-tuned distances against where players are now.
69. Code run every frame that forgets the frame's length plays differently at each frame rate.
70. Maps and items made by others run against a game's own code, and a change to it breaks them.
71. A step that must run at a fixed rate is counted by hand: frame events come 30 to 240 times a second, so a physics model keeps its own clock and divides it, and Roblox's fixed step (`BindToSimulation`) is only reached through Luau.
72. A control read from keys is all or nothing, so flying, driving and anything steered ramps it by hand.
73. What each player is sent is picked by hand: a grid of who is near, kept up to date, and each send filtered by it, or every player is sent everything.
74. Only what changed since a player last heard is worth sending, and finding it is written by hand: each player's last copy kept, compared and cleared.
75. A simulation meant to come out the same everywhere, for replays, lockstep and tests, has no help: floats, Roblox's random numbers and a map's order of keys each break it quietly.

## Using the collected projects

The old project collected about 550 open-source Roblox repositories, from Wally, pesde, Ember and the Roblox OSS Community Discord, with counts for each. They carry over. They can be used six ways:

1. **Rank the pains by real code.** Across all of them, grouped by kind (games, libraries, frameworks, tools), count how much code goes to each pain: `nil` checks, hand-written remote validation, Maid or Janitor cleanup, data store retry loops, metatable classes. Done 2026-12-14: [research/pains/](research/pains/README.md).
2. **Find the bugs people actually fixed.** Read the commits whose messages say "fix", and sort them by pain: a `nil`, a leak, a race after a wait, a bad save. That shows which pains cost real bugs, not only lines. Done with step 1, in the same ranking.
3. **Find the forms that are used most.** Method calls, table literals, closures and loops get counted. The forms written most often should be the clearest and shortest.
4. **See what the community already built for each pain.** Every library in the collection that answers a pain is read, not one per pain or a chosen few, since libraries differ a lot. They are compared side by side on design, speed (benchmarked by us) and reliability (tests, bug history, upkeep). Each is a rival answer, and together they show what game developers reach for.
5. **Judge the syntax on real code.** The syntax map's families are written over real snippets, not only our own games.
6. **Set the speed bar.** For each kind of work, such as networking, entities or number crunching, the candidates in the collection are benchmarked by us, and the fastest becomes the "extremely optimized Luau" that Rivet must never be slower than. Reputation picks nothing.

**A gap to fill first:** the scan never read npm, where roblox-ts packages live under `@rbxts`. So Flamework, the most used roblox-ts framework, and the rest of that ecosystem are missing. The setup step adds npm's `@rbxts` packages to the collection, with the same counts.

Only licensed code is ported or copied. Code without a license is only counted.

The setup step runs ways 1 and 2, so the pain list comes ranked by evidence before the syntax map starts.

## What carries over

- **The test games.** The ported real code (Vesteria's damage, Chickynoid, JECS and others), as targets the new compiler must run.
- **The tools that work.** The Luau build and test runner, the 50,000-enemy benchmark and its hand-written Luau.
- **Platform facts.** The platform log and the gotchas, such as Luau calling `__eq` when a table is compared with itself.
- **A one-page [lessons.md](lessons.md)** with what went wrong, so it does not happen a third time.
- **The Alloy notes**, read again at Alloy 0.2.1 before any feature is taken from it.

None of the owner's old answers and none of Claude's picks carry over. Every form of Rivet is chosen again, fresh, as each game needs it.

## What is dropped

- The owner's old answers and Claude's picks, sure or not.
- Pick notes, pages, fresh reviews, the daily blind look-back, the 70-row queue, `tried/` tags.
- Stand-in headers on game files. The old wave round opens with 60 lines of them before any code.
- Measuring memory and frames on every branch. Once per game is enough.
- The 43,000-line compiler. The new one is written fresh, one game at a time. Old code is copied in piece by piece only where it fits.
- The old repository is left as it is, read-only, as a record.

## The first steps

**0. Done by the owner on 13 December.** The repository `rivet-lang`, a new project for it, and the old threads and scheduled tasks stopped.

**1. Setup (about two days).** The new repository gets the short method, the new sheet, an empty `language.md` and `decisions.md`, the carried-over tests and tools, and a command that turns `.rivet` files into a place file for Studio. Within the first two days, a walking skeleton runs: a three-line Rivet program compiled, built into a place and run on real Roblox through Open Cloud. Every later step widens that pipe. The compiler is laid out for speed from day one, as source, parser, typed program, optimizer, then Luau writer with its line map, written up by Claude in a short note.

**2. Evidence (a few days, beside setup).** Add npm's `@rbxts` packages to the collection. Rank the 40 pains by how much real code and how many bug fixes each costs. Read Alloy 0.2.1 and Flamework again. All of it runs in parallel threads.

**3. Syntax map (about a week).** List every form Rivet will likely need, the game forms included. Write two or three complete syntax families over the same game code, ours and real snippets. Mark where each family blocks something later. Claude picks one, shows you the families side by side, and you can overrule. The map then lives on inside `language.md`: each form is either built, shown as working code, or planned, shown as a sample line. The planned sample lines are parser tests, so a new form that clashes with a planned one fails a test, and any thread that meets a new likely form adds its sample line.

Combinations are covered three ways, not only by examples. **The grammar is written down formally** and checked by a parser tool that reports every ambiguity, which covers every combination, not a sample. **Generated nesting** puts every form inside every other form, prints it and parses it back, and must get the same tree. **Real code** from the collection, written in each family, catches combinations that parse fine but read badly.

While the map runs, the compiler's back half is built: types, the optimizer, the Luau writer, the line map and the build. Only the parser waits for the map, so game 1 follows right after it.

**4. Game 1, Coin field (3 to 5 days).** Players walk around, touch coins, and a leaderboard counts them. Coins come back after a few seconds. About 150 lines of Rivet. You open the place and play it.

**5. Game 2, the wave defense round.** Enemies walk a path, turrets fire, players place buildings, coins are saved. Written fresh. The 50,000-enemy speed check is read here.

**6. Games 3 to 10. Done 14 December.** The arena, a lobby that runs matches, saving progress and the screens, then games picked by the highest-ranked pain no game had answered yet: Beacons (tests written in Rivet), Lanterns (`Result`, `try`, `?.` and `rivet fmt`) and Harbor (whole numbers, generic functions, and errors that name their Rivet lines). Each is a place you play. After game 10, the only pains left in the top 20 are tools, which no game can answer.

## The next part: to Rivet's first version

Written 14 December, when steps 0 to 6 had taken about 7½ hours instead of the weeks guessed. A step says what done looks like, never how long it takes.

### The finish line

Rivet's first version is done when you would rather write your next real game in Rivet than in Luau. That is true when four things are:

1. **A whole game is built in it.** A round-based team game: a lobby, two teams, weapons and abilities, many projectiles, the screens, saving and a purchase. A few thousand lines, played on real Roblox.
2. **You can work in it day to day.** Your editor colours Rivet, shows errors as you type, completes names and jumps to where a name is made. One `rivet` command builds, syncs to Studio while you edit, and runs tests without Studio.
3. **It is as fast as possible.** Never slower than the best hand-written Luau, and ahead of it wherever a compiler can do more. "Best" means the fastest code for the same work in the collected projects, timed by us.
4. **Each of the 20 worst pains is answered**, or has a written reason why not, by [the ranking](research/pains/ranking.md).

The sheet stays as it is. After the first version, Rivet stays private until you say otherwise.

### The steps

Three tracks run side by side, because their work doesn't touch the same files: the whole game, the tools, and speed. Step 13 started once the whole game was built, without waiting for the speed work, since step 12 can't finish for screens as first written.

```
Track 1: the whole game     Track 2: working in Rivet     Track 3: speed
  7. The whole game           8. The rivet command          11. Set the speed target
                              9. The editor extension       12. As fast as possible
                             10. Packages
                  \                  |                  /
                      13. Rivet's own framework
                      14. Your turn
                      First version done
```

**Track 1, the whole game**

**7. The whole game.** Game 8, Beacons, grown into the round-based team game above: more weapons and abilities, many projectiles, the full screens, and a purchase with Robux. A few thousand lines, in many files. Done when: two test players on opposite teams play a whole match on real Roblox, and a test purchase gives its item exactly once. **Done 14 December** (PR 39): `examples/beacons`, with four weapons, four abilities, relays, turrets, a lobby, a board, a shop and a Robux coin pack; a whole match and a purchase pass on real Roblox (`tests/roblox/run.py beacons`).

Small games, each picked by the highest-ranked pain still open, run beside it, as games 8 to 11 did. With the top 20 answered, they take pains from rank 21 down. They are where new ideas come from. What one adds also lands in every large game that does its job (step 22), and is condensed after every five games ("Ideas first, then condensed", below).

**Track 2, working in Rivet day to day**

**8. The `rivet` command.** One command that builds a game, syncs it to Studio while you edit, and runs its tests. Rojo and Lune are no longer needed. Answers pains 30, 33 and 35. Done when: you change a line, save, and see the change in Studio without doing anything else. **Built 14 December:** `rivet dev`, with Studio's own Script Sync, and Rivet's own place files; you try it in Studio. **Changed 15 December:** Script Sync is gone. Rivet's own Studio plugin, which `rivet setup` and `rivet dev` put in, connects by itself to the `rivet dev` of the place's game, with nothing to set up in a place, and brings packages' text and models too.

**9. The editor extension,** for VS Code first. Colours, errors as you type, completing names, jumping to where a name is made, and renaming, on Rivet's own language server. The colours come from how the compiler reads the code, so they always match the language. Answers pain 32. Done when: you open a game in your editor, type a mistake, and see the error under it before you save. **Built 14 December:** `rivet lsp` and the VS Code extension in `editors/vscode`, checked in VS Code itself, run headless; you try it in your editor.

**10. Packages.** `rivet` adds a community Luau package, or a Rivet one, to a game with one command. Answers pain 34. Done when: a game uses a package added that way, and its tests pass. **Built 14 December:** `rivet add`, from Wally's registry, a folder or git; game 13, Hedge, uses daemon6109/astar-pathfinding added that way, and its tests pass off Roblox and on it. **Grown 14 December:** pesde's registry, generic package functions and types (sleitnick/signal's `new`), packages' data and model files, and Rivet packages with packages of their own; tests/cases/kits uses all of them, off Roblox and on a real server.

Threads can't open Studio or your editor, so they prove steps 8 and 9 with their own tests and land them. You try them when you have time.

**Track 3, speed**

**11. Set the speed target.** For each kind of work, such as entities, networking, screens and number crunching, the fastest code in the collected projects, timed by us, becomes the target. Done when: each kind has a target in hand-written Luau that does exactly what the Rivet version does. **Done 14 December:** [bench/targets/](bench/targets/README.md). Code by hand beats every library in the collection in all four kinds, and Rivet in all four on Roblox.

**12. As fast as possible.** The compiler writes faster Luau until Rivet is at least even with each target, then keeps going ("The speed search", below). Done when, for the first version: Rivet is ahead of or even with every target in the middle of nine runs, interpreted and native, off Roblox and on it. Even means within the runs' own spread. On screens nearly all the time is Roblox's own calls, which the target makes as few of as the job allows, so even may be the most there is today. **15 December:** ahead on entities, networking and number crunching, off Roblox and on it. Screens are not done: on Roblox a shop is 9% slower than the target and a price 5%, a label even ([bench/targets/](bench/targets/README.md)); no pull request has worked on screens since PR 109.

**After the three tracks**

**13. Rivet's own framework.** What the games each wrote again, such as start-up, players joining and leaving, rounds, teams and cleanup, moves into a framework written in Rivet, or into the language where the compiler can check it or make it faster. Answers what is left of pain 24. Done when: every game built so far is rewritten on it, each one shorter, with the same tests passing. **Done 15 December** (PR 114): `framework/`, with `player struct`, `@leaderboard` and `list.sort` in the language; all 20 games rewritten on it, 15,944 lines to 15,415.

**14. Your turn.** You write a small game of your own in Rivet, in your editor, with the tools above. What gets in your way becomes the next list. Done when: you say so. That is also the finish line's real test.

### Alongside, each part before the step that needs it

- **What Roblox and Luau ship,** asked of every change: what can Rivet do with this? See "Keeping up" below.
- **Roblox Archives (`.rbx`),** the new place format ([announcement](https://devforum.roblox.com/t/5027517), [spec](https://create.roblox.com/docs/format/rbx)). From mid-January 2027, places are saved to the cloud as archives by default, so the download of your test place must handle them before then. `rivet` could write archives itself.
- **Every library for every pain,** compared group by group, as `research/` does.
- **The speed search,** which never ends. It looks where the time goes: each large game's three hottest spots, profiled, and every target where Rivet is only even or behind. For each spot it writes several versions of the Luau, times them all, keeps the fastest, and teaches the compiler the rule. It looks first where a compiler sees more than a person: every caller of a function and every use of a field across the whole game. Facts about what is cheap come from Luau's and Roblox's own source and our runs, never memory. It counts memory, garbage, bytes sent, load time and a full server beside time. A trick an expert would also write by hand goes into the hand-written target too, so "ahead" always means ahead of the best by hand.
- **Rivet's own screens, timed** on the same jobs as the screen libraries in [research/screens.md](research/screens.md). One risk to check: when one row of a list changes, Rivet makes the whole row again.
- **Which forms real code uses most,** so the most-written forms are the clearest and shortest. Before step 7 ends.
- **The syntax tried on more real code** from the collected projects, not only on our own games. Before step 7 ends.

### Ideas first, then condensed

Each game meets a pain and may add a form for it, judged on its own. That is how new ideas come, and an idea is judged better once games use it than on the day it is born. But nothing condensed the first 235 decisions, and by game 20 there were seven kinds of struct with different words for the same things (`Garden.of(player)` and `on Garden.loaded`, but `Ready.of(player)` and `on Ready.added`). So after every five games, one thread lays every form in `language.md` side by side and condenses what says one idea, with these questions as its checklist:

1. Is one idea said with different words?
2. Does one word mean two things, as `.of` and `.add` do today?
3. Does a plain-looking line do something big, as `seed_pack()` on a client opens a purchase prompt?
4. Does a form bring its own list of "can't"?
5. Does only one game use it?
6. Does a name secretly change what code does, as `fn next` does for `for` and `walk` or `idle` for an asset struct?
7. Is the compiler doing what a function in Rivet's framework could do, which the compiler need not see to catch a mistake or make it faster? Where only the compiler can check it today, what building block would let Rivet code say the same, as `impl` for a Roblox class would let `entered` be the framework's? That block becomes work, not a reason to keep.

The questions say where to look, never what to do. Nothing is condensed by force, and nothing is kept by default:

- **Both answers need the same proof.** Two forms are merged only when they are one idea and the merged form reads at least as well in every game that uses either. Two forms a question flagged stay apart only when the game code shows why. Either way, the pass shows that game code, the large games' first, beside how it would read the other way. A line of why alone is not enough.
- **What a reader has to learn is a cost.** Each form is one more thing to learn before a game reads easily, and the sheet asks that Rivet's own forms never get in the way day to day. It is weighed beside how each game reads, and never wins alone.
- **A form no game uses comes out** of the language and language.md until a game needs it. Its decision says what it was, and git keeps the code, so bringing it back is cheap. Step 20's standard parts are exempt: every language ships them.
- **Every pass looks at the whole language,** not only what came since the last. What an earlier pass kept is evidence, never a lock: the large games may show what small games could not.

A pass may change nothing, as long as every keep is shown on game code.

Each change is a decision with its before and after, and the games, tests, docs and `docs/style.md` are rewritten with it (step 21's `rivet fix` makes this cheaper). Done each time when every form has been looked at beside all the others on the large games' code, you get one note with every change as before and after, and every test passes. The first two passes, on 15 December, changed four small things and merged no two forms: they wrote a line of why for each keep, the second looked only at what was new, and both had only small games to look at. The third pass comes once the first large game (step 22) builds and plays, so it has a game of real size to judge on, without waiting for the rest of steps 22 and 23; after it, every five games again.

### So the map never runs out

- **Work that is found becomes work.** The watch, and any thread that finds work it won't do itself, writes it under "Start now" in the state file. The coordinator starts a thread for each.
- **The coordinator watches the end of the map.** When every step left is already running, it tells you once and asks for the next part. It never invents the next step itself.

## The part after: what every language ships

Written 15 December, from [research/product](research/product/README.md). The pains ask what hurts in Luau; this asks what ten toolchains (Rust, Go, Gleam, Zig, TypeScript, Deno, Dart, roblox-ts, Roblox's own and the community kit) and eight languages ship that Rivet doesn't, ranked by how many of the collected Roblox projects were built to do it and how much DevForum asks for it. You asked for `rivet setup`, `rivet new` and `rivet update` though every toolchain ships them; nothing on this list should need asking for again.

These steps run beside step 14, since step 14 is you trying Rivet as a whole product. The part is done when every item in [the ranking](research/product/ranking.md) is built, or has a written reason why not.

**15 December:** every step was built the same day; each names its pull requests. Each step's "Done when" was then checked against what merged, and `research/product/rank.py` ran again: 31 of the 33 product items are built, npm's roblox-ts packages have a written reason why not, and only game passes and badges are left (P27), for the first large game that sells or gives one. All 16 language features are built. Steps 15 to 21 are done.

### The steps

Seven steps, each a thread, side by side where their files allow. Inside a step, the order is the ranking's, except what you asked for, which comes first.

```
15. Get Rivet and keep it current     17. Learn Rivet           19. Studio both ways
16. Start a game and ship it          18. The editor, the rest   20. The language's standard parts
                        21. Move to Rivet, and try it
```

**15. Get Rivet and keep it current.** `rivet update` (you asked; being built in "Refresh rivet.exe and the VS Code extension"), Rivet installed by one line rather than a zip unpacked by hand, `rivet --version` naming a numbered release with notes, a game's `rivet.toml` naming the Rivet it needs, and builds for macOS and Linux beside Windows. Done when: one line installs Rivet and the extension on a fresh machine, `rivet update` moves it from one numbered release to the next, a game that needs a newer Rivet says so, and CI builds and tests Rivet on Windows, macOS and Linux. **Done 15 December** (PRs 115, 123 and 151): the one line, from a fresh home on Linux with VS Code 1.151.0, put in Rivet 0.2.204 and its extension; `rivet update` moved 0.2.200 to 0.2.204; a game whose `rivet.toml` asks for 0.3.0 says "run `rivet update`"; every merge builds and tests Rivet on Windows, macOS and Linux, where the same one line and `rivet update` run too.

**16. Start a game and ship it.** `rivet new` with several starting points (you asked), a CI workflow it writes that installs Rivet, checks and tests, and several places of one game in one project sharing code. Done when: each starting point builds and its tests pass, its workflow is green on GitHub, and a game of a lobby and a match builds both places from one project. **Done 15 December** (PR 128): each of the four starting points, pad, obby, round and lobby, builds and its tests pass with Rivet 0.2.204; the lobby builds both places; each workflow passes, run step by step as GitHub runs it, Rivet installed from the release (`tools/run-workflow.py`, every pull request). That run stands for GitHub's: you are out of private Actions minutes for a few weeks (15 December), so no game repository was made to run it there.

**17. Learn Rivet.** The guide and reference ("Write Rivet's documentation" is writing them), doc comments shown on hover and `rivet doc`, a page for every built-in and for Roblox's API as Rivet types it, docs and tools a coding agent can use, and error codes with `rivet explain`. Done when: hovering a function shows the comment above it, `rivet explain` prints an error's page by its code, and a coding agent given only the docs writes a game that builds. **Done 15 December** (PRs 122 and 131): hovering `orb_damage` shows its comment, in `rivet lsp`'s tests and in VS Code's; `rivet explain flow` prints its page; an agent given only the docs and `rivet` wrote a 184-line game that `rivet check` passes.

**18. The editor, the rest.** Studio opened on the game and played from `rivet` or the editor, Rivet in editors beyond VS Code and coloured on GitHub, quick fixes from each error's own fix, signature help, inlay hints and an outline, Studio's output linked to Rivet lines, and breakpoints in Rivet lines. Done when: one command opens Studio on the game and starts a playtest, an error's fix is one click in VS Code, and the same language server works in a second editor. **Done 15 December** (PRs 125 and 137): `rivet play` opens Studio on the game and starts a playtest; VS Code's test applies an error's own fix in one step; the same `rivet lsp` runs in Neovim, headless, on every merge. You try `rivet play` in your own Studio when you next play, as for steps 8 and 9.

**19. Studio both ways.** Studio plugins written in Rivet, what is built in Studio saved back to the project, images, sounds and meshes uploaded from files with their ids written into code, products and passes made through Open Cloud (already under "Start now"), and a player's saved data read and changed from the command line. Done when: a plugin written in Rivet runs in Studio, a part moved in Studio shows in the project's files, and a sound uploaded by `rivet` plays in a game by name. **Done 15 December** (PRs 127, 141 and 143), on real Roblox servers, since threads can't open Studio: `examples/tidy`, a plugin written in Rivet, runs its 6 checks with Studio's services stood in for; Roblox writes out a moved map and `rivet dev` puts the move in `place/`; a sound uploaded by `rivet assets` plays by name. You see them in Studio itself when you next open it. Products are made through Open Cloud; game passes and badges wait for the first large game that sells or gives one.

**20. The language's standard parts,** in the ranking's order: type aliases, printing and interpolating any value, `find`, `contains`, `map`, `filter` and `pop` on lists, bounds on generic types with traits beside them, `assert`, methods on enums, labelled `break` and `continue`, sub-lists by range, structs equal by value and as map keys, functions that take any number of values, structs taken apart into names, Luau's library typed as Luau types it, and operators on your own structs. Traits come beside bounds, ahead of their place in the ranking: bounds need them, and some kinds of struct, and the method `for` needs to be named `next`, may become traits. Each is one entry in decisions.md and a form in language.md. Done when: each is built or has a written reason why not, and the 19 find loops and 77 enum-matching functions in our games are written with them. **Done 15 December** (PRs 129, 135, 148, 152, 156, 159, 163, 169 and 171): each is built, with its decision and its form in language.md. Of the 19 find loops, two in the games stay loops because they walk a tag struct, which is no list, and two in the Vesteria port keep its original's shape. Of the 77 enum-matching functions, 67 are methods; the rest live in the file that draws or places the case, since a method is written inside its enum and `impl` from another file comes with step 23.

**21. Move to Rivet, and try it.** Luau converted to Rivet, Luau code requiring Rivet's with its types, packages updated and listed when out of date, Rivet packages published for others, a REPL, code changed while a playtest runs, `rivet bench`, screens seen without playing, `rivet fix` when a form changes, and roblox-ts packages from npm. Done when: a Luau game from the collection converts to Rivet that builds and plays as before. **Done 15 December:** PR 140 converts simple-game, which builds and plays as before; PRs 124, 130, 145, 149, 161, 165 and 166 built the rest, and roblox-ts packages from npm have a written reason why not (PR 165).

## The part after that: large games of every kind

Written 15 December. Rivet's games are about 800 lines each, and the largest, Beacons, is 2,557. The 21 Luau games in the collection average about 13,000. The rarer forms never meet: entity structs, trades, products, value structs and `defer` are each in one game, and no game has two of them. A small game shows a form where it helps, on its own. It can't show how the forms work together, or what a game of real size asks of the language and the tools. The sheet asks for both: code that keeps working as the game grows, and no form that gets in the way day to day.

One large game isn't enough either. You, 15 December: "Vesteria is something completely different from a high fidelity flight simulator and that is also completely different from a shooter." Each kind of game leans on different parts of Rivet: where its state lives, what runs every frame, how much it saves, how it is split into files.

The kinds come from the games you plan to make with Rivet ([research/large-games.md](research/large-games.md): your list of about 90 games, 15 December), sorted by what each needs from it, and from your aim: very many players in one server, and one day a combined-arms game at very large scale, "like DCS + Squad + Arma + Warthunder + Sea Power + Escape from Tarkov".

**22. The large games.** Several, each the size of a real game, each a different kind, built on a different architecture. Where the collection has a licensed game of that kind, it is ported whole with `rivet convert` and rewritten in Rivet's forms, as docs/style.md writes them. Claude didn't write it to show a form, so it shows what real code needs. Where none exists, Claude writes one, and its list of features is written first, from what real games of its kind do, before any Rivet, so the game isn't picked to fit the forms. Each is its own thread:

| Kind | Your games like it | Leans on | From |
|---|---|---|---|
| Combined arms at scale | DCS, Squad, Arma, War Thunder, Sea Power, Tarkov, PlanetSide 2, Foxhole | as many players as one server holds, a huge map streamed in, vehicles on land, sea and air, ballistics, work spread over cores | written, and grown in stages: each other large game hands it the part it built |
| Tactical shooter | Counter-Strike, Rainbow Six Siege, Call of Duty, Insurgency, Redliner | a client that predicts, the server judging hits as the shooter saw them, rounds | Traitor! ported (round-based hidden roles, MPL-2.0, about 39,000 lines), then a competitive mode written |
| Vehicle simulation | DCS, VTOL VR, Flyout, iRacing, Assetto Corsa, Kerbal Space Program | physics and arithmetic every frame on the client, what the server trusts, joysticks and wheels | written: a flight simulator first |
| Strategy | Age of Empires 2, StarCraft 2, Total War, Empire at War, Crusader Kings 3 | thousands of units, pathfinding, sending many units' state, a simulation that stays the same everywhere | written |
| Automation and building | Factorio, Industrialist, Minecraft, Cities Skylines | huge numbers of placed machines stepped together, big saved worlds | Miner's Haven ported (a tycoon of placed machines, Apache-2.0, about 19,000 lines), then grown |
| Survival and co-op | The Forest, Subnautica, DayZ, Left 4 Dead, Deep Rock Galactic, Helldivers 2, Lethal Company | hordes of enemies, crafting, inventories, a world that keeps what players did | Zombie Strike ported (co-op shooter, MPL-2.0, about 37,000 lines) |
| Melee and action combat | Chivalry 2, Mount & Blade 2, Elden Ring, Deepwoken, The Strongest Battlegrounds, Brawlhalla | hitboxes timed to animations, combos, many fighters near each other | written |
| VR | Boneworks, Blade and Sorcery, Pavlov, Onward, Into the Radius | hands driven by physics, headset and controller input, comfort | written |
| MMO and RPG | World of Warcraft, RuneScape, Star Wars: The Old Republic, Kingdom Come, Fallout | saved data, many systems and files, quests, screens, many places of one game | Vesteria ported (fantasy MMORPG, Apache-2.0, about 54,000 lines) |

**First, what their makers struggled with.** You, 15 December: "each game probably had or still has their own difficulties during development and implementation and execution. It's probably worth learning those pain points since those are valuable discoveries." So before a large game starts, its thread studies the games of its kind in research/large-games.md: post-mortems, conference talks, developer blogs and patch notes, and for the Roblox games, their developers' DevForum posts, which come first since they met the same engine. Each difficulty is written with its source, whether it holds on Roblox, and what Rivet could do about it. One that Rivet could answer joins the pain list and the game's feature list; one only Roblox can fix goes to the platform watch.

Social places built by their players, like VRChat and Rec Room, can join later. Today Rivet has no form for several things these need: work spread over cores (Roblox's Actors), a world streamed in around each player, moving players between servers and places, and VR. Each comes in when the first large game needs it, as any form does.

A new form lands in every large game that does its job, in the same pull request or the next. Each large game's compile time, `rivet check` time and the editor's response on it are measured beside its speed, and, where it is played by many, a full server's step and the bytes each player gets (limit 3). Done when, for each: it builds into its places, plays as the original does (or as its feature list says) on real Roblox, its tests pass, and no Luau is left in it that Rivet can write. A kind of game none of them covers can join the list later, with the reason.

**23. Blocks that let forms leave the compiler.** The second condensing pass found why forms pile up: `entered`, `players` and `Players.entered` are the compiler's because Rivet code can't add to Roblox's classes, and `every` and `trade` because only the compiler can check `until` and "can't wait". Rust gives a library the same power through building blocks: `impl` for a type it doesn't own, lifetimes, and traits such as `Send`. Build Rivet's: `impl` for Roblox's classes, and a way for Rivet code to say "lasts until" and "can't wait". Then each form they let leave moves into the framework, where it reads as well in the large games. Done when: each of those forms is the framework's, or the large games' code shows why it stays.

## Rivet's own framework and tools

**Rivet's own framework.** Rivet gets its own framework, the one that fixes what Knit and Flamework get wrong. The open question is where the line sits: what goes into the language, which the compiler checks and speeds up, and what goes into the framework, written in Rivet, which is easier to change. The games decide it, one part at a time, and the syntax map keeps room for both. Step 13 builds it.

**Rivet's own tooling.** The same goes for the rest of the tools: one `rivet` command that builds, syncs to Studio, builds a place file, runs tests off Roblox, formats, lints and manages packages, plus Rivet's own language server. Steps 8 to 10 build them; they no longer wait for a game to need them. Until then a community tool, such as Rojo, stands in, and is marked as a stand-in. A stand-in never shapes Rivet: Rivet decides its own project layout, and the compiler writes a build folder and the stand-in's config from it. Nobody writes Rojo files, and replacing Rojo changes nothing in a game's source.

## Keeping up with Roblox, Luau and the community

The platform watch ([platform/watch.md](platform/watch.md)) asks one question of every change: what can Rivet do with this? It runs every day and reads:

- **Roblox:** release notes, DevForum announcements, Creator Hub docs, Open Cloud APIs and RDC.
- **Luau:** releases, RFCs open and merged, and Lute.
- **The community:** new versions of the tools Rivet stands in for or competes with (Rojo, Wally, pesde, luau-lsp, Alloy, roblox-ts and Flamework), and new or changed libraries that answer a pain.

Each item is sorted by what it changes for Rivet:

- **Now possible:** something Rivet or its tools could not do before, such as an Open Cloud API that lets the `rivet` command publish a place, a Studio sync API our own sync tool could build on, or `SerializationService` for saving.
- **Faster:** a Luau or native-code change that lets the compiler write faster Luau, or that moves the speed bar.
- **A pain eased or added:** an entry on the pain list that Roblox fixes, or a new one.
- **Breaks:** something deprecated or changed that Rivet, its tools or a game relies on.
- **A rival moved:** a new version of a tool or library Rivet compares against, read again before it is next used.

Every item gets its own line, read from its own page, never a row of several. What breaks, opens something or makes Rivet faster is written as a task under "Start now" in the state file, and the coordinator starts a thread for it. A breaking item names its deadline. The rest go into the platform log.

A one-time sweep asks the same question of the past: every Luau release and RFC in Luau's whole public history, every Roblox announcement and release note since January 2022, and today's Open Cloud and engine docs. The watch filed Roblox Archives as "Nothing yet" on 12 December; the sweep is there so other items like it get a second look.
