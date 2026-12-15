2026-12-15  Miner's Haven's 82 mines are one table of `Mine` values and one engine, not 82 scripts
  before:  -- ReplicatedStorage/Items/Basic Iron Mine/Model/DropperScript.server.lua, one of 82
           wait(math.random(1,1000)/500)
           repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")
           local lib = require(game.ReplicatedStorage.OreLibrary)

           while true do
               wait(2) -- How long in between drops
               if script.Parent.Parent.Parent.Producing.Value then
                   local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)
                   cash.Value = 2 -- How much the drops are worth
                   part.TopSurface = "Smooth"
                   part.BottomSurface = "Smooth"
                   part.CFrame = script.Parent.Drop.CFrame - Vector3.new(0,1,0)
                   part.Size=Vector3.new(1,1,1) -- Size of the drops
                   script.Parent.Drop.Thump:Play()
               end
           end
  after:   -- mines.rivet
           "Basic Iron Mine": Mine(
               worth: .Fixed(2),
               below: 1,
           ),

           "Twitchite Mine": Mine(
               worth: .Between(50000, 3_000_000, times: 200),
               when: .Every(0.7),
               material: .Sand,
               color: brick("Magenta"),
               below: 1,
               owned: true,
               then: by_twitch,
           ),

           -- main.rivet
           on tycoon.ChildAdded |child| {
               let item = child as? Item ?? return
               start_mine(item)
           }
  why:     plan step 22 and the sheet's code size: the 82 scripts are 2,737 lines, 65 shapes of the
           same loop copied and edited, each finding its parts through `script.Parent.Parent.Parent`.
           The table says only what differs, with the defaults in `struct Mine`; a mine that does
           something of its own names a hook (`then: by_twitch`) or a starter in odd_mines.rivet
           (Hades' Fang, the Symmetrium, the SpookDemon's ghosts). The scripts are gone from the
           world and a placed machine starts from its base's `ChildAdded`, so nothing runs in a
           machine on a shelf. 1,762 lines in four files, money.rivet and world.rivet besides.
           Two of the original's slips are not copied: Clovium stopped at its first ore on a base
           with no owner, half made; an `owned: true` mine starts only when the base has an owner,
           as the five that checked do, instead of running into nil.
           Checked on a real server (Roblox 0.751, 2026-12-15): the originals, each wrapped as a
           module, and Rivet's ran side by side on two bases for 14 s; the 70 mines that drop on
           their own made the same ore (worth, material, colour, size, transparency, reflectance,
           marks, tags, offset from the drop) at the same rate. The 12 that drop when clicked or
           called need a player's remote and were read line by line.
  undo:    easy: mines.rivet, odd_mines.rivet, mine.rivet; the scripts are in the original's
           repository at d5c8b41
