2026-12-15  `rivet convert` reads a place file; its world is kept beside the Luau, binary past 2 MB
  before:  $ rivet convert minershaven.rbxl miners-haven
           -- not a Rojo project: Miner's Haven's src/, made by rbxlx-to-rojo, holds 143 of its
           -- 710 scripts; the 478 in its machines, and the machines, are only in the place
  after:   $ rivet convert minershaven.rbxl miners-haven
           kept place/ReplicatedStorage/MoneyLib.luau as Luau: required by ReplicatedStorage/Items/Advanced Furnace/Model/MoneyScript, which stays Luau
           kept place/ReplicatedStorage/Items.rbxm, 7686 KB of the place
           ...

           miners-haven/
               main.rivet
               place/ReplicatedStorage/MoneyLib.luau
               place/ReplicatedStorage/Items.rbxm        -- 576 machines, their 478 scripts beside them
               place/ReplicatedStorage/Items/Basic Upgrader/Model/UpgraderShip.server.luau
               place/Workspace/Market.rbxmx
  why:     pain 37 and plan step 22: a large game is ported whole, and the old games that are worth
           porting were never kept as Rojo projects. A script comes out of the place when its path
           names it alone at every level; one whose path names another too, or a Script turned off
           outside storage, stays in the world as Luau, and the command says so. A script that holds
           parts of the world becomes a Folder of them. Each other child of a service is a kept file;
           past 2 MB as XML it is `.rbxm` (Miner's Haven's world is 149 MB as XML, 10 MB binary). A
           module that kept Luau requires stays Luau, since the Rivet that would replace it is not a
           ModuleScript there. `rivet place` now puts kept files in before the game's Luau, and a
           script takes the children of the instance of its name, so a script that holds parts of the
           world gets them back. A class whose property mixes String and SharedString across files
           (Camera.Tags, 2019 against today's template) is written as one type. No change to how
           Rivet looks.
           Checked: `tests/convert/tycoon.rbxlx` builds back into its own tree; Miner's Haven's built
           place holds the original's 710 scripts but the 35 left out on purpose; a real server
           (Luau execution task, 2026-12-15) read its built ReplicatedStorage, 576 items and 477
           scripts, and its MoneyLib names 1e40 `$10.0DD` as Luau 0.750 does here.
  undo:    easy: convert/place.rs, the `found` loop in convert/mod.rs, project.rs `kept_file`
