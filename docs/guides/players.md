# Players

What a player has while they are here, what they keep between visits, what the leaderboard shows, and a line on their screen. In Luau, that is a table keyed by player, cleared by hand in `PlayerRemoving`, a `leaderstats` folder of `IntValue`s kept in step by hand, and a remote and a label for messages.

## What a player has while here: player struct

A `player struct` is each player's own while they are in the game: made with its defaults as they join, and gone when they leave.

```rivet
player struct Runner {
    laps: int = 0
    boost_ready: Moment = Moment.now()
}

@limit(per_second: 4)
server remote fn boost(player: Player) {
    let runner = Runner.of(player) ?? return
    let now = Moment.now()

    if now < runner.boost_ready {
        return
    }

    runner.boost_ready = now + 5
    let humanoid = player.Character?.Humanoid ?? return
    humanoid.WalkSpeed += 8
}
```

`Runner.of(player)` gives it, or `nil` for a player who isn't here. `on Runner.added` runs for each player as theirs is made. `Runner.reset()` puts every player's back to its defaults, for a new round:

```rivet
on Runner.added |player, runner| {
    print("{player.Name} starts with {runner.laps} laps")
}

fn new_round() {
    Runner.reset()
}
```

It is the server's, and it can't be made with `Runner()`, copied or sent. No map keyed by player to clear when they leave, so none that leaks.

## What lasts one life: `until life`

A field that ends `until life` goes back to its default each time the player's character dies, is removed or goes as they leave. A disguise, a combo or a cooldown is set back with no `Died` handler to write:

```rivet
player struct Thief {
    coins: int = 0
    disguised: bool = false until life
    combo: int = 0 until life
}

server remote fn disguise(player: Player) {
    let thief = Thief.of(player) ?? return
    thief.disguised = true
}
```

It goes back once each life, after the game's own handlers of the death have run, so they still read the life's values. A client's `.mine` and the leaderboard follow it back. `Thief.reset()` still sets every field back, `until life` ones too, for a new round.

## What their screen shows of it: `.mine`

On a client, `Runner.mine` is its own player's `Runner`, as the server last sent it. The server sends the fields client code reads, once the code that changed them is done, and all of them as the player joins, so no remote is written to keep the client's copy, and a screen that reads it follows it ([screens](screens.md)):

```rivet
client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    ScreenGui(Name: "Boost", ResetOnSpawn: false, Parent: gui) {
        TextLabel(Text: "{Runner.mine.laps} laps")
        TextLabel(Text: if Moment.now() < Runner.mine.boost_ready { "Boost charging" } else { "Boost ready" })
    }
}
```

A time both sides read is a `Moment`, not `os.clock()`, which each side counts on its own. Only that player's client gets it; what every client sees is a [`synced var`](synced.md). A client can't change its copy, since the next send would undo it, and a field it reads holds what a save can, or a player. Any other Instance stays on the server, since a client may not have it; every client has every player.

A party's members, who asked a player in, who is ready: each is a `Player`, and the screen reads it as one, with no names or user ids kept beside it. A player goes as their user id and the client finds them again, so one who has left by the time a send arrives drops out of a list, a set or a map's keys, and an optional keeps what it held:

```rivet
player struct Partying {
    members: [Player] = []
    asked_by: Player? = nil
}

@limit(per_second: 2)
server remote fn ask(player: Player, who: Player) {
    let theirs = Partying.of(who) ?? return
    theirs.asked_by = player
}

client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    ScreenGui(Name: "Party", Parent: gui) {
        TextLabel(Text: if let by = Partying.mine.asked_by { "{by.DisplayName} asks you in" } else { "" })

        for member in Partying.mine.members {
            TextLabel(Text: member.DisplayName)
        }
    }
}
```

## What a player keeps: saved struct

A `saved struct` is kept between visits ([saving](saving.md)). The two go together: a race's laps are a `player struct`, a player's coins a `saved struct`.

## The leaderboard

`@leaderboard` before a field of a saved struct or a player struct puts it on Roblox's leaderboard, the list of players in the top corner, in a column that follows the field:

```rivet
saved struct Racer {
    @leaderboard
    wins: int = 0

    @leaderboard("Best lap")
    best_lap: number = 0

    coins: int = 0

    @leaderboard
    fn rank(self) -> string {
        if self.wins >= 10 { "Pro" } else { "Rookie" }
    }
}

fn finish(player: Player, lap: number) {
    let racer = Racer.of(player) ?? return
    racer.wins += 1

    if racer.best_lap == 0 or lap < racer.best_lap {
        racer.best_lap = lap
    }
}
```

The column is named from the field, `best_lap` as "Best lap", or as `@leaderboard("...")` says, and the columns come in the order of the fields. A field on it is an `int`, a `number`, a `string` or a `bool`. A method that takes `self` alone can be a column too, worked out again when a field changes.

## A line on a player's screen

Rivet's framework has it: `tell(player, text)` shows a player a line for 4 seconds, and `tell.all(text)` shows everyone. On a client, `note` is the line now, `""` when there is none:

```rivet
use rivet.note.{tell, note}

on Players.entered |player| {
    tell(player, "Welcome, {player.Name}!")
}

client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    ScreenGui(Name: "Note", ResetOnSpawn: false, Parent: gui) {
        TextLabel(Text: note, Size: UDim2(0, 300, 0, 40), Visible: note != "")
    }
}
```

## Waiting for players

`wait_for_players(count)` waits until that many players can play, and `count_down(seconds, shown)` waits a second at a time, giving `shown` what is left, 0 last:

```rivet
use rivet.round.{count_down, wait_for_players}

synced var countdown = 0

fn start_race() {
    await wait_for_players(2)
    await count_down(10, |left| { countdown = left })
    tell.all("Go!")
    new_round()
}
```

## Where it is in the reference

[language.md, Players](../../language.md#players), and [Rivet's framework](../../language.md#rivets-framework).
