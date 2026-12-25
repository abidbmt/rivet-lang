# Finding a bug

<!-- guide 270
job: from what a player says to a test that shows it, and the fix
luau: `print`, Studio's debugger, the Error Report
-->

Much of what a Luau game finds out while it runs, Rivet says as you type: a misspelt field, a `nil` nobody looked at, a case forgotten. What is left are the real ones, where the code does what you wrote and not what you meant. This guide finds one, start to finish, and says where to look for the others.

| What you see | Look here |
|---|---|
| Rivet refuses the code | The error names the line and often the fix. `rivet explain maybe-nil` says more about an error's code, and so does [Errors explained](../errors.md) |
| The game stops | [The line it stopped at](#a-stop-names-its-line), and how it got there |
| No error, and a wrong number | [A test that shows it](#make-it-a-test), then [a look inside](#look-inside) |
| It only happens to others | [Their side, and their connection](#it-only-happens-to-others) |
| You saw it while you played, and it is gone | [One key keeps the moment](#it-just-happened) |
| Players tell you of it | [The live game's errors](#it-happens-in-the-live-game) |
| It is slow | [`rivet profile`](shipping.md#slow-code) |

## A stop names its line

Rivet stops where something can't go on, such as a `!` on a `nil`, and never goes on with a wrong value:

```rivet
struct Hit {
    shooter: string
    damage: int
}

synced var hits: [Hit] = []

fn best(hits: [Hit]) -> Hit {
    hits[hits.len()]
}

fn report(hits: [Hit]) -> string {
    let hit = best(hits)
    "{hit.shooter} hit hardest, for {hit.damage}"
}

@limit(per_second: 1)
server remote fn ask_report(player: Player) {
    print("{player.Name} is told: {report(hits)}")
}

test("a report") {
    let ana = await join("Ana")
    hits = [Hit(shooter: "Ana", damage: 34)]
    ask_report(ana)
    await task.wait(2)
    hits = []
    ask_report(ana)
    await task.wait(1)
}
```

```text
$ rivet test range
FAIL  a report
      stopped with an error: main.rivet:9: no place 0 in a list of 0
      it printed:
      Ana is told: Ana hit hardest, for 34
      [warning] main.rivet:9: no place 0 in a list of 0
        at main.rivet:9, in best
        at main.rivet:13, in report
        at main.rivet:19, in ask_report
        at main.rivet:18
        in the remote `ask_report`, sent by Ana (4960259406): ask_report()
        the last calls the server heard, oldest first:
          Ana (4960259406): ask_report(), 2.0 s before
          Ana (4960259406): ask_report(), 0.0 s before
1 test: 0 passed, 1 failed
```

Read it from the top. The first line says what went wrong and where: `best` asks for the last hit of a list that has none. Then comes how it got there: the remote, who sent it, and what the server heard just before. Each function on the way is named. A live game's errors [look the same](shipping.md#live-errors-by-rivet-line), but for a short function: Luau makes it part of its caller there, and the stop reads `at main.rivet:9, called in report`.

`best` is right to stop. The slip is in `report`, which never asked if there was a hit. In Luau, `hits[#hits]` would be `nil`, and the game would stop later, in `report`, naming a line that isn't to blame.

So make the type say so. With `-> Hit?`, Rivet points at every place that has to ask:

```rivet,fails
struct Hit {
    shooter: string
    damage: int
}

fn best(hits: [Hit]) -> Hit? {
    if hits.len() == 0 { nil } else { hits[hits.len()] }
}

fn report(hits: [Hit]) -> string {
    let hit = best(hits)
    "{hit.shooter} hit hardest, for {hit.damage}"
}
```

```text
main.rivet:12:7: error[maybe-nil]: `hit` may be nil (Hit?), so it has no `shooter`
  12 |     "{hit.shooter} hit hardest, for {hit.damage}"
     |       ^^^
    help: handle the nil where `hit` is made: `let hit = best(hits) ?? return ""`
```

And `let hit = best(hits) ?? return "nobody hit anything"` answers it.

In Studio, `rivet play my-game` starts a playtest and shows its output in your terminal, each stop with its Rivet line.

## Make it a test

Players say: "Sometimes I have one round too few after a reload." Here is the reload. It is close to [the library's own](../../framework/rifle.rivet), where a carbine holds 30 rounds in its magazine and one more in the chamber:

```rivet,new
struct Gun {
    rounds: int = 31
    chambered: bool = true
    spare: [int] = [30, 30]
}

-- The old magazine goes back in its pouch, and the fullest one goes in. The round in the chamber stays.
fn reload(gun: Gun) {
    if gun.rounds > 0 {
        gun.spare.push(gun.rounds)
    }

    gun.spare.sort(|a, b| a < b)
    gun.rounds = gun.spare.pop() ?? 0
    gun.chambered = true
}
```

Don't play until it happens. Write down what should be true, in numbers, the smallest case first:

```rivet
fn all_rounds(gun: Gun) -> int {
    var sum = gun.rounds

    for rounds in gun.spare {
        sum += rounds
    }

    sum
}

test("a reload keeps the round in the chamber") {
    let gun = Gun(rounds: 11)
    let before = all_rounds(gun)
    reload(gun)
    expect(all_rounds(gun) == before)
    expect(gun.rounds == 31)
}
```

```text
$ rivet test range
FAIL  a reload keeps the round in the chamber
      main.rivet:33: expect(gun.rounds == 31)
        left:  30
        right: 31
1 test: 0 passed, 1 failed
```

That is the bug, every time, in a moment, and with nothing else around it. It says more, too: no round is lost, since the first `expect` holds. The gun holds one too few.

## Look inside

A `print` in the code or the test shows under a test that failed, and under every test with `--verbose`. A string holds any value, a struct or a list too:

```rivet
test("where the chamber's round goes") {
    let gun = Gun(rounds: 11)
    print("before {gun}")
    reload(gun)
    print("after  {gun}")
    expect(gun.rounds == 31)
}
```

```text
$ rivet test range
FAIL  a reload keeps the round in the chamber
      main.rivet:33: expect(gun.rounds == 31)
        left:  30
        right: 31
FAIL  where the chamber's round goes
      main.rivet:41: expect(gun.rounds == 31)
        left:  30
        right: 31
      it printed:
      before Gun(rounds: 11, chambered: true, spare: [30, 30])
      after  Gun(rounds: 30, chambered: true, spare: [11, 30])
2 tests: 0 passed, 2 failed
```

There it is: the old magazine went back with 11. One of those was in the chamber, not in the magazine.

To see every step instead, stop the program and look. In VS Code, click beside a line to set a breakpoint, and press F5: the test stops there, with each name's value, and goes on a line at a time. The game's own code never changes for it. [Neovim](../../editors/nvim/README.md) does the same through nvim-dap.

To try one line of Rivet, type it: `rivet repl` runs each line as you enter it and shows what it gives.

## Fix it, and keep the test

```rivet,new
struct Gun {
    rounds: int = 31
    chambered: bool = true
    spare: [int] = [30, 30]
}

-- The old magazine goes back in its pouch with what it holds, and the fullest one goes in. The round in the
-- chamber stays.
fn reload(gun: Gun) {
    let chamber = if gun.chambered { 1 } else { 0 }

    if gun.rounds > chamber {
        gun.spare.push(gun.rounds - chamber)
    }

    gun.spare.sort(|a, b| a < b)
    gun.rounds = chamber + (gun.spare.pop() ?? 0)
    gun.chambered = gun.rounds > 0
}

test("a reload keeps the round in the chamber") {
    let gun = Gun(rounds: 11)
    reload(gun)
    expect(gun.rounds == 31)
    expect(gun.spare.contains(10))
}

test("an empty gun gets a whole magazine") {
    let gun = Gun(rounds: 0, chambered: false)
    reload(gun)
    expect(gun.rounds == 30)
}
```

```luau,beside
type Gun = { rounds: number, chambered: boolean, spare: { number } }

-- The old magazine goes back in its pouch with what it holds, and the fullest one goes in. The round in the
-- chamber stays.
local function reload(gun: Gun)
	local chamber = if gun.chambered then 1 else 0

	if gun.rounds > chamber then
		table.insert(gun.spare, gun.rounds - chamber)
	end

	table.sort(gun.spare)
	gun.rounds = chamber + (table.remove(gun.spare) or 0)
	gun.chambered = gun.rounds > 0
end

-- ReplicatedStorage/Reload.spec.luau, with TestEZ, run in Studio
return function()
	it("keeps the round in the chamber", function()
		local gun = { rounds = 11, chambered = true, spare = { 30, 30 } }
		reload(gun)
		expect(gun.rounds).to.equal(31)
		expect(table.find(gun.spare, 10)).to.be.ok()
	end)

	it("gives an empty gun a whole magazine", function()
		local gun = { rounds = 0, chambered = false, spare = { 30, 30 } }
		reload(gun)
		expect(gun.rounds).to.equal(30)
	end)
end
```

```text
$ rivet test range
ok    a reload keeps the round in the chamber
ok    an empty gun gets a whole magazine
2 tests: 2 passed, 0 failed
```

Leave the test in. `rivet dev` runs it at each save, so this bug can't come back unseen. Write the neighbour's test while you are there, as the second one here: a bug is seldom alone.

`rivet test my-game --coverage` lists the lines no test ran, which is where the next one hides.

## Rivet's warnings

`rivet check my-game` lists code that is allowed and is likely a slip. The editor underlines the same. Read them before you search:

```rivet,warns
struct Gun {
    rounds: int = 30
}

fn reload(gun: Gun, full: int) {
    let rounds = gun.rounds
    gun.rounds = gun.rounds
    print("{full} rounds")
}

reload(Gun(), 30)
```

```text
main.rivet:6:9: warning: `rounds` is never read
  6 |     let rounds = gun.rounds
    |         ^^^^^^
   help: remove it
main.rivet:7:5: warning: this sets `gun.rounds` to itself, which changes nothing
  7 |     gun.rounds = gun.rounds
    |     ^^^^^^^^^^^^^^^^^^^^^^^
   help: remove the line, or set it to the value meant
```

## It only happens to others

A bug you never see is often on a player's side, or on a player's connection. Three things to try, each a test:

- **Their side.** Each player who joins a test runs the client's code too. A stop there names them: `on Ana's side: main.rivet:7`. [Each player's side](testing.md#each-players-side).
- **Their connection.** `rivet test my-game --ping 150 --loss 2`: [Bad connections](bad-connections.md).
- **Two at once.** Have two players join, and let them do it in the same second.

## It just happened

Something looked wrong, and a second later it was gone. With `rivet.here` in the game, U keeps the last 15 seconds and the next 2, so you need no film and no words:

```rivet,new
use rivet.act.{Nothing, RATE, Rules, host, screen_of}
use rivet.here.{Moments, moment_key}

struct Near {
    at: Vector3 = Vector3(0, 3, 0)
}

struct Hands {
    way: Vector3 = Vector3.zero
}

let rules: Rules[Near, Nothing, Nothing, Hands, Nothing] = Rules(
    near: Near(),
    own: Nothing(),
    kept: Nothing(),
    hands: Hands(),
    step: |runner, _| {
        runner.near.at += runner.hands.way * 12 / RATE
    },
    place: |runner| CFrame(runner.near.at),
)

let arena = host(rules)

-- What everybody did.
Moments(host: arena).keep()
arena.run()

on Players.entered |player| {
    arena.add(player)
}

-- What this player saw, heard and pressed.
client let screen = screen_of(rules, Players.LocalPlayer!, |_| {})

client {
    moment_key(screen)
    screen.run()
}
```

It works in Studio alone, and a small line at the left says that it is on. In a game that players join, it keeps nothing and shows nothing. A second U within a second asks for a word on what was wrong. A game that keeps its things some other way than `rivet.act` writes `moment_key_alone()`: then only the player's own screen is kept.

What is kept is the game and nothing else: what everybody did, your hands, the camera of each frame, the sounds, the words on the screen, the errors, and what the rules knew. Players' names are gone over. Nothing is sent anywhere: it is printed, and what a game prints stands in Studio's own log on your computer (`%LOCALAPPDATA%\Roblox\logs` on Windows, `~/Library/Logs/Roblox` on a Mac). [tools/here.py](../../tools/here.py) reads such a log, films the moment without Studio, and with `--test` writes a copy of the game with a test that plays the same moment again.

## It happens in the live game

`rivet errors my-game` lists what stopped in the live game, by Rivet line, with how often. For a remote it says who sent it and what the server heard just before, so you can play it again as a test: [Live errors](shipping.md#live-errors-by-rivet-line).

For what isn't an error but shouldn't happen, leave a note. A `warn` with its values in the string is counted once however the values change, and `rivet logs my-game` shows it:

```rivet,new
fn refuse(item: string, coins: int, price: int) {
    warn("could not buy {item}: {coins} coins, needs {price}")
}
```

## Where to go next

- [Testing](testing.md): players, time that jumps, and tests on real Roblox.
- [Errors explained](../errors.md): each error, with code that gives it and the fix.
- [Shipping](shipping.md): live errors, logs and slow code.
