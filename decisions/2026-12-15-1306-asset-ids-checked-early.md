2026-12-15  Asset ids caught early: a written image id warns, `--roblox` asks Roblox about each id, `anvil dev` shows files not uploaded
  before:  let coin = ImageLabel(Image: "rbxassetid://86471768414552", Parent: hud)   -- no warning

           $ anvil test tests/roblox/ids --roblox
           ok    each image is named once, by its id, and each sound played by name, on Roblox
           1 test: 1 passed, 0 failed, 1 on Roblox 0.751.0.7511587

           -- anvil dev, images/coin.png not uploaded: `Bell.coin` is "", Studio shows nothing
  after:   let coin = ImageLabel(Image: "rbxassetid://86471768414552", Parent: hud)
           -- warning: an image's id written where it shows
           -- help: name it once in an `asset struct`, `@id(...) name: Image`, and show it by name

           asset struct Look {
               @id(86471768414552)
               coin: Image
           }

           let coin = ImageLabel(Image: Look.coin, Parent: hud)

           $ anvil test tests/roblox/ids --roblox
           ok    each image is named once, by its id, and each sound played by name, on Roblox
           FAIL  4 asset ids, each one Roblox has, of its field's kind, on Roblox
                 `Look.coin` is asset 29202694692, which Roblox doesn't have
                 `Axe.swish` is asset 522635514, an Animation, but `swish` is a Sound
           2 tests: 1 passed, 1 failed, 2 on Roblox 0.751.0.7511587

           -- anvil dev: in Studio before it is uploaded: rbxasset://anvil/bell/images/coin.png
  why:     research/assets.md asks 1 to 3 (pain 49). Images are 1,091 of the 1,580 ids in the collection whose kind
           the line tells, and Anvil warned only for sounds and animations; the image warning fires on a written
           `rbxassetid://`, `rbxasset://` or `roblox.com/asset` string given to one of the 30 properties Roblox types
           `ContentId` that show an image, so `Look.coin` and a thumbnail the code makes stay quiet. Ids go wrong by
           being gone (Vesteria's two 404s) far more than by kind, and only a server can tell: the first test's task
           asks `GetProductInfo` 8 at a time, so the check costs no task of its own (a game with no test on Roblox
           gets one task for it); a decal's id on an `Image` field fails too, the DevForum's complaint. Timber's 13
           ids pass on Roblox 0.751. Studio shows a file before upload from its content folder, as asphalt, tungsten,
           rebar and assetman do, but the path is written only into `anvil dev`'s build, never a module the game
           keeps, so none of the 119 paths the collection committed can happen in Anvil.
  undo:    easy: lints/older.rs `IMAGES` and `image_id`; tests.rs `asset_ids`, `assets_head`, `asset_outcome`;
           project.rs `build_for`, studio.rs `content` and `copy_in`
