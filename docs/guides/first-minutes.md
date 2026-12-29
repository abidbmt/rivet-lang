# The first minutes

<!-- guide 135
job: the one key a new player doesn't find, shown when they need it and never again
luau: a flag for each hint in the save, a picture of the key for each device, an analytics call at each step
-->

A new player decides within minutes whether a game is for them. They skip pages of text, and they find W, the mouse and the left click without you. What they don't find is the key that makes your game good. `rivet.goals` tells them that one key at the moment they need it, and never again.

```rivet
-- main.rivet
use rivet.goals.{Ask, RivetGoals, goals, teach}

client input struct Keys {
    @keys(.MouseRightButton, .ButtonL2, touch: "Shield")
    guard: bool

    @keys(.R, .ButtonR1, touch: "Heavy")
    heavy: bool
}

-- What the player's fight is like now. Your game has this already.
player struct Fight {
    foe_near: bool = false
    shield_ahead: bool = false
}

pub enum Lesson {
    Shield
    Heavy
    Chest
}

text Taught in English {
    Shield => "Shield up"
    Heavy => "Breaks a shield"
    Chest => "Find the chest"
}

let lessons = goals(Lesson.cases, |lesson| "{lesson}")

client fn ask(lesson: Lesson) -> Ask[Lesson] {
    match lesson {
        Shield => Ask(text: Taught.Shield, key: Keys.guard, needed: || Fight.mine.foe_near, wait: 1)
        Heavy => Ask(text: Taught.Heavy, key: Keys.heavy, needed: || Fight.mine.shield_ahead, after: .Shield)
        Chest => Ask(text: Taught.Chest, wait: 20)
    }
}

client {
    teach(Lesson.cases, ask)
}
```

Each goal is a case of your own enum, so a new one without its line in `ask` doesn't compile. The player sees the key of what they hold, and your words beside it, in their language. A key is drawn with its name on it, a mouse button as a mouse with that button lit, a gamepad's as its own picture. On a phone the button itself gets a ring. [`keycap`](input.md#what-the-player-sees) draws the same key anywhere else in your game.

In Luau this is a flag in the save for each hint, a loop that looks when to show it, a picture of the key for each device, and a line for the analytics at each place where it is done.

## When a line comes, and when it goes

| Field | What it says |
|---|---|
| `text` | Four words or fewer. It is read again while it shows, so it can say where somebody is now |
| `key` | The action to press. Using it while it is needed is what does the goal |
| `needed` | Whether now is the time. Asked ten times a second, so keep it short |
| `done` | Whether it is done, when a key alone doesn't tell: `\|\| me.climbing` |
| `after` | Another goal that comes first |
| `stays` | `true` for what a player can't go on without: the line stays until it is done |
| `wait` | So many seconds it is needed before it shows, 3 if you say nothing |

`wait` is what keeps a tutorial out of the way: whoever knows the key uses it within three seconds, and never sees a word. One line shows at a time. It goes when the goal is done, when it isn't needed any more, or after nine seconds. Then it comes back only when it is needed anew, three times a visit at most: what is needed all along, such as picking somebody in a game of orders, says `stays: true`. Twenty seconds pass before the next one, unless that one `stays`: a player who is taught one key after another leaves.

A goal with neither `key` nor `done` is finished by the server, with `finish`. It gives `true` the first time only, which is the moment for a reward:

```rivet
saved struct Purse {
    coins: int = 0
}

fn open_chest(player: Player) {
    if lessons.finish(player, .Chest) {
        let purse = Purse.of(player) ?? return
        purse.coins += 50
    }
}
```

## It is saved

What a player has done is saved with them, by the case's name. A goal you add later is asked of old players too, once they need it. Rename a case and it is a new goal. When the save can't be loaded, nothing is asked: a player who knows the game is never taught it again by mistake.

## Where players leave

Roblox counts it for you. In the Creator Dashboard, under Analytics, Funnels, the funnel "Goals" has two steps: `Came`, the first time a player needed the goal, and `Done`. Break it down by the custom field `CustomField01`, which holds the goal's name, and you see for each how many came to it and how many got through. The game writes nothing for this. Roblox counts only in a published game, not in Studio.

A goal many come to and few do is either said badly or not worth doing. Try fewer words first.

## A test that learns

Play it as a new player does: need it, wait for the line, press the key.

```rivet
test("the shield is taught once") {
    let ana = await join("Ana")
    await task.wait(1)
    Fight.of(ana)!.foe_near = true
    await task.wait(2)
    expect(RivetGoals.of(ana)!.came.has("Shield"))
    press(ana, .MouseRightButton)
    await task.wait(0.5)
    expect(lessons.knows(ana, .Shield))
}

test("a chest pays once") {
    let ana = await join("Ana")
    open_chest(ana)
    open_chest(ana)
    expect(Purse.of(ana)!.coins == 50)
}
```

```text
$ rivet test my-game
ok    the shield is taught once
ok    a chest pays once
2 tests: 2 passed, 0 failed
```

## Choose few

We asked three strangers what they would press in the first minute of three of our own games, from pictures alone. All three knew walking, looking, hitting, aiming, reloading and running. None found the parry, the heavy blow, leaning or holding their breath. So the crypt teaches three things and the farm five, and neither teaches walking.

- **Teach what makes the game yours,** not what every game has.
- **Say it where it helps.** On the farm nothing shows while an enemy is near.
- **Say what it is for,** if a name isn't enough: "Breaks a shield", not "Heavy attack".

Roblox gives the same advice: teach [in the moment and by doing](https://create.roblox.com/docs/production/game-design/onboarding-techniques), and let players have [fun within the first five minutes](https://create.roblox.com/docs/production/analytics/engagement) (both read 24 December 2026).
