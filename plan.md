# The plan

Since 28 December 2026. It replaces the plan of 24 December, which is in [the repository as it stood that day](https://github.com/abidbmt/rivet-lang/blob/64c10f42a496594d669f03672eed3206658bf01f91dea0ac8e740515f56d1a63/plan.md).

**The goal: a whole toolkit for making Roblox games,** a language that compiles to Luau, the parts that games share, and tools, and with it games the owner would call excellent, made by one person with agents. It will be called Anvil.
What the games are is in [games.md](games.md), and what Luau makes hard in [pains.md](pains.md).

One game leads, the farm, and grows into the big one. The other six rest.
Eight stages follow each other, and the farm's pieces run beside them:

1. **Make safe, and agree.** A second copy of everything, and rules on one page.
2. **Play and see.** The server that stands in for Roblox gives no wrong answer we know of, and learns to draw.
3. **The new way, tried once,** on one piece of the farm.
4. **Throw away, move, rename.** One tidy repository, called Anvil.
5. **Put the compiler in order.**
6. **The new syntax, first its look.**
7. **What the language can say,** one new thing at a time, each because the farm needed it.
8. **The toolkit.** The tools hidden in the games become commands that every game can use.

The plan in full is not in this repository, since it holds private things. [CLAUDE.md](CLAUDE.md) says where those who work on it read it.

## The sheet

Only the owner changes it.
Written on 13 December 2026; what they changed since is at its end.

**What Rivet is.**
A language made for Roblox games.
The things every game is built from are part of the language, not libraries you wire up by hand: entities and their step, server and client, remotes, saved data, cleanup and tests.
Each feature starts from a problem game code has, and takes the best answer from any language.
Rust and Alloy are strong sources of ideas, beside other languages and Roblox's own libraries.
Neither is the base, and no answer is taken from either without being weighed against its rivals on game code.
The syntax is designed for the whole language at once, so no form blocks a later one.
The owner plans to overhaul it later (26 December: "i plan to make overhaul the syntax in the future anyway").
Until they begin, a new form only has to be good enough to write games with, and nobody rewrites old ones for their looks.
It compiles to Luau that is as fast as it gets.

**Why.**
The owner's words, 11 November: "Luau is a pain for experienced developers to write easily write great game code, maintain it, test it."
Rivet makes all three easy: writing game code, keeping it working as the game grows, and testing it.

**Who it is for.**
The owner.
It may go public one day, for every Roblox developer who wants it, if the owner decides so, and nothing waits for that.
It may take some learning, but once they know it, Rivet's own forms should never get in their way day to day.

**The games.**
Rivet is built for the games the owner wants to make.
The list, [games.md](games.md), shows what such games need.
It is not a set of games to copy, and the owner's may do things no game on it does.

**Quality.**
What a player sees, feels and hears counts as much as what the code looks like.
It is judged by watching and playing, against what this game wants to be.
Other games help to find our faults, but being different from them is not a fault.
What aims to be realistic is measured against the real thing.

**Hard limits.**
A choice that breaks one is out.

1. **Same behaviour at every optimization level.**
   An optimization may make a game faster or smaller, never different: the same results, the same order of effects, the same mistakes caught.
   Errors should name the line in the Rivet file, through a line map rather than by keeping the Luau's layout, so this never blocks a big optimization.
   Where an optimization makes the exact line impossible, the optimization wins and the error names the nearest line it can.
2. **As fast as possible.**
   Rivet's Luau is never slower than extremely optimized, safe and reliable hand-written Luau doing the same work with the same checks.
   And the compiler keeps looking for ways past it: everything an expert does by hand, plus what only a compiler can do across a whole game, like specializing generic functions, inlining across files, choosing data layouts and removing checks it proves never fire.
   Checks that catch real mistakes stay.
   Where Rivet is only even, that is today's result, never proof that nothing faster exists, and the search comes back to it.
3. **Scales to big games.**
   50,000 entities at 60 steps a second, interpreted and native.
   And a full server: as many players as Roblox lets one server hold, where the server's step and the bytes sent to each player are no more than careful hand-written Luau of the same game needs.

**What makes one option better than another**, in no order.
Each choice is judged as a whole, on the same game code, and its reason is written in one line:

- **It reads clearly.**
  Someone reading the line knows what it does.
- **It catches mistakes early.**
  A compile error beats a stop at the line, which beats a wrong result.
- **It makes real game code easier to write, change and test.**
- **It is smooth every day.**
  No fighting the compiler, clear errors, good editor support.
- **It is consistent.**
  One idea, one form.
- **It leaves room for later forms.**
  It uses up no symbol, word or grammar spot that a later feature will need, checked against the list of forms Rivet will likely need.
  Luau's `f<<T>>()` is the warning.
- **It is fast to run**, in time, memory and bytes sent.
- **It is quick to type.**

**Real code to judge on.**
A form is judged on the code a finished game of the owner's needs, also when nobody has written such code before.
A demo proves nothing.

**Learn from others, judge by our own.**
Before a feature is designed, we study how others solve the same problem, to find the traps.
That nobody does it our way counts neither for nor against it.
Our own game code and measurements decide.
If others tried it and gave it up, we find out why, and whether that reason holds for us.

**Not a reason on its own:** "Rust does it", "Luau does it" or "we did it before".
Rust is where the search starts, not a template.

**What the owner changed since:**

- **15 December:** limit 3 also counts a full server, its players and what each is sent.
- **15 December:** limit 2 is "as fast as possible".
  Hand-written Luau is the floor, and the search for more never ends.
- **24 December:** the games, quality, real code to judge on, and learning from others are new.
- **25 December:** Rivet "is not public and might never be public".
  Before, it said that it goes public later.
- **28 December:** the goal is a whole toolkit for making Roblox games, called Anvil. This sheet is about its language.
