# Testing

<!-- guide 260
job: tests off Roblox, with players, and on real servers
luau: TestEZ, Jest-Lua, playing in Studio
-->

Rivet's tests run without Studio. Tests of game logic run on Luau in a moment; tests that reach Roblox run on a stand-in for a Roblox server, also in a moment, and on real Roblox servers when you ask. They can wait without waiting, play several players, press their buttons, and check what they saved.

## A test

`test("what it checks") { ... }` at the top level of any file of the game. `expect(ok)` fails the test when `ok` is false; for a comparison, a failure shows both sides, and for `expect(a and b)` it names the one that isn't so.

```rivet
enum Side {
    Red
    Blue
}

fn pick_side(red: int, blue: int) -> Side {
    if blue < red { .Blue } else { .Red }
}

test("a newcomer joins the smaller side") {
    expect(pick_side(3, 2) == .Blue)
    expect(pick_side(2, 2) == .Red)
}
```

```luau,beside
-- ReplicatedStorage/Rules.spec.luau, with TestEZ
return function()
	local Rules = require(script.Parent.Rules)

	describe("pickSide", function()
		it("puts a newcomer on the smaller side", function()
			expect(Rules.pickSide(3, 2)).to.equal("Blue")
			expect(Rules.pickSide(2, 2)).to.equal("Red")
		end)
	end)
end

-- ServerScriptService/RunTests.server.luau, run in Studio:
-- TestEZ.TestBootstrap:run({ ReplicatedStorage })
```

```text
$ rivet test my-game
ok    a newcomer joins the smaller side
1 test: 1 passed, 0 failed
```

`--only` runs those with the words in their name, or those of one file, `--only rules.rivet`. `rivet bench` takes it too:

```text
$ rivet test my-game --only newcomer
ok    a newcomer joins the smaller side
1 test: 1 passed, 0 failed
```

A case that holds values is compared whole, and `is` asks only which case it is:

```rivet
enum Answer {
    Started
    TooPoor(short: int)
}

fn judge(coins: int, stake: int) -> Answer {
    if coins < stake { .TooPoor(stake - coins) } else { .Started }
}

test("a duel needs its stake") {
    expect(judge(10, 10) is .Started)
    expect(judge(4, 10) == .TooPoor(short: 6))
}
```

```luau,beside
return function()
	local Rules = require(script.Parent.Rules)

	it("needs its stake for a duel", function()
		expect(Rules.judge(10, 10).kind).to.equal("Started")
		local answer = Rules.judge(4, 10)
		expect(answer.kind).to.equal("TooPoor")
		expect(answer.short).to.equal(6)
	end)
end
```

In a test, write `!` where the game writes `?? return`: `Wallet.of(ana)!.coins`. A `nil` there is a failure. A test that returns early passes, and when it ran none of its `expect`s, its line says so:

```text
ok    a purse opens, but it checked nothing
      it ended without running an `expect`: the first is at main.rivet:12
1 test: 1 passed (1 checked nothing), 0 failed
```

The game never runs a test, and its Luau leaves them out. Each test runs on its own, in a fresh copy of the program, once the game's top lines have run: bots made at the top of a file are there, and a timer started there goes on while the test waits. A test that wants none of it [begins with an empty game](#an-empty-game).

Keep the rules a game's tests check in functions with no Roblox in them, such as a price, a damage curve or who wins. Those tests run on Luau alone, the fastest way.

A comparison is checked before it runs. In Luau, a side compared with `"blue"` fails the test with nothing pointing at the comparison:

```rivet,fails
enum Side {
    Red
    Blue
}

fn pick_side(red: int, blue: int) -> Side {
    if blue < red { .Blue } else { .Red }
}

test("a newcomer joins the smaller side") {
    expect(pick_side(3, 2) == "Blue")
}
```

```text
main.rivet:11:12: error[wrong-type]: Side and string are never equal
  11 |     expect(pick_side(3, 2) == "Blue")
     |            ^^^^^^^^^^^^^^^^^^^^^^^^^
    help: a case of Side is written with a dot: `.Blue`
```

A loop that never ends is stopped, and the test says at which line. Roblox stops one too. Here it takes three minutes, since a whole war in one test may calculate that long without a wait. `RIVET_PATIENCE=20` makes it twenty seconds.

## A check that several tests share

`expect` goes in a test, or in a `test fn`: a function that only tests call. It may do all that a test may, so it can also `join` a player and press their keys.

```rivet,new
struct Run {
    left: int
    slowest: number
}

fn walk(men: int, gap: int) -> Run {
    Run(left: 0, slowest: 1 + men / gap / 100)
}

test fn all_came(run: Run, at_most: number) {
    expect(run.left == 0)
    expect(run.slowest <= at_most)
}

test("200 men go through a gap") {
    all_came(walk(200, 4), 1.6)
}

test("200 men go through a narrow gap") {
    all_came(walk(200, 2), 1.6)
}
```

```luau,beside
local function allCame(run: Run, atMost: number)
	expect(run.left).to.equal(0)
	expect(run.slowest <= atMost).to.equal(true)
end

it("200 men go through a gap", function()
	allCame(walk(200, 4), 1.6)
end)
```

A failure names the line that failed, both sides, and the test's line that asked:

```text
$ rivet test my-game
ok    200 men go through a gap
FAIL  200 men go through a narrow gap
      main.rivet:12: expect(run.slowest <= at_most)
        left:  2
        right: 1.6
        at main.rivet:20, in the test
2 tests: 1 passed, 1 failed
```

The game is built without its `test fn`s, so it can't call one:

```rivet,fails
test fn check(coins: int) {
    expect(coins >= 0)
}

on Players.entered |player| {
    check(0)
}

test("no debts") {
    check(5)
}
```

```text
main.rivet:6:5: error[test]: `check` is a `test fn`, which only a test calls, and this is the game's
  6 |     check(0)
    |     ^^^^^
   help: the game is built without it: a plain `fn check` can be called here too, with no `expect`, `join` or `press` in it
```

## An empty game

A game often fills its world at the top of a file. A test of twenty men then finds the game's own 600 there. With `empty: true` none of the game's lines has run: names have their values, and nothing is made, no timer goes on, and no `on` hears.

```rivet,new
struct Man {
    at: number
    goal: number
}

let men: [Man] = []

fn step() {
    for man in men {
        man.at += math.sign(man.goal - man.at)
    }
}

for i in 1..600 {
    men.push(Man(at: i, goal: 0))
}

every(0.1) {
    step()
}

test("the game begins with 600") {
    expect(men.len() == 600)
}

test("a man stops where he was sent", empty: true) {
    let man = Man(at: 0, goal: 5)
    men.push(man)

    for _ in 1..20 {
        step()
    }

    expect(man.at == 5)
    expect(men.len() == 1)
}
```

```text
$ rivet test my-game
ok    the game begins with 600
ok    a man stops where he was sent
2 tests: 2 passed, 0 failed
```

A `bench` takes it too. Nobody can `join` an empty game, since the lines that greet them haven't run. A test with players begins with the game as it is, and clears away what it doesn't want.

## Time that jumps

A test runs on a clock of its own. `await task.wait(30)` moves it 30 seconds on at once, running each `spawn` block, `after` timer, `every` turn and `task` thread due before then, in order. `os.clock()` and `os.time()` read it. It stands still while a test's code runs, so what a function takes is always 0 there: a [bench](speed.md) times it.

```rivet
var shield_up = false

fn raise_shield(seconds: number) {
    shield_up = true

    after(seconds) {
        shield_up = false
    }
}

test("a shield lasts its time") {
    raise_shield(10)
    await task.wait(9.9)
    expect(shield_up)
    await task.wait(0.2)
    expect(not shield_up)
}
```

```luau,beside
-- With TestEZ, a test waits as long as the game does: over 10 seconds here
return function()
	it("lasts its time", function()
		Shield.raise(10)
		task.wait(9.9)
		expect(Shield.up).to.equal(true)
		task.wait(0.2)
		expect(Shield.up).to.equal(false)
	end)
end
```

A stop in any of those threads fails the test, naming the thread. A wait that nothing will ever end fails it too, and so does a day of game time.

## Tests that reach Roblox

A test that reaches anything only Roblox has, such as `workspace`, a new Instance, a property, a remote, an `on` handler or a player's save, runs on a Roblox server instead, in the world as the place holds it, with the whole program run there first as the game does.

`rivet test` runs those on Rivet's stand-in server: a Roblox server written in Luau, off Roblox. Its clock jumps as a test's does, a tween moves with it, its events are deferred as Roblox's are, what no script holds any more is forgotten there too, and its random numbers start the same each run. What a server's script asks has Roblox's answer or none, but for the few below and what [a test's player](#what-a-tests-player-isnt) isn't: a test that reaches what it can't give as Roblox would, such as a property read before the game sets it, is listed as `skip`, with the line, and runs only on real Roblox. A test's world holds what the game keeps of its place in `place/`, as the place it builds does, so a test can read the map built in Studio. Its tags and attributes come too, so a `tag struct` hears what was tagged in Studio. A `Sound` plays to its end there, moves its `TimePosition` and fires `Ended`. How long its file is only Roblox knows: on the stand-in it is a second, or what the test says with `sound.SetAttribute("TimeLength", 2.5)`. A value the stand-in has no way to make, such as a `PhysicalProperties`, is kept as read: a test that reads it is `skip`, and runs on Roblox.

Two answers are its own, on purpose or because nobody outside Roblox knows better:

- **Work takes no time.** On Roblox, `os.clock()` before and after a loop says how long the loop took. Here the clock goes on with the frames, and by less than a millionth of a second each time it is read, so that a test says the same on every computer. A [bench](speed.md), or `rivet test --roblox`, says how long something takes.
- **The last digits of a hit.** Where a ray or a ball meets a part may be otherwise in the seventh digit, and so may the middle of `GetBoundingBox`. Ask whether two places are close, `(hit - there).Magnitude < 0.001`, never whether they are the same.

A test that needs physics runs on real Roblox alone, as [below](#tests-that-need-physics).

`rivet test --roblox` runs them on real servers of the test place too, through Open Cloud, and fails a test where the two disagree. It needs an Open Cloud key with Luau execution, in `$ROBLOX_API_KEY`, and the test place: `tools/roblox-test-place.json`, or `$RIVET_UNIVERSE_ID` and `$RIVET_PLACE_ID`. Its last line names the Roblox the servers ran, which is often a build ahead of Studio:

```text
12 tests: 12 passed, 0 failed, 7 on Roblox 0.751.0.7511587
```

A game's tests share one real server and run one after another, so a game takes one run, however many tests it has. When they go on for more than 15 seconds, up to four more servers take some of those left, if the place has them free. The longest begin first, as this computer remembers them from the last time, here and on the stand-in. After each test its scripts stop and the world is put back: parts, tags, attributes, terrain and the services' settings. Each test has data stores of its own, which are emptied after it: it finds nothing that another one saved. Rivet starts another server by itself where it has to, and says why:

- **A test left what can't be put back.** The tests after it go on a new server.
- **A test asks the data stores for more** than a server past its first seconds may. It runs again at the end, first on a new server.
- **The server died in a test,** as one does that runs out of memory. That test fails by its name, and the others go on.

The tests take real seconds there, while the stand-in server plays its own: one that waits half a minute takes half a minute. With `--verbose`, the report starts with how long each took. A place holds five test servers at once, shared by everyone who tests on it, so a run may wait for its turn. It says so, and for how long at most:

```text
waiting for Roblox's limit: 33 s so far, 15 minutes at most (This place already has 5 active game servers (limit 5). Delete a game server or wait for one to shut down.)
4 of 22 tests on Roblox are in, after 57 s, on 3 servers
```

`$RIVET_PATIENCE` sets how many seconds it waits. When that is over, the results that are in stay, and each test that had no turn is `skip`, `not run`, which fails the run.

The stand-in takes as many requests to data stores as Roblox does from a server with the test's players, and no more. Those that find no room wait or fail, with Roblox's words. On Roblox the test's server takes the most there can be, since its players aren't Roblox's.

The server is also asked about every asset id the game names, and one more line says whether each is there and of its field's kind ([animations and sounds](assets.md#each-id-checked-on-roblox)).

With `--verbose`, the place's switches follow, one a line: how the place sets each change Roblox is rolling out, as the server read it.

### Other luck, another order, another machine

To check that no test needs another one, run them in another order: `RIVET_ORDER=7` shuffles them, each number its own way, and `RIVET_ORDER=alone` gives each a server of its own.

Off Roblox a test runs the same way each time: `Random()` begins with the same seed, and the test in the server's first frame. `Random.new(7)` draws the same numbers as on Roblox, to the last digit. `RIVET_LUCK=2 rivet test` begins with another seed and up to a second later, each number its own way. With `--loss` it also loses other messages: which ones go is drawn for each frame by itself, so that a game which sends one more in some frame loses the same ones in all the others. A test that passes with some numbers and fails with others would fail now and then on Roblox: it looks a moment too early, or the game does something else when its player comes a moment later.

Each test's player sits at a machine with 60 frames a second and a screen of 1280 x 720. `RIVET_PLAYER=frames=30 rivet test` gives them another, and so do `screen=844x390` and `calm`, for whoever asked Roblox for less movement: one of them, or some with commas. At 30 frames a second a key that is tapped may be up again before the game looks. And what a game does a piece each frame takes twice as long there: the road's ground, made one sheet after the other, kept its players in the dark for 6.9 seconds instead of 3.9. Count seconds, and begin a few pieces at once.

### The Roblox that is coming

Roblox rolls out a change of behaviour in three phases, through a switch on a service, such as `Workspace.UseFixedSimulation`: first a place may turn it on early (`Enabled`), then it is on unless a place turns it off, then always on. A place that leaves it at `Default` gets the change when Roblox moves the phase.

`rivet test --roblox --next` runs the tests with every switch the test place leaves at `Default` turned on. The place goes to Roblox as a saved version, never published, so no live server runs it: of the place named `scratch` in `tools/roblox-test-place.json` (or `$RIVET_SCRATCH_PLACE_ID`), and without one of the test place itself, which is then saved back as it was. A test that fails there runs again with each switch on alone:

```text
FAIL  sounds are made the old way, on Roblox
      it fails with SoundService.AudioApiByDefault turned on alone
      main.rivet:18: expect(not new_audio_by_default())
2 tests: 1 passed, 1 failed, 2 on Roblox 0.751.0.7511587 with 5 switches turned on early
```

### Its settings on and off

A place can also be made with other settings than your test place: signals that run at once, parts that stream in, a physics step that isn't fixed, a rollout turned off. Two of them can break a test that each alone leaves alone.

`rivet test --roblox --switches` runs the tests in eight places, each a saved version of the scratch place as above. In the first every setting is off. In the others they are on and off in such a way that each two of them are once both on, once both off, and once only the one or the other. So eight places are enough for 25 settings, where every combination would be 33 million. A test that fails in some places and passes in others fails in a pattern that belongs to one setting, or to two:

```text
place 1 of 8, version 90: 0 of 2 tests failed
place 2 of 8, version 91: 1 of 2 tests failed
FAIL  sounds are made the old way, on Roblox
      it fails where SoundService.AudioApiByDefault is Enabled
      main.rivet:18: expect(not new_audio_by_default())
2 tests: 1 passed, 1 failed, 2 on Roblox 0.751.0.7511608 in 8 places, 25 settings on and off
```

What a test prints is compared too. A number that is further apart between two settings than between two places set alike is named, though every test passed:

```text
a ball falls: `height after half a second: #`, number 1 of 1: 35.27 where Workspace.PhysicsSteppingMethod is Fixed, 34.03 where Workspace.PhysicsSteppingMethod is Adaptive (13 times as far apart as places set alike)
```

It covers what a server does: a test server has no player's screen. Studio's beta features aren't among the settings, since no player has them.

Saving a version needs the key's `universe-places:write`, and downloading the test place its `legacy-asset:manage`.

## Players

Only in a test:

| | |
|---|---|
| `await join("Ana")` | Ana joins, with no character: her saves load, and `PlayerAdded`, `.added` and `Players.entered` handlers run |
| `await join("Bo", at: Vector3(10, 0, 0))` | Bo joins and gets a character standing there. As on Roblox it comes a frame after `PlayerAdded`, so a handler of that finds none yet, and also after one that the handler loads itself, unless `Players.CharacterAutoLoads` is false |
| `await join("Cy", loading: 8)` | Cy joins still loading, or watching a pre-roll ad: `PlayerAdded` runs at once, `on Players.entered` after 8 seconds |
| `await leave(ana)` | Ana leaves; waits until her saves are written |
| `build(ana, .Tower, at)` | a server remote, called as Ana's client would, through its checks and `@limit` |
| `say.last(ana)` | the last value the client remote `say` sent Ana, or `nil` |
| `press(ana, .ButtonR2)` | Ana presses and lets go of a key or button, of a `client input struct` too: her own client runs in the test |
| `await open_chest(ana)` | a server remote that answers: its answer, as Ana's client would get it |
| `await her_bag(ana)` | a client remote that gives back a value: what Ana's side holds. Only a test can call one |
| `press(ana, "Swing")` | Ana presses the touch button an `input struct` gives her, by its text |
| `press(ana, "Buy")` | Ana moves her mouse to the button on her screen that says so, itself or with a label on it, and clicks, after scrolling to it where a list hides it. The test fails, and says why, when none does or two do, and when no player could: another lies over it, it has no size, is cut off or beside the screen, or the game holds the mouse |
| `press(ana, "Open")` | Ana uses the nearest `ProximityPrompt` with that `ActionText`, held for its `HoldDuration`. The test fails when Roblox wouldn't show it to her: too far, switched off, or behind a wall from her head and from everywhere her camera can turn to about it, 12.5 studs out as it begins, or when she joined without `at:` and has no body. If she is moved away while she holds it, nothing is triggered |
| `hold(ana, .Space)`, `release(ana, .Space)` | presses without letting go, and lets go: for what a client reads each frame with `GetState()`, `IsKeyDown` or `IsMouseButtonPressed` |
| `tilt(ana, .Thumbstick1, Vector2(0, 1))` | moves a stick, or a trigger with a number |

The same name joins again as the same player, so a save loads back. A test's saves are removed after it.

```rivet
saved struct Wallet {
    coins: int = 0
}

client remote fn say(text: string) {
    print(text)
}

@limit(per_second: 2)
server remote fn claim(player: Player) {
    let wallet = Wallet.of(player) ?? return
    wallet.coins += 10
    say(player, "{wallet.coins} coins")
}

test("a claim pays, is limited, and is kept after leaving") {
    let ana = await join("Ana")
    claim(ana)
    claim(ana)
    claim(ana)
    expect(say.last(ana) == "20 coins")
    await leave(ana)
    let back = await join("Ana")
    expect(Wallet.of(back)!.coins == 20)
}
```

```luau,beside
-- A test can't make a Player, so the players, the saves and the remotes are
-- stand-ins written by hand, and the rate limit reads a clock the test fakes.
return function()
	it("pays, is limited, and tells the player", function()
		local ana = Fake.player("Ana")
		Profiles.fake(ana, { coins = 0 })
		Claim.onEvent(ana)
		Claim.onEvent(ana)
		Claim.onEvent(ana)
		expect(Profiles.dataOf(ana).coins).to.equal(20)
		expect(Fake.lastSent(ana, "Say")).to.equal("20 coins")
	end)
end
```

```text
$ rivet test my-game
ok    the game begins with 600
ok    a man stops where he was sent
ok    a shield lasts its time
ok    a claim pays, is limited, and is kept after leaving
4 tests: 4 passed, 0 failed
```

The third claim in the same second is dropped by `@limit(per_second: 2)`, as it would be from a real client.

## A full server

`rivet test --verbose` shows what each test printed (without it, the report shows what a failed test printed, and says how many others did), and after a test with players that lasted a second or more, the bytes the server sent each player, a second, by the model of Roblox's sends that [bench/wire](../../bench/wire/README.md) uses: 9 bytes a call, each value by its kind. The five remotes that sent most follow. A value it has no size for, such as an Instance, is counted apart:

```text
$ rivet test my-game --verbose
ok    the game begins with 600
ok    a man stops where he was sent
ok    a shield lasts its time
ok    a claim pays, is limited, and is kept after leaving
      Ana's side: 20 Instances, 0 calls heard, 0 sent, 0 lost
      Ana's side: 20 Instances, 0 calls heard, 0 sent, 0 lost
4 tests: 4 passed, 0 failed
```

A test of a full server joins as many players as one holds and plays the game for a while. On the stand-in its clock is the test's, so the seconds are game seconds; with `--roblox` they are a real server's.

## Each player's side

Each player who joins has the client's program run for them, in a world of their own: what the server puts in the Workspace, ReplicatedStorage and the other services Roblox shows a client, their own copy of every client variable, and nothing else. A stop there fails the test, and says whose side it was on:

```rivet,new
Folder(Name: "Map", Parent: ServerStorage)

client {
    let map = ServerStorage.FindFirstChild("Map")!
    print("playing on {map.Name}")
}

test("a player sees the map") {
    await join("Ana")
    await task.wait(1)
}
```

```text
$ rivet test my-game
FAIL  a player sees the map
      stopped with an error: on Ana's side: main.rivet:4: `ServerStorage.FindFirstChild("Map")` is nil
1 test: 0 passed, 1 failed
```

What a client changes stays on its side, as on Roblox, and a test's own lines are the server's. To check a player's side, ask it: a `client remote fn` that gives back a value runs there, and `await` waits for its answer.

```rivet
client var bag: [string] = []

client remote fn found(what: string) {
    bag.push(what)
}

client remote fn her_bag() -> [string] {
    bag
}

test("what Ana finds is in her bag, and in nobody else's") {
    let ana = await join("Ana")
    let ben = await join("Ben")
    found(ana, "a key")
    let hers = await her_bag(ana)
    let his = await her_bag(ben)
    expect(hers.len() == 1 and hers[1] == "a key")
    expect(his.len() == 0)
}
```

It gives back what a remote can: numbers, texts, structs, lists, or several values, `-> (int, string)`. The game itself never waits on a client, so only a test calls one, and it is not in the live game, nor is any other remote that only tests call. To see what a screen shows in each of its states, write a [story](screens.md#seeing-a-screen-without-playing).

### What a test's player isn't

On the stand-in she is a real `Player` in `Players`, with a `Backpack`, a `StarterGear` and a `PlayerGui`, and each new body brings what `StarterPack` and `StarterGui` hold. The rest of her nobody can make without a player:

- **Her body** has a root, a head and a Humanoid with an Animator, beside what `StarterCharacterScripts` holds and an empty `Health` and `Animate`. Asked for a limb or its `RigType`, the test is `skip`. A game or a test that puts a `StarterCharacter` into `StarterPlayer` gives everybody that body, as on Roblox. It doesn't walk or fall: a test moves it with `PivotTo`. The server says that its parts are loose and hers (`Anchored`, `GetNetworkOwner`). With `--roblox`, where things fall and nobody plays, they are anchored and nobody's. Another comes only by `LoadCharacterAsync`, where the old one stood, which is out of the world at once and destroyed a second later.
- **She heals** as on Roblox: a hundredth of `MaxHealth` each second, for as long as she lives. A script of the game's own named `Health` in `StarterCharacterScripts` ends that.
- **Her hands** press the game's own actions, buttons and prompts. `InputBegan` isn't told of it, and a run names each line that listens to it. What a held key does when a menu opens over it, and whether the dead can use a prompt, was never seen on Roblox: here the key stays down, and they can.
- **How her side answers** is held against recordings of Studio's play mode and Roblox's own pages, not against the app, which only a player runs.

With `--roblox` a real server has no player either: there she is a table that knows a player's most used names, and any other name stops the test.

A player is next to the server, unless a run says how far:

```text
rivet test my-game --ping 150 --loss 2
```

Everything then takes 75 to 105 ms each way, and 2% of it is lost and sent again, or lost for good when it went by `@latest`. With `--pause 300`, alone or beside them, a player's line stops for 300 ms, first within five seconds and then 5 to 15 seconds from one stop to the next: nothing arrives on either end, and then all of it at once. A test's line that calls a remote or presses a key for a player goes on once the server has heard it. The clock is still the test's own, so a run takes no longer, and goes the same way every time. This finds what a fast network hides, such as a call that names a part Roblox hasn't shown the player yet ([Bad connections](bad-connections.md) has what to write instead):

```rivet,new
server remote fn buy(player: Player, name: string) {
    Part(Name: name, Anchored: true, Parent: workspace)
    bought(player, name)
}

client remote fn bought(name: string) {
    let crate = workspace.FindFirstChild(name)!
    print("bought {crate.Name}")
}

test("every crate bought is there") {
    let ana = await join("Ana")

    for i in 1..20 {
        buy(ana, "Crate {i}")
        await task.wait(0.1)
    }
}
```

```text
$ rivet test my-game --ping 150 --loss 2
FAIL  every crate bought is there
      stopped with an error: on Ana's side: main.rivet:7: `workspace.FindFirstChild(name)` is nil
      it printed:
      Ana: bought Crate 1
      Ana: bought Crate 2
      Ana: bought Crate 3
      Ana: bought Crate 4
      [warning] Ana: main.rivet:7: `workspace.FindFirstChild(name)` is nil
        at main.rivet:7, in bought
        in the remote `bought`
1 test: 0 passed, 1 failed
```

Where the stand-in can't say what Roblox does, such as where a loose part falls, that player's side stops there and the test goes on. It then says `part` in place of `ok`, with where the side stopped under it, since what it checks may not have run.

A test's side has what goes wrong on some players' machines:

- **Frames of 0 seconds,** as Roblox may give: the first three, and three more half a second on. The next frame has their time. So a speed that divides by `dt` without asking whether it is 0 fails its test.
- **No memory left** for a mesh the game makes itself: `AssetService.CreateEditableMesh` gives one to a test's first player and `nil` to the second, and so on in turn. The first has room for 8 that aren't destroyed yet, and gets `nil` for a ninth, as in Studio on a PC: [`mesh_part`](loading.md#a-shape-the-game-works-out-itself) waits its turn. A picture, `CreateEditableImage`, is always `nil`.
- **A mesh too large for Roblox.** `CreateMeshPartAsync` refuses one wider than 2,048 studs, with more than 60,000 corners or 20,000 triangles, or without a face, in Roblox's words. `rivet place` names one from a file: [What Roblox doesn't tell you](traps.md#the-ground-ends-too-early).

What to know besides:

- Roblox lets a client move its own character and sends the server where it is. Here the test moves it, on the server.
- The first 8 players of a test have a side, and the rest are on the server alone.
- With `--verbose`, a line under each test says how many Instances and calls each player's side got, and what it sent and lost.
- `--roblox` runs no player's side, since a server started for a test has no real players. A test that asks one something runs here alone, and says so. One that only tells it something, such as a `client remote fn` that pulls a trigger, runs there too, and nothing happens. So press the hands on the server when it's the server's work you check.

What a player's side asks of Roblox and the stand-in doesn't have is listed before the tests run, each with the first line that asks for it:

```text
a test player's side has no `UserInputService.GetStringForKeyCode` (shop.rivet:11): it stops there
a test player's side never hears `Part.Touched` (pads.rivet:17): it goes on without
```

## What no test ran

`--coverage` lists the game's lines no test ran, on Luau or on the stand-in server, without the tests' own, the framework's and the packages':

```text
$ rivet test examples/beacons --coverage
...
coverage: 322 of 726 lines ran
  rules.rivet:31-35      match self {
  rules.rivet:42-44      Scatter => 60
```

The players' sides are counted on their own, after it: `on the players' sides, coverage: 550 of 652 lines ran`.

## A game that plays itself

Your tests check what you thought of. `rivet test --random` looks for what you didn't: players join, act, die and leave at random, 1 to 200 of them, near and far, and every one of them sends every remote and presses every key and button, mostly as a player would and sometimes as a cheat would.

```rivet,new
let PRIZES = ["a hat", "a boat", "a dog"]

player struct Bag {
    prize: string = ""
}

@limit(per_second: 20)
server remote fn choose(player: Player, prize: int) {
    let bag = Bag.of(player) ?? return
    bag.prize = PRIZES[prize]
}

test("a prize is chosen") {
    let ana = await join("Ana")
    choose(ana, 2)
    expect(Bag.of(ana)!.prize == "a boat")
}
```

The test passes. A minute of play finds what it doesn't ask about, and gives a test that shows it, to paste into the game and keep:

```text
rivet test --random 1m my-game

fault 1: the game's code stops
  main.rivet:10: no place 5 in a list of 3
  found after 1 s, in 41 of 64 plays
  play it again: rivet test --random --play 1 my-game
  a test that fails the same way:

    test("random play 1") {
        let ana = await join("Ana")
        choose(ana, 5)
    }
```

A fault is one of these:

| It says | What went wrong |
|---|---|
| the game's code stops | an error, on the server or on a player's side |
| code that never ends | a loop that never waits |
| code that takes too long | more than a quarter of a second in one go; a whole one behind the dark of `rivet.loading`, where nobody sees a frame that takes longer |
| steps that take too long | a server's step longer than three frames, second after second |
| something grows without end | Instances, waiting threads, `on` blocks, a list or memory that each visit leaves more of, once everybody has left |
| a save goes wrong | a value that can't be saved, a save that didn't load, or one that the game changed after its player had left and it was written for the last time, so that the change is lost |
| a player's side differs from the server | a field of a `.mine`, or a `synced var`, that stood still on the server and is still something else on a player's side seconds later |

A refused call or your own `warn` is no fault. After the faults come the lines of the game that no play ran, longest first: a fault there isn't found. Where the stand-in can't say what Roblox does, that thread stops and the report says so. It has no physics: a player who walks into a part touches it, but a loose part stays where the game put it. Each player's machine stands still now and then for up to 5 seconds, as when a picture loads; the next frame has all their time.

`rivet test --random` plays for a minute; give it a time to play longer, `10m` or `8h`. Each play has a number, and `--play 37` plays that one again, the same way. `--from 1000` starts at another number, so a second night plays other games. `--players 8` is how many are here at once at most, `--ping 150 --loss 2` puts all of them that far away, and `--at-once 2` leaves the rest of your computer free. It ends with an error when it found a fault, as a failed test does.

An hour in one go shows what only an evening of play does. `--minutes 60` makes one play that long, with one player here from its start to its end and others who come and go. It prints a line for each minute: a step's time, the memory, the Instances, what waits, on the server and on that player's side. What still rises after the first quarter of an hour is a fault, with the name of what there is more of:

```text
$ rivet test --random --minutes 60 --players 6 --ping 200 --loss 5 my-game
                        the server                      | a player's side
minute players step ms     MB Instances  waiting on blocks | Instances waiting calls
     1       6    0.01    1.8       103        1         1 |       120       0     0
     2       6    0.00    2.0       163        1         1 |       180       0     0
   ...
    45       6    0.02   12.1      2743        1         1 |      2760       0     0

fault 1: something grows without end
  Instances on the server: 1273 in minutes 16 to 25, 2471 in minutes 36 to 45, 1800 more of Part "Mark"
```

`MB` counts all of it, the players' sides too. When it climbs and no list is named, look for a map the game fills with what it makes once and uses again: it is full only when everything has been seen, which takes hours. The farm kept the steps of soldiers far away for each speed, way and height of the look, 200 KB each. Say how many stay, and let go of the one used longest ago:

```rivet,new
struct Drawing {
    of: string
    used: number = 0
}

let KEPT = 50

client let drawings: [string: Drawing] = [:]

client fn drawing(of: string) -> Drawing {
    let there = drawings[of]

    if there == nil and drawings.len() >= KEPT {
        var oldest = ""
        var used = math.huge

        for (name, one) in drawings {
            if one.used < used {
                oldest = name
                used = one.used
            }
        }

        drawings.remove(oldest)
    }

    let one = there ?? Drawing(of: of)
    one.used = os.clock()
    drawings[of] = one
    one
}

client {
    print(drawing("oak").of)
}
```

What a list keeps for each player or bot, by their id, goes into their own struct: it goes with them.

## What always holds

Some things hold whatever happens: nobody stands in a wall, a tank is never below empty. Say each once, in the game, and every test asks it in every frame:

```rivet,new
use rivet.holds.{always}

player struct Bag {
    coins: int = 10
}

always("nobody owes coins", || {
    let owes = Players.playing().find(|player| (Bag.of(player)?.coins ?? 0) < 0) ?? return nil
    "{owes.Name} has {Bag.of(owes)!.coins}"
})

server remote fn buy(player: Player) {
    let bag = Bag.of(player) ?? return
    bag.coins -= 4
}

test("a hat costs four coins") {
    let ana = await join("Ana")
    buy(ana)
    expect(Bag.of(ana)!.coins == 6)
}
```

The function gives what is wrong, or `nil`. What is wrong stops the code there, so a test fails by it that asks about something else, and a game that plays itself gives the shortest way to it:

```text
fault 1: the game's code stops
  rivet/holds.rivet:37: nobody owes coins: Di has -2
  found after 1 s, in 141 of 141 plays
  a test that fails the same way:

    test("random play 26") {
        let di = await join("Di", at: Vector3(-33, 3, -40))
        buy(di)
        buy(di)
        buy(di)
    }
```

It is asked off Roblox and in Studio. A live game asks nothing, so it costs nothing there.

`grows`, in a test, asks that more of something does more: `grows("gas", [0, 0.5, 1], |gas| drive(gas), by: 1)` stops where one amount doesn't do at least 1 more than the one before it. An air brake that slows an aircraft less when it is open is found that way.

## Tests that need physics

The stand-in runs no physics, so `rivet test` lists a test that needs it as `skip`, and `rivet test --roblox` runs it, on a server where parts fall and touch. Physics is a touch (`Touched`, `TouchEnded`), where a loose part is once a moment has passed, a Humanoid's deaths and states (`Died`, `StateChanged`, `Running`, `MoveToFinished` and the rest), an Explosion's `Hit`, an animation track's `Ended`, `DidLoop` and `KeyframeReached`, and RunService's `Stepped`, `PreSimulation` and `PostSimulation`:

```rivet,new
test("a ball falls onto the floor") {
    let floor = Part(
        Anchored: true,
        Size: Vector3(40, 1, 40),
        Position: Vector3(0, 500, 0),
        Parent: workspace,
    )

    var touches = 0

    on floor.Touched |_| {
        touches += 1
    }

    let _ball = Part(
        Position: Vector3(0, 520, 0),
        Parent: workspace,
    )

    await task.wait(3)
    expect(touches > 0)
}
```

```text
$ rivet test my-game
skip  a ball falls onto the floor
      runs on Roblox, with --roblox: the stand-in server runs no physics, so it can't fire `Part.Touched`, at main.rivet:11
1 test: 0 passed, 0 failed, 1 on Roblox not run
```

With `--roblox`:

```text
ok    a ball falls onto the floor, on Roblox
1 test: 1 passed, 0 failed, 1 on Roblox 0.751.0.7511604
```

The floor stands high up, since the test runs in the test place's own world, where a ball at 20 studs may land on something else.

To test who stands where, use `part.entered` and `part.players()` ([areas](areas.md)), which Rivet works out without physics, so those tests run off Roblox too.

## Every save, and in CI

`rivet dev` runs the tests each time a file is saved, and begins again when you save before they are done. In CI, run `rivet check`, which fails on any error or warning, then `rivet test`, which fails on any failed test.

Some checks need two servers, or a real Roblox client, which a test can't have. The repository's own are in `tests/roblox/`, run with `python3 tests/roblox/run.py <name>`.

## Where it is in the reference

[language.md, Tests](../../language.md#tests).
