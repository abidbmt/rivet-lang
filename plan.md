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

1. **One goal at a time: the next game you can play.** A game is a few hundred lines of Rivet, built into a place file you open in Studio.
2. **Claude makes the small choices** and writes each as one entry in `decisions.md`. No branches, pages, pick notes, reviews or look-backs.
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

An entry in `decisions.md` looks like this (an example, not a real pick):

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
2. **Faster than the best hand-written Luau.** At minimum, Rivet's Luau beats extremely optimized, safe and reliable hand-written Luau doing the same work, and the aim is as fast as it gets. Checks that catch real mistakes stay. The compiler removes the ones it can prove never fire.
3. **Scales to big games.** 50,000 entities at 60 steps a second, interpreted and native.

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

## Using the collected projects

The old project collected about 550 open-source Roblox repositories, from Wally, pesde, Ember and the Roblox OSS Community Discord, with counts for each. They carry over. They can be used six ways:

1. **Rank the pains by real code.** Across all of them, grouped by kind (games, libraries, frameworks, tools), count how much code goes to each pain: `nil` checks, hand-written remote validation, Maid or Janitor cleanup, data store retry loops, metatable classes. Done 2026-12-14: [research/pains/](research/pains/README.md).
2. **Find the bugs people actually fixed.** Read the commits whose messages say "fix", and sort them by pain: a `nil`, a leak, a race after a wait, a bad save. That shows which pains cost real bugs, not only lines. Done with step 1, in the same ranking.
3. **Find the forms that are used most.** Method calls, table literals, closures and loops get counted. The forms written most often should be the clearest and shortest.
4. **See what the community already built for each pain.** Every library in the collection that answers a pain is read, not one per pain or a chosen few, since libraries differ a lot. They are compared side by side on design, speed (benchmarked by us) and reliability (tests, bug history, upkeep). Each is a rival answer, and together they show what game developers reach for.
5. **Judge the syntax on real code.** The syntax map's families are written over real snippets, not only our own games.
6. **Set the speed bar.** For each kind of work, such as networking, entities or number crunching, the candidates in the collection are benchmarked by us, and the fastest becomes the "extremely optimized Luau" that Rivet has to beat. Reputation picks nothing.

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

**6. Games 3 and on.** The old roadmap's games in order: the arena with networking, abilities and a backpack, a lobby that runs matches, saving progress, the screens, then one whole game. Each is a place you play.

## Rivet's own framework and tools

**Rivet's own framework.** Rivet gets its own framework, the one that fixes what Knit and Flamework get wrong. The open question is where the line sits: what goes into the language, which the compiler checks and speeds up, and what goes into the framework, written in Rivet, which is easier to change. The games decide it, one part at a time, and the syntax map keeps room for both.

**Rivet's own tooling.** The same goes for the rest of the tools: one `rivet` command that builds, syncs to Studio, builds a place file, runs tests off Roblox, formats, lints and manages packages, plus Rivet's own language server. Each is built when a game first needs it. Until then a community tool, such as Rojo, stands in for the first games only, and is marked as a stand-in. A stand-in never shapes Rivet: Rivet decides its own project layout, and the compiler writes a build folder and the stand-in's config from it. Nobody writes Rojo files, and replacing Rojo changes nothing in a game's source.

## Keeping up with Roblox, Luau and the community

The old weekly platform watch carries over ([platform/watch.md](platform/watch.md)), widened from "what changed in Luau and Roblox" to "what changes for Rivet". Each week it reads:

- **Roblox:** release notes, DevForum announcements, Creator Hub docs, Open Cloud APIs and RDC.
- **Luau:** releases, RFCs open and merged, and Lute.
- **The community:** new versions of the tools Rivet stands in for or competes with (Rojo, Wally, pesde, luau-lsp, Alloy, roblox-ts and Flamework), and new or changed libraries that answer a pain.

Each item is sorted by what it changes for Rivet:

- **Now possible:** something Rivet or its tools could not do before, such as an Open Cloud API that lets the `rivet` command publish a place, a Studio sync API our own sync tool could build on, or `SerializationService` for saving.
- **Faster:** a Luau or native-code change that lets the compiler write faster Luau, or that moves the speed bar.
- **A pain eased or added:** an entry on the pain list that Roblox fixes, or a new one.
- **Breaks:** something deprecated or changed that Rivet, its tools or a game relies on.
- **A rival moved:** a new version of a tool or library Rivet compares against, read again before it is next used.

Items that change a choice already made, or open something worth building, lead the next daily note. The rest go into the platform log.
