# Before others play

<!-- guide 335
job: who may send somebody away, what people do in numbers without names, and a number that changes while they play
luau: an admin script from the Creator Store, a line of analytics in each handler, and a new version for each number
-->

Your game runs, and now people come who aren't you. Three things you need then, and can't add in the evening itself: somebody has to be able to throw out who spoils it, you want to know what they did, and a rifle that is too strong should be weaker without everybody leaving.

```rivet
-- main.rivet
use rivet.counted.{count, count_first, leaves_as}
use rivet.live.{live}
use rivet.wardens.{wardens}

synced var body_hit = 65.0

player struct Fighter {
    alive: bool = true
}

wardens()
live("body_hit", at: body_hit, from: 20, to: 100, step: 5, sets: |at| { body_hit = at })
leaves_as(|player| if Fighter.of(player)?.alive == true { "alive" } else { "dead" })

fn falls(player: Player, by: string, place: string) {
    count_first(player, "First fight")
    count(player, "Died", of: [by, place])
}
```

In Luau, the first is an admin script somebody else wrote, with rights over your whole game. The second is a call of `AnalyticsService` in each handler, whose charts come a day later. The third is a new version, and each server starts again.

## Who may send somebody away

Whoever made the game is a warden. Name others by the number in the address of their Roblox profile: `wardens([66818151])`. A warden has a button at the top of the screen for the first minute, on a phone all the time, and **F7**, or up on a gamepad's cross. Nobody else has any of it, and a call from a changed machine does nothing, since the server asks each time who called.

| In the menu | What happens |
|---|---|
| Send away | They leave, and this server lets them back after three minutes |
| Ban for a day, a week or good | Roblox's own ban: every server of the game, and what Roblox takes for other accounts of the same person |
| Let back | The ban ends |
| Numbers | The numbers of `live`, for this server |
| Record | What each warden did, to whom, when and why |

Whoever is sent away reads why: one of three reasons, so nobody types anything. Sending away and banning ask for a second press. No warden can do either to another warden.

If Roblox doesn't take a ban, they are sent away instead, and the warden reads that. In Studio no ban is real.

The record holds ids and no names, forgets what is older than ninety days, and keeps a ban for as long as it holds.

Your own game often needs one more, such as to give back what a fault took. It gets a button beside the others and its line in the record:

```rivet
use rivet.wardens.{Deed}

player struct Purse {
    coins: int = 0
}

fn have_helpers() {
    wardens([66818151], deeds: [
        Deed(name: "Give 100 coins back", does: |player| { Purse.of(player)!.coins += 100 }),
    ])
}
```

## What people do

`count(player, "Died", of: ["rifle", "the barn"])` is one more of a line, and a value makes it a measure: `count(player, "Died", 42, of: ...)` for how far the shot came. `count_first` counts once a visit, with the seconds since they joined. Two come by themselves:

- `Stayed`: the minutes from joining to leaving, by what `leaves_as` says and by the kind of device.
- `Frames` and `Slowest frame`: frames a second and the longest frame in milliseconds, each minute, by the kind of device.

Rivet's repository has the command that shows it, also while they play. It is a minute behind:

```text
python3 tools/evening.py did 126266032320624
```

It prints a row for each line: how often, the middle value, the least and the most. Roblox's own charts have the same a day later, on the Creator Hub under Analytics, Explore.

Nothing in it says who it was: only sums are kept, a day each, for ninety days, in your game's own data store. Keep it so. The words in `of` are yours and few, never a name or something a player typed. A playtest in Studio isn't counted.

## A number that changes while they play

`live` gives a number a name, and the least and the most your game still stands. From then on it changes in two ways:

- **On this server, at once:** a warden presses + or − on the page Numbers. It holds until the server ends.
- **On every server:** the Creator Hub, under Configs, with the name you gave it. No version, and nobody leaves. `python3 tools/evening.py numbers 126266032320624 body_hit=50` does the same.

As long as there is no config, the number is the one in your code. A wrong one, a word or 5,000 for 50, changes nothing and is a warning in `rivet logs`.

`sets` runs on the server. Put the number into a `synced var`, as above, and every screen has it too. What was made with the old number keeps it, as a wall that already has its health.

For finding a number by feel, alone and before anybody comes, use [the sliders](tuning.md) instead: they write it into your file.

## In a test

A test's players can be banned: they leave, and Roblox hears nothing of it. `ConfigService.SetTestingValue("body_hit", 50)` is a config for that test alone. Counting is off in Studio and on in a test that says so: `workspace.SetAttribute("CountsInStudio", true)`.

```rivet
test("a config makes a hit weaker while they play") {
    ConfigService.SetTestingValue("body_hit", 50)
    await task.wait(0.5)
    expect(body_hit == 50)
}
```

## Where it is

[Shipping](shipping.md) has publishing, live errors and the logs, [Cheaters](cheating.md) what a changed machine can do, and `rivet doc rivet.wardens`, `rivet.counted` and `rivet.live` each part.
