# A step that keeps something outside its thing is an error

A `step` of `rivet.act` can go back and run again. What it changes outside its thing isn't put back, so the count below grew by itself, and `math.random()` and `os.clock()` gave each side another number. Studio's check found some of these while the game ran. Now the compiler finds them, and says what to write instead. [Acting at once](../guides/at-once.md#the-usual-slip)

```rivet,before
var dashes = 0

fn step(runner: Runner, at: Now) {
    if runner.near.left > 0 and runner.hands.dash.take() {
        dashes += 1
        runner.near.speed = 60 + math.random() * 5
    }
}
```

```rivet,new
use rivet.act.{Nothing, Press, Step, Thing}

struct Pace {
    left: int = 3
    dashes: int = 0
    speed: number = 16
}

struct Pads {
    dash: Press = Press()
}

fn step(
    runner: Thing[Pace, Nothing, Nothing, Pads],
    at: Step[Pace, Nothing, Nothing, Pads, string],
) {
    if runner.near.left > 0 and runner.hands.dash.take() {
        runner.near.dashes += 1
        runner.near.speed = 60 + Random(at.tick).NextNumber() * 5
    }
}
```

A step that goes through a map or a set is an error too where the order matters, as when the first one it comes to takes the most: the same keys come in another order on each side. [What to write](../errors.md#again-a-function-that-runs-again-which-keeps-or-reads-what-doesnt-go-back)

A library of your own says the same with two marks: [`@again` and `@once`](../../language.md#functions-that-run-again).
