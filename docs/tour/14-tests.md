# 14. Tests

Testing Luau game code means opening Studio and playing. Rivet's tests run without Studio, in a moment, and can play players.

## A test

`test("what it checks") { ... }` at the top level of a file is a test. `expect(ok)` fails the test when `ok` is false.

```rivet
fn damage(distance: number) -> int {
    if distance < 5 { 14 } else if distance < 20 { 8 } else { 3 }
}

test("a hit is hardest up close") {
    expect(damage(1) == 14)
    expect(damage(10) == 8)
    expect(damage(50) == 3)
}
```

```luau,beside
-- ReplicatedStorage/Damage.spec.luau, with TestEZ, run in Studio
return function()
	local damage = require(script.Parent.Damage)

	describe("damage", function()
		it("is hardest up close", function()
			expect(damage(1)).to.equal(14)
			expect(damage(10)).to.equal(8)
			expect(damage(50)).to.equal(3)
		end)
	end)
end
```

```text
$ rivet test tour
ok    a hit is hardest up close
1 test: 1 passed, 0 failed
```

The game never runs a test; the Luau it is built into leaves them out. `rivet test` runs each test on its own, in a fresh copy of the program, once the game's top lines have run.

When an `expect` that compares fails, it shows both sides:

```rivet,new
fn damage(distance: number) -> int {
    if distance < 5 { 13 } else { 3 }
}

test("a hit is hardest up close") {
    expect(damage(1) == 14)
}
```

```text
$ rivet test tour
FAIL  a hit is hardest up close
      main.rivet:6: expect(damage(1) == 14)
        left:  13
        right: 14
1 test: 0 passed, 1 failed
```

## Time that jumps

A test can wait, on a clock of its own. `await task.wait(30)` moves the clock 30 seconds on at once, running every `spawn`, `after` and `task` thread due before then, in order. A minute of a round takes no time:

```rivet,new
var round_left = 0

fn start_round(seconds: int) {
    round_left = seconds

    spawn {
        while round_left > 0 {
            await task.wait(1)
            round_left -= 1
        }
    }
}

test("a round counts down to 0") {
    start_round(60)
    await task.wait(30.5)
    expect(round_left == 30)
    await task.wait(30)
    expect(round_left == 0)
}
```

```luau,beside
-- With TestEZ. The round takes its wait as a value, so a test can fake it.
local function startRound(seconds: number, wait: (number) -> ())
	local round = { left = seconds }

	task.spawn(function()
		while round.left > 0 do
			wait(1)
			round.left -= 1
		end
	end)

	return round
end

return function()
	it("counts down to 0", function()
		local waits = 0

		local round = startRound(60, function()
			waits += 1
		end)

		expect(round.left).to.equal(0)
		expect(waits).to.equal(60)
	end)
end
```

```text
$ rivet test tour
ok    a round counts down to 0
1 test: 1 passed, 0 failed
```

`os.clock()` and `os.time()` read the test's clock. A stop in any thread fails the test, naming the thread.

## Tests that play players

A test that reaches Roblox, such as an Instance, a remote, an `on` handler or a player's save, runs on a Roblox server instead. `rivet test` runs it on Rivet's stand-in server, a Roblox server written in Luau, off Roblox; `rivet test --roblox` runs it on a real server too, through Open Cloud, and fails it where the two disagree.

In a test, `await join("Ana")` plays a player who joins. A server remote is called with the player first, and goes through the same checks a client's call does. `say.last(ana)` is the last value the client remote `say` sent Ana.

```rivet,new
var visits = 0

client remote fn say(text: string) {
    print(text)
}

on Players.entered |player| {
    visits += 1
    say(player, "Welcome, {player.Name}, visitor {visits}")
}

@limit(per_second: 2)
server remote fn wave(player: Player) {
    say.all("{player.Name} waves")
}

test("each player is welcomed, and a wave reaches everyone") {
    let ana = await join("Ana")
    expect(say.last(ana) == "Welcome, Ana, visitor 1")
    let bo = await join("Bo")
    wave(ana)
    expect(say.last(bo) == "Ana waves")
}
```

```luau,beside
-- A test can't make a Player, so it hands the code tables that look like one,
-- and the remotes are played by hand in Studio with two clients.
return function()
	it("welcomes each player", function()
		local sent = {}

		local remote = {
			FireClient = function(_, player, text)
				sent[player.Name] = text
			end,
		}

		Welcome.onPlayer({ Name = "Ana" }, remote)
		expect(sent.Ana).to.equal("Welcome, Ana, visitor 1")
	end)
end
```

```text
$ rivet test tour
ok    each player is welcomed, and a wave reaches everyone
1 test: 1 passed, 0 failed
1 test printed something: --verbose shows it
```

`await leave(ana)` waits until her saves are written, and the same name joins again as the same player, so a test can check that progress survives a visit. `press(ana, .ButtonR2)` presses a key or button for her. [Testing](../guides/testing.md) has all of it, with coverage and runs on real Roblox.

Leaving out the `await` is an error. In Luau, the test goes on before the player is in, so it passes some runs and fails others:

```rivet,fails
test("a player joins") {
    let ana = join("Ana")
    expect(ana.Name == "Ana")
}
```

```text
main.rivet:2:15: error[await]: `join` can wait, and other code runs meanwhile: write `await` before the call
  2 |     let ana = join("Ana")
    |               ^^^^^^^^^^^
```

Next: [a whole game](15-a-whole-game.md).
