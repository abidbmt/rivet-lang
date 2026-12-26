# The plan

Agreed with the owner on 24 December 2026.
It replaces the plan of 13 December, which is in [the repository as it stood before the overhaul](https://github.com/abidbmt/rivet-lang/tree/afc07e2e24): a step number in an older file means that one.

**The goal: games the owner would call excellent, made by one person with agents, in Rivet.**
What the games are is in [games.md](games.md).
What Luau makes hard is in [pains.md](pains.md).

## Why it changed

The first 32 games felt like demos.
Compared with what makers of excellent games say and show:

| Cause | Share, estimated |
|---|---|
| Made in hours by one agent, called done when the tests passed, and nobody looked | About half |
| No source of models, animation or sound | A quarter |
| Nothing ready for how things feel, sound and look on screen | A fifth |
| Missing in the language | Under a tenth |

So four things change together: the language, the framework, how agents see what they build, and how games are made.
The studies found 50 pieces of machinery that make excellent games good.
Rivet has 3 in good shape, 14 in part, 33 not at all.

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
It is aimed at people who already program well, not at beginners.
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

## The order

1. **Save and cut.**
   Finished work lands, unfinished work goes to branches, the repository shrinks, the name becomes Anvil.
2. **Solid ground and eyes.**
   Large games build, the known bugs go, tests play every player's side with delay, and agents play in Studio.
3. **Tests that can change this plan:** the sword fight four ways (done), one gun at final quality, one car four ways, 200 and 700 soldiers (done), motion on real Roblox (done).
4. **The farm.**
   The framework is built inside it, each part when the fight needs it.
5. **The first evening.**
   The smallest version of the big game, built from the farm.
6. **The road.**
7. **The crypt and the depot.**
8. **Toward the big game,** in the same valley: one arm at a time, each together with what stops it.

Commands, editor and docs go on beside steps 3 to 7.

**One game has the focus, and all others keep growing** (the owner, 26 December: "we could still have a focus on the farm or any single game but we should still keep the other games growing").
For now the focus is the farm.
Beside its mends every game always has one new piece in the works, one that asks something of Rivet that no game has asked yet, since mends alone show Rivet nothing new.
When usage or the PC runs short, the game whose last piece is the oldest goes first.
The owner's words on a game go before all of it.

**A piece is made well, not rushed** (the owner, the same day).
First how the real thing works and how the best games do it, from sources.
Then the bar, before any code.
It reaches the owner whole, with its look, its sound, its feel in the hand and two players on a bad line, and somebody who didn't build it has judged it.
It has no date.
The first ones: the F-16's radar and the missile it guides, the race in the manner of the film Speed Racer, a battle of regiments in the depot's place, the farm's own body that is the same from inside and from outside, the road's steel cable, the evening's radio, and friends in the crypt.
Behind them: a ghost of your best lap, a battle that goes on tomorrow, and the farm's hand grenade.

**The next new game,** after the farm, is a fighting game like The Strongest Battlegrounds, where fun wins over realism.
All seven are realistic so far, "which is a gap ive noticed now".
The owner sees one page and a drawing before any code.

**The games stay private,** "or atleast only tested with close friends", unless the owner changes their mind.
So nothing is built for strangers yet.

## The big game

**One long war in which you are one person among hundreds, on foot, in a tank or in a jet, and what happened yesterday still counts today.** (The owner said yes to this sentence on 25 December.)

The owner's words are in [games.md](games.md#the-owners-own-games): realistic infantry, tanks and aircraft in one long war, modern to near future, players and AI on both sides, played by a closed community where a character's death is final.

What the study of 24 December says about it:

- **Infantry first, one arm at a time,** and the tools of its staff before its map: throw out, ban, give back.
  It gets a private repository of its own when it begins.
  Every game of this kind that lasted began with infantry on one map.
  Foxhole's aircraft came after nine and a half years, and its next updates mostly gave people on foot an answer to them.
- **The long war is evenings by appointment,** with a front that is kept between them and an end everyone knows.
  It keeps one side from winning while the other sleeps.
- **AI carries the numbers.**
  Far away, units are only numbers.
  They become real before anyone can see them.
- **A death is a story, not an accident:** wounded, carried, treated, captured, and only then dead.
  The squad keeps the name, and the player is back as a recruit within minutes.
- **100 players with voice.**
  Roblox allows voice only in places for at most 100.
  More than that needs another way to talk.
- **The war is invented:** its countries, flags and leaders.
  Roblox takes down real conflicts, and sometimes invented ones.
- **Radio, names and orders never read what players type.**
  Roblox ends that in May 2027.

## Ready to play

By the morning of 25 December the owner had played all seven, some of them twice, and new builds follow their words.

| What | The owner | What it becomes |
|---|---|---|
| The farm | "A huge improvement visually", "still huge room for improvement" | Feet that step as people's do, enemies who don't see or shoot through walls, bushes and sound put right, lying down |
| The F-16 | "A huge improvement", but "it flies like a brick" | Its real flight, felt in the hand, on War Thunder's mouse and keys. Then its first missile |
| The road | "Pretty decent" | A steadied gun and a zoom (done), hits and an engine with their causes, vehicles, valley and sound |
| The race | "It feels awesome", but "very bland and boring" to look at and to hear | A car simulated down to its four tyres, and a track, cars and music in the manner of the film |
| The crypt | "A big improvement", "leg movement is still horrible", blows like with a rapier | Whole recorded steps, a sword that weighs what it should, a camera that stays out of the walls |
| The depot | "Not fun at all", and with squads "weird to play" | Regiments one can stand among, on a real piece of land |
| The first evening | "Not fun at all": where to go, what to do, and bots like props | Twenty good minutes with one squad and one goal. Its soldiers get a mind of their own task |

## The language

- **The core stays:** functions, structs, enums with `match`, `?? return`, `until`, typed calls over the network.
  It is cleaned up: `entity` for the three kinds of struct that are left, saved, player and tag, one way for state to reach a player, `ask` and `tell` for remotes, `x is .Starting`.
- **`client` opens a block or a whole file,** never one line.
  In front of each line, 334 of 521 marks repeat what the whole file already is.
- **Library first.**
  Three ideas start as a library, [rivet.act](framework/act.md): who is told what, a player's own actions at once with going back, and behaviour in states.
  In the sword fight test a Luau library did as well as new language.
  An idea becomes language only when a real game's code is worse without it.
  The first such reason is found: only the compiler can refuse a step that keeps something outside its thing.
- **A new word** is added only when a game is worse without it, and two fresh readers understand it.

## The framework

No single way of drawing motion suits everything:

| What moves | How it is drawn |
|---|---|
| People, thrown things, slow units | A moment in the past, along a curve that keeps their speed |
| Vehicles | At the server's present, by running their own step onward |
| Things that touch, such as racing cars | Every screen runs all of them (`.Together`) |
| Riders and held things | In the space of what carries them |

It also gets what nearly every excellent Roblox game builds for itself: weapons and hands, the moment of a hit, fair hits, bodies that never pop, sound ranked by what matters, camera, effects and screens with a budget, crowds, and moving with friends between places.
Each is written in Rivet, and a game can replace any of them.
On 24 December the first of these came out of the slices: a soldier and his rifle, a car, sound, effects, screens, ways, what players build, and numbers that know their causes.
[framework/README.md](framework/README.md) lists them all.

**Large servers.**
Above a few dozen players, soldiers and vehicles are data that Rivet sends itself.
Roblox's predicted physics suits a few vehicles near you, with 10 to 20 players in view, and is on or off for a whole place.

**Several cores.**
Rivet gets a form for them.
A server's step with 100 players takes 25.6 ms, and 16.7 is the budget (25 December, `rivet/overhaul/trials/cores/faster.md` in the project files).
First each part gets as fast as it can on one core, then it is spread.
The largest are each soldier's own step, 6.9, and packing and sending, 6.2.

**A car runs on our own step** (`.Vehicle`), measured against Roblox's prediction, springs and a pulled body.
Its corrections take 1.0 ms at most, Roblox's 2.6.
It still has to learn wedges, loose parts and characters, and the owner hasn't driven either.

## How games are made

**A slice is one small scene at final quality,** played for two minutes.
What is in it is finished, and what isn't finished isn't in it.
Five slices share one valley, one style and one set of models and sounds:

| Slice | What you do |
|---|---|
| The farm | A rifle fight around a farmhouse, 2 to 8 players and bots |
| The first evening | First twenty minutes with one squad: ride out, take one place, hold it. When those are good, 20 to 40 players of one community against AI, one named character each, medics, capture and rescue, an officer with a map, and a front that is kept until the next evening |
| The road | Crew an armoured car, hit a target at 1,200 m, watch what killed you |
| The crypt | Three friends, swords, a rush of 40 enemies, loot that is still there tomorrow |
| The depot | In the time of muskets, cannon and horses, lead an army of regiments, and fly down among the men at any moment, like Total War (the owner, 26 December) |

- **Each game has a first page,** and a new one has it before any code: one sentence on why one plays it, which wins when fun and realism pull apart, how much blood it shows, what of today is still there tomorrow, and which of music, playing with friends and watching a friend it has.
  Settings and a pause menu are in every game.
- **The owner alone decides** what a game is about, which one comes first, how much blood, how long death lasts, and whether Rivet goes public.
- **Grey boxes first,** until it feels right.
  Then one corner is finished completely, and only then the rest.
- **Somebody watches it played.**
  Three minutes on film, as one who opens it for the first time, and the five worst things are mended before the owner gets it.
  The first evening passed a hundred evenings played by programs.
  In its first two minutes the owner found it no fun, and nobody of us had watched one fight.
  A program's number shows that something holds, never that it is fun.
- **Better ears and eyes, not a hired person** (the owner, 25 December).
  Tools check motion, sound, timing and picture before each build.
  A tool earns its place by finding, in the old builds, what the owner found in them.
- **Two versions for the owner to see or hear** lie in one place, and one key switches between them in the same moment.
  Where we can't tell them apart, we choose.
  What the hands learn, driving and flying, isn't compared at all, neither by a key nor in two builds, which is "just the same thing" (the owner).
  We choose between small differences by measuring, they get one build and say what feels wrong, and the last build is kept only so we can go back.
  A small difference is shown in a film, both side by side at the same moment, as with the F-16's flight models: films "show you the difference between small things better".
- **Nothing stale, nothing forgotten** (the owner, 25 December: "a general rule for everything").
  A fact stands in one place, with its date or a check that proves it.
  A change says what was learned and where it is written.
  What the owner writes is on the list of their points the same day.
  Programs watch over all three, since a rule alone is forgotten too.
- **An idea is dropped only by the owner.**
  A thread may stop its way, and writes what is still worth something and when it should come back.
- **Then numbers,** then an agent that hasn't seen the code, then the owner.
  The one who builds never judges.
  Only the owner calls a game done.
- **Art and sound cost nothing:** free packs whose license allows it, each on a list with maker, source and license.
  A missing line fails the build.

**The farm is milsim grade.**
Its guns are measured against the real rifle: weight, rate of fire, bullet speed and drop.
There is no crosshair, no hit mark and no ammunition number.
It must also hold these:

- 99 of 100 shots answer on the very next frame, at 100 ms delay and 2% loss.
- 99 of 100 shots that were dead on for the shooter count.
- Others move within 1.5 pixels of their true path.
- No sound, flash or hit plays twice.
- With eyes shut, the owner can point at who shoots, 9 times in 10.
- 60 frames a second on a middling PC, 30 on the weakest phone.
- From joining to the first shot takes under 30 seconds.

These are first guesses.
A measurement may correct them, never a wish to pass.

**No big compromise just for a weak device** (the owner, 24 December).
What would change decides: a way that looks and plays the same on a good machine is welcome.
One that makes the game plainer there is not, and then the weak device shows less.

## Documentation

The owner learned Rivet from the docs and from [their page](https://claude.ai/artifact/CqYVsvD4rKMn2W1DHUDQG5), with the docs, the playground and Rivet beside Luau.
Great documentation is part of Rivet, not something written about it.

- **Nothing you can learn there goes away.**
  Text is cut only where the same thing is said twice, and only once its better place is there.
- **A form isn't finished until the docs show it,** with code that `cargo test` runs, the Luau it replaces, and what the compiler says to the usual slip.
  The same goes for each part of the framework, with something to play.
- **The page is never behind.**
  It is published again when a page of the docs or a form changes.
- **What changed** is a page of its own: every change to how Rivet looks, newest first, before and after, with the reason in one line.
- **To come,** once the farm has settled the code they show: Rivet in 15 minutes, and guides for a big game's files, bad connections, who is told what, speed, finding a bug, several places, and working in a team.

## Saved for later

Work that was halted on 22 December and lies on a branch.
Each piece has the moment it comes back.
It then gets a new thread with a short task, on top of today's main.
On 3 January the planning thread goes through this list: what still waits gets a thread or is dropped.

The compiler's core takes one thread at a time, in this order:

| # | What | Where |
|---|---|---|
| 1 | As fast as by hand: native code where the time goes, without running over Luau's limit | pull request 559. Copying written out for each type and rows packed once for all are on main |
| 2 | One step for both sides: the server's own names inside `if at.server`, a value worked out once for both sides, a `Player` in a client's copy | the last on `claude/project-thread-3gxck5` |
| 3 | Screens as fast as hand-written Luau, if the gap is still there | pull request 258 |
| 4 | A `Vector3` written with one buffer call, 2.4 times faster | `claude/project-thread-nng388` |
| 5 | Lists used again each step, if a game's step shows it | `wip/step-lists` |
| 6 | Methods with a type of their own, a remote as a value, and asking whether a struct can be stored | not started |

The rest:

| What | Where | When |
|---|---|---|
| Angles and Roblox's ids as types of their own | pull request 253 | with the language's clean-up, if the farm's code gets better by it |
| The name Anvil | `wip/rename-anvil`, `tools/rename-anvil.py` | the first quiet moment, since it touches nearly every file |
| Roblox's own way to write saves (`SerializeValue`) beside Rivet's | not started | now that saves hold (24 December) |
| `MessagingService` on the stand-in server | in `claude/vesteria-more-1797362275` | when the first evening's war runs over several servers |
| Our own far ground (`draw_far`), since Roblox's terrain is heavy and ends early: at 170 m on the lowest graphics level, at 2 km on the highest | tried in `rivet/overhaul/trials/far/`, not built | with the big game, whose map is 8 km wide, or for the first game that needs to see farther than its own parts reach |
| Bare `use` lines from `rivet convert` | `claude/project-thread-j9gv27` | if converting Luau becomes a goal again |

**The four ports have stopped,** because the five slices take their place.
What is on main stays as tests.
The owner agreed on 25 December to delete their branches and the other old ones.
Every commit of them is kept in the project's folder, `rivet/old-branches/`, with how to bring one back.

## What is not proven

- On the owner's PC other players are drawn at most 0.7 pixels off their true path, with 0.2 hitches a second (the bars: 1.5 and 0.5).
  No phone has run it, and no real player's line.
- A fight's step for 20 fighters takes 0.4 to 0.7 ms on a real server.
  With 140 it is 5 to 9 ms, by how fast the server is: Roblox's differ by up to 1.7 times.
  The aim is 6.
- **Hard limit 2 is close, not yet held.**
  With the sending to every player in it, a step takes this long beside one an expert writes, in ms on the same real server: road 2.7 against 2.4, crypt 1.0 against 0.9, depot 4.0 against 3.5, farm 5.4 to 7.2 against 4.3 to 5.3.
  The evening with 38 players takes 5 to 13 ms, by how fast the server is, and fits.
  In the morning of 24 December it took 23.
- **Soldiers that are programs don't fight yet.**
  On 24 December 36 attacked 12 for three minutes.
  Each walked 201 m to gain 44, and 2,706 shots killed one man.
- **Reading Rivet is as hard as before.**
  Ten new strangers made the ten changes of the morning again: no hidden bug (one before), but as many places read twice (23, and 24 before) and as many lines.
  And 7 of 15 looked in vain for how the library works, which is being mended.
- A server commands 1,200 units, and that is its limit: 95 of 100 steps take up to 6.8 ms, in a bar of 8.
- **No weak phone has run anything yet.**
  Grass, soldiers and far shapes are the risk.
- **Nobody can stop a machine that aims.**
  At 200 ms it won 183 of 200 fights in the farm, and a person's program 109.
  Every other lie we tried gains nothing any more, or little.
- In 5,809 tries, a crash at any moment never lost a character's death or gave a life back.
  Nobody has shown permanent death in a war of many weeks.
- A front over several servers gave no wrong answer.
  But if every server gives orders everywhere, Roblox's limits are too small.
- On a PC the whole valley shows, 4 km far, with ground of our own.
  A careful eye still finds where Roblox's ends and ours begins, at woods and from the air.
  At the lowest graphics level Roblox stops at about 450 studs.
  Shapes of our own can show the whole valley there too, but cost a strong PC a fifth of its frames, so a PC keeps the ordinary way.
  No phone has tried it.
- An 8 by 8 km map holds, but far from its middle a gun in the hands shakes unless it is drawn in another way.
  That way is being tried on a real gun.
- A critic who saw only pictures gave the farm's first finished corner 4.5 to 6.5 of 10, and Frontlines 8.
  Six faults are mended since, and nobody has marked it again.
- Nobody knows yet if agents and free art can make a game this good.
  The farm is there to find out early.
