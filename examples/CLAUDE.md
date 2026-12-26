# Working on a game

Every folder here is a program that builds into a place; `hello` is the walking skeleton. A game's `README.md` says what each of its files holds: read it first. What the owner said of a large game, and what comes next, is in `/mnt/project-files/rivet/overhaul/trials/<game>/`, `owner-*.md` and `next.md`.

What it looks like is [looks.md](looks.md), what it sounds like [sound.md](sound.md).

## Writing it

- **Rivet has a form for most jobs. Use it,** not the Luau way written in Rivet. If you haven't written Rivet in this thread yet, read all of it as code first, 250 lines: `sed -n '/^## How Rivet looks/,/^## The framework/p' /mnt/project-files/rivet/state.md`. Then look up each job as you meet it: `grep -n '^## ' ../docs/style.md`.
- **Before you write what another game may have,** read `rivet doc rivet`, a line for each part: the framework may have it.
- **Numbers that tune the feel** stand at the top of a file or in `numbers.rivet`, with their unit in a comment.
- **Game files hold game code.** Notes go into the game's README, not to the top of a file. A comment says why.
- **Each rule is a function of plain values** with a test. A test that plays people uses `join`: [Testing](../docs/guides/testing.md) has it, with clicks, lag and what the stand-in for Roblox can't do. A test of a key also says what the key left alone: two keys swapped passed one that pressed both and looked only for both results.

## The loop

```sh
eval "$(sh ../tools/build-luau.sh)"   # Luau for the tests, once in each shell
rivet=../compiler/target/release/rivet
$rivet check farm                     # until it says: no errors, no warnings
$rivet test farm --only "a wave"      # what you change; all of them once, at the end
$rivet fmt farm
python3 ../tools/watch.py farm --play first --seconds 180   # the game filmed here, without Studio
$rivet test farm --roblox             # all its tests on a real server, once: five servers for all threads
```

`python3 ../tools/drawn.py farm` says whether a wall stops a body where one sees it, `weigh.py` what it gives Roblox to draw, `broken.py` what its tests wouldn't notice, `places.py try farm out.rbxl` makes a place for a film.

## What every game owes who plays it

1. **Nothing happens to a player without a word.** Whatever takes the game out of their hands says so at once, in one short line on the screen: what it was, from where, and the next key. "Shot from the barn, 80 metres. R: back at the camp." A wait shows how long it lasts and has a way out. The first words stay 8 seconds, also for who walks at once.
2. **The first thing that can kill them** comes after they have seen it, or heard it with time to take cover.
3. **What one sees is what the rules know.** A wall hides, stops a bullet and dulls a sound where one sees it, and nobody shoots through it.
4. **Every control does something.** Hold each one at nothing, half and full, and write down what changes, as a number beside the real thing's.
5. **What is steered by degrees takes a stick and triggers** by how far they are pushed. A held key eases to what the machine can carry.
6. **The game never plays for the player.** Let go of all keys for twenty seconds, then press only one: what still goes well is too much help.
7. **What moves has weight.** Draw its speed over time: an even line, a corner or a dead stop is what looks stiff.
8. **Realistic means the real thing,** people and machines on film or in a study, not another game, which shows moves bigger and faster than they are. Gather many real examples of it done in earnest before you build it, infer what they share and how far they vary, and lay ours among them from two sides: `../tools/among.py`. Never copy one. If what you measure against can be read (a mod, an open simulator), read how it works before you tune: its license first, then its three largest differences to ours. Copy nothing.
9. **A program that plays finds what is broken.** It never says that something is fun and never tunes how a game feels. Feel starts from the last build the owner liked, one change at a time.
10. **A weak device never makes a good machine's game plainer.** It draws less.
11. **One fault is the start of a search.** Look for its like in the whole game. What belongs to another thread goes to it at once, with how to see it.

The large games lie in one invented country, today or in the near future: no real country's name, flag, war or date.

## Before the owner gets it

1. Film three minutes as somebody who opens it for the first time and reads nothing but the screen. Watch all of it. Its first picture shows where to go, and who goes with them.
2. Write down its five worst things in the owner's words: stupid, boring, silent, broken, where do I go? Mend them and film again.
3. Measure in the same film: frames a second, the loudest moment, and how long until there is something to decide.
4. Somebody who hasn't seen the code looks at it. Who builds never judges.
5. Choose between versions yourself, by measuring. Ask the owner only between two that lie far apart, and never about what hands learn, such as driving: they get one build and say what feels wrong. A small difference worth showing is a film: both side by side, the same moment, the numbers written in.

Light, materials, sound, frames and feel show only on the owner's PC, one film for each new build. Ask with `python3 ../tools/watch.py farm --job <request.md>`, which plays the request here first and shows what its camera sees; `--job` alone says how one is written. Speed is measured once a game, on three real servers, with a fixed sum timed in the same run: a step of it against careful Luau written by hand and, for a large game, a full server's step and what each player is sent.

A new large game adds its page, `site/games/<game>.md`. A small one shows only if [README.md](README.md) lists it; the others are tests.
