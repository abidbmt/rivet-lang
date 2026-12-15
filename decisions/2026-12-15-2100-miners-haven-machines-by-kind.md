2026-12-15  Miner's Haven's other 124 machine scripts are tables by kind and one function a machine, not scripts
  before:  -- ReplicatedStorage/Items/Haste Infuser/Model/Infuse.server.lua, one of 15 like it
           local Debounce = true
           script.Parent.Pad.Touched:connect(function(hit)
               if Debounce then
                   local Human = hit.Parent:FindFirstChild("Humanoid")
                   if Human and hit.Parent:FindFirstChild("Infusion") == nil then
                       Debounce = false
                       local tag = Instance.new("StringValue",hit.Parent)
                       tag.Name = "Infusion"
                       tag.Value = "Speed +12"
                       Human.WalkSpeed = Human.WalkSpeed + 12
                       -- the pad's sound and puff, then a second's rest
                   end
               end
           end)
  after:   -- gear.rivet
           "Haste Infuser": Infusion(tag: "Speed +12", speed: 12),

           "Giant Infuser": Infusion(tag: "BigBoye", speed: 5, jump: 25, scale: 2.5),

           -- lights.rivet
           "Evil Flood Light": .One("Persimmon", "Black", .Everything),

           -- gadgets.rivet
           "Ore Nebula" => start_pulser(item, .Nebula)
  why:     plan step 22 and the sheet's code size, as the mines, upgraders and furnaces: the
           infusers, particle pads, tool stands and security gates (gear.rivet), the 22 lamps
           (lights.rivet), and the belts, gates, pulsers, base paints, refineries, zombies and
           show pieces (gadgets.rivet) were 124 scripts of 3,721 lines, most a copy with a name or
           a number changed. A kind that recurs is a table of what differs; a machine of its own
           is one function. 2,031 lines in three files. The two mines with a model of drop points
           (Arachnid Mine, Nightmare) join the odd mines, and the Electronic Furnace the furnaces.
           A machine can have several kinds at once (a scanner's belt is a script beside its
           upgrader), so each kind starts on its own as the machine is placed.
           Roblox's deprecated calls are written as Roblox's current ones: `AwardBadgeAsync`,
           `IsFriendsWithAsync`, `AssemblyLinearVelocity`, `PivotTo`.
           Fixed slips: Arcane Lightning connected its charge's `Changed` after an endless loop,
           so its belt caught up only every 10 seconds; Rivet's follows the charge at once. The
           Iron Turret Wall's seat called its turret's `ResetIcon`, a BindableFunction the client
           answers, from the server, where nothing answers; Rivet takes the turret back. A particle
           pad touched by a character with no root part stopped with an error and never worked
           again; Rivet's skips that touch.
           Kept as they were: the Party Boombox's model has no `Music`, so the original stopped
           before any song and only bounced; Rivet's bounces. The Resetting Infuser never rested.
           The Iron Turret Wall's turret is a HopperBin, which Roblox deprecated and Rivet's types
           leave out (compiler/roblox/api.txt), so its client script stays Luau.
           Checked on a real server (Roblox 0.751, 2026-12-15): each original, wrapped as a
           module, and Rivet's were placed side by side, night fell and ended, and a base's paint,
           a gate's timer, a furnace's power and a belt's charge were changed; 468 looks of the
           machines' parts, lights, screens and ore compared the same but for chance (the
           boombox's colours), timing (the hue screens, the statue's turn, the light's fade) and
           Arcane Lightning's fix. Those a player must touch or click were read against the
           originals line by line.
  undo:    easy: gear.rivet, lights.rivet, gadgets.rivet; the scripts are in the original's
           repository at d5c8b41
