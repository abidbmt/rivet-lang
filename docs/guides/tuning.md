# Change a number while you play

<!-- guide 250
job: how fast, how far, how hard: tried in the match, and kept in the file
luau: attributes read again everywhere, and copied back by hand
-->

How a game feels is found by many small tries. With `rivet dev` running, a number you change goes into the match you are playing, on the server and on every player's screen, and into its `.rivet` file. The game's code says nothing of it.

```rivet
-- main.rivet

-- How fast the coin falls.
let FALL = 12    -- studs a second

let coin = Part(
    Name: "Coin",
    Position: Vector3(0, 40, 0),
    Anchored: true,
    Parent: workspace,
)

every(0.05) {
    coin.Position -= Vector3(0, FALL * 0.05, 0)

    if coin.Position.Y < 1 {
        coin.Position = Vector3(0, 40, 0)
    }
}
```

In Luau, a match that runs keeps the numbers it started with, so the usual answer is an attribute for each number, read again wherever it is used, and copied back into the script by hand:

```luau
-- ServerScriptService/Coins.server.luau
workspace:SetAttribute("Fall", 12)

local function step(coin: Part)
	local fall = workspace:GetAttribute("Fall") :: number
	coin.Position -= Vector3.new(0, fall * 0.05, 0)
end
```

## In three steps

1. Run `rivet dev my-game`, open the place it names, and press Play.
2. Press **Shift+F4**, and pull a slider in the panel that opens on the game's screen.
3. Your file has the new number half a second after you let go.

The **Numbers** button in Studio's Plugins tab opens the panel too, and before you play, in a window of its own, which you can dock. A mouse your game holds is free while the panel is open.

Saving the file does the same. When only numbers changed, the match goes on:

```text
[Rivet] build 3: FALL (main.rivet:4) is now 20, and the match goes on (0 ms)
```

Any other change starts the match again, with the players in it, and says what it was:

```text
[Rivet] build 4: the game restarted, players kept: main.rivet:14 changes more than a number (1 ms)
```

## What the panel shows

Each number written in a top-level `let` or `var`, and each field's default, by file and in the file's order, with the file's comments. Search looks through names, files and comments. A number nothing reads is left out.

A slider goes from nothing to about three times the number; one pulled to its end gets longer. Type a number to go past it. "was 12" beside a number puts it back.

Some numbers can't show at once, and the panel says so:

| It says | What it means | Example |
|---|---|---|
| nothing | The next line that reads it has the new one. | `FALL` above |
| in what is made next | What was made before keeps its own. | a default, `health: int = 100` |
| partly after a restart | The game also made something of it as it started. | the size of a field, used for its floor and for its rules |
| after a restart | Only the start reads it. | `for i in 1..COINS` at the top level |

**Restart** starts the match again with the numbers as they are.

A number in the middle of a function has no name, so it isn't in the panel, and changing it starts the match again. Give it a name when you want to try values: `let FALL = 12`.

## Compare two sets

Press F4 while you play. From then on there are two sets, A and B, equal at first. Change numbers in B, then go back and forth with F4 and feel the difference. Every player changes with you, and the name of the set shows on the screen for a moment.

Your files hold the set you are playing. A yellow mark on a slider is where the other set has it. **Keep only** ends the comparing. The key can be another one: press the button beside A and B. With Shift, the same key opens and closes the panel.

## On every screen at the same step

In [`rivet.act`](at-once.md), a step runs on the player's screen first and on the server after. If the number changed on one side before the other, the screen would be put right for a moment. So the server says from which step it holds, and both sides change there. That is about 0.2 seconds ahead on one PC, and as much more as the slowest player's connection needs. A step that runs again after that still uses the number it had.

Two things to know:

- With [Server Authority](../reference/project.md), Roblox runs the steps and doesn't tell Rivet which is next, so a change holds from when it arrives.
- An editor with unsaved changes in the same file will say the file changed. Save before you use the panel.

Only the build `rivet dev` sends to Studio has any of this. `rivet publish` and `rivet place` write each number into the code, as before.
