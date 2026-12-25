# Loading

<!-- guide 145
job: the first picture whole and smooth: shapes, pictures and a world built while it is still dark
luau: `PreloadAsync`, a loading screen that opens after so many seconds, `task.wait()` every hundred parts
-->

A player's first minute must not stutter. `rivet.loading` keeps the screen dark until your game is there: the shapes and pictures of every `asset struct`, and whatever you build at the start. You name nothing twice, and you guess no time.

```rivet
-- main.rivet
use rivet.loading.{breathe, load}

client {
    load() {
        for i in 1..5000 {
            await breathe()
            Part(Anchored: true, Position: Vector3(i % 100 * 4, 0, i // 100 * 4), Parent: workspace)
        }
    }
}
```

```luau,beside
-- In a LocalScript in ReplicatedFirst
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")

local gui = Instance.new("ScreenGui")
gui.IgnoreGuiInset = true
gui.DisplayOrder = 1000

local dark = Instance.new("Frame")
dark.Size = UDim2.fromScale(1, 1)
dark.BackgroundColor3 = Color3.new(0, 0, 0)
dark.Parent = gui
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

if not game:IsLoaded() then
	game.Loaded:Wait()
end

-- Every shape has to be named, and the pictures of a SurfaceAppearance don't come this way.
ContentProvider:PreloadAsync({ game.ReplicatedStorage.Models })

for i = 1, 5000 do
	if i % 100 == 0 then
		task.wait()
	end

	local part = Instance.new("Part")
	part.Anchored = true
	part.Position = Vector3.new(i % 100 * 4, 0, i // 100 * 4)
	part.Parent = workspace
end

-- Nothing says when the pictures are there, so one guesses.
task.wait(3)
gui:Destroy()
```

- `load` runs its lines at once and keeps the game dark until they are done. A game may have as many as it likes, each in the file that builds something.
- `await breathe()` goes on at once while this frame has time left, and else in the next frame. So a loop builds as fast as the player's device can, and never stops the picture. It works after the start too, with a smaller share of each frame.

Using anything of `rivet.loading` is enough for the dark: it waits for your `asset struct`s without being asked.

While it is dark the keys of your input structs wait too, so nobody walks or fires at what they can't see.

## Why shapes stand before the camera

Roblox loads a picture when something wearing it is drawn, and its `PreloadAsync` [does nothing for a `SurfaceAppearance` or a `MaterialVariant`](https://create.roblox.com/docs/reference/engine/classes/ContentProvider). So behind the dark, one small copy of each shape stands before the camera until its pictures are there. You don't see it, and you write nothing for it.

A thing that wears a picture of its own, by its address and not through an `asset struct`'s shape, you name once:

```rivet
-- shots.rivet
use rivet.loading.{show_ahead}

pub client let flash = Decal(Name: "Flash", Texture: "rbxasset://textures/particles/fire_main.dds")
pub client let smoke = ParticleEmitter(Name: "Smoke", Texture: "rbxasset://textures/particles/smoke_main.dds", Rate: 0, Lifetime: NumberRange(1, 2))

client {
    show_ahead([flash, smoke])
}
```

A copy of each is drawn in the dark, so the first shot looks like the tenth. Sparks, beams, lamps and glass without a picture need nothing: on a PC their first time took no longer than their second.

## While it is dark

`loading_says` sets the words on the dark, which are "Loading" until you say others. Below them a line shows how far it is.

`loading` is true while it is dark, and a screen can follow it. `await loaded()` waits until the game is seen, for what should begin only then:

```rivet
-- hints.rivet
use rivet.loading.{loaded, loading, loading_says}

client {
    loading_says("The islands are being painted")
    let gui = await Players.LocalPlayer!.PlayerGui ?? return

    ScreenGui(Name: "Map", Enabled: not loading, Parent: gui)

    await loaded()
    print("The first picture is there")
}
```

The clock of `rivet.seen`, by which notes and hints count, starts with the first picture as well.

## When it opens

It opens when all of this is so: every `load` is done, Roblox has drawn the shapes for a second, and for half a second no frame was long and no picture came. On a device whose frames are always long it waits 3 seconds for that calm and no more.

In a test a player's side opens after about two seconds, so wait `await task.wait(3)` before you press a key.

## When something doesn't come

A shape Roblox doesn't give, or a `load` that never ends, keeps nobody out. After 20 seconds the game opens without it, and Studio's output says what was missing:

```text
rivet.loading: 1 of the 3 blocks of `load` weren't done after 20 seconds. The game goes on without it
```
