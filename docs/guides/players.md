# Players

What a player has while they are here, what they keep between visits, what the leaderboard shows, and a line on their screen. In Luau, that is a table keyed by player, cleared by hand in `PlayerRemoving`, a `leaderstats` folder of `IntValue`s kept in step by hand, and a remote and a label for messages.

## What a player has while here: player struct

A `player struct` is each player's own while they are in the game: made with its defaults as they join, and gone when they leave.

```rivet
player struct Runner {
    laps: int = 0
    boost_at: number = 0
}

@limit(per_second: 4)
server remote fn boost(player: Player) {
    let runner = Runner.of(player) ?? return

    if os.clock() < runner.boost_at {
        return
    }

    runner.boost_at = os.clock() + 5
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

It is the server's: a client can't read it, and it can't be made with `Runner()`, copied or sent. No map keyed by player to clear when they leave, so none that leaks.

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

on Players.PlayerAdded |player| {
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

`wait_for_players(count)` waits until that many players are here, and `count_down(seconds, shown)` waits a second at a time, giving `shown` what is left, 0 last:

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
