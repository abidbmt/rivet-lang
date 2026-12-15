# Game 26: Hatchery

A meadow where eggs keep turning up, in a field to the north and one to the south. Walk into an egg
to put it in your basket; a basket holds three. Hatch them at the incubator and each one gives a
bird, which lays coins every second, from a Sparrow's 1 to a Phoenix's 25,000. An Owl, a Peacock or
a Phoenix is told to everyone: your name in bold, the bird in its colour, and how rare it was. The
stall sells a basket that holds two more, six times dearer each time; the hearth warms the
incubator, so rare birds hatch one and a half times as often, eight times dearer each time. Your
coins, birds and what you bought are kept between visits.

| What | Keyboard and mouse | Gamepad | Touch |
|---|---|---|---|
| Hatch your eggs at the incubator, buy at the stall or the hearth | E | X | The Use button |

About 720 lines of Rivet with its tests, in six files. Every line a player reads is built from
values: try it with a display name that has `<` or `&` in it.

| File | What it holds |
|---|---|
| [rules.rivet](rules.rivet) | The birds, their odds and coins, prices, what a hatch says; two tests |
| [look.rivet](look.rivet) | Colours, and each bird's |
| [flock.rivet](flock.rivet) | What a player keeps, the feed of rare hatches, the board, coins each second |
| [meadow.rivet](meadow.rivet) | The meadow, eggs, the incubator, the stall and the hearth; five tests with players |
| [screen.rivet](screen.rivet) | Your coins, basket and flock, prices, the feed and the board |
| [main.rivet](main.rivet) | The start |

```sh
cd compiler
cargo run -- test ../examples/hatchery            # all seven, five with players on the stand-in server
cargo run -- test ../examples/hatchery --roblox   # and on a real server, where both must agree
cargo run -- place ../examples/hatchery           # build/place.rbxl: open it in Studio and press Play
```

The pains it removes (plan.md):

62. **Text for players is put together by hand: rich text, numbers, plurals and translations,** in
    part. A `Rich` is text with Roblox's rich text tags, read as Rivet compiles: a tag left open,
    out of order, misspelt or without quotes is an error, where Roblox would show every tag as
    written or drop it with nothing said. A value in it is shown as itself: a player's name is
    escaped as the game runs, a colour is written as `#ff6028`. A label given a `Rich` turns
    `RichText` on. `rivet.text` writes numbers and counts as players read them: `grouped` puts in
    commas, `short` gives `45.6M` and never rounds up, `count` says `1 egg` and `2 geese`,
    `ordinal` says `2nd`, and `listed` says `Ana, Bo and Cy`. Translations are not answered yet.

```rivet
pub fn hatch_line(player: Player, bird: Bird, warmth: int) -> Rich {
    "<b>{player.DisplayName}</b> hatched <font color={bird_colour(bird)}>{bird.one()}</font>, 1 in {grouped(odds(bird, warmth))}"
}
```
