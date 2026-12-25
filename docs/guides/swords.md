# A sword fight

<!-- guide 90
job: moves that link, a shield that parries in time on its bearer's screen, stones that fly, and raiders who take turns
luau: a hitbox module, a combat framework and a boss script, each with its own idea of when a blow lands
-->

Swords that wind up, cut and recover, a shield that parries when it comes up in time, and raiders who take turns. Each player's own blows show at once, a parry counts when it was in time on their own screen, and the server decides what it did.

Rivet has these parts ready. This guide puts them together on a flat field, from an empty folder. It assumes [Acting at once](at-once.md): a step, `near`, `own` and `hands`.

| Part | What it does | What it asks of you |
|---|---|---|
| `rivet.moves` | what somebody fights with, and each move they have | the numbers |
| `rivet.melee` | the fight itself: moves, shield, parry, throws, and who is struck | where its parts are in your structs, and who may strike whom |
| `rivet.turns` | those whom the game leads: they notice, come, wait their turn, strike, search and go home | what they see, and how they are |

`rivet.melee` stands alone too: a duel of players leaves `rivet.turns` out.

## A move, said once

```rivet
-- swords.rivet
use rivet.moves.{Kit, Move, Throw, Way}

-- What people fight with here. A `Way` is where the blade points: so many degrees to the left, and up.

pub let METRE = 1 / 0.28        -- studs

pub let SWORD = Kit(
    shield: 100,
    gains: 45,
    parry: 0.2,
    row: [
        Move(
            winds: 0.24,
            cuts: 0.14,
            recovers: 0.34,
            from: Way(left: -115, up: 15),
            to: Way(left: 95, up: -5),
            harm: 20,
            force: 25,
            staggers: 0.45,
            carries: 0.5 * METRE,
        ),
        Move(
            winds: 0.2,
            cuts: 0.14,
            recovers: 0.5,
            from: Way(left: 115, up: 5),
            to: Way(left: -95, up: 0),
            harm: 25,
            force: 25,
            staggers: 0.45,
            carries: 0.5 * METRE,
        ),
    ],
    heavy: [
        Move(
            winds: 0.55,
            cuts: 0.15,
            recovers: 0.6,
            from: Way(left: 0, up: 135),
            to: Way(left: 0, up: -40),
            harm: 55,
            force: 60,
            breaks: true,
            staggers: 0.9,
            carries: 0.9 * METRE,
        ),
    ],

    -- With a button of its own: a knife, in a low arc.
    also: [
        Move(
            winds: 0.35,
            cuts: 0.1,
            recovers: 0.7,
            from: Way(left: -40, up: 110),
            to: Way(left: 10, up: 0),
            harm: 15,
            force: 20,
            staggers: 0.3,
            throws: Throw(fast: 18 * METRE, far: 12 * METRE, lift: 1 * METRE, drop: 4 * METRE),
        ),
    ],
)

pub let CLUB = Kit(
    health: 60,
    patience: 2,
    row: [
        Move(
            winds: 0.7,
            cuts: 0.16,
            recovers: 0.7,
            from: Way(left: -120, up: 20),
            to: Way(left: 90, up: -5),
            harm: 16,
            force: 25,
            staggers: 0.4,
            carries: 0.7 * METRE,
        ),
    ],
)

pub let STONES = Kit(
    health: 40,
    row: [
        Move(
            winds: 0.6,
            cuts: 0.1,
            recovers: 0.8,
            from: Way(left: -30, up: 120),
            to: Way(left: 0, up: 0),
            harm: 14,
            force: 30,
            staggers: 0.3,
            throws: Throw(fast: 16 * METRE, far: 14 * METRE),
        ),
    ],
)
```

A move winds up to `from`, cuts on its way to `to`, and recovers. Everything takes its times from here: the blade that is drawn, the sound, and the judge. So what a player sees and what strikes them can't differ.

| | |
|---|---|
| `row` | One press begins the first. Another press, as one ends, links the next. |
| `heavy` | The heavy button's, from a stand or after any move of the row. More than one is a row of its own, and the last recovers whole. |
| `also` | Each has a button of its own: a throw, a kick. From a stand, or after any move of the row. The game holds the presses in its own hands and gives them to `fight.step` in the same order. |
| `force` | What it takes from a shield. |
| `breaks` | It beats a shield aside whatever is left of it, and a third of its harm comes through. |
| `staggers` | How long whoever it finds stands. |
| `opens` | How long its striker stands open when it is parried. Without it, `Fencing.parried`. |
| `carries` | How far it takes its striker ahead. |
| `throws` | It lets something fly instead: `fast` studs a second, until it is `far` studs away. For an arc, `lift` is how many studs a second it rises at first, and `drop` how much faster it falls each second. |

A kit says the rest. What it leaves out is this:

| | | |
|---|---|---|
| `health` | 100 | `mends` of it come back in a second, 0, after six seconds without harm |
| `round`, `high` | 0.3 and 1.8 metres | the body: a post, seen from above a circle |
| `arm`, `blade` | 0.5 and 1 metre | how far they reach |
| `shield` | 0, none | how much force it takes before it is beaten aside, and `gains`, how much of that comes back in a second |
| `parry` | 0, never | for how many seconds after it is raised the shield parries. A weapon that parries without a shield is a `shield` too |
| `poise` | 0 | a blow of less force doesn't stagger them |
| `patience` | 99 | after so many light ones in a row, no light one does |

## What a swordsman is

The parts are plain structs. You hold them in your own, beside your own fields, and say once where each is:

```rivet
-- swordsman.rivet
use rivet.act.{Nothing, Press, Since, Step, Thing}
use rivet.melee.{Clash, Fight, FightHands, Fighting, Guarding, Paces}
use rivet.moves.{Kit}
use rivet.turns.{Habits}
use swords.{CLUB, METRE, STONES, SWORD}

-- What a swordsman is in this game.

pub enum Kind {
    Knight
    Raider
    Slinger

    fn kit(self) -> Kit {
        match self {
            Knight => SWORD
            Raider => CLUB
            Slinger => STONES
        }
    }

    -- How they fight when the game plays them.
    fn habits(self) -> Habits {
        match self {
            Slinger => Habits(throws_from: 10 * METRE, backs_from: 4 * METRE)
            _ => Habits(links: 2)
        }
    }

    fn paces(self) -> Paces {
        match self {
            Knight => Paces(walk: 2.9 * METRE, run: 5.2 * METRE)
            _ => Paces(walk: 2 * METRE, run: 4 * METRE)
        }
    }
}

pub struct Near {
    kind: Kind = .Knight

    @sent(nearest: 1 / 64)
    at: Vector3 = Vector3(0, 0, 0)

    @sent(nearest: 1 / 16)
    velocity: Vector3 = Vector3(0, 0, 0)

    @sent(nearest: 0.0005)
    yaw: number = 0

    fight: Fighting = Fighting()

    -- Since a stone last struck them.
    dazed: Since = Since()

    fn paces(self) -> Paces {
        let paces = self.kind.paces()

        if self.dazed.age() < 2 {
            paces.walk /= 2
            paces.run /= 2
        }

        paces
    }
}

-- What only their own player knows, and what the hands ask.
pub struct Own {
    guard: Guarding = Guarding()
}

pub struct Hands {
    fight: FightHands = FightHands()
    throw: Press = Press(keep: 0.35)
}

pub type Swordsman = Thing[Near, Own, Nothing, Hands]
pub type Now = Step[Near, Own, Nothing, Hands, Clash]

-- Knights strike each other and the raiders, and raiders the knights alone.
pub let fight: Fight[Near, Own, Nothing, Hands, Clash] = Fight(
    fighting: |near| near.fight,
    guarding: |own| own.guard,
    hands: |hands| hands.fight,
    kit: |near| near.kind.kit(),
    at: |near| near.at,
    faces: |near| near.yaw,
    foes: |near, other| near.kind == .Knight or other.kind == .Knight,
    told: |clash| clash,
    struck: |man, by| {
        if by.near.kind == .Slinger {
            man.near.dazed.start()
        }
    },
)

-- Puts somebody on the field, in metres, well and with a whole shield.
pub fn stand(man: Swordsman, at: Vector3) {
    man.near.at = at * METRE
    man.near.velocity = Vector3.zero
    fight.start(man)
}
```

`Fighting` is what everybody is told of a fighter, `Guarding` what only their own player knows, and `FightHands` what their hands ask. `foes` is the whole rule of who strikes whom. All of these are asked several times a step, so they only look something up. When a kit has to be worked out, for somebody with rings on, give the fight `round: |near| ...` too: how wide a body is, without its kit. Everybody near asks that in each step, and in the crypt it was half of a step's time.

A game with walls gives `free: |from, to| ...` too, how much of a straight way is free, 1 for all of it. Then a wall stops a blade and what is thrown. `fell: |man, by| ...` runs on the server when somebody falls. `struck: |man, by| ...` runs when a blow hurts somebody who still stands: [what a blow does besides](#what-a-blow-does-besides).

## The step

```rivet
-- arena.rivet
use rivet.act.{Nothing, RATE, Rules, host, screen_of}
use rivet.melee.{Clash}
use swordsman.{Hands, Near, Now, Own, Swordsman, fight}

-- One step of a swordsman, 60 times a second: on the server, and on their own player's machine.
fn step(man: Swordsman, at: Now) {
    let near = man.near
    let hands = man.hands.fight

    if let push = fight.step(man, at, also: [man.hands.throw]) {
        near.velocity = push
    }

    if near.fight.up() and not near.fight.since.frozen() {
        near.yaw = fight.faced(near, near.yaw, hands)
        near.velocity = fight.stride(near, near.velocity, near.yaw, hands, near.paces())
        near.at = fight.apart(man, near.at + near.velocity / RATE, at)
    }
}

pub fn rules() -> Rules[Near, Own, Nothing, Hands, Clash] {
    Rules(
        near: Near(),
        own: Own(),
        kept: Nothing(),
        hands: Hands(),
        step: step,
        place: |man| CFrame(man.near.at) * CFrame.Angles(0, man.near.yaw, 0),
        kind: |_| .Person,
    )
}

-- What each screen shows of what it hears.
pub client let heard: [fn(Clash)] = []

pub client let screen = screen_of(rules(), Players.LocalPlayer!, |clash| {
    for hear in heard {
        hear(clash)
    }
})

pub let arena = host(rules())
```

`fight.step` does the hands, the blade and whatever comes at this one. Everything a fighter does goes on in it, so it runs for whoever has fallen too. With `able: false` the hands hold nothing, for somebody who opens a door. It gives back how fast a blow throws them back. The rest is the legs: `faced` turns the body, slower in a blow; `stride` is its speed, which a move or a raised shield holds back; `apart` keeps bodies out of each other. Nobody moves a player: whoever walks into a foe stops there or slides past, and players walk through their friends. Whoever the game leads keeps an arm's length from a player, and a player's friend among them steps out of the way. Only a blow that lands moves a player, the way it came. On a ground with walls, give `apart` what keeps your bodies out of them, `walls: |to| free(to)`: then no wall pushes one body into another.

## What a blow does besides

The stone above slows whoever it strikes. The fight's `struck: |man, by| ...` runs for whoever a blow hurt and left standing, and only notes in their `near` that it happened, and since when. The legs then ask `near.paces()`, which is half as fast for two seconds. Another stone starts the time again.

A blade that burns is the same, with a `burns: Since = Since()` in `Near`, `man.near.burns.start()` in `struck`, and this in the step:

```rivet,piece
if near.fight.up() and near.burns.age() < 4 {
    near.fight.health -= 5 / RATE

    if near.fight.health <= 0 {
        near.fight.go(.Fallen)
    }
}
```

`struck` runs where the harm is done: on the server, and for a player on their own machine too, so they are slowed at once and not when the server's word comes. So it changes what `near` holds, and nothing else. A blow that a shield or a parry stops hurts nobody, and doesn't call it; one that beats the shield aside does. `fell` hears of blows alone, so whoever a fire kills is the step's to tell.

## Raiders who take turns

```rivet
-- raiders.rivet
use rivet.turns.{Minds}
use arena.{arena}
use swordsman.{Kind, fight, stand}
use swords.{METRE}

-- Those whom the game leads. They come, stand round a player, and strike two at a time.
pub let raiders = Minds(
    arena: arena,
    fight: fight,
    habits: |near| near.kind.habits(),
    senses: |raider, player| (raider.near.at - player.near.at).Magnitude < 15 * METRE,
)

pub fn raider(kind: Kind, at: Vector3) {
    let man = arena.add()
    man.near.kind = kind
    stand(man, at)
    raiders.add(man, home: man.near.at)
}
```

Two strike at a time, four stand close, and the others wait behind them. One who throws keeps away, and waits for a turn too. `Manners` has those numbers, `Minds(how: Manners(at_once: 3))`, and `Habits` those of one kind:

| | |
|---|---|
| `links`, `heavies` | how many moves they link, and how often they strike the heavy one |
| `guards`, `reads` | how often they circle behind the shield, and how often they meet a blow with it |
| `weight` | how much of `at_once` one of them takes up |
| `throws_from`, `backs_from` | for one who throws, in studs between the two: how near they come before they throw, and how near is too near |

In a game with walls, `heading` says which way leads round them: `|from, to| WAYS.heading(from, to)` with [`rivet.ways`](crowds.md).

A friend for whoever is missing is led by you: `raiders.let_go(man)` in each step, then `raiders.spar(mind, foe)` at whom you choose, or `raiders.head_for(man, place, run)`. Their `Mind` stays out of `raiders.add`.

When a round is over, `raiders.call_off()` lets them all go home. `raiders.danger(at)` is how far the nearest of them who is after somebody is from a place, for whoever comes in.

## The keys

```rivet
-- keys.rivet
pub client input struct Keys {
    @keys((.W, .A, .S, .D), .Thumbstick1, touch: nil)
    walk: Vector2

    @keys(.LeftShift, .ButtonL3, touch: "Run")
    run: bool

    @keys(.MouseLeftButton, .ButtonR1, touch: "Cut")
    cut: bool

    @keys(.R, .ButtonR2, touch: "Heavy")
    heavy: bool

    @keys(.MouseRightButton, .ButtonL1, touch: "Shield")
    guard: bool

    @keys(.Q, .ButtonY, touch: "Knife")
    throw: bool
}
```

Each key goes to the hand of its own name, in `FightHands` or in your own `Hands`.

## What the player sees

```rivet
-- view.rivet
use rivet.gaze.{Gaze}
use arena.{heard, screen}
use keys.{Keys}
use swords.{METRE}
use swordsman.{Swordsman, fight}

-- What a player sees: everybody with their blade, from behind their own shoulder.

let GREY = Color3.fromRGB(128, 126, 118)
let AWAY = CFrame(0, -100, 0)

pub client let gaze = Gaze()

client fn grey(size: Vector3, color: Color3) -> Part {
    Part(Anchored: true, CanCollide: false, CanQuery: false, Size: size, Color: color, Parent: workspace)
}

struct Body {
    trunk: Part
    blade: Part
    stone: Part
}

client fn body() -> Body {
    Body(
        trunk: grey(Vector3(0.45, 1.8, 0.3) * METRE, GREY),
        blade: grey(Vector3(0.05, 0.05, 1) * METRE, Color3.fromRGB(190, 196, 204)),
        stone: grey(Vector3.one * 0.24 * METRE, Color3.fromRGB(90, 84, 78)),
    )
}

client let bodies: [int: Body] = [:]

client fn draw(man: Swordsman, place: CFrame) {
    let body = bodies[man.id] ?? body()
    bodies[man.id] = body

    -- What this player's own blows did to them shows at once.
    let shown = fight.drawn(screen, man)
    let blade = fight.blade(man.near.kind.kit(), shown, place)
    let lies = if shown.up() { CFrame(0, 0.9 * METRE, 0) } else { CFrame(0, 0.2 * METRE, 0) * CFrame.Angles(math.pi / 2, 0, 0) }
    body.trunk.CFrame = place * lies
    body.trunk.Color = body.trunk.Color.Lerp(GREY, 0.1)
    body.blade.CFrame = CFrame.lookAt(blade.hand.Lerp(blade.tip, 0.5), blade.tip)

    let stone = fight.thrown(screen, man)
    body.stone.CFrame = if let at = stone { CFrame(at) } else { AWAY }
}

client fn flash(id: int, color: Color3) {
    if let body = bodies[id] {
        body.trunk.Color = color
    }
}

client {
    grey(Vector3(400, 2, 400), Color3.fromRGB(104, 122, 82)).Position = Vector3(0, -1, 0)
    screen.follow(Keys)
    gaze.run(Keys)

    screen.read = |_| {
        screen.hands.fight.there = true
        screen.hands.fight.yaw = gaze.yaw
    }

    screen.drawn = |_| {
        for man in screen.things() {
            draw(man, screen.place(man) ?? continue)
        }

        for (id, body) in bodies {
            if screen.at.thing(id) == nil {
                body.trunk.Destroy()
                body.blade.Destroy()
                body.stone.Destroy()
                bodies.remove(id)
            }
        }

        let me = screen.own() ?? return
        let over = (screen.place(me) ?? return).Position + Vector3(0, 1.9 * METRE, 0)
        let camera = workspace.CurrentCamera ?? return
        camera.CameraType = .Scriptable
        camera.CFrame = gaze.frame() * CFrame(0.75 * METRE, 0, 3.4 * METRE) + over
    }

    heard.push(|clash| {
        match clash {
            Hits(of, _, _, _) => flash(of, Color3.fromRGB(190, 60, 50))
            Blocks(of, _) => flash(of, Color3.fromRGB(230, 220, 190))
            Parries(of, _) => flash(of, Color3.fromRGB(255, 200, 90))
            _ => {}
        }
    })

    screen.run()
}
```

`fight.drawn` is what somebody does as this screen shows it, with what this player's own blows did to them already. `fight.blade` is where the blade is, the same one that strikes, and `fight.thrown` where a stone flies. Whoever threw it is its `man`, and each has one in the air at a time.

What a blow sounds and looks like comes as a `Clash`:

| | |
|---|---|
| `Winds(of, place)` | somebody the game leads begins a move |
| `Swings(of, place)` | the blade cuts, or the stone leaves the hand |
| `Hits(of, by, harm, through)` | `through` when it beat a shield aside |
| `Blocks(of, by)`, `Parries(of, by)` | what the shield did |
| `Clanks(of, at)` | a blade or a stone meets a wall |

[A hammer hits a stone](hits.md) makes a whole effect of one. A game with sounds of its own puts the clash in a case: `told: |clash| .Fight(clash)`.

## On the field

```rivet
-- main.rivet
use arena.{arena}
use raiders.{raider, raiders}
use swordsman.{stand}

-- Who is on the field: the players, and four raiders in the north. A swordsman is a thing of `rivet.act`, and
-- nobody has a Roblox character.

Players.CharacterAutoLoads = false

for i in 1..3 {
    raider(.Raider, Vector3(i * 3 - 6, 0, -25))
}

raider(.Slinger, Vector3(0, 0, -28))

on Players.entered |player, stay| {
    let man = arena.add(player)
    stand(man, Vector3(math.random(-4, 4), 0, 0))

    on stay.ended {
        raiders.forget(man)
        arena.remove(man)
    }
}

arena.before = |_| {
    raiders.think()

    -- A player who has fallen stands again after five seconds.
    for man in arena.at.things() {
        if man.player != nil and not man.near.fight.up() and man.near.fight.since.age() > 5 {
            stand(man, Vector3.zero)
        }
    }
}

arena.run()
```

Run `rivet dev`, and walk north. The left button cuts, R strikes heavily, Q throws a knife, and the right button holds the shield.

## Who is right

There is one judge for everybody, and it looks at the screen of whoever plays:

| A blow | is judged by |
|---|---|
| of a player at a raider | where that player's screen showed the raider |
| of anybody at a player | what the struck player's screen showed: the blade on their body, and their shield up or not |
| of a raider at somebody the game leads | the server |

The same step runs on the server, which decides. So a parry is worth what its player saw, 100 ms from the server too, and nobody can claim one that their shield wasn't up for. Against another player it costs the striker something: they see that they were parried a moment late.

A parried blow leaves its striker open. A parried throw does nothing to whoever threw it.

## Make it feel like your game

Every number of the fight itself is in `Fencing`, given as `how:`:

```rivet
use rivet.melee.{Fencing}

let how = Fencing(hit_stop: 0.09, parried: 1.8, front: 60)
```

`hit_stop` holds blade and body still where a blow lands, `thrown_back` and `foes_back` are how fast it throws them, `arms` how near a move carries anybody to a foe, `feint` is how much of winding up the shield may still break off, `parried` how long a parried striker stands open, `open_more` what a blow on them does, and `heavy_again` lets the heavy blow follow itself without a rest.

## Add a move of your own

A third cut is one more `Move` in `row`, and an axe is another `Kit`. A kick goes in `also`, with a `Press` in your `Hands` and a key. No file of the library changes, and the raiders use what is in the `row` and `heavy` of their kit.

A new kind of raider is a kit and its habits. The slinger above is all of one: a kit with one move, and one line of habits.

## Test it

A server of the test's own runs as fast as its steps go:

```rivet
use rivet.act.{RATE, host}
use arena.{rules}
use swordsman.{stand}

test("a cut takes a third of a raider") {
    let server = host(rules())
    let man = server.add()
    stand(man, Vector3.zero)
    let raider = server.add()
    raider.near.kind = .Raider
    stand(raider, Vector3(0, 0, -1.3))
    man.hands.fight.cut.press()

    for _ in 1..RATE {
        server.turn()
    }

    expect(raider.near.fight.health == 40)
}
```

The hands of whoever no player leads hold what you set until you change it.

Then [play it at a player's own keys](testing.md), and once more far from the server: `rivet test --ping 100 --loss 2`. Far away, a parry is as easy as near by, but the player sees the blow later: such a test raises the shield by what the screen shows, not after so many seconds.

## What is left to you

A blow that comes through a raised shield in part: a shield here takes it whole or is beaten aside. A blow held back while its button is down. A second thing in the air from one hand: [`rivet.bullet`](soldier.md) has many.

What a new kind looks like. A slinger strikes from ten metres off, so a mark at the edge of the screen, a spark, or a friend who only looks at who is near has to know of it.

Animations. The blade and the body here are grey boxes; `fight.blade` gives a hand and a tip to pose arms by, and a `Move`'s times say how fast an animation has to play. Sounds, as above. And what a fall means: here a player stands again after five seconds, and a raider is gone after twelve.
