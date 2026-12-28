# Text for players

<!-- guide 120
job: names, prices, counts and places, in rich text that can't break
luau: `gsub` of `<` and `&`, `addCommas`, `if n == 1 then` for plurals
-->

What a player reads is put together from the game's values: a name, a price, a count, a place on the board. Rivet checks rich text as it compiles, escapes what a player typed, asks Roblox's filter in one call, and writes numbers and counts the way players read them. There is no `string.gsub` of `<` and `&`, no `addCommas`, and no `if n == 1 then "egg" else "eggs"`.

## Rich text

A `Rich` is text with Roblox's rich text tags. A string written where one is wanted is read as rich text as Rivet compiles, so a tag left open or misspelt is an error, not a label that shows `<b>` on a player's screen:

```rivet
let GOLD = Color3.fromRGB(255, 206, 84)

fn hatched(player: Player, bird: string) -> Rich {
    "<b>{player.DisplayName}</b> hatched <font color={GOLD}>{bird}</font>"
}
```

```luau,beside
local ESCAPES = { ["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;" }

local function escape(text: string): string
	return (string.gsub(text, "[&<>\"']", ESCAPES))
end

local GOLD = Color3.fromRGB(255, 206, 84)

local function hatched(player: Player, bird: string): string
	return `<b>{escape(player.DisplayName)}</b> hatched <font color="#{GOLD:ToHex()}">{escape(bird)}</font>`
end
```

A `{value}` in it is shown as itself. A string's `<`, `>`, `&` and quotes are escaped as the game runs, so a name like `<b>Bo</b>` shows as written and can't open a tag of its own. A `Rich` goes in as it is, and a number as it is. An attribute takes a value too: `color={GOLD}` writes a `Color3` as `#ffce54`, and so does `color='{GOLD}'` in quotes.

The tags are Roblox's: `<b>`, `<i>`, `<u>`, `<s>`, `<br/>`, `<font color size face family weight transparency>`, `<stroke color thickness transparency joins sizing>`, `<mark color transparency>`, `<uppercase>` (`<uc>`) and `<smallcaps>` (`<sc>`). Each is written in lower case and closed in the order it was opened. An attribute's value is in quotes, `size='24'`, or a `{value}`. An `&` starts an escape: `&lt;`, `&gt;`, `&amp;`, `&quot;`, `&apos;`, or a character's number, `&#65;`.

A tag left open doesn't compile. In Luau it runs, and Roblox shows the whole line with its tags as written:

```rivet,fails
fn hatched(player: Player, bird: string) -> Rich {
    "<b>{player.DisplayName} hatched <i>{bird}</i>"
}
```

```text
main.rivet:2:5: error[rich]: `<b>` is never closed, and Roblox shows every tag of a rich text that leaves one open as written
  2 |     "<b>{player.DisplayName} hatched <i>{bird}</i>"
    |     ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
   help: close it where it ends: `</b>`
```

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

```luau,beside
local function coins(total: number): TextLabel
	local label = Instance.new("TextLabel")
	label.RichText = true
	label.AutoLocalize = false -- Roblox's translation would take the tags out
	label.Text = `<b>{total}</b> coins`
	return label
end

local function line(text: string): TextLabel -- text is rich: nothing says whether a caller escaped it
	local label = Instance.new("TextLabel")
	label.RichText = true
	label.AutoLocalize = false
	label.Text = text
	label.Size = UDim2.new(1, 0, 0, 22)
	return label
end
```

`label.Text = hatched(player, "an Owl")` turns it on too, before the text is set. A plain string given to `line` is escaped, so it shows exactly as it is.

## Strings and `Rich`

A string goes into a `Rich` escaped wherever one is wanted: given to a function that takes one, given back by a function that gives one, joined to one with `+`, or in an `if` whose other branch is one. The other way is an error, since the tags would show: a `Rich` in a plain string, `"{line} more"`, or sent by a client. A player's text comes to the server as a `string`; the server puts it into a `Rich` where it is shown.

```rivet
-- feed.rivet
use rivet.typed.{filtered}

pub synced var feed: [Rich] = []

pub fn say(player: Player, text: string) {
    let shown = await filtered(player, text) ?? return
    feed.push("<b>{player.DisplayName}</b>: {shown}")
}
```

`tell` from `rivet.note` takes a `Rich`, so `tell(player, "You bought <b>{item}</b>")` shows the item's name in bold and as written.

In Luau the label's `RichText` is off, so the row shows `<b>3</b> sparrows` on the screen. Here it doesn't compile:

```rivet,fails
client fn label(text: string) -> TextLabel {
    TextLabel(Text: text)
}

client fn row(count: int) -> TextLabel {
    let line: Rich = "<b>{count}</b> sparrows"
    label(line)
}
```

```text
main.rivet:7:11: error[wrong-type]: expected string, and this is Rich
  7 |     label(line)
    |           ^^^^
   help: a `Rich` holds tags and escapes (`&lt;` for `<`), so it goes where rich text is shown: a `Rich`, a label's `Text`, `DisplaySystemMessage`
```

## What a player typed

A name for a boat, a wish, a sign: before others see what a player typed, Roblox's filter has to. [Roblox takes a game down](https://create.roblox.com/docs/ui/text-filtering) that leaves it out, until it is there. Only its own chat asks by itself. And [one player's words change once in 60 seconds](https://create.roblox.com/docs/chat/guidelines), or Roblox limits all typed text of the game for a day. `filtered` asks on the server:

```rivet
-- signs.rivet
use rivet.typed.{filtered}

pub synced var sign = "Welcome"

-- One a minute from each player: Roblox's rule for words that others read.
@limit(per_second: 0.0166, words: 40)
pub server remote fn write(player: Player, words: string) {
    sign = await filtered(player, words) ?? return
}
```

```luau,beside
local TextService = game:GetService("TextService")

local function filtered(player: Player, text: string): string?
	local ok, shown = pcall(function()
		local result = TextService:FilterStringAsync(text, player.UserId)
		return result:GetNonChatStringForBroadcastAsync()
	end)

	return if ok then shown else nil
end

writeRemote.OnServerEvent:Connect(function(player, words)
	local shown = filtered(player, words)

	if shown then
		sign.Text = shown
	end
end)
```

It puts `#` for what isn't allowed. It waits, so what was true before may not be after: the player may have left. It gives `nil` when Roblox can't be asked, and in a test, whose players have no account; then nobody else may see the text. What is saved is filtered again when it is shown, since what is allowed changes.

## Rich text in chat

Roblox's chat shows rich text, so what it shows is a `Rich`: a system message, `DisplaySystemMessage`, and a bubble, `DisplayBubble`, take one, and a chat message's `Text` and `PrefixText` are one. A player's `<` comes in a message's `Text` as `&lt;`, so the message goes into another `Rich` as it is. Build nothing on reading them: from May 2027 [both come empty](https://create.roblox.com/docs/chat/platform-integrated-chat) in every game, and a word to the game is a `TextChatCommand`. `SendAsync` takes a `string`: it sends a player's words, and Roblox escapes them.

```rivet
-- chat.rivet
let GOLD = Color3.fromRGB(255, 219, 12)

pub client remote fn leveled(name: string, level: int) {
    let channels = TextChatService.FindFirstChild("TextChannels") ?? return
    let general = channels.FindFirstChild("RBXGeneral") as? TextChannel ?? return
    general.DisplaySystemMessage("<font color={GOLD}><b>{name}</b> has reached Lvl.{level}!</font>")
}
```

```luau,beside
-- In a LocalScript
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")

local CHAT_GOLD = Color3.fromRGB(255, 219, 12)
local leveled = ReplicatedStorage:WaitForChild("Leveled") :: RemoteEvent

leveled.OnClientEvent:Connect(function(name: string, level: number)
	local channels = TextChatService:FindFirstChild("TextChannels")
	local general = channels and channels:FindFirstChild("RBXGeneral")

	if general and general:IsA("TextChannel") then
		general:DisplaySystemMessage(
			`<font color="#{CHAT_GOLD:ToHex()}"><b>{escape(name)}</b> has reached Lvl.{level}!</font>`
		)
	end
end)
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

```luau,beside
local SHORT = { "K", "M", "B", "T", "Qd", "Qn" }

local function short(n: number): string
	local step = 0

	while n >= 1000 and step < #SHORT do
		n /= 1000
		step += 1
	end

	if step == 0 then
		return tostring(n)
	end

	-- Three digits, rounded down, so it never shows more than there is.
	local places = if n >= 100 then 0 elseif n >= 10 then 1 else 2
	local text = string.format("%." .. places .. "f", math.floor(n * 10 ^ places) / 10 ^ places)
	return (if places > 0 then (string.gsub(text, "%.?0+$", "")) else text) .. SHORT[step]
end

local function grouped(n: number): string
	local text = tostring(math.floor(math.abs(n)))
	local commas = string.gsub(string.reverse(text), "(%d%d%d)", "%1,")
	local shown = string.gsub(string.reverse(commas), "^,", "")
	return if n < 0 then "-" .. shown else shown
end

local function ordinal(n: number): string
	local tens, ones = n % 100, n % 10

	if tens >= 11 and tens <= 13 then
		return `{n}th`
	end

	return n .. (if ones == 1 then "st" elseif ones == 2 then "nd" elseif ones == 3 then "rd" else "th")
end

local function listed(names: { string }): string
	if #names < 2 then
		return names[1] or ""
	end

	return `{table.concat(names, ", ", 1, #names - 1)} and {names[#names]}`
end

local function priceLine(price: number): string
	return `A bigger basket costs <b>{short(price)}</b>`
end

local function boardLine(place: number, name: string, total: number): string
	return `{ordinal(place)} <b>{escape(name)}</b> {grouped(total)}`
end

local function found(eggs: number, names: { string }): string
	return `{listed(names)} found {grouped(eggs)} {if eggs == 1 then "egg" else "eggs"}`
end
```

| Call | Gives |
|---|---|
| `grouped(1234567)` | `"1,234,567"` |
| `grouped(1234.5, places: 2)` | `"1,234.50"` |
| `short(999)`, `short(1234)`, `short(45600000)` | `"999"`, `"1.23K"`, `"45.6M"` |
| `short(1234, places: 1)` | `"1.2K"`: at most so many digits after the point |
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

```luau,beside
-- Roblox's own tables take {1:int}, but no plurals, and translating a label
-- takes its tags out. So each language is a table of functions.
local LINES = {
	en = {
		Full = function(holds: number)
			return `Your basket holds {grouped(holds)} {if holds == 1 then "egg" else "eggs"}`
		end,
		Empty = function()
			return "Your basket is empty"
		end,
	},
	es = {
		Full = function(holds: number) -- 1.000 in Spanish, not 1,000
			local number = string.gsub(grouped(holds), ",", ".")
			return `Tu cesta lleva {number} {if holds == 1 then "huevo" else "huevos"}`
		end,
		Empty = function()
			return "Tu cesta está vacía"
		end,
	},
}

local function say(player: Player, key: string, ...: any): string
	local language = string.sub(string.lower(player.LocaleId), 1, 2)
	local lines = (LINES :: any)[language] or LINES.en
	return (lines[key] or (LINES.en :: any)[key])(...) -- a line left out shows in English
end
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

A translation that leaves out a value is an error. In Luau the Spanish line runs without it, and nobody hears of it until a Spanish player reads "1 de cada" with nothing after it:

```rivet,fails
use rivet.text.{grouped}

text Say in English {
    Rare(who: string, odds: int) => "<b>{who}</b> hatched a Phoenix, 1 in {grouped(odds)}"
}

text Say in Spanish {
    Rare(who, odds) => "<b>{who}</b> incubó un Fénix, 1 de cada"
}
```

```text
main.rivet:8:15: error[text]: the Spanish line `Rare` never shows `odds`
  8 |     Rare(who, odds) => "<b>{who}</b> incubó un Fénix, 1 de cada"
    |               ^^^^
   help: put it in the text, `{odds}`
```

