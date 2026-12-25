# The tools

| Script | What it does |
|---|---|
| `check.sh` | Every check a pull request needs, here, as GitHub runs them |
| `land.py` | A pull request merged once its checks pass. One that changes no page says in its text what it learned, and where that is written: `Learned: <what>, <page>`, or `Learned: nothing` |
| `needed.sh` | Whether a pull request can touch what one part of GitHub's checks reads; a game or a page skips the others |
| `kept.sh` | The built compiler, kept from one run of GitHub's checks to the next, so a run builds only what changed |
| `lists.py` | A README with its list filled in from what each file says of itself: `docs/changed`, `docs/guides`, `framework`, `tests` |
| `lines.py` | One sentence on each line in `language.md` and `docs/style.md`, so that a search gives back one sentence. Run it after a change to either; a line of prose over 400 characters fails `cargo test --test format` |
| `stale.py` | What our own pages say that is no longer true: a file, a script or a name that is gone. A step of `lint`. `--folder /mnt/project-files` asks it of the project's folder: what waits for a pull request that landed, a date that passed, a request to the PC that is done |
| `twice.py` | Twenty lines in a row that are the same in two games: a mend to one never reaches the other. What every game wants goes into `framework/`, what a few share into a folder of `kits/` that each adds with `rivet add`. A step of `lint`. `--lines 8` shows what comes near |
| `said.py` | The owner's words, each with where it is kept, so none is forgotten: in the project's folder alone |
| `luau-diff.py` | What a change does to a program's Luau, against main |
| `rename-anvil.py` | Rivet renamed to Anvil, and a branch brought across the rename |
| `run-workflow.py` | The workflow `rivet new` writes, run here step by step as GitHub would; `check.sh` asks it of every starting point |
| `release-build.sh` | The zips for Windows, macOS and Linux, built on Linux |
| `build-luau.sh` | Luau for the tests |
| `roblox-run.py` | A run on real Roblox, for some seconds, or of a Luau file |
| `roblox-template.py` | The test place as the owner saved it, the template of every place they get |
| `places.py` | Every place the owner plays, built from main with its version in the name; what is new in each; and which build is theirs. `look` lists what a new player reads in the first half minute and what stands near them without a shadow, `keys farm` what each key changes on their screen, `senses farm` whether its people move as people do, and `long farm` whether the game holds ever more, Instances and its scripts' memory. A key or an action goes on the owner's page only once it was seen to do what the page says. `try my-game out.rbxl` makes any place for a film or a test: always with this, since a place without the owner's template has no sky, and the template's baseplate is taken out here, for a game with its own ground (`--baseplate` keeps it). A game whose `rivet.toml` has `[sliders]` gets them in both, and `--plain` leaves them out, for how fast it is to its players |
| `copied.py` | A game copied to a folder of its own, with the kits it wears: for every script that plays or changes a game elsewhere |
| `watch.py` | A game filmed here, without Studio or the owner's PC: `python3 tools/watch.py examples/farm --play first --seconds 180` lets `watch/farm-first.rivet` play it as somebody new and writes `farm.mp4`, `farm.jpg` (a picture every five seconds) and `farm.txt` (what the screen said, when it was black, frozen, silent or without a word, which text is made anew all the time, where the camera jumps, and what hides the player or lies over the lens) into the game's `build/`. Three minutes take about three. The evening's fight begins after a minute on the truck: `--seconds 260`. After a change to a camera behind the player: `--play walls --no-film --seconds 205` walks backwards into whatever is there and looks round, and says what went wrong in words. It shows the game's own shapes (also those it makes itself, as a valley's ground, with their colours), places, moves and screens, and plays its sounds as loud as the game does (uploaded ones, from the folders `--sounds` names); light, materials, walls and rooms round a sound, frame rates, feel and beams hung on the Terrain still need real Roblox. **Each request to the owner's PC goes through it first:** `--job` alone says how one is written, `python3 tools/watch.py <game> --job <request.md>` plays the same camera and keys here in half a minute, draws six stills, and refuses what lacks something, was filmed already or shows nothing (`watch/job.py`); `--send "<what the stills show>"` puts it into the PC's row. **Each build's six pictures:** `python3 tools/watch.py examples/farm --six 1093` asks the PC for them, from the six cameras in the game's `pictures.txt`, which are the same for every build; without the number it draws them here, in a minute |
| `phone.py` | Half a minute of a build with sound, for the owner's phone, cut from the PC's films of it: first what is new, then an ordinary moment. `python3 tools/phone.py crypt 1075 <film>@16-28 "New: …" <film>@30-46 "A fight like any other"` writes it into the project's `rivet/games/films/`, with a picture every two seconds to look at first. It refuses a film of another build, and one that is silent, black or stands still. The message with each build carries it |
| `senses.py` | How far a game's people are from real ones, measured in the game itself: `python3 tools/senses.py examples/farm` compares their steps with 84 people who walk and run, says how near the gun is to the head, how fast the player's eye bobs and how many sounds stop while one hears them, and with `--play moves` whether a lean goes at one speed and a hand stands still in a reload. `--play others` has another player go aside and back, stand, crawl and turn before your eyes (`watch/farm-others.rivet`), and compares each with recorded people (`sideways.py`), in two minutes. A line each, OK or NO, in a minute; each bound lies between builds the owner called wrong and ones they passed. Its recorder is `watch/senses.luau` |
| `strips.py` | Strips of films for a Claude who sees them blind: `python3 tools/strips.py /tmp/blind --pairs old.mp4@12 new.mp4@12` lays two builds one above the other in an order by chance, with what to ask in `ask.txt`, and `--answers` says which is nearer to the real thing. Believe it from a difference of 4 on; without `--pairs` it lists faults, some in every build. `--six farm-1075 farm-1093` lays the six fixed pictures of two builds so, and side by side on a page in the project's `rivet/games/pictures/` |
| `here.py` | What the key U kept in Studio (`rivet.here`), opened here: `python3 tools/here.py <Studio's log>` lists the moments in it, and `--open last` films one and writes what the rules knew, what was on the screen and where the rules end elsewhere now. It opens with the code of the build, by the pull request in its name; `--today` takes this checkout, to try a fix. `--no-film` takes twenty seconds, `--test <folder>` writes a game with a test that plays it again. What is kept is the owner's own play: it never goes into the repository |
| `weigh.py` | What a game gives Roblox to draw, counted here: `python3 tools/weigh.py examples/farm` lists each shape with its triangles and shadows, and names what costs and nobody can see: a shape that stands twice in one place, one shape under two ids, and a shadow no light reaches. It takes a minute, and says nothing of how long a frame takes: only a real computer can |
| `heap.py` | What holds the memory of a game's scripts, and what grows: `python3 tools/heap.py examples/farm --at 3,12` lets the game play itself here and weighs all that Luau holds at both minutes, by the names in the code; `--of Fog` says what keeps the destroyed Instances of that name. For when an hour of `rivet test --random --minutes 60` says that memory grows, and for a map or a list that is large. The first time it builds a Luau of its own, some minutes |
| `broken.py` | Whether a game's tests would notice: `python3 tools/broken.py examples/farm` swaps two keys, leaves out a sound or a call, or sets a number to nothing or tenfold in a copy, one at a time, and lists what no test noticed. `broken/<game>.txt` names what no player would notice either, and is left out. A list to read, and no score to raise: a test is written for a break that a player would notice within a minute, and says what they get, never a number of the code. One game a night by itself (`.github/workflows/broken.yml`) |
| `drawn.py` | Whether a wall stops a body and a bullet where it is drawn: `python3 tools/drawn.py examples/farm` lays the triangles a player sees over the boxes of the rules and names what is off, the worst first. A game gets it by a file in `drawn/`, which prints its boxes and says what is so on purpose |
| `roblox-archive-run.py` | A game built into an archive, run by Roblox from a saved version of the test place, which it then saves back |
| `roblox-api.py` | Roblox's API for the compiler, [compiler/roblox/](../compiler/roblox/README.md) |
| `roblox-tells.py` | Which of Roblox's properties tell when they change, asked of a real server, for `compiler/roblox/tells.txt` |
| `traps.py` | Whether what [What Roblox doesn't tell you](../docs/guides/traps.md) says still holds, asked of a real server; `--write` dates each entry that does |
| `studio-only.py` | Whether what Rivet warns of as Studio's alone still is: `compiler/roblox/studio-only.txt` against Roblox's posts and flags; `--new` names the betas it lacks |
| `roblox-watch.py` | The daily watch's run on today's server: `api.txt` moved to its build, every game's checks there |
| `platform-age.py` | The log's age, at session start |
| `cldr.py` | `framework/language.rivet` and `compiler/src/text/cldr.rs`, each language's plurals, numbers, lists and ordinals, from CLDR |
| `see_through.py` | Whether one can look through a shape in a .glb: missing backs, by lines of sight from all around, and a body with bones in many poses |

## Sharing Roblox's limits

Every thread's runs share the key's limits, so use the cheapest way to the answer:

- **A game's tests:** `rivet test <game> --roblox` runs them all on one server, one after another. It counts as one run, not one a test, and works for a game of more than 1 MB. The tests take real seconds, so a game with long waits takes minutes.
- **A place holds five such servers,** for all threads together. A run waits up to 15 minutes for its turn and says so; `RIVET_PATIENCE=60` makes that a minute. Don't start two runs of one game at once.
- **`roblox-run.py` and `tests/roblox/run.py`** each take one of 5 Luau execution tasks a minute.
- **A test that passes only after another:** `RIVET_ORDER=1`, `2` or any number shuffles them, and `RIVET_ORDER=alone` gives each a server of its own, which is one start a test: use it for one test's trouble, not for a whole game.
- **A test that passes here and fails on Roblox:** run it with `RIVET_LUCK=1` to `8` first. Each number is another seed and another first frame. On 25 December that found six such tests of the road, and two faults of the game behind them.

## GitHub's checks

- **`tests`** runs on every pull request and merge. On main alone it plays each game's tests whole and at each level of the compiler; a pull request plays an untouched game's for five seconds each, and one of games or pages skips the parts that never read it (`needed.sh`). The crypt plays itself at random in each of them, and so does a big game that a pull request changes (`compiler/tests/plays.rs`). **`grammar`** runs when the grammar or the parser changes, and once a day. **`release`** runs on Windows, macOS and Linux, once a day when main changed. **`broken`** breaks one game on purpose each night and lists what its tests missed.
- **Main is checked at its newest merge,** and at the first of each ten minutes. `land.py` waits for main's own checks on your merge, or says that a newer one's speak for it.
- **GitHub Actions is free only while the repository is public.** If it is ever private again, make every workflow run by hand only (`on: workflow_dispatch`) in the same hour: as a private repository it used 90% of a month's minutes in a day, macOS counting ten times. Then `check.sh` is the check, and `release-build.sh` builds the zips for all three systems in a container.

## Real Roblox

- **The Open Cloud key** is added by the cloud environment to every request to apis.roblox.com (a network secret; `$ROBLOX_API_KEY` works too). The test place is in `roblox-test-place.json`. A run puts Rivet's scripts into it as it is, for that run only: nothing is uploaded or saved, and the owner's settings there stay.
- **`rivet publish` and `rivet errors`** are checked on "Rivet publish check" (place 126266032320624, in the test game), never on the owner's test place. They send requests through the system's `curl`.
- **A place for the owner** is built into the template, so their settings stay. Download it fresh before each game.
- **A stand-in,** when a community tool does a job Rivet doesn't yet, says STAND-IN and never shapes Rivet: nobody writes its files by hand. None is left: Rivet writes its own place files.

## Sharing GitHub's machines

GitHub gives all threads together forty machines at a time, and on a busy day 35 to 40 of them are taken. A machine that a pull request takes for nothing keeps main's checks waiting, so:

- **A test of 100 seconds is better cut in two.** A game's tests are shared among machines and cores test by test, and nothing splits a test. The evening's longest took 515 seconds and held all of main's checks up.
- **A new step goes to a machine that ends early,** not to one of its own: each one spends about a minute before its first test. Which end last: `gh api repos/abidbmt/rivet-lang/actions/runs/<run>/jobs`.
- **Don't push for each small change** while the last push is still being checked, and don't run a workflow by hand to see whether it works when a pull request runs it anyway.
- **No change to `.github/workflows/` lands while a `release` run builds on main:** GitHub refuses the release at its end with a 403, "Resource not accessible by integration".
