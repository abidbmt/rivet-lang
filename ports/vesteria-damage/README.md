# Port: Vesteria's damage manager

How a hit becomes damage in Vesteria, a fantasy MMORPG that ran on Roblox, released by its studio under Apache-2.0 after it closed. The original is [original/manager_damage.lua](original/manager_damage.lua), unchanged, from [berezaa/vesteria](https://github.com/berezaa/vesteria) at commit `d99de18cff82fc326fc6778571709a1ead3407d8` (2020-10-28), with its [LICENSE](original/LICENSE) (Copyright (c) 2020 Vesteria, Inc.; the repository has no NOTICE file). The port is also Apache-2.0, as a work derived from the original; its first lines say what changed.

**Result, 2026-12-14.** The port prints the original's 172 lines at every level of Rivet's, at Luau -O2 and natively, in `cargo test` (`compiler/tests/ports.rs`); the original prints them at -O0, -O2 and natively. It is one Rivet module inside a Luau game, as a studio porting one file would have it: its hits come in on the RemoteEvent and BindableEvents Vesteria's network module made, and it sends on others. Three gaps on that edge were fixed on the way (below, "Fixed here").

| | Lines of code |
|---|---|
| The original | 1,247, of which 1,189 ported |
| The port, [damage.rivet](damage.rivet) | 1,134, of which 109 declare what the Luau never wrote down: the network folder's remotes, a hitbox's children, the damage's fields, a fighter's numbers |
| Vesteria's other modules, standing in | 336 in [vesteria.rivet](vesteria.rivet) for the port, 230 in [modules.luau](modules.luau) for the original |

Lines of code are without blanks and comments, and without the original's commented-out code.

| File | What it is |
|---|---|
| [damage.rivet](damage.rivet), [main.rivet](main.rivet) | The port, and its start (the original's `init`) |
| [vesteria.rivet](vesteria.rivet) | STAND-IN: Vesteria's other modules (player and monster data, ability casts, the monster manager, utilities, configuration, the lookups with their perk, ability and monster steps), with modules.luau's numbers. A Rivet file can't use a Luau module of the place yet |
| [roblox.luau](roblox.luau) | Roblox as far as the file reads it: Instances (userdata, as Roblox's), deferred signals, remotes and bindables that print what they send, a clock, `Random` |
| [world.luau](world.luau) | Three players with characters, three monsters, the remotes and bindables, the weapons' asset folders, the animations measured at start |
| [modules.luau](modules.luau) | Vesteria's other modules for the original |
| [play.luau](play.luau) | Ten seconds: a sword combo of three slashes, a goblin's and a spider's attacks, a bow drawn and three arrows that kill a giant spider, a fireball against a parry, an ability past its hit lockout, a source tag it doesn't know, a target that can't be hit, a staff, an ogre against a block, six arrows that kill a player in the arena place (a level up, a badge), arrows too old, a player who leaves |
| [drive.luau](drive.luau), [stand-in.luau](stand-in.luau) | The original's run and the port's, put together by `compiler/tests/ports.rs` (`--#include`, `--#program`) |
| [expected.out](expected.out) | What the original prints |

`RIVET_PORTS=vesteria cargo test --test ports` runs it alone.

## What was not ported

The sampling of each monster's attack animations at start (58 lines): it plays each animation in Studio and writes `monsterDamageValidationData`, which nothing in the file reads. The port keeps the loop around it, which warns `invalid monster` for each, as the original does in this world. The weapons' animation modules are `require`d in the original; the port reads the same ids from the stand-in (`weaponAnimations`), since Rivet can't `require` a ModuleScript (below).

## Fixed here

Each was a wall: the port could not be written without it.

**A Roblox call or event of any count of values.** Roblox's API types a BindableEvent's and a RemoteEvent's values `Tuple`, and Rivet read that as one `any`.

```lua
network_folder.log:Fire("monster hit", manifest, manifest.health.Value)
network:create("playerRequest_damageEntity", "RemoteEvent", "OnServerEvent", playerRequest_damageEntity)
```
```rivet
network.log.Fire("monster hit", manifest, manifest.health.Value)    -- was: `Fire` takes 1 values, and is given 3
on network.playerRequest_damageEntity.OnServerEvent |player, hitbox, position, sourceType, sourceId, sourceTag, guid| {
```

**`as?` from `any` to an Instance or a Roblox value.** What arrives from Luau is `any`, and `as?` asked only for Luau's own types.

```lua
local function playerRequest_damageEntity(player, serverHitbox, damagePosition, sourceType, sourceId, sourceTag, guid)
```
```rivet
let part = hitbox as? BasePart ?? return          -- was: `as?` from `any` gives an int, a number, ...
let target = part as? Hitbox ?? return
let at = position as? Vector3 ?? return
```

**A game's own characters.** `player.Character` is Roblox's rig, a `Humanoid` and a `HumanoidRootPart`, so in Vesteria, whose characters are a model around a hitbox part, it was always `nil`.

```lua
if player.Character and player.Character.PrimaryPart and playerData and serverHitbox and ...
```
```rivet
fn manifestOf(player: Player) -> Hitbox? {
    let character = player.Character as? Model ?? return nil     -- the model as it is
    character.PrimaryPart as? Hitbox
}
```

## Where Rivet hurt

Each with the original's line and the port's. The first five are filed under "Start now" in the state file.

**Roblox's own global functions can't be called** (`time`, `tick`, `tonumber`, `require`). 14 lines.
```lua
if tick() - arrowData.timestamp >= ARROW_DATA_MAX_LIFETIME then return false end
local weaponAnimationData = require(weaponAnimationModule)
```
```rivet
if workspace.DistributedGameTime - arrowData.timestamp >= ARROW_DATA_MAX_LIFETIME {
-- require: the stand-in gives the ids, `weaponAnimations(i)`; tonumber: the stand-in reads digits by hand
```

**A data type's method of two forms takes only the last.** `Random.NextNumber()` is refused: "takes 2 values, and is given 0". 2 lines.
```lua
if attackerStats.criticalStrikeChance >= critChanceRandom:NextNumber() then
```
```rivet
if crit > 0 and crit >= critChanceRandom.NextNumber(0, 1) {
```

**`?.` stops at one step.** In Luau a missing table stops the chain with an error; in Rivet each step after the first `?.` needs its own. 5 lines.
```lua
local attackerPerks = attackerData and attackerData.nonSerializeData.statistics_final.activePerks or {}
```
```rivet
let noPerks: [string: bool] = [:]
for (perkName, active) in attackerData?.stats?.activePerks ?? noPerks {     -- `?.stats.activePerks` is refused
```
The `noPerks` line is a second hurt: `?? [:]` asks for the empty map's type, though the left side gives it.

**`player.Character as? Model` through `?.`** still checks Roblox's rig: `cy?.Character as? Model` is `nil` for Vesteria's characters, so the stand-in writes `cy.Character` after a `?? return`. 1 line.

**A value that may be absent can't stop with a message.** `x ?? error("…")` is refused ("`??` gives Network or ()"), since `error` gives nothing; the port writes `!`, which names the expression instead. 1 line.
```rivet
pub let network = (ReplicatedStorage.FindFirstChild("network") as? Network)!
```

The rest are smaller, or what Rivet asks on purpose:

- **A number or a name.** `sourceId` is an ability's number from a client and an attack's name from the monster manager, and the damage's table sends either on. `abilityId ?? attack` is refused (int or string), so the port writes `var sourceId: any = attack`, then `if let id = abilityId { sourceId = id }`; the field is `sourceId: any`.
- **Waits climb.** `BadgeService.AwardBadgeAsync` waits, so the killing blow, `playerDamageRequest_server` and both doors each need `await` (4 lines). The original calls `AwardBadge` in a `pcall`, which waits too, unmarked.
- **A Luau table arrives as `[string: any]`.** The monster manager reports a killing blow with the damage's table; the port reads three fields with `as?` (`data["damage"] as? number ?? 0`) and passes the table on as it came.
- **`table.remove` past the end.** After taking an arrow out, the original takes out the item at the same index again if the arrow lived past 5 s, which may be the next arrow or nothing. Rivet's `remove(i)` stops past the end, so the port asks `i <= arrows.len()` first. It never runs: an arrow past 3.5 s is refused before.
- **A field read by a name made at run time** (`stats[damageType .. "Damage"]`, `weaponValidationData[weaponType][animationName .. "_animationLength"]`): the first is always `"physical"`, so the port reads `stats.physicalDamage`; the second is a struct per strike, `[string: [string: Strike]]`.
- **Two Model-or-part values don't meet.** `manifest.Parent as? Model ?? manifest` is refused (Model or BasePart), where both are PVInstances; the stand-in writes `holder?.Name ?? manifest.Name`.
- **A block gives no value**, so `processed ?? { warn(…); return }` is an `if let … else` (planned form).
- **An `on` in a function must say `until`**, and the original connects in `init`; the port connects at the top level. A top-level `on` can't call a function declared below it, so the two doors sit after `playerRequest_damageEntity`.
- **Two returns of two kinds.** `playerHasArrowToShoot` gives `true, id` or `false, "arrow not primed"`, and nothing reads the text; the port gives `int?`.

## Where Rivet helped

- **A misspelt field.** The original reads `sourceWeaponBaseData.projectileSeeed or 200`; no item has `projectileSeeed`, so an arrow's speed is always 200 and a ball's 50. Rivet refuses the name; the port writes the numbers the original always gets.
- **An undeclared name.** `abilityStatistics["blast radius"]` is declared nowhere, so that branch would stop the hit if it ran. It never runs (`firstHitDataForSourceTag` is set only in code the original comments out), and the port leaves it out.
- **The doors check what comes in.** A client sending a text as the target or a number as `sourceType` is dropped where it comes in; the original takes it and errors later.
- **A stop names the Rivet line.** A property the world lacked stopped the first run with `damage.rivet:1190: DistributedGameTime is not a valid member of Workspace`, then `at damage.rivet:1190, in onPlayerAnimationReplicated` and the `on` it ran in.
- **Roblox's API as it is now.** `AnimationController:LoadAnimation`, `SetPrimaryPartCFrame`, `BadgeService:AwardBadge` and `tick()` aren't in it; the port uses `Animator.LoadAnimation`, `PivotTo`, `AwardBadgeAsync` with a `User`, and `workspace.DistributedGameTime`.
- **A struct per kind of record.** `attackerStats` was the player's own stats table, into which the original writes `level` on every hit; the port makes a `Fighter` from a player's stats or a monster's numbers and leaves the player's data alone.

Studio says nothing of a value worked out and never read, and Rivet said nothing either until its warnings (2026-12-15). Now `rivet check ports/vesteria-damage` names `degreesOffPredictedCourse` and `…3`, `playerPositionFromServerAtFiring` and `DEFENSE_MODULATOR`, which both languages work out and drop, the uncalled `getDamageMitigationByVIT`, three names brought in and never used, and the parameters no line reads: 19 warnings, kept in [warnings.out](warnings.out), because the port keeps the original's code as it is.
