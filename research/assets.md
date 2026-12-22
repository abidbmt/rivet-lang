# Asset ids in strings: every project in the collection for pain 49

Read on 2026-12-15, beside Anvil's `asset struct` (game 20, Timber) and `anvil assets`. Pain 49: "Images, sounds, animations and meshes are numbers in strings." Its DevForum topics ask for the id Roblox sanitizes ([2556354](https://devforum.roblox.com/t/2556354), [2652038](https://devforum.roblox.com/t/2652038)) and for an image's id from a decal's ([847125](https://devforum.roblox.com/t/847125)) ([pains/new-pains.md](pains/new-pains.md)). The sort of the projects no pain covered puts 4 projects under it; five more that the census lists under pains 30 and 40 answer it too and are read again (asphalt, tungsten, assetman, rebar, roact-spritesheet), with every other project a search of the collection found, and Tarmac, Roblox's tool that four of them use.

The answer first:

- **Code in the collection types 3,123 asset ids by hand, in 129 projects.** They are 2,238 distinct ids. 156 of them are typed again in another file (32 projects), and 74 files hold 5 or more, a game's list of its assets (40 projects). By the words before them, 1,091 are images, 246 sounds, 133 animations, 110 meshes and 1,543 can't be told.
- **Almost every id is the kind its line wants, so a wrong kind is not what hurts.** Roblox was asked the type of 2,289 ids on a real server. Of 1,260 typed by hand whose line says what it wants, 1,253 are that kind. The 7 others: two images Roblox no longer has, in Vesteria's game code; `rbxassetid://1234` in Jexplorer's plugin; and four ids in docs and a test, three made up and one a place's. All 1,013 ids the tools wrote are images, and all 15 of Anvil's games' ids are what their fields say. What hurts is a number with no name, typed again wherever it is used.
- **Two tools upload images as decals, so their ids don't show from a script.** Roblox says a decal upload makes a separate image, and "scripts don't" convert a decal's id to it ([usage-assets.md#L377](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/cloud/guides/usage-assets.md#L377)). tungsten uploads every image as `Decal` unless told `type = "image"`, and vitre, its one user, tells it ([asset.rs#L66-L72](https://github.com/pwnwrkz/tungsten/blob/f60861da1f3f53767bfa45eaeff2673d53210a9d/src/core/assets/asset.rs#L66-L72)). rbxcloud always does ([assets.rs#L196-L202](https://github.com/Sleitnick/rbxcloud/blob/251d8c40f6267f49217af3034eb91718a90c3c4c/src/rbx/v1/assets.rs#L196-L202)). tungsten also sends an animation as `Model`, though Roblox lists `Animation` as a type of its own. Every other uploader, and Anvil, sends `Image`.
- **Five tools upload a game's files and write a table of names.** Tarmac (Roblox's, images only), asphalt, tungsten, rebar and assetman. Code reads `Assets.images.coin` instead of a number. A misspelled name is `nil` at run time; Luau's checker catches it only in a `--!strict` file. 10 projects keep an `asphalt.toml` and 3 a `tarmac.toml`; Lydie and two copies of Roblox's Foundation packages ship Tarmac's tables; rebar and assetman have no user yet.
- **Four of the five show a file in Studio before it is uploaded, and the path leaks.** asphalt, tungsten, rebar and assetman copy the file into Studio's content folder and point code at `rbxasset://...` there. That path works on that one computer. 119 such paths are committed in 5 projects, all asphalt's: images and sounds in Welcome To Hell's game (two copies of it) and its tower kit, images in rocket's plugin and in ink's examples. Each plays or shows nothing anywhere else.
- **Icon libraries name thousands of icons, and look them up at run time.** lucide-roblox finds an icon by its name and size, `Lucide.GetAsset("server", 48)`: 0.79 µs on Roblox, 40 times a written string. rbx-iconify reads the names a game writes as strings, `"lucide:x"`, packs those icons into sheets when the game is built, and looks them up by name: 0.21 µs. A table of names costs 0.004 to 0.014 µs more than the string itself, which Anvil writes for `Bell.coin`.
- **Asking Roblox about an id is cheap.** `GetProductInfo` answers in 33 to 50 ms in the middle, 2 s at worst, 8 at a time: 327 ids in a task of 6 to 9 s. It tells a gone id and a wrong type. A server can't tell whether a sound will play: every sound preloads with `Success` there, and none reports `IsLoaded`.
- **Anvil takes three asks, and a fourth waits.** An image id written where it shows warns, as a written `SoundId` and `AnimationId` already do. `anvil test --roblox` asks Roblox about every id an asset struct names. `anvil dev` shows a `@file` in Studio before it is uploaded, and no place built to publish ever holds such a path. Animations from a file wait until a game brings one.

How it was measured. The counts come from [scripts/assets.py](scripts/assets.py), run over the collection's clones (output in `research/out/assets.tsv`; `--each` writes every id with what its line wants to `research/out/assets-each.tsv`). It reads code that is not a test, a fixture, a type file or a package folder, and skips lines that are comments. It counts ids in `rbxassetid://`, `roblox.com/asset/?id=` and `rbxthumb://type=Asset` strings, and numbers of 6 digits or more given to a field named for an asset; files an asset tool wrote are counted apart, by their header. [scripts/assets_probe.py](scripts/assets_probe.py) writes the Luau that asks `MarketplaceService:GetProductInfo` each id's type, run in 7 tasks on a server of the test place ([bench/assets-probe.out](bench/assets-probe.out)). The timings are [bench/assets.luau](bench/assets.luau), run by `ROBLOX=1 sh research/bench/run.sh assets` off Roblox and in three tasks on it ([bench/assets.out](bench/assets.out)); [bench/assets-preload.luau](bench/assets-preload.luau) asks `ContentProvider:PreloadAsync` about 13 ids ([bench/assets-preload.out](bench/assets-preload.out)). The tools that upload were read, not run: each uploads to the account its key belongs to.

## What Roblox says each id is

| Ids | Asked | The kind wanted | Not |
|---|---|---|---|
| Typed by hand, the line says image | 895 | 891 | 3 Roblox doesn't have (404), 1 made up |
| Typed by hand, sound | 166 | 165 | 1 made up (a `Model`) |
| Typed by hand, animation | 98 | 96 | 1 made up, 1 a `Place` in a doc comment |
| Typed by hand, mesh | 101 | 101 | |
| Written by Tarmac (Lydie, slither, Roblox's Foundation twice) | 771 | 771 images | |
| Written by asphalt (photobooth, react-studio-properties, rodeo) | 64 | 64 images | |
| Written by tungsten (vitre) | 3 | 3 images | tungsten's own test module holds `rbxassetid://0` |
| lucide-roblox's sheets | 175 | 175 images | |
| Anvil: `@id`s in the games, ids in `assets.lock` | 15 | 15 | |

The 7 typed by hand that are not:

- Vesteria's `rbxassetid://31886504632`, an icon for a cost, and `rbxassetid://29202694692`, compared with a button's image: Roblox answers 404 for both ([inventory.lua#L130](https://github.com/berezaa/vesteria/blob/d99de18cff82fc326fc6778571709a1ead3407d8/src/StarterGui/inventory.lua#L130), [input.lua#L229](https://github.com/berezaa/vesteria/blob/d99de18cff82fc326fc6778571709a1ead3407d8/src/StarterGui/input.lua#L229)). The second sits beside `"rbxassetid://3437374574shadow"`, an id with a word stuck to it.
- Jexplorer sets class icons to `"rbxassetid://1234"`, which Roblox doesn't have ([UniPlugin.luau#L176](https://github.com/athar-adv/Jexplorer/blob/230cba31939f7f8ac18048158cdd02445fad2e53/src/UniPlugin.luau#L176)).
- `1234567890` in cyclone's doc comment and ejt's test, `123456789` in SoundtrackController's usage notes: made up. wrello's Animations shows `rbxassetid://89327320` in a doc comment, which is a place.

Ids typed by hand fail where nothing checks them, and almost never by kind. The one DevForum complaint about kind, a decal's id where an image is wanted, shows in two tools' upload types and nowhere in the collection's code.

## What a game writes

Each row is how the same image reaches the same label. The first is by hand; Anvil's is last.

```lua
-- by hand: 156 ids are typed again in another file
coin.Image = "rbxassetid://14884183308"

-- Tarmac, asphalt, tungsten, rebar: a module the tool writes
local Assets = require(ReplicatedStorage.Assets)
coin.Image = Assets.images.skins.snake_awesome_body

-- lucide-roblox: by name and size, at run time
local icon = Lucide.GetAsset("server", 48)
coin.Image = icon.Url
coin.ImageRectSize = icon.ImageRectSize
coin.ImageRectOffset = icon.ImageRectOffset

-- rbx-iconify: the names written as strings are packed when the game is built
local icon = iconify("lucide:x", "ui")
coin.Image = sheets.ui[tostring(icon.sheet)]
coin.ImageRectOffset = icon.offset
coin.ImageRectSize = icon.size
```

```anvil
asset struct Bell {
    @file("images/coin.png")
    coin: Image
}

let sign = Decal(Texture: Bell.coin, Parent: workspace)
```

Anvil writes `sign.Texture = "rbxassetid://86471768414552"`, the id `anvil assets` kept in `assets.lock`.

## The tools that upload and name

| | Tarmac | asphalt | tungsten | rebar | assetman | Anvil |
|---|---|---|---|---|---|---|
| Uploads | images | images, sounds, videos, animations, models | images, sounds, animations, models | images, sounds, videos, animations, models; passes and products | images, sounds, meshes (FBX and glTF made into meshes) | images, sounds |
| Images go up as | `Image` | `Image` | `Decal`, unless `type = "image"` | `Image` | `Image` | `Image` |
| Code reads | a nested table of strings | nested or flat tables, of strings or `Content` | nested or flat; a sprite `{ Image, ImageRectOffset, ImageRectSize }`; a function of the screen's scale | nested by folder; a model is a function that returns a copy | the string itself, which the tool rewrites in the open place | a field of an asset struct, of its kind |
| A misspelled name | `nil`; an error in `--!strict` | same | same | same | no names | a compile error |
| In Studio before upload | no | `sync studio` | a Studio target | a Studio target | always first | warns, shows nothing |
| A file taken out | stays on Roblox | stays | stays | archived on Roblox | its lock entry marked deleted | leaves `assets.lock`, stays on Roblox |
| After the upload | retries under another name if the name is moderated | | | reads the moderation result | warns of rejected assets on later syncs; gives the game permission | |
| Without changing Roblox | `--target none` checks all are synced | `sync --dry-run` fails when any is out of date | `--dry-run` shows what it would upload | `rebar plan` | `sync --dry-run` fails when any is out of date | `anvil check` warns until uploaded |
| Users in the collection | 3 `tarmac.toml`; Lydie; Roblox's Foundation in 2 copies | 10 `asphalt.toml`, and towerkit | vitre | none | none | Anvil's games |

Each in a line:

- **Tarmac** (Roblox, `01fa334`) packs images into sheets and writes Lua tables; it can sign in with a `.ROBLOSECURITY` cookie ([README.md#L70](https://github.com/Roblox/tarmac/blob/01fa334ebc5dc5b72a17dd5182c500ffca7b2b00/README.md#L70)). No commit in the last year; asphalt calls itself a modern alternative to it, and rebar means to succeed asphalt.
- **asphalt** writes Luau or TypeScript, nested or flat, strings or `Content.fromUri`. Its Studio target writes `rbxasset://.asphalt-<project>/...` ([studio.rs#L39](https://github.com/jackTabsCode/asphalt/blob/fb5a0ae21be6b1d7a8ab6181fd4d92d001791ed5/src/sync/backend/studio.rs#L39)) into the same module the cloud target writes. Committing the module after a Studio sync ships those paths.
- **tungsten** adds sprite sheets, sheets per screen scale, audio loudness and compression. Images default to `Decal`, animations to `Model` ([asset.rs#L66-L72](https://github.com/pwnwrkz/tungsten/blob/f60861da1f3f53767bfa45eaeff2673d53210a9d/src/core/assets/asset.rs#L66-L72)); vitre sets `type = "image"` ([tungsten.toml#L14](https://github.com/sylrdev/vitre/blob/e785cb415679551d7f5874f606c2fa2164a8beb1/tungsten.toml#L14)). GPL.
- **rebar** shows a plan before it changes anything, archives an asset whose file left the project, and keeps a model's id across new versions ([README.md#L22-L27](https://github.com/savruun/rebar-rbx/blob/91efb2ce689b85e987bd0b06b08bf116fa05bc79/README.md#L22-L27)). Its Studio target leaves models and animations out until a cloud sync ([sync.rs#L812-L815](https://github.com/savruun/rebar-rbx/blob/91efb2ce689b85e987bd0b06b08bf116fa05bc79/crates/rebar-core/src/sync.rs#L812-L815)).
- **assetman** writes no names. It works through Studio's MCP server: it puts the file in Studio's content folder, then rewrites every property and script string in the open place that holds the old value ([README.md#L16-L18](https://github.com/Ransomwave/assetman/blob/9bdef1b44cfd9e322c4617ade67d47e2b710191b/README.md#L16-L18)). After an upload it gives the game permission to use the asset ([openCloud.ts#L103-L113](https://github.com/Ransomwave/assetman/blob/9bdef1b44cfd9e322c4617ade67d47e2b710191b/src/cloud/openCloud.ts#L103-L113)).

The Studio paths in the collection, all from asphalt's Studio target:

| Project | Paths | What they are |
|---|---|---|
| towerkit (Welcome To Hell's tower kit) | 39 | 26 images and 13 sounds ([init.luau#L6](https://github.com/welcomestohell/towerkit/blob/ec3b4d5daad903d03d437919884140f60c2b9651/workspace/core/assets/init.luau#L6)) |
| wthrblx's archive and welcomestohell's wth-poc, one game in two copies | 28 each | 20 sounds and 8 images ([audios.luau#L2-L3](https://github.com/wthrblx/archive/blob/58ad4779ea49e1ec738455903043183af5c7180d/src/core/shared/audios.luau#L2-L3)) |
| rocket, a Studio plugin | 19 | its images ([assets.luau#L5-L6](https://github.com/team-fireworks/rocket/blob/8775da576299775dc2447a19b95b623e955b5aba/include/assets.luau#L5-L6)); in `include/`, which assets.py skips, so counted by hand |
| ink, its examples | 5 | images ([assets.luau#L4](https://github.com/teamfireworks/ink/blob/f73477050cac1edf5f6dd3623a455877cd7c980e/examples/lib/assets.luau#L4)) |

## Names for ids someone else uploaded

| Library | What it names | How code asks | A wrong name |
|---|---|---|---|
| lucide-roblox | 1,573 Lucide icons, at 48 and 256 px, on 175 sheets | `Lucide.GetAsset("server", 48)`: id, rect size and offset | an error at run time ([init.luau#L100-L124](https://github.com/Finchasaurus/lucide-roblox/blob/cc964eaa657c2291a1323c4f3ff2bb0e897c417b/lib/init.luau#L100-L124)) |
| Lydie's icons | 497 icons, Tarmac's table | `Icons.activity` | `nil` |
| Roblox's Foundation images (in vide-foundation and FusionFoundation) | its UI images, Tarmac's tables, a set for each screen scale | a table by name | `nil` |
| rbx-iconify | any of Iconify's icons a game names | `iconify("lucide:x", "ui")`: sheet, offset, size | the build fails if Iconify has no such icon; a name built at run time is never packed |
| uiblox-rbxts | 41 icons as a TypeScript enum | `Icons.Delete` | a type error |
| RadialSpriteSheetGenerator's RadialImage | a radial progress sheet the web app draws | a JSON config whose ids are typed in by hand after upload | |
| roact-spritesheet, SpriteClip | one sheet, framed | the sheet's id, by hand | |

rbx-iconify finds the names by a pattern over the game's strings ([index.js#L124](https://github.com/revvy02/rbx-iconify/blob/480caaaa1defc1a8d380c7345e6466337b0dbff2/index.js#L124)), so the sheets hold only the icons a game uses; another tool (asphalt, in its README) uploads the sheets.

## Uploading one file, and asking about an id

- **From Studio or Blender.** photobooth uploads the pictures it takes with `AssetService:CreateAssetAsync(..., Enum.AssetType.Image, ...)`. AnimationPublisher and Roblox-BlenderBridge keep each upload's id beside its source (an `AnimationId` attribute on the KeyframeSequence; a property in Blender), so a new version replaces the old; their repositories hold only a README and a license, so their code is not read.
- **Open Cloud clients.** rbxcloud, bedrock, Tripwire, Roblox Studio MCP, rodeo's import skill and SilkDiff's `upload_icons.py` upload a file and hand back its id; none writes a name for it in code. rbxcloud sends images as `Decal`. SilkDiff's script says why it sends `Image`: "Uploading a Decal returns the Decal/Creator Store asset ID instead, which cannot be used as the button image" ([upload_icons.py#L83-L86](https://github.com/Jianbe-03/SilkDiff/blob/dedfe52184916f4f7b92d8905750ad7eab6e7b7e/SilkDiffDev/upload_icons.py#L83-L86)).
- **Asking Roblox an id's type, by hand.** minershaven's radio refuses a player's id that isn't audio, `if Asset.AssetTypeId ~= 3` ([RadioControl.server.lua#L44](https://github.com/berezaa/minershaven/blob/d5c8b41ca8ed9f1bd91176ec397e8dff9a259130/src/ServerScriptService/RadioControl.server.lua#L44)); rocket's insert extension reads the type of an id a user gives. Super-Nostalgia-Zone does the DevForum's decal job by hand: it asks the type, and for a decal loads the asset and takes its `Texture`, the image ([AssetUtil.lua#L57-L76](https://github.com/MaximumADHD/Super-Nostalgia-Zone/blob/bd97c5742d20bd6194b1fa38bc559056c6bbd14c/Shared/AssetUtil.lua#L57-L76)). No project checks its own ids.

## How long each takes

Each version in its middle of 9 rounds; on Roblox, the middle of three tasks ([bench/assets.out](bench/assets.out)). "By name" is a call that returns one named image's id, 100,000 times; the call alone is most of the first row.

| By name | Off Roblox, interpreted | On Roblox |
|---|---|---|
| By hand, and Anvil's `Image` field | 0.023 µs | 0.020 µs |
| Tarmac, flat (Lydie's icons) | 0.031 µs | 0.024 µs |
| tungsten, flat (vitre) | 0.028 µs | 0.024 µs |
| asphalt, nested (photobooth) | 0.044 µs | 0.033 µs |
| Tarmac, nested (slither) | 0.043 µs | 0.033 µs |
| rbx-iconify, its module | 0.44 µs | 0.21 µs |
| lucide-roblox, `GetAsset` | 1.62 µs | 0.79 µs |

| On a label, two images by turns, on Roblox | Each |
|---|---|
| `ImageContent`, a `Content` made once | 0.236 µs |
| By hand, `Image` as a string | 0.343 µs |
| `ImageContent`, a `Content` made each time | 0.390 µs |
| rbx-iconify, with its sprite's offset and size | 0.659 µs |
| lucide-roblox, with its sprite's offset and size | 1.461 µs |

| Asking Roblox | Each | |
|---|---|---|
| `GetProductInfo(id, Enum.InfoType.Asset)`, 8 at a time | 33 to 50 ms in the middle, 2.0 s at worst | 327 ids in a task of 6 to 9 s |
| `PreloadAsync` of a Sound, Animation or Decal | 76 to 300 ms | every sound and animation `Success`, the gone image `Failure`; a sound is never `IsLoaded` on a server |

A table of names costs a game nothing it would notice: 0.01 µs a read. Looking an icon up by name at run time costs 0.2 to 0.8 µs, and 1.5 µs with its sprite on a label. A `Content` made once goes on a label a third faster than a string.

## What Anvil takes

**1. An image's id written where it shows warns, as sounds and animations do.** Images are 1,091 of the 1,580 ids whose kind the collection's lines tell; Anvil warns only for the 379 sounds and animations. The same warning, for the image properties an `Image` field fills (`Image`, `Texture`, `TextureID`, `TextureId` and the other images that take an id):

```anvil
let coin = ImageLabel(Image: "rbxassetid://86471768414552", Parent: hud)
```

```text
warning: an image's id written where it shows
help: name it once in an `asset struct`, `@id(...) name: Image`, and show it by name
```

```anvil
asset struct Look {
    @id(86471768414552)
    coin: Image
}

let coin = ImageLabel(Image: Look.coin, Parent: hud)
```

**2. `anvil test --roblox` asks Roblox about every id an asset struct names.** It already runs a task there. Each `@id` and each id in `assets.lock` goes to `GetProductInfo`, 8 at a time: a game's 15 ids take two rounds of about 50 ms, 2 s at worst. A gone id, or one whose type is not its field's kind, fails the run:

```text
error: `Look.coin` is asset 29202694692, which Roblox doesn't have
error: `Axe.swish` is asset 522635514, an Animation, but `swish` is a Sound
```

Wrong kinds are rare in the collection, and gone ids are the ones found. The check costs one task Anvil runs anyway.

**3. `anvil dev` shows a `@file` in Studio before it is uploaded, and only there.** asphalt, tungsten, rebar and assetman show a file in Studio by copying it into Studio's content folder. Anvil shows nothing until `anvil assets` runs:

```text
warning: `images/coin.png` isn't on Roblox yet, so `coin` shows nothing
```

After, `anvil dev` and `anvil play` copy each file not in `assets.lock` to Studio's content folder, and their build writes `rbxasset://anvil/<game>/images/coin.png` for it. The warning stays. `anvil place`, `anvil publish` and `--roblox` never write such a path, so the 119 paths the collection committed can't happen: the names live in the game's code, the ids in `assets.lock`, and a build, which git ignores (`build/`), is the only place a path is written.

**4. Waits: animations from a file.** asphalt and rebar upload an `.rbxm` KeyframeSequence as an `Animation`. Anvil's `@file` takes sounds and images. `@file("anims/chop.rbxm")` on an `Animation` field waits until a game brings its own animation; Anvil's games use Roblox's and the catalog's.

## What stays

- **No mesh field.** 110 mesh ids are typed by hand. A script can't set `MeshPart.MeshId` (its write security is `NotAccessibleSecurity` in the 0.751 API); it can set `SpecialMesh.MeshId` or call `AssetService:CreateMeshPartAsync`. Open Cloud takes a mesh only as it came from Roblox's asset delivery ([usage-assets.md#L123](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/cloud/guides/usage-assets.md#L123)), so `@file` can't carry one. Stays until a game sets a mesh by id.
- **No sprite sheets.** Tarmac, tungsten, rbx-iconify and lucide-roblox pack many icons into one image and give each its rect. Anvil's `Image` is one id. Stays until a game shows many icons.
- **`Image` stays a string.** A `Content` made once is 0.11 µs faster a set; 10,000 sets save 1 ms. Not worth a change of form.
- **No permission step.** assetman gives the game permission after each upload. Roblox makes images, decals and meshes Open Use unless the creator turns Asset Privacy on ([privacy.md#L44](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/projects/assets/privacy.md#L44)), and a restricted asset used in a script needs the game's permission ([privacy.md#L153](https://github.com/Roblox/creator-docs/blob/922ac3d7c12ab39fddc98867221b3c7ee9c71b8b/content/en-us/projects/assets/privacy.md#L153)). Anvil uploads under the place's own creator; the image it uploaded preloads on a server of the test place. Revisit if a game's upload doesn't show.
- **A removed file's asset stays on Roblox**, as in asphalt and tungsten; rebar archives it. Harmless.

## Read, not counted as answers

- charmed-icons is a VS Code icon theme; charmed-components is Flamework components. Neither names Roblox assets.
- rbxasset-cli downloads avatar items; rojo-tools lists and rolls back place versions through the assets API.
- Type files and API dumps (luau-lsp, Alloy, larvae, Loom, rbx-tsx, roblox-ts's types, Roswaal's member list) name `CreateAssetAsync` without calling it.
- Nevermore's LipsumIconUtils picks random icons for placeholder text.

## Reliability

Read from each repository's history on 2026-12-15 by [scripts/reliability.py](scripts/reliability.py): the tools with `--any-language` (Tests counts tests), the Luau libraries without (Tests counts lines). Tarmac is not a clone of the collection, so its row was counted the same way by hand from its repository. Open Cloud clients' rows are in [studio-and-live.md](studio-and-live.md#reliability).

| Tool | Language | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests |
|---|---|---|---|---|---|---|---|---|---|
| [Tarmac](https://github.com/Roblox/tarmac) | Rust | 3,613 | 15 | MIT | 2025-07-23 | 0 | 9 | 6 of 119 | yes |
| [asphalt](https://github.com/jackTabsCode/asphalt) | Rust | 1,908 | 17 | MIT | 2026-07-13 | 34 | 18 | 2 of 363 | yes |
| [tungsten](https://github.com/pwnwrkz/tungsten) | Rust | 8,706 | 119 | GPL | 2026-10-25 | 204 | 5 | 2 of 187 | yes |
| [rebar](https://github.com/savruun/rebar-rbx) | Rust | 5,337 | 64 | MIT | 2026-12-07 | 14 | 1 | 0 of 14 | yes |
| [assetman](https://github.com/Ransomwave/assetman) | TypeScript | 1,870 | 31 | MIT | 2026-12-14 | 18 | 1 | 2 of 13 | none |
| [rbx-iconify](https://github.com/revvy02/rbx-iconify) | JavaScript | 361 | 1 | MIT | 2026-07-14 | 9 | 1 | 0 of 9 | yes |

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | npm a month |
|---|---|---|---|---|---|---|---|---|---|
| [lucide-roblox](https://github.com/Finchasaurus/lucide-roblox) | 1,763 | 0 | MIT | 2025-07-19 | 0 | 2 | 3 of 56 | none | 64 |
| [Lydie](https://github.com/7kayoh/Lydie) | 2,564 | 250 | MIT | 2026-08-13 | 1 | 2 | 1 of 24 | none | |
| [RadialImage](https://github.com/evaera/RadialSpriteSheetGenerator/tree/3fd0c03097a00616114a7d11bf82e9976e4ca0b4/roblox) (`roblox`) | 83 | 0 | MIT | 2020-04-23 | 0 | 2 | 1 of 7 | none | 57 |
| [roact-spritesheet](https://github.com/jackTabsCode/roact-spritesheet) | 42 | 0 | MIT | 2023-04-18 | 0 | 1 | 2 of 4 | none | 55 |
| [SpriteClip](https://github.com/Firere/SpriteClip) | 173 | 0 | GPL | 2024-08-28 | 0 | 1 | 7 of 13 | none | 30 |

tungsten has the most tests and upkeep; asphalt the most users and authors; rebar is newest and one person's. Tarmac and the sprite libraries are no longer kept up.

## So

- **The pain is names, not kinds.** Ids typed by hand are the right kind 1,253 times in 1,260. They go wrong by being gone or made up, and by having no name, so the same number is typed in two files 156 times.
- **The tools that name ids split on Studio.** Four of five show a file before uploading by writing a path that works on one computer into the module the game ships, and 5 projects committed it. Anvil keeps names in the game's code and ids in `assets.lock`, so it can show the file in Studio and still never ship the path.
- **Two uploaders make decal ids where images are wanted,** the DevForum's complaint; Anvil uploads images as `Image` already.
- **Anvil's asset struct is the cheapest name:** a compile error for a wrong name, the bare string at run time. Its gaps are the warning for written image ids, a check that each id still exists, Studio before upload, and later animation files, meshes and sprites.
