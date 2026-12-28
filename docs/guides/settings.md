# Settings

<!-- guide 137
job: a menu where each player sets how fast they look, their keys, the sound, the picture, and pauses
luau: a settings screen for each game, its own save, key names and rebinding by hand
-->

A game that fits one hand fits no other: somebody looks twice as fast, plays without a right Shift, or has a slow laptop. `rivet.settings` is one menu for all of that. A game writes its own rows, and each player's are there again in their next visit.

```rivet
-- main.rivet
use rivet.gaze.{Gaze}
use rivet.keycap.{key_word}
use rivet.settings.{choice, look, pausing, settings, slide}
use rivet.sound.{hold_sounds, set_loud}

client input struct Keys {
    @keys((.W, .A, .S, .D), .Thumbstick1, touch: nil)
    walk: Vector2

    @keys(.R, .ButtonX, touch: "Reload")
    reload: bool
}

client let gaze = Gaze()
client let grass = choice("Grass", ["Little", "Some", "All of it"], at: 3)

client {
    settings(
        [
            ("Look", look(gaze)),
            ("Sound", [slide("Effects", sets: |at| set_loud(.Effect, at))]),
            ("Picture", [grass]),
        ],
        keys: [("On foot", [Keys])],
        named: [Keys.walk: ["Forward", "Left", "Back", "Right"]],
        waits: hold_sounds,
    )
}
```

```luau,beside
-- The row for the effects alone. The other rows, the menu, its look on a phone, the keys and
-- the pause are each as much again.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local store = DataStoreService:GetDataStore("Settings")
local remote = ReplicatedStorage:WaitForChild("Settings") :: RemoteEvent
local kept: { [Player]: number } = {}

remote.OnServerEvent:Connect(function(player, effects)
	if type(effects) == "number" and effects >= 0 and effects <= 1 then
		kept[player] = effects
	end
end)

Players.PlayerAdded:Connect(function(player)
	local ok, saved = pcall(store.GetAsync, store, tostring(player.UserId))

	if ok and type(saved) == "number" then
		kept[player] = saved
		remote:FireClient(player, saved)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	local effects = kept[player]
	kept[player] = nil

	if effects ~= nil then
		pcall(store.SetAsync, store, tostring(player.UserId), effects)
	end
end)
```

O opens it (beside Roblox's own camera, that camera zooms with O too), a gamepad's Select held for half a second, or the small button at the top of the screen, which a phone always has and a computer for its first minute. While it is open the game's keys are off. `settings` is called once.

## Rows

| Row | What it is |
|---|---|
| `slide("Effects")` | a number from 0 to 1, shown in percent. `from:`, `to:`, `step:` and `shows:` make it another |
| `choice("Grass", ["Little", "Some", "All of it"], at: 3)` | one of a few words, by its place among them |
| `switch("Names over heads", at: true)` | yes or no |
| `look(gaze)` | the rows for a [`Gaze`](../../framework/gaze.rivet): the mouse, the stick or the finger, whichever is in use, and up and down turned over. `sight: true` adds one through a sight |

Read a row where you need it, `grass.at`, or give it `sets:`, which is called with each change and once with what was saved:

```rivet
client fn blades() -> int {
    if grass.at == 3 { 4000 } else { 500 }
}

client let shadows = choice("Shadows", ["None", "All"], at: 2, sets: |at| {
    Lighting.GlobalShadows = at == 2
})
```

A row's name is what it is saved under, so a new name starts from the first value again.

**What Roblox's own menu has, leave there:** how loud everything is, the mouse for all games, the graphics level, the size of text. The Mouse row is a share on top of Roblox's.

**In a game against others, a picture's row must not show more of them.** Take away shadows and far trees, never a wall, a hedge or the grass somebody lies in.

**A page "Credits" comes by itself** in a game whose [`credits.toml`](assets.md#whose-it-is-and-what-it-costs) names somebody else's work, since most licenses ask for the maker's name where a player can read it.

## Keys

`keys:` lists the game's `input struct`s, and the menu has a row for every action, with the key it is on. A click and the next key pressed is the new one. A key that another row of its group has is said at both rows, at once. `named:` gives an action better words than its field's name. A `Vector2` has four: up, left, down, right. Words about a key have to follow the change, so write no letter into a text:

```rivet
client fn hint() -> string {
    "{key_word(Keys.reload, touch: "Reload")} to reload"
}
```

`keycap(Keys.reload)` of the same [`rivet.keycap`](../../framework/keycap.rivet) draws the key.

A finger's buttons stay where they are.

A game that reads the mouse itself, or locks it in every frame, asks `settings_open()` first: then the mouse is the menu's.

## A pause

Alone, a player wants the game to wait while they read. With others it can't. `pausing` on the server gives how your game stops and goes on:

```rivet
var stopped = false

pausing(|stops| {
    stopped = stops
})
```

It is called when the only player there opens the menu, and again when they close it or somebody joins. The menu says which it is: the game waits, or goes on meanwhile. A game made with [`rivet.act`](../../framework/act.md) stops whole with `arena.rests = stops`. `waits: hold_sounds` keeps it quiet meanwhile.

## In a test

`put_setting("Grass", 1)` puts a row where a player would, and `choose_key(.T)` gives the row that was clicked its key. In a story, `settings_shown("Look")` is the menu, open at that page.
