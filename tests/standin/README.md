# The stand-in server beside Roblox

The same questions for Rivet's stand-in server (`compiler/src/standin/`, where `rivet test` runs tests that reach Roblox) and for a real one. Each `.luau` file asks, and its `.roblox` file has Roblox's answers, to which `cargo test` holds the stand-in. `python3 tests/standin/check.py`, or `check.py surface` for one of them, asks Roblox again and writes the answers.

| File | What it asks |
|---|---|
| `probe` | A first walk through all of it |
| `math` | CFrame, Vector3 and Vector2, to the last digit |
| `calls` | Tweens, parts in a box, BindableEvents, collision groups, ordered data stores, BrickColors |
| `random` | The numbers that `Random` draws for a seed, to the last digit |
| `properties` | What properties are at the start, what they take and how far they go |
| `order` | Who hears of a change, when and in which order |
| `json` | What `HttpService` writes and reads |
| `saves` | What a data store keeps |
| `worked` | What Roblox works out itself when something else is set |
| `types` | The data types: what they are made of, compare and say |
| `called` | Methods called with what they don't expect |
| `texts` | How values are written out |
| `ground` | What `Terrain` takes and refuses |
| `surface` | Where rays and balls meet that ground, and what it is of |
| `games` | What scripts of real games do, asked by somebody who hadn't seen the stand-in: health, models that grow, events, joints, seats, teams |
| `casts` | Rays, balls, blocks and overlaps at random boxes and balls |
| `parents` | Which classes a script can't make, and which can't go into which |
| `wakes` | Which thread wakes when, and who hears an event first |
| `instances` | How things are made, tagged, copied, destroyed and used as keys |
| `tweens` | Tweens that are paused, cancelled, played again and that move the same thing |
| `library` | Luau's own library, and small systems as games write them |
| `values` | UDim2, Color3, sequences and enums with odd arguments |
| `letters` | Small first letters, old names and members that are locked |
| `pivots` | Pivots, bounding boxes, scaled models, rays at their limits |
| `screens` | What things on a screen take, and what they say when they change |
| `services` | What services and less common classes have and do |
| `odd` | Every kind of value into every kind of property, long rays, addresses of pictures |
| `clones` | What `Clone` keeps |
| `clocks` | Clocks and what a frame's time is spent on |
| `chance` | 250 small programs thrown by dice: trees of things, events, threads, tweens |
| `daily` | Texts, tables, errors, threads, models and the classes of every day |
| `shops` | Casts and groups, clean-up helpers, saves, screens |
| `turns` | Pivots, welds, copies, sums, limbs, and what was found wrong before, once more |
| `fights` | Tools, hats, touch, damage, conveyors, grips, enums |
| `numbers` | Every number that a class keeps: at the start, below, between and above |
| `kinds` | Each kind of value given to each kind of method |
| `nearest` | Which part is said first of those in a box or a ball |
| `rigs` | What Roblox does by itself with limbs, tools, hats and body colours |
| `ends` | Sun and moon, tags, ropes and hinges, groups |
| `places` | Which errors have their place in the file before them, a zero in a text, what a hat's handle gets |
| `edges` | Collision groups, sound wires, handles, how deep a table may go, sizes and angles at their ends |
| `named` | What a script gets for the name of each service, and of what is none |
| `reasons` | Whether what [outside.txt](outside.txt) gives as a reason is so |
| `tried` | The same, asked by somebody else |
| `everyday` | Ten small things that a game like ours does, by somebody who hadn't read the stand-in |
| `fans` | Where Roblox drops a round of deferred work that grows |
| `boxes` | Where a box says that it touches another |
| `tables` | What a function that takes a table, a number or a call says of Roblox's own values |
| `small` | What others' questions found wrong, one by one, with what is next to each |
| `heard` | What an `AudioPlayer` does of itself |
| `turned` | What an attachment tells of when it is turned or moved, by each of its names |
| `odds` | The same as `small`, a day later, and each method of a vector and a `CFrame` asked wrongly |
| `bent` | What each thing keeps of a frame that is bent, mirrored or flat, and of the sign of a zero |
| `rounds` | The frame on which each round of a tween begins, rests and ends |
| `reset` | Which properties say that they were changed, what putting them back does, and many parts moved at once |
| `rights` | What a script may read and not write |
| `marks` | Marked-up text (`<b>`), right and wrong, and who tells of it |
| `miscalled` | A name called that is no function, what `debug.info` says of Roblox's functions, options that a store can't use, what always lies in a service |
| `begins` | What each service is like in a new game before a script sets anything |
| `singles` | What Roblox gives as a 32-bit number, to its last bit, and what a `Ray` can do |
| `wrongly` | What a signal, a colour, a region, a `Random` or an `Enum` says when a script calls it wrongly, and which of their names a script may read |
| `made` | Which of 978 classes a script may make |
| `sounds` | Which of Roblox's own sounds are there, how long each is, when it has loaded and whom it tells |
| `stored` | What a data store takes, keeps and gives back: keys and values of every kind, sorted lists, users and metadata, a function that changes a value |
| `limited` | Numbers without an end, huge or below zero in every kind of value and property that holds several |
| `tagged` | Tags asked wrongly, and which text Roblox makes of each kind of value |
| `stats` | The tree of numbers that `Stats` holds on a server |
| `fields` | Every kind of value: its fields read and set by right, small and wrong names, its methods called on something else, two reads of the same method |
| `strays` | `debug` and `Debris` asked with too little or of the wrong thing, where a `ScrollingFrame` is held, the ground's slots, callbacks that only a client may set, pictures of keys, the order of parts that came in together |
| `forgotten` | What goes once no script holds it, what does hold it, and what a tween, a connection and a weak table have then |
| `tweened` | What a tween says while it waits, plays, goes back and is told to play again, and the last digits that it ends on |
| `tracks` | An animation's track: what `Play`, `Stop`, `AdjustSpeed` and `AdjustWeight` take, change and tell |
| `acted` | An `InputAction` that a script fires: what it takes, in which order it tells, and when it goes to rest. Each key's name |
| `focus`, `cursor`, `leaves` | The box that somebody writes in: who has the focus, where its cursor can stand, and what happens when the box goes elsewhere |
| `posted` | What `MessagingService` takes, how long a message may be, and its words when it refuses one |
| `tag_order` | When a tagged Instance is told of, and when that the tag itself came or went |
| `stopped` | What `ScriptContext.Error` tells of a thread that an error ended: the words, and the lines it came through |
| `learned` | What others' questions (`outside.py`) showed that we had wrong, asked in our own words: half turns, lights, hats, body colours, screens on the server, `MoveTo`, the order of `ScaleTo`, two names of one property, casts far outside, bodies that Roblox sizes |
| `yields` | What a script gets that waits where it can't, and who gets the answer of a function that waited |
| `deep` | The 80th step of what sets itself off again |
| `roots` | The same as `fans`, from events that fire themselves, begun where a script waits and where it hears a frame |
| `states` | When `StateEnabledChanged` is told |
| `light` | When `LightingChanged` is told, and with what |
| `taglife` | When a tag begins and ends for `CollectionService` |
| `move` | What `Humanoid:Move` makes of a direction, and when it takes one |
| `beside` | A child that comes in the same moment as the end of a `WaitForChild` |
| `loads` | When a sound's file is there, and whom it tells |
| `invokes` | Which side a `RemoteFunction`'s callback is for |
| `thin` | How thin a part may be and still be met |
| `canvas` | Of what a `ScrollingFrame`'s `CanvasSize` takes its shares on a server |
| `dead` | What `task` and `coroutine` do with a thread that is over |
| `ordered` | Which of several wrong arguments a method names, and what `CollectionService` makes of a call without its Instance |
| `hid` | What the comparing let pass until 2026-12-31, and what is like it: a method of one Instance called on another, seeds past 2^53, 8,000 values at once, the old `spawn` and `delay`, and who is told that an `AudioPlayer` begins and ends |
| `together` | What hangs together by welds, motors and joints: which part is the root, where each one is and when a joint takes effect, what a joint keeps, which one of a ring holds nothing |
| `cars` | What makers do with a car of six parts, by Weld, WeldConstraint and Motor6D: copy it, move it whole or part by part, scale it, take a part or the root out, hitch another on, store it, search for it |

From `properties` on the stand-in may also say that it doesn't know, which is honest: a test that gets there stops with "the stand-in server can't ...". `cases.rs` counts these, and their number only goes down. In `surface`, `games`, `casts` and from `wakes` on the last digit of a number may be off by one, and what a question prints behind a `~` by five: it hangs on how long Roblox's frames took. The files from `wakes` on begin with the lines of `head.luau`, and [otherwise.txt](otherwise.txt) says of each question that isn't held to Roblox's answer why. [elsewhere.txt](elsewhere.txt) has those that plain Luau itself answers otherwise on macOS or Windows: they are compared on Linux only. Each was asked twice on Roblox: what it answers otherwise the second time is no rule.

**The whole of it at a glance:** `python3 tools/parity.py` counts what is the same, different with a reason, and unknown, with the version of Roblox that answered ([asked.tsv](asked.tsv), written by `check.py`). `--stops` says what the stand-in most often stops at: that is where a new question helps most. Ways that failed stand in [platform/tried.md](../../platform/tried.md).

**Every line counts, in both directions.** Until 2026-12-31 `check.py`, `cases.rs` and `outside.py` only looked for each of Roblox's answers among ours. So an event fired twice, two in the wrong order, one that never came and an error after the last answer all passed. In our own 95 files nothing had hidden there. In r-engine's files it hid five real faults, which a real server confirmed (`hid`), and behind one of them a file whose other answers nobody had compared. What a server can't be asked stands as "TO ASK" in their lists, and `tests/player` asks it. `python3 tests/standin/planted.py` plants such faults and fails when one passes: it runs with every pull request, and whoever changes how answers are compared plants a new one first.

**"None differs" is said of these questions only.** Whoever writes the stand-in thinks of the same things twice, once for the rule and once for the question. On 2026-12-29 all of 4,200 answers were the same, and somebody who had never seen them found about 25 wrong rules in 12 minutes, with what scripts of real games do. A second one found 40 more the same day in about 5,000 questions, and a third 19 in about 2,600. So after a larger change somebody new asks, and their questions stay here.

**What others asked:** `python3 tests/standin/outside.py` runs the 1,047 files of questions of r-engine, a Roblox server by others, whose makers wrote down what Studio answered. It fetches them beside this repository and never into it, since they are under the GNU GPL: only what is found out goes into the stand-in, in our own words. On its first day, 2026-12-30, about 2,450 of 67,000 answers were wrong, and 435 more in what they wrote while we mended: look for a newer version of theirs before you call it done. By evening about 300 are left. They stand in [outside.txt](outside.txt) with 68 reasons, and the check `otherwise` asks again each night. A reason is for answers that begin so, or for one shape of answer, never for a whole file: on the first day whole files had one, and of 33 reasons that somebody new looked at 12 were wrong, with real faults behind them. Two thirds of the answers are never compared: a file stops at the first thing the stand-in says it doesn't have. 169 of the files were also asked on a real server that day: 15,700 answers of 18,300 were Studio's. Of the rest most are fonts, animations and `loadstring`, which a task on a server has otherwise. In three places the stand-in had followed Studio where a server does otherwise. **Before a file that others wrote runs with our key, somebody goes through it** for the internet, saved data, money, players, uploads and hidden code, and the owner hears first what runs and where.

**The same for a player's side:** `python3 tests/standin/outside-player.py` puts their 1,191 files for a client to a test player, about 88,000 answers in a minute, and tells apart whose word each is: Studio's play mode, Roblox's documentation, or a tool of their own, which is only a hint. On its first day, 2026-12-30, with their files at ccee273 (`$R_ENGINE`), 19,800 were the same and 1,961 wrong. 58,862 were never reached, and physics is the largest part of that. The same evening each of those was mended or has its reason in [outside-player.txt](outside-player.txt), and it fails when one comes up without. What stands in `outside.txt` counts here too. Where Roblox's own server answers our question otherwise than their recordings of Studio, the server's answer counts, and the reason names the file that asked. What only a player's real client could say stays theirs, not checked: no rule here comes from it alone.

## Known to be otherwise

- A `UDim2`'s side or a `Rect`'s corner that is read twice is the same key of a table, and on Roblox another one.
- `setfenv` isn't there.
- Welded parts: of 900 further cases by dice, each with up to six parts and eight changes in a row, 16 were otherwise (2026-12-31, 0.753). Nearly all are a part that should have been put in its place, or left out of it, just before a joint went or its model moved. Whoever goes on throws `many things` of `together.luau` with new seeds. A player's own side doesn't work out what hangs together yet, and says so.
- An error that Roblox raises itself has no `file:line:` before it, unless it is of Luau's own kind (`invalid argument #1`, `attempt to`). Whoever catches it here gets the same words. Where nobody does, the stand-in says where the game called.
- The test place has a Baseplate and a Camera of its own.
- Ground is there for casts at once, and on Roblox after about half a second.
- Work takes no time. On Roblox a loop that runs for 0.2 seconds sees `os.clock()` go on by 0.2. Here the clock goes on with the frames, and by a hair for each look at it, so that a test says the same on every computer. A loop that waits for the clock (`while os.clock() - from < 0.1 do end`) ends here too, much later. Whoever measures how long something takes does it on Roblox.
- Where a ray or a ball meets a part, and the middle of `GetBoundingBox`, may be off in the seventh digit: Roblox counts there in numbers of 32 bits, in an order that we don't know. A test that compares places asks whether they are near (`:FuzzyEq`), not whether they are the same.
