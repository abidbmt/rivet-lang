# Game 26: Hatchery

A meadow where eggs keep turning up. Walk into them to fill your basket, hatch them at the incubator, and your birds lay coins every second. A rare bird is told to everyone, your name in bold and the bird in its colour. Bigger baskets and a warmer hearth cost more each time, so the numbers run into millions. Every line a player reads is built from values, and Rivet checks the tags and writes the numbers.

## beside: A rare hatch, told to everyone
rivet: flock.rivet "pub fn hatch_line"

The text is a `Rich`: Rivet reads its tags as it compiles, escapes the player's name as the game runs, writes the colour as `#ff6028`, and puts the odds in with commas. By hand, each of those is a call someone has to remember, and a name with `<` or `&` in it breaks the line:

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

## beside: A row of the flock
rivet: screen.rivet "client fn bird_text"

`counted` says "1 Goose" and "2 Geese", and the label turns `RichText` on because it is given a `Rich`. By hand, `RichText = true` is a line of its own, and a label that leaves it out shows every tag:

```luau
local function birdText(bird)
	local held = flock.birds[bird] or 0
	local word = if held == 1 then NAMES[bird] else PLURALS[bird]
	return `<font color="#{BIRD_COLOURS[bird]:ToHex()}"><b>{commas(held)} {word}</b></font> <font color="#{DIM:ToHex()}">1 in {commas(odds(bird, flock.warmth))}</font>`
end

local label = Instance.new("TextLabel")
label.RichText = true
label.Text = birdText(bird)
```

## slip: A tag left open
flock.rivet: `{bird.one()}</font>, 1 in` → `{bird.one()}, 1 in`

In Luau this runs, and Roblox shows the whole line with its tags as written: `<b>Ana</b> hatched <font color="#ff6028">a Phoenix, 1 in 444`.

## slip: Rich text where a plain string goes
screen.rivet: `client fn label(text: Rich,` → `client fn label(text: string,`

In Luau the label's `RichText` is off, so a row of the flock shows `<font color="#b08860"><b>3 Sparrows</b></font>` on the screen.
