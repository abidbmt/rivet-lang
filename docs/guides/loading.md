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
- Give it everything one sees from where one starts, the hills behind the last hedge too. What is built outside of `load` comes after the light, while the player watches: the road's hills came 3 seconds late that way. A test can hold you to it: `await loaded()` on the player's side, and count what stands.
- `await breathe()` goes on at once while this frame has time left, and else in the next frame. So a loop builds as fast as the player's device can, and never stops the picture. It works after the start too, with a smaller share of each frame.

Using anything of `rivet.loading` is enough for the dark: it waits for your `asset struct`s without being asked.

While it is dark the keys of your input structs wait too, so nobody walks or fires at what they can't see.

## Why shapes stand before the camera

Roblox loads a picture when something wearing it is drawn, and its `PreloadAsync` [does nothing for a `SurfaceAppearance` or a `MaterialVariant`](https://create.roblox.com/docs/reference/engine/classes/ContentProvider). So behind the dark, one small copy of each shape stands before the camera until its pictures are there. You don't see it, and you write nothing for it.

A thing that wears a picture of its own, by its address and not through an `asset struct`'s shape, you name once:

```rivet
-- coins.rivet
use rivet.loading.{show_ahead}

asset struct Look {
    @id(86471768414552)
    coin: Image
}

pub client let coins = ParticleEmitter(Name: "Coins", Texture: Look.coin, Rate: 0, Lifetime: NumberRange(1, 2))

client {
    show_ahead([coins])
}
```

A copy of each is drawn in the dark, so the first burst looks like the tenth. Sparks, beams, lamps and glass without a picture need nothing: on a PC their first time took no longer than their second.

## A shape the game works out itself

A track, a hillside or a cave made of numbers is built as a mesh on each player's device. `mesh_part` gives you an empty one to fill, and gives back the part, or says why there is none:

```rivet
-- hills.rivet
use rivet.loading.{load}
use rivet.mesh.{mesh_part}

client fn hill(at: Vector3) {
    let made = await mesh_part(|mesh| {
        let corners = [Vector3.zero, Vector3(0, 20, 40), Vector3(40, 0, 0)].map(|corner| mesh.AddVertex(corner))
        mesh.AddTriangle(corners[1], corners[2], corners[3])
    })

    match made {
        Ok(part) => {
            part.Position = at
            part.Parent = workspace
        }
        Err(why) => warn("A hill is missing: {why}")
    }
}

client {
    for i in 1..70 {
        load() {
            await hill(Vector3(i * 40, 10, 0))
        }
    }
}
```

Each in its own `load`, they are made three at a time. One after another takes longer, since each waits for Roblox twice. And all at once loses some: a device has room for few meshes that can still be changed, 8 in Studio on a PC, and `CreateEditableMesh` gives `nil` for the next. `mesh_part` waits until there is room. Of 32 shapes with 5,000 triangles, one by one took 788 ms, four at a time 291 and sixteen 849 (one run, 25 December 2026).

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

The game's files start one after another, and a `client` block that waits holds up those after it. So `loaded()` lets such a block go on a moment earlier, in the dark, and it stays dark for what later files `load`. In a `spawn` block it holds up nothing and waits until the game is seen.

The clock of `rivet.seen`, by which notes and hints count, starts with the first picture as well.

## When it opens

It opens when all of this is so: every `load` is done, Roblox has drawn the shapes for a second, and for half a second no frame was long and no picture new, and for 0.3 seconds nothing was fetched. On a device whose frames are always long it waits 3 seconds for them to end and no more, and 10 seconds for pictures Roblox still fetches.

A picture of a `SurfaceAppearance` that nobody has seen before takes longer. Roblox bundles the pictures of each into an asset of its own, a texture pack, which `rivet assets`, `rivet publish` or Studio [makes](assets.md#the-pictures-of-a-material). Until Roblox has finished it, Studio puts the pictures together by itself, while the shape is white, and the output says "No asset content representation found" of an id you never wrote. Later it comes finished. In Studio the pictures up to 2,048 pixels came finished 3 minutes after their first use, and of eight with 4,096 pixels three did after 25 minutes. On a strong PC that takes 12 seconds for 4,096 pixels, 3 for 2,048 and under 1 for 1,024 (all measured on 25 December 2026, not yet in a published game). The dark waits for it, but 3.5 seconds at most, so a larger one is seen white at first. So play a place once before you show it to anybody, and make a picture no larger than it is seen.

Roblox never says that such a picture is finished, and what looks like a sign isn't one. `GetAssetFetchStatus` says `Success` when the picture has been fetched, two seconds before the F-16 got its paint. `RequestQueueSize` was empty four times before that, and is seldom empty for long in a game. What tells it is `Stats.GetMemoryUsageMbForTag(.GraphicsTexture)`: it grows with every picture, but one that was only fetched gives a quarter back in the next frame (13.33 MB more, then 3.33 less), and a finished one keeps it all (one start in Studio on a PC, 25 December 2026). `rivet.loading` goes by that.

In a test a player's side opens after about two seconds, so wait `await task.wait(3)` before you press a key.

## When something doesn't come

A shape Roblox doesn't give, or a `load` that never ends, keeps nobody out. After 20 seconds the game opens without it, and Studio's output says what was missing:

```text
rivet.loading: 1 of the 3 blocks of `load` weren't done after 20 seconds. The game goes on without it
```

A device that is only slow gets longer. As long as `breathe` or a finished `load` shows that it still builds, it stays dark for up to 60 seconds: a race without its track is worse than some seconds more. So put `await breathe()` into every loop that builds. Two seconds without a step count as stuck.
