# Screens

A screen in Rivet is written once, as a tree of Instances whose properties read the game's state. When what a property reads changes, the property is set again. There is no handler that sets `.Text`, and no library: no React, no Fusion, no `Instance.new` chains.

## A tree of Instances

An Instance's children go in a block after it. The tree is made, then put into its parent at once:

```rivet
client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    ScreenGui(Name: "Hello", ResetOnSpawn: false, Parent: gui) {
        Frame(Size: UDim2(0, 240, 0, 80), Position: UDim2(0, 20, 0, 20)) {
            UICorner(CornerRadius: UDim(0, 8))
            TextLabel(Text: "Hello", Size: UDim2(1, 0, 1, 0))
        }
    }
}
```

## Properties that follow

A property follows what its value reads. When a `var` it reads changes, by `=` or through its name (`names.push(x)`, `stats.coins += 1`), the property is set again, through every function the value calls:

```rivet
client var coins = 0
client var picked = "Sword"

client fn coin_text() -> string {
    if coins == 1 { "1 coin" } else { "{coins} coins" }
}

client remote fn got_coins(total: int) {
    coins = total
}

client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    ScreenGui(Name: "Coins", ResetOnSpawn: false, Parent: gui) {
        TextLabel(Text: coin_text(), Size: UDim2(0, 200, 0, 40))

        TextLabel(
            Text: "Holding the {picked}",
            Position: UDim2(0, 0, 0, 44),
            Size: UDim2(0, 200, 0, 30),
        )
    }
}
```

When `got_coins` sets `coins`, the first label's text is set again; the second label reads nothing that changed, so nothing is done to it. Changes one after another, `first = top` then `last = bottom`, set what follows them once, after both.

What a property can follow:

- a `var` or `client var`
- a [`synced var`](synced.md), as the server last sent it
- `Purse.mine`, the client's own [saved struct](saving.md), and `Runner.mine`, its own [player struct](players.md#what-their-screen-shows-of-it-mine)
- a [tag struct's](tags.md) field
- a [`client input struct`'s](input.md) state, `Menu.scores.GetState()`
- a property of a service: `UserInputService.PreferredInput` and `GuiService.ViewportDisplaySize`
- the clock, `Moment.now()`, [every frame](#a-countdown-everyone-sees)

## Buttons

`let` names a child, and `on` handles its event:

```rivet
client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    ScreenGui(Name: "Pick", ResetOnSpawn: false, Parent: gui) {
        let bow = TextButton(Text: "Bow", Visible: picked != "Bow") {
            UICorner(CornerRadius: UDim(0, 8))
        }

        on bow.Activated {
            picked = "Bow"
        }
    }
}
```

The button hides once the bow is picked, since `Visible` reads `picked`.

## Lists and choices: for, if and match in the tree

A `for`, `if` or `match` in the tree is made again when what its head reads changes:

```rivet
client var names: [string] = []

client remote fn show_names(list: [string]) {
    names = list
}

client fn name_row(name: string) -> Frame {
    Frame(Size: UDim2(1, 0, 0, 30)) {
        TextLabel(Text: name, Size: UDim2(1, 0, 1, 0))
    }
}

client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    ScreenGui(Name: "Names", ResetOnSpawn: false, Parent: gui) {
        Frame(Size: UDim2(0, 200, 0, 300), Visible: names.len() > 0) {
            UIListLayout()

            for name in names {
                name_row(name)
            }
        }

        if names.len() == 0 {
            TextLabel(Text: "Nobody yet")
        }
    }
}

on Players.entered {
    let list: [string] = []

    for player in Players.playing() {
        list.push(player.Name)
    }

    show_names.all(list)
}
```

A `for x in list` whose rows read nothing else that changes keeps each row whose item is the same as before, so a list where one name is added makes one row, not all of them. A `for (i, x) in list.enumerate()` keeps each row whose item is the same at the same place: a name added at the end makes one row, and one taken out makes again only the rows after it, whose places moved. A `for i in a..b` keeps each row whose `i` is still in the range.

## Parts of a screen as functions

A function whose last line makes an Instance with a block gives it; calling it in a tree puts it there, as `name_row` does above. A call of such a function takes a block of children too, which go in after the function's own:

```rivet
client fn card(title: string) -> Frame {
    Frame(Size: UDim2(0, 200, 0, 100)) {
        UIListLayout()
        TextLabel(Text: title)
    }
}

client fn pages(count: int) -> Frame {
    var page = 1

    card("Pages") {
        for i in page..math.min(page + 2, count) {
            TextLabel(Text: "page {i}")
        }

        let next = TextButton(Text: "Next")

        on next.Activated {
            page = math.min(page + 1, count)
        }
    }
}
```

A `var` inside such a function, `page` here, belongs to the Instances that call made: each card has its own, and it ends with them.

What such a function is given follows too, as it would written in place. `label("{coins} coins")` sets the label's text again when `coins` changes, through every function that passes it on, and a `let` in such a function follows what it read, so the `if` below is made again when the bow is bought:

```rivet
client var coins = 0
client var owned: [string] = []

client remote fn got(total: int, items: [string]) {
    coins = total
    owned = items
}

client fn label(text: string) -> TextLabel {
    TextLabel(Text: text, Size: UDim2(1, 0, 0, 30))
}

client fn item_row(item: string) -> Frame {
    let have = owned.contains(item)

    Frame(Size: UDim2(1, 0, 0, 30)) {
        if have {
            label("{item}: yours")
        } else {
            label("{item}: 50 coins")
        }
    }
}

client fn wallet() -> Frame {
    Frame(Size: UDim2(0, 200, 0, 60)) {
        UIListLayout()
        label("{coins} coins")
        item_row("Bow")
    }
}

client {
    let gui = await Players.LocalPlayer!.PlayerGui ?? return

    ScreenGui(Name: "Wallet", ResetOnSpawn: false, Parent: gui) {
        wallet()
    }
}

on Players.entered |player| {
    got(player, 50, ["Bow"])
}
```

A `let` anywhere else keeps the value it was given, and so does a `Moment`: `let opened = Moment.now()` stays when the screen opened. A value that changes something as it is worked out is worked out once, and the property that reads it [warns](../errors.md#warnings), naming what it won't follow.

## Seeing a screen without playing

A `story` shows one screen on its own, with the values it reads made up: `rivet story` prints it, an Instance a line, and `rivet test` shows each once, so a screen that stops fails.

```rivet
story("a card titled Pages") {
    card("Pages")
}
```

```text
$ rivet story my-game
a card titled Pages
  ScreenGui  "Story"
    Frame  size {0, 200}, {0, 100}
      UIListLayout
      TextLabel  text "Pages"  size {0, 0}, {0, 0}
```

## A screen for each device

A property of a service is followed too, so a screen fits the device in hand. `UserInputService.PreferredInput` is keyboard and mouse, gamepad or touch, whichever the player used last; `GuiService.ViewportDisplaySize` is `Small` for a phone and `Large` for a TV:

```rivet
client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    ScreenGui(Name: "Fit", ResetOnSpawn: false, Parent: gui) {
        UIScale(Scale: if GuiService.ViewportDisplaySize == .Large { 1.6 } else { 1 })
        TextLabel(Text: "Click to buy", Visible: UserInputService.PreferredInput != .Touch)
    }
}
```

## A countdown everyone sees

A `Moment` is a point on the clock the server and every client share, so a round's end set on the server is the same moment on each screen. A property that reads `Moment.now()` follows the clock, set again each frame; `clock_to` from `rivet.time` writes the time left as `"1:05"`:

```rivet
use rivet.time.{clock_to}

synced var round_ends = Moment.now()

fn start_round() {
    round_ends = Moment.now() + 120
}

client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    ScreenGui(Name: "Round", ResetOnSpawn: false, Parent: gui) {
        TextLabel(Text: "{clock_to(round_ends)} left", Visible: Moment.now() < round_ends)
    }
}
```

Only a property follows the clock. A `for`, `if` or `match` among children that reads it would be made again every frame, which is an error: read the clock in a property, such as `Visible`, instead.

## Screens in the world

A `SurfaceGui` or `BillboardGui` is built the same way, on the server or a client:

```rivet
var round = 1

SurfaceGui(Name: "Round", Parent: workspace) {
    TextLabel(Text: "Round {round}", Size: UDim2(1, 0, 1, 0))
}

fn next_round() {
    round += 1
}
```

## Where it is in the reference

[language.md, Screens](../../language.md#screens). The style guide's [screens section](../style.md#screens) shows the habits to keep.
