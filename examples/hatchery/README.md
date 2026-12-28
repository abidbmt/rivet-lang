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

About 920 lines of Rivet with its tests, in nine files. Every line a player reads is built from
values: try it with a display name that has `<` or `&` in it. Every line is in English and in
Spanish: set your Roblox to Spanish and the game is in Spanish, signs and all.

| File | What it holds |
|---|---|
| [rules.rivet](rules.rivet) | The birds, their odds and coins, prices; two tests |
| [say.rivet](say.rivet) | Every line a player reads, in English, and the signs; a test |
| [spanish.rivet](spanish.rivet) | The same lines in Spanish; a test |
| [look.rivet](look.rivet) | Colours, and each bird's |
| [flock.rivet](flock.rivet) | What a player keeps, the feed of rare hatches, the board, coins each second |
| [meadow.rivet](meadow.rivet) | The meadow, eggs, the incubator, the stall and the hearth; six tests with players |
| [screen.rivet](screen.rivet) | Your coins, basket and flock, prices, the feed, the board, the signs, and what a newcomer is told |
| [sounds.rivet](sounds.rivet) | An egg picked up, a basket hatched, and a rare bird |
| [main.rivet](main.rivet) | The start |

```sh
cd compiler
cargo run -- test ../examples/hatchery            # all ten, six with players on the stand-in server
cargo run -- test ../examples/hatchery --roblox   # and on a real server, where both must agree
cargo run -- place ../examples/hatchery           # build/place.rbxl: open it in Studio and press Play
```

The pains it removes ([pains.md](../../pains.md)):

62. **Text for players is put together by hand: rich text, numbers, plurals and translations.**
    A `Rich` is text with Roblox's rich text tags, read as Rivet compiles: a tag left open,
    out of order, misspelt or without quotes is an error, where Roblox would show every tag as
    written or drop it with nothing said. A value in it is shown as itself: a player's name is
    escaped as the game runs, a colour is written as `#ff6028`. A label given a `Rich` turns
    `RichText` on, and Roblox's translation, which would take the tags out, off. `rivet.text`
    writes numbers and counts as players read them: `grouped` puts in commas, `short` gives
    `45.6M` and never rounds up, `count` says `1 egg` and `2 geese`, `ordinal` says `2nd`, and
    `listed` says `Ana, Bo and Cy`. The lines are a `text` block in English and one in Spanish,
    checked as Rivet compiles: every line in each, every value in each line. In the Spanish block
    the same calls write `1.000.000`, `2.º` and `Ana, Bo y Cy`. A line is a value the server
    sends, and each player reads it in the language their Roblox is set to.

```rivet
pub text Say in English {
    RareHatch(who: string, bird: Bird, odds: int) => "<b>{who}</b> hatched <font color={bird_colour(bird)}>{one(bird)}</font>, 1 in {grouped(odds)}"
}

text Say in Spanish {
    RareHatch(who, bird, odds) => "<b>{who}</b> incubó <font color={bird_colour(bird)}>{one(bird)}</font>, 1 de cada {grouped(odds)}"
}

tell_all(.RareHatch(who: player.DisplayName, bird: bird, odds: odds(bird, flock.warmth)))
```
