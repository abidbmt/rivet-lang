2026-12-15  Sounds and images from the game's files: `@file`, uploaded by `anvil assets`, ids kept in assets.lock
  before:  -- upload chime.wav on Creator Hub, wait, copy the number it gives
           asset struct Bell {
               @id(75946704103621, volume: 0.8)
               chime: Sound
           }

           local sign = Instance.new("Decal")
           sign.Texture = "rbxassetid://86471768414552"   -- the image, copied by hand
  after:   asset struct Bell {
               @file("sounds/chime.wav", volume: 0.8)
               chime: Sound

               @file("images/coin.png")
               coin: Image
           }

           let sign = Decal(Texture: Bell.coin, Parent: workspace)
           Bell.of(sign).chime.Play()

           $ anvil assets tests/roblox/assets 126266032320624
           uploaded sounds/chime.wav: 75946704103621
           uploaded images/coin.png: 86471768414552
  why:     plan step 19, item P28. The file is the asset's name in the code, as asphalt and tungsten have it, so
           nobody copies a number; the id is kept in a lock file beside anvil.toml, keyed by the file's BLAKE3 hash, as
           asphalt.lock.toml is, so a file goes up once and again only when its bytes change, and git holds every id.
           An `Image` is the id itself, a string, since Roblox's image properties take a content id and no Instance.
           Uploads go through Open Cloud's Assets API as the owner of the place's game, so the game plays them;
           `anvil publish` uploads first, and `anvil check` warns about a file not up yet, which plays nothing.
           Not meshes: Open Cloud makes an .fbx into a Model package with fixed import settings, and asphalt's own
           docs advise against it; Studio's 3D Importer, then Keep into `place/`, keeps what was imported. Not
           animations: they are made in Studio and keep `@id`. Checked on real Roblox (`python3 tests/roblox/run.py
           assets`, 11 checks): Roblox loads both, and the sound, 0.6 s, plays by name, once Roblox had reviewed it
           (a few minutes after the upload: "Asset has not been reviewed" before).
  undo:    easy: assets.rs, check.rs `asset_file`, lints.rs `not_uploaded`, cloud.rs `Part::Typed`
