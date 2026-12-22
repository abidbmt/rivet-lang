# Text for players

What a player reads is put together from the game's values: a name, a price, a count, a place on the board. Rivet checks rich text as it compiles, escapes what a player typed, and writes numbers and counts the way players read them. There is no `string.gsub` of `<` and `&`, no `addCommas`, and no `if n == 1 then "egg" else "eggs"`.

## Rich text

A `Rich` is text with Roblox's rich text tags. A string written where one is wanted is read as rich text as Rivet compiles, so a tag left open or misspelt is an error, not a label that shows `<b>` on a player's screen:

```rivet
let GOLD = Color3.fromRGB(255, 206, 84)

fn hatched(player: Player, bird: string) -> Rich {
    "<b>{player.DisplayName}</b> hatched <font color={GOLD}>{bird}</font>"
}
```

A `{value}` in it is shown as itself. A string's `<`, `>`, `&` and quotes are escaped as the game runs, so a name like `<b>Bo</b>` shows as written and can't open a tag of its own. A `Rich` goes in as it is, and a number as it is. An attribute takes a value too: `color={GOLD}` writes a `Color3` as `#ffce54`, and so does `color='{GOLD}'` in quotes.

The tags are Roblox's: `<b>`, `<i>`, `<u>`, `<s>`, `<br/>`, `<font color size face family weight transparency>`, `<stroke color thickness transparency joins sizing>`, `<mark color transparency>`, `<uppercase>` (`<uc>`) and `<smallcaps>` (`<sc>`). Each is written in lower case and closed in the order it was opened. An attribute's value is in quotes, `size='24'`, or a `{value}`. An `&` starts an escape: `&lt;`, `&gt;`, `&amp;`, `&quot;`, `&apos;`, or a character's number, `&#65;`.

## Labels

A label given a `Rich` turns `RichText` on. `RichText: true` written reads the label's `Text` as a `Rich`:

```rivet
client fn coins(total: int) -> TextLabel {
    TextLabel(Text: "<b>{total}</b> coins", RichText: true)
}

client fn line(text: Rich) -> TextLabel {
    TextLabel(Text: text, Size: UDim2(1, 0, 0, 22))
}
```

`label.Text = hatched(player, "an Owl")` turns it on too, before the text is set. A plain string given to `line` is escaped, so it shows exactly as it is.

## Strings and `Rich`

A string goes into a `Rich` escaped wherever one is wanted: given to a function that takes one, given back by a function that gives one, joined to one with `+`, or in an `if` whose other branch is one. The other way is an error, since the tags would show: a `Rich` in a plain string, `"{line} more"`, or sent by a client. A player's text comes to the server as a `string`; the server puts it into a `Rich` where it is shown.

```rivet
-- feed.rivet
pub synced var feed: [Rich] = []

pub fn say(player: Player, text: string) {
    feed.push("<b>{player.DisplayName}</b>: {text}")
}
```

`tell` from `rivet.note` takes a `Rich`, so `tell(player, "You bought <b>{item}</b>")` shows the item's name in bold and as written.

## Rich text in chat

Roblox's chat shows rich text, so what it shows is a `Rich`: a system message, `DisplaySystemMessage`, and a bubble, `DisplayBubble`, take one, and a chat message's `Text` and `PrefixText` are one. A player's `<` comes in a message's `Text` as `&lt;`, so the message goes into another `Rich` as it is. `SendAsync` takes a `string`: it sends a player's words, and Roblox escapes them.

```rivet
-- chat.rivet
let GOLD = Color3.fromRGB(255, 219, 12)

pub client remote fn leveled(name: string, level: int) {
    let channels = TextChatService.FindFirstChild("TextChannels") ?? return
    let general = channels.FindFirstChild("RBXGeneral") as? TextChannel ?? return
    general.DisplaySystemMessage("<font color={GOLD}><b>{name}</b> has reached Lvl.{level}!</font>")
}
```

## Numbers and counts

`rivet.text` writes numbers as a counter or a shop shows them:

```rivet
-- shop.rivet
use rivet.text.{grouped, short, count, ordinal, listed}

pub fn price_line(price: int) -> Rich {
    "A bigger basket costs <b>{short(price)}</b>"
}

pub fn board_line(place: int, name: string, coins: int) -> Rich {
    "{ordinal(place)} <b>{name}</b> {grouped(coins)}"
}

pub fn found(eggs: int, names: [string]) -> string {
    "{listed(names)} found {count(eggs, "egg")}"
}
```

| Call | Gives |
|---|---|
| `grouped(1234567)` | `"1,234,567"` |
| `grouped(1234.5, places: 2)` | `"1,234.50"` |
| `short(999)`, `short(1234)`, `short(45600000)` | `"999"`, `"1.23K"`, `"45.6M"` |
| `short(999999)` | `"999K"`: rounded down, never more than there is |
| `count(1, "egg")`, `count(3, "egg")` | `"1 egg"`, `"3 eggs"` |
| `count(2, "goose", "geese")` | `"2 geese"` |
| `ordinal(1)`, `ordinal(12)`, `ordinal(22)` | `"1st"`, `"12th"`, `"22nd"` |
| `listed(["Ana", "Bo", "Cy"])` | `"Ana, Bo and Cy"` |

`short` goes on past `B` with `T`, `Qd`, `Qn`, `Sx`, `Sp`, `Oc`, `No` and `Dc`, a thousand times each.

Each takes `language:` too, `count(3, "huevo", "huevos", language: .Spanish)`, and writes the number as that language does: `1.234,50` in Spanish, `1,00,00,000` in Hindi, `2.º`, `第2`, `Ana, Bo y Cy`. A game's lines say it for them.

## Translations

A game's lines are a `text` block: each line with its values, and the text it shows, in English.

```rivet
-- say.rivet
use rivet.text.{count, grouped}

pub text Say in English {
    Full(holds: int) => "Your basket holds {count(holds, "egg")}"
    Rare(who: string, odds: int) => "<b>{who}</b> hatched a Phoenix, 1 in {grouped(odds)}"
    Empty => "Your basket is empty"
}
```

Each other language is a block of the same lines, in a file of its own or beside them, with each line's values named and in any order:

```rivet
-- spanish.rivet
use rivet.text.{count, grouped}

text Say in Spanish {
    Full(holds) => "Tu cesta lleva {count(holds, "huevo", "huevos")}"
    Rare(who, odds) => "<b>{who}</b> incubó un Fénix, 1 de cada {grouped(odds)}"
    Empty => "Tu cesta está vacía"
}
```

Rivet checks every language as it compiles: each has every line, each line shows every value, and each is rich text whose tags are read. In a block, `count`, `grouped`, `short`, `ordinal`, `listed` and `plural` follow its language. A language whose plural isn't the word with `s` added gives `count` both words, and one with more forms writes each:

```rivet
-- polish.rivet
use rivet.text.{grouped, plural}

text Say in Polish {
    Full(holds) => match plural(holds) {
        One => "Twój koszyk mieści {holds} jajko"
        Few => "Twój koszyk mieści {holds} jajka"
        Many => "Twój koszyk mieści {holds} jajek"
    }

    Rare(who, odds) => "<b>{who}</b> wykluł Feniksa, 1 na {grouped(odds)}"
    Empty => "Twój koszyk jest pusty"
}
```

A line is a value, `Say.Full(holds: 3)`, and shows in the language of the player who reads it, the one their Roblox is set to. One in a language the game has no lines for reads the first block's. A client shows its own player's: a label given a line, or a function that takes a `Rich`. A client remote's line is in the language of the player it goes to, so `tell(player, Say.Full(holds: 3))` sends Ana hers in Spanish and Bo his in English. A synced var holds lines, `pub synced var feed: [Say] = []`, and each client shows them in its own. `line.text(.Spanish)` names the language. The server shows no line by itself, since nobody reads it there.

A label given a line, or any `Rich`, has Roblox's own translation turned off, `AutoLocalize: false`, since it would take the tags out. `rivet.language` holds the languages, Roblox's 46, with `Language`, `language_of_locale` and `plural_of`, and `rivet.text` has `language_of(player)` and, on a client, `language_here()`. In a test, `join("Ana", locale: "es-es")` plays a player whose Roblox is in Spanish.

