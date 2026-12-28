# Working on a game

Every folder here is a program that builds into a place; `hello` is the walking skeleton. A game's `README.md` says what each of its files holds: read it first. What the owner said of a game, and what waits for it, is in `owner.md` ([the first page](../CLAUDE.md) says where), under the game's name.

What it looks like is [looks.md](looks.md), what it sounds like [sound.md](sound.md).

## Writing it

- **Rivet has a form for most jobs. Use it,** not the Luau way written in Rivet. If you haven't written Rivet in this thread yet, read [Rivet in one read](../docs/in-one-read.md) first, nearly every form as one program. Then look up each job as you meet it: `grep -n '^## ' ../docs/style.md`.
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
8. **Realistic means the real thing,** people and machines on film or in a study, not another game, which shows moves bigger and faster than they are. Gather many real examples of it done in earnest before you build it, infer what they share and how far they vary, and lay ours among them from two sides: `../tools/among.py`. The goal isn't to take one of them and make it identical. If what you measure against can be read (a mod, an open simulator), read how it works before you tune: its license first, then its three largest differences to ours. Take its code or shapes only if the license lets us, and name the maker.
9. **A program that plays finds what is broken.** It never says that something is fun. Feel starts from the last build the owner liked. Where something has to be real, three versions far apart are laid side by side, not one number moved.
10. **A weak device never makes a good machine's game plainer.** It draws less.
11. **One fault is the start of a search.** Look for its like in the whole game, and for what else breaks the same rule: a hedge that hides nobody is also a question about grass, smoke and the dark. What belongs to a game that rests goes on its list.

The large games lie in one invented country, today or in the near future: no real country's name, flag, war or date. That is Claude's guard, since Roblox takes real conflicts down ([games.md](../games.md), "The war is invented"): if the owner wants one, say so, and build it in a copy.

## Before the owner gets it

The plan's eight steps say who judges and when a piece is ready. For a game that means:

1. Film three minutes as somebody who opens it for the first time and reads nothing but the screen. Watch all of it. Its first picture shows where to go, and who goes with them.
2. Write down its five worst things in the owner's words: stupid, boring, silent, broken, where do I go? Mend them and film again.
3. Measure in the same film: frames a second, the loudest moment, and how long until there is something to decide.
4. Somebody who hasn't seen the code writes down what is missing before they see your list. Who builds never judges.
5. What is real, correct and fast you prove. Whether it is better, the owner says: a film with old, new and real side by side at the same moment, and a build that asks with one key: better, the same, worse, or "I can't tell", which counts nothing. A version that is proven more real stays even if it feels worse (the plan, step 7). Driving and flying are not compared in two builds: they get one, and say what feels wrong. The last build is kept.

Light, materials, sound, frames and feel show only on the owner's PC, in Studio with its window or in the real app: Studio without a window draws no glow. Each request needs a yes that still holds; `owner.md` says which one does and where it is asked. Write it with `python3 ../tools/watch.py farm --job <request.md>`, which plays the request here first and shows what its camera sees; `--job` alone says how one is written. A frame's time in Studio is not the game's, since the server runs on the same machine: it is measured in the real app. A server's step is measured on three real servers, with a fixed sum timed in the same run: a step of it against careful Luau written by hand and, for a large game, a full server's step and what each player is sent.

**One file goes up to Roblox once.** Locks of different branches don't know of each other's, so the same picture sent from six branches lies there six times. Roblox forbids sending nearly the same thing again and again ([sound.md](sound.md)), and the account pays for it. Pictures and sounds that are still being tried go up from one branch only, and a branch takes main's `assets.lock` before it uploads.

**A new large game** has a first page before any code: one sentence on why one plays it, which wins when fun and realism pull apart, how much blood it shows, what of today is still there tomorrow, and which of music, playing with friends and watching a friend it has. The owner alone decides those. Grey boxes come first, until it feels right; then one corner is finished completely, and only then the rest. Settings and a pause menu are in every game. If strangers may see it, it adds its page, `site/games/<game>.md`. A small one shows only if [README.md](README.md) lists it; the others are tests.
