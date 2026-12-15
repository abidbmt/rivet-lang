# Zombie Strike

A large game (plan.md, step 22: survival and co-op): Kampfkarren and Megahammer's co-op zombie shooter, [Kampfkarren/zombie-strike](https://github.com/Kampfkarren/zombie-strike) at `9a3497e`, MPL-2.0, ported whole into Rivet. The original is 45,582 lines of Lua and 8,245 of TypeScript in two places: the hub (lobbies, inventory, shops, trading) and the mission (rooms of zombies, bosses, loot). What its makers struggled with, and the feature list, are in [research/large-games/zombie-strike.md](../../research/large-games/zombie-strike.md).

The port is under way. Files ported so far, each from the original's:

| Rivet | From the original | Checked against the original |
|---|---|---|
| [items.rivet](items.rivet) | `Core/Loot`, `Core/GunScaling`, `Core/ArmorScaling`, `Core/LootStyles`, `Core/LinearThenLogarithmic`, `Core/AttachmentsConstants`, `Core/QualityDictionary` | every gun type's numbers at five levels and five rarities, armor's health ([numbers.rivet](numbers.rivet)) |
| [campaigns.rivet](campaigns.rivet) | `Core/Campaigns` | written from the original's own tables by `original/campaigns.luau` |
| [profile.rivet](profile.rivet), [dungeon.rivet](dungeon.rivet) | `Core/Data`, `Core/XP`, `Core/InventorySpace`, `DungeonState` | the XP curve and a level's health |
| [mission/rooms.rivet](mission/rooms.rivet), [mission/here.rivet](mission/here.rivet) | `Gamemodes/Standard` (the dungeon it builds) | each room's back meets the front of the one before; an enemy room spawns half its spots on the tutorial |
| [mission/run.rivet](mission/run.rivet) | `RoomHandler`, `Gamemodes/Standard` | the wait for players, the countdown, each gate, the boss's timer |
| [mission/zombies.rivet](mission/zombies.rivet), [mission/kinds.rivet](mission/kinds.rivet) | `Zombies/Zombie`, `Common`, `Fast`, `Strong`, `Bomber` | wandering, aggro, attacks, a zombie's health for more players |
| [mission/specials.rivet](mission/specials.rivet) | each campaign's special zombies: `Shielder`, `Splitter`, `SplitterBaby`, `Gravity`, `Taser`, `Flamecaster`, `Meteor`, `Blizzard`, `MegaSnowball`, `Lasso`, `Sniper`, `DarkMagic`, `Enchanter`, with their client scripts | each one's attack or effect |
| [mission/guns.rivet](mission/guns.rivet) | the Ruddev gun server and client, `Core/DamageCalculations` | a shot's damage near, far and to the head; a shot hurts a zombie and costs a bullet |
| [mission/boss.rivet](mission/boss.rivet) | `Bosses/Boss`, `Boss1` (the Giga Zombie) | its boulders, slams and summons, from the original's tables |
| [mission/waves.rivet](mission/waves.rivet) | `Gamemodes/WaveDefense` (the wave room of a mission) | |
| [mission/powerups.rivet](mission/powerups.rivet), [mission/lives.rivet](mission/lives.rivet) | `Libraries/Buffs`, `TankBuff`, `RespawnHandler` | |
| [perks.rivet](perks.rivet), [mission/perked.rivet](mission/perked.rivet) | `Core/Perks` (`Basic`, `DamageMods`, `Defeat`, `FireRateMods`, `Shooting`, the list in `index`, `Legendary/`) | each rarity's count of perks, none twice, legendary ones only on a legendary; each perk's number between its ends and grown by upgrades; Gunpowder's damage; the legendary perks' numbers; Vampire, Finisher, Tank, Hustle, Croupled, Show of Skill, Overkilled, Veteran, Stoic, Zombie-go-Boom, Resplosion, Incendiary Rounds and Medic |
| [mission/rewards.rivet](mission/rewards.rivet) | `Libraries/GenerateLoot`, `GenerateTreasureLoot`, `ExperienceUtil` | a legendary's chance with its pity timer; the rarities' chances; the first mission's epic rifle and gold |
| [mission/camera.rivet](mission/camera.rivet), [mission/screen.rivet](mission/screen.rivet) | the over-the-shoulder camera, the HUD, nametags, the death and results screens | |

The mission plays the Retro City's tutorial whole: rooms of zombies, the treasure room, the boss. A new gun rolls its perks as the original's do, and all 43 work. Four do what the original meant where its code slipped: Hustle's speed comes after each kill, not only the first; Incendiary Rounds burns by the hardest shot, not the first; Zombie-go-Boom hurts the zombies around, not the dead one again; Resplosion's blast counts the bullets fired, which the original counted after the magazine was full again, so it never hurt anything. Every campaign's special zombies work. Where the original let a client say it was hit (the Meteor, the Mega Snowball, the Dark Magic bolts, the Sniper), the server decides. Still to come: the treasure room's loot, the other five campaigns' bosses, the Arena, Boss and Wave Defense modes, and the hub.

## The world

The original's rooms, zombie rigs and gun models were built in Studio and aren't open. `world.py` makes a stand-in for each, STAND-IN, by the names and attachments the original's scripts find them by: `mission/place/ServerStorage/Rooms.rbxmx` (each campaign's rooms, with their `Start`, `End` and spawn points), `Zombies.rbxmx` (a rig for each kind of zombie) and `mission/place/ReplicatedStorage/Items.rbxmx` (each gun model, its `Handle` with `Muzzle` and `Grip`). The mission's tests run in that world, as the built place holds it.

## Running the original

The original's world isn't open: its maps, zombie and gun models, animations and the frames its scripts find by name were built in Studio and live in its places. Its modules that work out numbers run off Roblox, though:

```sh
eval "$(sh ../../tools/build-luau.sh)"
python3 original.py original/gun-stats.luau   # what numbers.rivet holds the port to
```

`original.py` fetches the original at its commit into `~/.cache/rivet/zombie-strike`, compiles its TypeScript with the roblox-ts of its day (0.3.2, from npm), and runs a drive with `luau`, its modules found by their path in the place, on `original/stand-in.luau`.
