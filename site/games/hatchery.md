# Game 26: Hatchery

A meadow where eggs keep turning up. Walk into them to fill your basket, hatch them at the incubator, and your birds lay coins every second. A rare bird is told to everyone, your name in bold and the bird in its colour. Bigger baskets and a warmer hearth cost more each time, so the numbers run into millions. Every line a player reads is built from values, and Rivet checks the tags and writes the numbers. Each line is written in English and in Spanish, and a player reads the one their Roblox is set to.

## beside: A rare hatch, told to everyone
rivet: say.rivet "RareHatch(who: string"

The line is rich text: Rivet reads its tags as it compiles, escapes the player's name as the game runs, writes the colour as `#ff6028`, and puts the odds in with commas. By hand, each of those is a call someone has to remember, and a name with `<` or `&` in it breaks the line:

```luau
local ESCAPES = { ["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;" }

local function escape(text)
	return (string.gsub(text, "[&<>\"']", ESCAPES))
end

local function commas(n)
	local text = tostring(math.floor(math.abs(n)))
	local head = (#text - 1) % 3 + 1
	local out = string.sub(text, 1, head)
	for at = head + 1, #text, 3 do
		out ..= "," .. string.sub(text, at, at + 2)
	end
	return if n < 0 then "-" .. out else out
end

local function hatchLine(player, bird, warmth)
	return `<b>{escape(player.DisplayName)}</b> hatched <font color="#{BIRD_COLOURS[bird]:ToHex()}">{ONE[bird]}</font>, 1 in {commas(odds(bird, warmth))}`
end
```

## beside: The same lines in Spanish
rivet: spanish.rivet "text Say in Spanish"

Each language writes every line, with every value, and Rivet checks it as it compiles. `count` and `grouped` follow Spanish here: `1.000.000 huevos`. A player whose Roblox is in Spanish reads these, and one in a language the game has no lines for reads English. Roblox's own tables take `{1:int}` but no plurals, and translating a label takes its tags out, so by hand each language is a table of functions, and the player's language is looked up again wherever a line is shown:

```luau
local LINES = {
	es = {
		Full = function(holds)
			return `Tu cesta lleva {commasEs(holds)} {if holds == 1 then "huevo" else "huevos"}: incúbalos en la incubadora`
		end,
		RareHatch = function(who, bird, odds)
			return `<b>{escape(who)}</b> incubó <font color="#{BIRD_COLOURS[bird]:ToHex()}">{ONE_ES[bird]}</font>, 1 de cada {commasEs(odds)}`
		end,
	},
}

local function say(player, key, ...)
	local language = string.sub(string.lower(player.LocaleId), 1, 2)
	local lines = LINES[language] or LINES.en
	return (lines[key] or LINES.en[key])(...)
end

Remotes.Tell:FireClient(player, say(player, "Full", holds))
```

## beside: A row of the flock
rivet: screen.rivet "client fn bird_line"

The screen gives the label a line, which the client shows in its own player's language. `count` says "1 Goose" and "2 Geese", and the label turns `RichText` on because it is given rich text, and Roblox's translation off, so it can't take the tags out. By hand, each is a line of its own, and a label that leaves out `RichText` shows every tag:

```luau
local function birdText(bird)
	local held = flock.birds[bird] or 0
	local word = if held == 1 then NAMES[bird] else PLURALS[bird]
	return `<font color="#{BIRD_COLOURS[bird]:ToHex()}"><b>{commas(held)} {word}</b></font> <font color="#{DIM:ToHex()}">1 in {commas(odds(bird, flock.warmth))}</font>`
end

local label = Instance.new("TextLabel")
label.RichText = true
label.AutoLocalize = false
label.Text = birdText(bird)
```

## slip: A tag left open
say.rivet: `{one(bird)}</font>, 1 in` → `{one(bird)}, 1 in`

In Luau this runs, and Roblox shows the whole line with its tags as written: `<b>Ana</b> hatched <font color="#ff6028">a Phoenix, 1 in 444`.

## slip: A translation that leaves out a value
spanish.rivet: `1 de cada {grouped(odds)}</font>` → `1 de cada</font>`

In Luau the Spanish line runs without the odds, and nobody hears of it until a Spanish player reads `1 de cada` with nothing after it.

## slip: Rich text where a plain string goes
screen.rivet: `client fn label(text: Rich,` → `client fn label(text: string,`

In Luau the label's `RichText` is off, so a row of the flock shows `<font color="#b08860"><b>3 Sparrows</b></font>` on the screen.
