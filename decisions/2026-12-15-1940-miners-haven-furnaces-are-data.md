2026-12-15  Miner's Haven's 92 furnaces are one table of `Furnace` values and one engine, not 92 scripts
  before:  -- ReplicatedStorage/Items/Basic Research Center/Model/MoneyScript.server.lua, one of 92
           local count = 0
           script.Parent.Lava.Touched:connect(function(hit)
               if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and ... then
                   pcall(function()
                       count = count + 1
                       if count >= 50 then
                           count = 0
                           -- 4 research points to the owner, and "+4RP" over the lava
                       end
                       -- a Tag; the material and three colours, 0.08 s apart
                       -- the worth, floored, into the owner's cash, and "+$..." over the lava
                   end)
                   hit:Destroy()
               end
           end)
  after:   -- furnaces.rivet
           "Basic Research Center": Furnace(
               points: 4,
               every: 50,
               material: .Plastic,
               burn: ["Medium stone grey", "Mid gray", "White"],
               shows_given: true,
           ),

           "Pot of Gold": Furnace(
               points: 0,
               burn: ["Bronze", "Bright orange", "Deep orange"],
               shown: Color3(1, 208 / 255, 67 / 255),
               shows_given: true,
               size: 2,
               sound: 198717452,
               worth: pot_of_gold,
           ),

           -- odd_furnaces.rivet
           pub fn pot_of_gold(ore: Ore, _: Item) -> number? {
               if ore.Cash.Value <= -10000 {
                   return nil
               }

               let shine = ore.Reflectance

               let times = if shine <= 0 {
                   5000
               } else if shine <= 0.1 {
                   1000
               } else if shine <= 0.25 {
                   500
               } else if shine <= 1 {
                   200
               } else {
                   100
               }

               ore.Cash.Value * times
           }
  why:     plan step 22 and the sheet's code size, as the mines and upgraders: 92 scripts, most a
           copy of one handler with a multiplier, a floor, research points, a burn of colours and
           a popup changed. A plain furnace is now a table entry; the rest name hooks in
           odd_furnaces.rivet for what differs: `takes` (what it accepts), `worth` (the cash an
           ore gives), `sells` (cash, text and colour together), `counts` (how many ores it is),
           `reached` (research points when the count comes round) and `start` (what runs while
           placed: Sakura's blooms, Aurora's charges, the Dreamcatcher's beams). `keeps` says
           what it leaves alone (Equinox keeps every ore, the Flying Dutchman those it doesn't
           sell). Blood Magic, Santa's Chimney and the two Eternals melt their own way. The 11
           other scripts went too: the 5 industrial mines are `Mine` entries (`When.Fueled`),
           the teleporters and the Ore Replicator are movers.rivet. 5,705 lines of Luau became
           3,312 in four files, laid out one idea a line.
           Fixed slips: Haunted Carnival showed another amount than it gave; Sweet Tooth's and
           the Justices' RP text; Thingamajig, Fracture, Pirate's Treasure and Eternal Fracture
           gave NaN for an ore worth less than nothing; Sunken Past and Dreamer's Fright showed a
           second draw of chance, not the one given; Sakura's regrowth read `Multi` and never
           regrew; Hungry Spirit's branch for 2 and up was never reached; Aurora showed x750 and
           gave x1700; Precursor compared `HasTag` with nil and never went back to x70; the
           Flying Dutchman gave x32 for 0 to 5 rebirths; Great Parasite's smoke was always speed
           5; Easter Shrine paid the running total, not the egg's reward; Dark Illuminator's x1.5
           for the Educated was never used; Solar Flare's night popup left out the power; Book of
           Knowledge wrote its clamp back into its multiplier; Shortcake's teleporter set its
           lava's colour twice; Equinox's `table.remove` in a loop skipped entries. The research
           points went to PointsService, which Roblox 0.751 no longer has: they go to the
           player's `Points`.
           Checked on a real server (Roblox 0.751, 2026-12-15): each original, wrapped as a
           module, and Rivet's took the same ores, in eight batches; the cash given, the text and
           colour shown, the ore's look and life, and the furnace's parts matched, but for the
           draws of chance, ores sold before the original had connected, and an owner, which a
           server with no players cannot give. The industrial mines made the same ores; the
           teleporters' colours and the Replicator's copies matched.
  undo:    easy: furnace.rivet, furnaces.rivet, odd_furnaces.rivet, movers.rivet; the scripts are
           in the original's repository at d5c8b41
