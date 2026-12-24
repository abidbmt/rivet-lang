2026-12-15  Miner's Haven's 150 upgraders are one table of `Upgrader` values and one engine, not 150 scripts
  before:  -- ReplicatedStorage/Items/Quantum Clockwork/Model/UpgraderShip.server.lua, one of 150
           script.Parent.Upgrade.Touched:connect(function(hit)
               if hit:FindFirstChild("Cash") then
                   if hit:FindFirstChild("OverClocked") == nil then
                       local tag=Instance.new("BoolValue",hit)
                       tag.Name="OverClocked"
                       hit.Cash.Value = math.ceil(hit.Cash.Value * 4.5)
                       hit.Reflectance = hit.Reflectance + 0.06
                   else
                       script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
                       script.Parent.Upgrade.Error:Play()
                       wait(0.1)
                       script.Parent.Upgrade.BrickColor = BrickColor.new("New Yeller")
                   end
               end
           end)
           script.Parent.Upgrade2.Touched:connect(function(hit)
               -- the same again, with Clockwork, x5.5, rounded down
           end)
  after:   -- upgraders.rivet
           "Quantum Clockwork": Upgrader(
               takes: .Once("OverClocked"),
               times: 4.5,
               round: .Up,
               shine: 0.06,
               back: brick("New Yeller"),
           ),

           "Way-Up-High Upgrader": Upgrader(
               tiers: [
                   Tier(upto: 4000000, times: 1.8, shine: 0.07),
                   Tier(upto: 10000000, times: 1.4, shine: 0.05),
                   Tier(upto: 500000000, times: 1.2, shine: 0.03),
                   Tier(upto: 1000000000, times: 1.05, shine: 0.01),
               ],
               back: brick("Institutional white"),
           ),

           "Morning Star": Upgrader(
               back: brick("Deep orange"),
               does: morning_star,
               start: start_stamp,
           ),

           -- the second part of an item with two
           let also: [string: Upgrader] = [
               "Quantum Clockwork": Upgrader(
                   takes: .Once("Clockwork"),
                   times: 5.5,
                   shine: 0.06,
                   back: brick("New Yeller"),
                   face: "Upgrade",
                   part: "Upgrade2",
               ),
           ]
  why:     plan step 22 and the sheet's code size, as the mines: 150 scripts of 3,995 lines, most a
           copy of one handler with a tag, a multiplier, a rounding, a shine and a colour changed.
           61 are now a table entry and nothing else; `takes`, `tiers` and `round` cover the shapes
           that recur, and the rest name a hook in odd_upgraders.rivet (`does`, `then`) and, for
           those that run while placed (a scanner's sweep, a rainbow, a clicker's charge), a
           `start`. Shared shapes became one function each: the blasters' explosion, the stars,
           the seven Schrodingers (a `Gamble` each), the tiers, the clickers. 3,966 lines in three
           files, laid out one idea a line where the originals crammed several. A placed machine
           starts from its base's `ChildAdded`, so nothing runs on a shelf.
           Fixed slips: Caramel Birthday Cake turned back to Color3.new(170, 85, 0), past white,
           where it meant caramel; Great Pumpkin, Scorching Heat (`hit.Relfectance`) and the
           Transylvanian Refiner (`PhysicalProperties.new(0, 1)`) stopped with an error halfway,
           and Rivet does what they did up to it, or, where the error only lost a shine, what they
           meant; the Ore Tixicator's tix held a copied `Cash` beside their own and were worth the
           first ore taken, not a sixth of the ten.
           Checked on a real server (Roblox 0.751, 2026-12-15): each original, wrapped as a module,
           and Rivet's took the same seven ores five times a frame apart, on each part it has; the
           ore's worth, shine, look, marks and life, and the part's colour, matched, but for the
           draws of chance (the blasters, the Schrodingers, the stars' and bolts' losses) and the
           Rainbow Upgrader's colour of the moment.
  undo:    easy: upgrader.rivet, upgraders.rivet, odd_upgraders.rivet; the scripts are in the
           original's repository at d5c8b41
