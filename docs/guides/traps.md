# What Roblox doesn't tell you

<!-- guide 275
job: what goes wrong on Roblox without an error: a floor that flickers, a ground that ends, a part that is gone
luau: found by playing, one game after another
-->

Roblox stops with an error for a wrong name. For what is on this page it says nothing: the game runs, and something looks or behaves wrong. Find what you see. Each entry says when it was last true, and on which Roblox; a check that starts `-- Still true?` is asked of a real server again every week (`python3 tools/traps.py`), and an entry that no longer holds goes.

## The ground ends too early

No part is longer than 2,048 studs: ask for 3,000 and Roblox makes 2,048 ([`BasePart.Size`](https://create.roblox.com/docs/reference/engine/classes/BasePart#Size)). `rivet place` tells you, and names a mesh that is too long, which Roblox refuses whole:

```text
warning: `Ground` is asked to be 3,000 studs long, and Roblox makes it 2,048 without a word
  help: put blocks of 2,048 studs or less side by side
```

```luau
-- Still true?
local part = Instance.new("Part")
part.Size = Vector3.new(3000, 1, 1)
return part.Size.X == 2048
```

Seen: 2026-12-30, Roblox 0.753.0.7530003

## A floor flickers

Two faces are in one place, and the graphics card draws now the one and now the other. `rivet place` tells you of blocks that stand still, where a player can see them:

```text
warning: `Floor` and `Path` have a face in one place, which flickers: near (0.7, 1.5, -9.5)
  help: move one 0.05 studs out, or make it end where the other begins
```

It doesn't look at models from Blender put into each other, nor at a block whose shape isn't a box. There, look yourself. Of one shape by itself it tells the next two.

Seen: a film in Studio is asked for, 2026-12-25

## Leaves flicker

A card of leaves with a face for each side, both in one place. Roblox draws a picture with holes from both sides, asked or not, so each of the two is drawn twice there, and the least step changes which one wins. It is the same for any material that asks for both sides. `rivet place` tells you:

```text
art/kit.glb: warning: `TreeLeaves` has two faces in one place, back to back, which flicker: Roblox draws each from both sides there, and they are lit differently
  help: move the two 0.02 studs apart where the file is made, or leave one of them out
```

Seen: 2026-12-25, in films on a PC

## Leaves are white against the sun

The normals of a tree's leaves often point out of its crown, on both sides of each leaf, so that the crown looks round. Then the side you see against the sun is lit as the sunny side is. `rivet place` tells you:

```text
art/kit.glb: warning: `HedgeA`, `TreeLeaves` have faces that are lit from behind: against the sun they are as bright as their sunny side
  help: turn their normals to the side they look to where the file is made, as `kits/valley/art/src/heap.py` does with leaves
```

It is the same with a flat picture of a tree, for far away, whose normals look up. Roblox mirrors the sun on it at a low angle even where its roughness is 1, so it is white-grey toward the sun, beside dark ones. Turn its normals to the side that one sees.

And with flat ground far off, toward the sun: a dark green field turned white. Its normals look to the farm now where one looks toward the sun, and its picture is as much brighter there as it lost in sunlight (`kits/war`, the hills).

Seen: 2026-12-25, in films on a PC

## You see into a shape

Roblox draws a face from its front alone, unless [`MeshPart.DoubleSided`](https://create.roblox.com/docs/reference/engine/classes/MeshPart#DoubleSided) is set. A shape whose faces look inwards is hollow. `rivet place` tells you:

```text
art/army.glb: warning: `Step`, `Stride` have pieces that are inside out: Roblox draws a face from its front alone, so one looks through them to their far side
  help: turn their faces outwards where the file is made (in Blender: Mesh, Normals, Recalculate Outside), or give their material both sides
```

A shape that lacks a side, a wall with no back, isn't told, since most are meant so.

```luau
-- Still true?
return Instance.new("MeshPart").DoubleSided == false
```

Seen: 2026-12-30, Roblox 0.753.0.7530003

## A shape close by has too few faces

A helmet of six triangles, a boot that is open, for a while or for good. Roblox loads the coarsest copy of a mesh first and finer ones "over time" where [`Workspace.MeshStreamingAndImprovedLods`](https://create.roblox.com/docs/reference/engine/classes/Workspace#MeshStreamingAndImprovedLods) is `Enabled`, and then [ignores](https://devforum.roblox.com/t/4601232) the `RenderFidelity` of every part, also the `Precise` that Rivet writes. `Disabled` is Roblox's way out, for as long as it keeps the switch, and `rivet place` writes it into every place. In a place you made otherwise, look in Studio under Workspace, Behavior: no script of a game can read it. On the farm `Disabled` took 5 MB more for shapes and no longer frames (one run each, the owner's PC, 26 December).

```luau
-- Still true?
local switches = game:GetService("PlaceSettings"):GetActiveRollouts()
return table.find(switches, "MeshStreamingAndImprovedLods") ~= nil
```

Seen: 2026-12-30, Roblox 0.753.0.7530003

## A part you made is gone

A part is loose unless you say `Anchored`. It falls, and 500 studs below the middle of the world Roblox removes it ([`Workspace.FallenPartsDestroyHeight`](https://create.roblox.com/docs/reference/engine/classes/Workspace#FallenPartsDestroyHeight)). Your variable still holds it.

Wrong:

```rivet,new
Part(
    Name: "Lamp",
    Position: Vector3(0, 14, 0),
    Material: .Neon,
    Parent: workspace,
)
```

Right:

```rivet,new
Part(
    Name: "Lamp",
    Position: Vector3(0, 14, 0),
    Material: .Neon,
    Anchored: true,
    Parent: workspace,
)
```

```luau
-- Still true?
return not Instance.new("Part").Anchored and workspace.FallenPartsDestroyHeight == -500
```

Seen: 2026-12-30, Roblox 0.753.0.7530003

## After a cut, a wall lacks half its boards

The camera is put elsewhere at once, and for two or three pictures some of what stands there isn't drawn. Roblox leaves out what was hidden, and [asks for it beside the drawing](https://devforum.roblox.com/t/3300953), so the answer is probably that of the place before. No script sees it, and a film does. Let the picture go dark for the cut, and stay dark for a tenth of a second after it. The farm does so where [a death is shown again](https://github.com/abidbmt/rivet-lang/blob/main/examples/farm/death.rivet) with other eyes: look for `dim`.

Seen: 2026-12-25, in a film of the farm

## Something is gone from one frame to the next

A number that is none, `0 / 0`, got into a property: a frame that took 0 seconds, the way between two places that are one, a share of nothing. Roblox takes it without a word. A part put there is a million studs down, a sound keeps its loudness, a bar on the screen has no size. `rivet test` stops at the line:

```text
stopped with an error: on Ana's side: gauge.rivet:12: Size of Bar is set to 0 / 0, which is no number. Roblox takes it without a word, and the thing is gone or stays as it was. A frame can take 0 seconds, and two places can be one: ask before you divide
```

```luau
-- Still true?
local part = Instance.new("Part")
part.Position = Vector3.new(0 / 0, 1, 1)
return part.Position.Y < -1000
```

Seen: 2026-12-30, Roblox 0.753.0.7530003

## Whoever turns the graphics down sees into the dark

At the graphics levels 4 and 1 Roblox draws no shadows at all. A cart's shadow on the grass is gone, and a room behind a window is half as bright again as at 21. So a soldier in a dark room stands out more for whoever turned the graphics down: a guess from the brightness, no soldier stood there. On the farm, in the same place:

| Graphics level | The room behind the window, from 0 to 255 | The grass in the cart's shade | The grass in the sun |
|---|---|---|---|
| 21 | 103 | 36 | 90 |
| 10 | 104 | 33 | 83 |
| 4 | 160 | 67 | 66 |
| 1 | 160 | 67 | 66 |

Let no rule of the game depend on shade, and look at a game at level 1 before you hide anybody in the dark. The fog of [`rivet.sky`](sky.md) hides alike at every level.

Seen: in Studio, 2026-12-25

## Far away, things move in jerks

A place in the world has about seven digits, so far from the middle few are left for small steps. A step of 0.01 studs is 0.0098 at 10,000 studs, 0.0078 at 100,000, and nothing at 1,000,000. Keep what a player looks at closely within some 10,000 studs of the middle.

```luau
-- Still true?
local part = Instance.new("Part")
part.Position = Vector3.new(1e6, 0, 0)
part.Position += Vector3.new(0.01, 0, 0)
return part.Position.X == 1e6
```

Seen: 2026-12-30, Roblox 0.753.0.7530003

## A thing of many parts is slow to move

Each part you move costs. Weld them to one and move that: the rest follow. Ten parts took 12.5 millionths of a second one by one, and 1.9 when one held the other nine (measured once).

Wrong:

```rivet,new
fn sail(parts: [Part], step: Vector3) {
    for part in parts {
        part.CFrame += step
    }
}
```

Right:

```rivet,new
fn join_up(hull: Part, parts: [Part]) {
    hull.Anchored = true

    for part in parts {
        part.Anchored = false
        part.Massless = true
        WeldConstraint(Part0: hull, Part1: part, Parent: part)
    }
}

fn sail(hull: Part, step: Vector3) {
    hull.CFrame += step
}
```

```luau
-- Still true?
local function moved(parts: { Part }): number
	local start = os.clock()

	for i = 1, 3000 do
		for _, part in parts do
			part.CFrame = CFrame.new(0, i / 100, 0)
		end
	end

	return os.clock() - start
end

local hull = Instance.new("Part")
hull.Anchored = true
hull.Parent = workspace
local apart: { Part } = {}

for _ = 1, 10 do
	local part = hull:Clone()
	part.Parent = workspace
	table.insert(apart, part)
end

for _ = 1, 9 do
	local part = Instance.new("Part")
	part.Massless = true
	part.Parent = workspace
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = hull
	weld.Part1 = part
	weld.Parent = part
end

task.wait()
return moved({ hull }) * 2 < moved(apart)
```

Seen: 2026-12-30, Roblox 0.753.0.7530003

## People on bones make single frames long

Roblox packs the meshes that move by bones together by where they stand, and packs them anew whenever one moves. Only a `Model` with a `Humanoid` in it is packed by itself, once ([Roblox says so](https://create.roblox.com/docs/performance-optimization/improve)). In a fight of 35 soldiers the slowest frame in a hundred took 16.1 ms without and 12.8 with, and the usual one 8.2 either way. The Humanoid has nothing to do: no states, no name over the head, no health.

```rivet,new
fn pack_alone(body: Model) {
    Humanoid(
        EvaluateStateMachine: false,
        DisplayDistanceType: .None,
        HealthDisplayType: .AlwaysOff,
        RequiresNeck: false,
        BreakJointsOnDeath: false,
        AutomaticScalingEnabled: false,
        Parent: body,
    )
}
```

[`rivet.others`](soldier.md) does this for its soldiers.

Seen: 2026-12-25, in the same fight on a PC, in and out every twelve seconds

## Glass has hard, torn edges

A picture that is partly see-through is cut out hard, each pixel there or not, while its part's `Transparency` is 0. From 0.02 on its edges are soft ([`SurfaceAppearance.AlphaMode`](https://create.roblox.com/docs/reference/engine/classes/SurfaceAppearance#AlphaMode)).

```rivet,new
fn glaze(window: MeshPart) {
    window.Transparency = 0.02
}
```

Seen: 2026-12-25, in Studio and on Roblox's page

## A key that was held does nothing

Keys that are off, with `Keys.Enabled = false`, are let go. Once they are on again, W that was down all the while does nothing until the player lets it go and presses it again: Roblox hears a key when it goes down, and doesn't look afterwards ([by design](https://devforum.roblox.com/t/4019333)).

```rivet,new
use rivet.steer.{turn_on}

client input struct Keys {
    @keys((.W, .A, .S, .D), .Thumbstick1, touch: nil)
    drive: Vector2
}

client fn starts() {
    turn_on(Keys)
}
```

`turn_on` gives back what steers, a `Vector2` or a `number`. A shot or a jump waits for a new press. `rivet.loading` and `rivet.window` do it by themselves.

Seen: 2026-12-25, in Studio with a held W

## Two players are taken for one

`DisplayName` is not one player's alone: two players on a server may show the same ([Roblox](https://create.roblox.com/docs/reference/engine/classes/Player#DisplayName)). Who is found by it is the wrong one now and then. Show it, and tell players apart by the `Player` or its `UserId`.

```rivet,new
struct Bid {
    by: int
    name: string
    coins: int
}

synced var highest: Bid? = nil

client fn i_lead() -> bool {
    highest?.by == Players.LocalPlayer!.UserId
}
```

Seen: 2026-12-25, on Roblox's page

## Roblox takes your game down for a name

What a player types for others to see, as a boat's name or a wish on a sign, has to go through Roblox's filter first. A game that leaves it out [is removed until it does](https://create.roblox.com/docs/ui/text-filtering), and nothing says so while you build it. Roblox's own chat asks by itself; everything else asks here:

```rivet,new
use rivet.typed.{filtered}

synced var sign = "Welcome"

@limit(per_second: 1, words: 40)
server remote fn write(player: Player, words: string) {
    sign = await filtered(player, words) ?? return
}
```

Seen: 2026-12-25, on Roblox's page

## A body spins after a pause

While a picture loads or the window is dragged, a machine draws nothing. The next frame's `dt` is all of that time, five seconds if it was so long. A speed of your own, `at += speed * dt`, then goes far past its goal and swings back. `settled` works out where a spring is after any time:

```rivet,new
use rivet.spring.{Spring, settled}

client {
    let door = Part(Parent: workspace, Anchored: true)
    var angle = Spring()

    on RunService.PreRender |dt| {
        angle = settled(angle, 10, 1, Vector3(0, math.rad(90), 0), dt)
        door.CFrame = CFrame.Angles(0, angle.at.Y, 0)
    }
}
```

What comes so many times a second, such as shots or sparks, takes `math.min(dt, 0.25)`, or five seconds of it come at once. `rivet test --random` lets each player's machine stand still now and then.

```luau
-- Still true?
local RunService = game:GetService("RunService")
RunService.Heartbeat:Wait()
local from = os.clock()
while os.clock() - from < 0.5 do end
return RunService.Heartbeat:Wait() > 0.45
```

Seen: 2026-12-30, Roblox 0.753.0.7530003

## Dust and splinters shine in a dark barn

Particles lie in no shadow. The sun lights them behind a wall and under a roof as in the open field, also with a `LightInfluence` of 1, so pale splinters look like sparks there: about four times as bright as the wall they came off. A lower `Brightness` changes nothing, for it counts only at a `LightInfluence` of 0. Make their `Color` darker.

[`rivet.effect`](hits.md#in-a-dark-room) does it for everything it shows, once the game says how much light a place gets.

Seen: 2026-12-25, in a film of shots through the boards of a barn

## Smoke behind something fast falls into balls

A `ParticleEmitter` gives so many puffs a second (`Rate`), however fast its part flies. At 890 studs a second, 85 of them lie 10 studs apart. Seen from behind it looks whole, and a few seconds later there is a row of balls. More `Rate` helps only up to one speed.

Give a puff each so many studs instead, with `Rate` 0 and `Emit(1)`: put an `Attachment` at the place of each puff between the last frame and this one, and one emitter in each. Whether one emitter could do several places in a frame wasn't tried. Three things keep it whole:

- The puffs lie less than half of their width apart, also far off: who follows is there two seconds later.
- They live equally long, or the last ones stand alone.
- They drift slowly, by `Speed`, or they leave each other.

[examples/flight/smoke.rivet](../../examples/flight/smoke.rivet) does this for missiles, flares and burning aircraft.

Seen: 2026-12-25, in films on a PC

## The server ends, and says nothing

An attribute whose name has a letter that English doesn't, `sign.SetAttribute("öl", 3)`, ended the test server four times out of four: no error, no line in the log, and minutes later Roblox said "internal error". A name takes the letters A to Z, digits, `_`, `.`, `-` and `/`, at most 50 of them. With a space or another sign the line stops with an error. So what a player or a builder named doesn't go into one. A field of a `tag struct` always fits, and `rivet test` stops at every other name that Roblox doesn't take.

Seen: 2026-12-25, on 0.751.0.7511605; the weekly check leaves it out, since it would end with it

## The last saves of a full server are refused

A server takes 60 requests a minute to its data stores, and 40 more for each player on it. Once its players are gone it takes what an empty one takes, from the next second on, and forgets what it had saved up. When a full server closes, the saves of everybody who was on it may come just after that. Some wait, and beyond 30 of them Roblox refuses the rest: `StandardWrite request was throttled by game server limits`.

A `saved struct` asks for more room when the server starts, so its last saves fit. A game that uses `DataStoreService` itself does the same, once for each kind:

```rivet
DataStoreService.SetRateLimitForRequestType(.StandardWrite, 1000, 40)
```

```luau
-- Still true?
local stores = game:GetService("DataStoreService")
local kind = Enum.DataStoreRequestType.OrderedWrite
stores:SetRateLimitForRequestType(kind, 6000, 0)
task.wait(2.5)
local before = stores:GetRequestBudgetForRequestType(kind)
stores:SetRateLimitForRequestType(kind, 10, 0)
task.wait(1.5)
return before > 100 and stores:GetRequestBudgetForRequestType(kind) <= 30
```

Seen: 2026-12-30, Roblox 0.753.0.7530003

## Two ways are the same, and the angle between them is no number

`a.Unit.Dot(b.Unit)` should be 1 at most. Rounded, it comes out a hair more for about one way in four, and `math.acos` of that is no number. Neither is `(1 + dot) ^ 1.5` when the two point apart, since what is under the power is then below 0. From there it goes into whatever it is multiplied with: a sound's volume, a part's place. Put it between the ends first:

```rivet,new
fn angle_between(a: Vector3, b: Vector3) -> number {
    math.acos(math.clamp(a.Unit.Dot(b.Unit), -1, 1))
}

print("{angle_between(Vector3(1, 2, 3), Vector3(1, 2, 3)) < 0.001}")
```

`rivet test` stops where such a number is set on a property.

```luau
-- Still true?
local random = Random.new(1)
local over = 0
for _ = 1, 1000 do
	local way = Vector3.new(random:NextNumber(-1, 1), random:NextNumber(-1, 1), random:NextNumber(-1, 1)).Unit
	if way:Dot(way) > 1 then over += 1 end
end
return over > 0
```

Seen: 2026-12-30, Roblox 0.753.0.7530003

## A sound has lost its start

A shot without its crack, a step that is only half there: the first sound an `AudioPlayer` plays after its `Asset` changed begins at a wrong place, up to 110 ms too late in the file or 40 ms too early. `IsReady` is true meanwhile, and waiting doesn't help. Only having played in that file does. `rivet.sound` sees to it; a player of your own plays a moment unheard first, and then keeps its file:

```rivet
client fn ready_for(player: AudioPlayer, file: string) {
    player.Asset = file

    while not player.IsReady {
        await task.wait()
    }

    player.Volume = 0
    player.PlaybackRegion = NumberRange(0, 0.1)
    player.Play(nil)
    await task.wait(0.5)
}
```

In a fight a sound loses its start for a second reason. Roblox's sound engine takes its orders one after another, and each sound that begins deep in a long file holds it up. With 60 sounds a second at the beginning of a file, a shot beside them lost up to 61 ms, and with 60 a second at 200 seconds into it up to 278. So keep files short, and put what is heard most often at the front.

It takes ears to check, or a recording laid over the file.

Seen: 2026-12-26, Roblox Studio on Windows

## A dark line where two pictures of the ground meet

Large ground wears several pictures side by side, each painted to its very edge. From afar Roblox takes a small copy of a picture, and there the last points mix with those of the opposite edge. A dotted dark line runs along the seam. Paint each picture a little past the edge of its shape, 20 points of 2,048, and let the shape wear the part inside.

Seen: 2026-12-26, in pictures that Roblox drew of the farm's hills

## A shape without metal is metal on Roblox

Gravel, a wet road or a stone statue is a little too dark, and more so where the place lets things mirror the sky (`EnvironmentSpecularScale`). In its `.glb` the material has `metallicFactor` 0, so in Blender and in every viewer it is no metal. Roblox takes the picture beside that number and forgets the number. In that picture (`metallicRoughnessTexture`) green says how rough a dot is and blue how much of a metal, and tools that write only the green leave the blue white: all metal. Make the blue black wherever nothing is metal. What wears no bumps (`normalTexture`) is spared: Roblox then takes it for no metal, whatever its picture says.

Seen: 2026-12-30, in pictures that Roblox drew of a road, a statue, and 12 hills, hedges and leaves

## The ground is gravel

Two slots of the ground, each with its own color, show the same `MaterialVariant`. At most starts of Studio both are gravel, now and then they are right, and no log says a word. Give each slot a variant of its own: a second file in the place's `MaterialService` with another name and the same pictures. `rivet test` stops at the second slot:

```text
Slots 40 and 41 of the ground both show "Turf". Roblox takes it without a word, and at most starts both are gravel. Give each a MaterialVariant of its own, a copy of the same
```

It takes eyes to check, and a Studio that was just opened: a second Play in the same one is right most of the time. Of eight new ones, the farm was gravel in seven, and with a second variant in none. Whether players see it too isn't known.

Seen: 2026-12-29, Roblox Studio on Windows

## The ground is white for players, and right in Studio

A `MaterialVariant` or a `SurfaceAppearance` names several pictures: its color, its bumps, its shine. Players' Roblox asks for one more asset, a texture pack, which says which pictures belong together. Studio makes the packs of a place that is opened there. A place that goes to Roblox without Studio has none, by Open Cloud, Rojo or `rivet publish` as it was before 29 December 2026. In the app the ground is then white, and a wall shows its color and nothing else. The app's log has a line for each material:

```text
Failed to load MaterialService.Mud. PBR textures may not be visible in game.
```

`rivet assets` and `rivet publish` [make each pack once](assets.md#the-pictures-of-a-material) and write its id into the place. `rivet place` warns of a material that has none:

```text
warning: the material `Mud` has no texture pack yet, so it would be white for players, though not in Studio
  help: `rivet assets <game> <place id>` makes it; `rivet publish` does too
```

Seen: 2026-12-29, the Roblox app on Windows

## Your own head is in the way, or your shadow has none

A camera in a body's head sees straps, teeth and the inside of a helmet. Hide the head, with `Transparency = 1` or `LocalTransparencyModifier = 1`, and the shadow on the ground loses it too; at 0.97 as well. Put a closed shell in its place, 160 triangles whose faces look outwards: Roblox draws no face from behind, so an eye inside sees nothing of it, and it throws its shadow. `rivet.own_body` has it as `MeshShell`. What is nearer to the camera than 0.1 studs, [`Camera.NearPlaneZ`](https://create.roblox.com/docs/reference/engine/classes/Camera#NearPlaneZ), isn't drawn at all.

It takes eyes to check: six heads side by side, from inside and from outside.

Seen: 2026-12-26, Roblox Studio on Windows

## Told on other pages

- Setting an attribute stops the code: [How much fits](tags.md#how-much-fits).
- Models are white, then their pictures pop in: [Loading](loading.md).
- A key does two things, or nothing, as O does under Roblox's own camera: [Keys Roblox uses too](input.md#keys-roblox-uses-too).
- A player's screen gets `nil` for a part that is there: [Waiting for what isn't there yet](../tour/11-events.md#waiting-for-what-isnt-there-yet).
- An update takes from everybody what a game takes from whoever leaves a fight: [Saving at once](saving.md#saving-at-once).
- What Rivet itself can't do: [Not yet](../not-yet.md).
