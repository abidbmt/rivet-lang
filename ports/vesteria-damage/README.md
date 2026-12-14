# Port: Vesteria's damage manager

How a hit becomes damage in Vesteria, a fantasy MMORPG that ran on Roblox, released by its studio under Apache-2.0 after it closed. The original is [original/manager_damage.lua](original/manager_damage.lua), unchanged, from [berezaa/vesteria](https://github.com/berezaa/vesteria) at commit `d99de18cff82fc326fc6778571709a1ead3407d8` (2020-10-28), with its [LICENSE](original/LICENSE) (Copyright (c) 2020 Vesteria, Inc.; the repository has no NOTICE file). The port is [port/damage.rivet](port/damage.rivet), written in Rivet as main builds it on 2026-12-13 (main at `ca9a688`). It is also Apache-2.0, as a work derived from the original; its first lines say what changed. Queue row port-vesteria-damage; the list it comes from is [research/real-code/](../../../research/real-code/README.md).

Nothing here is a decision about Rivet (rule 2). It is evidence: what a studio's real Luau asks of the language.

**Since 2026-12-13, in pool-key's meaning:** the port was written before pool-key, how values are shared, landed, and pool-key refused it in 35 places. Pool-key's finishing work moved it ([sketch/stages/1-wave-step/sharing/finish/](../../../sketch/stages/1-wave-step/sharing/finish/README.md), "6"): it compiles with the check on and prints the same 172 lines at every level. 139 of its 1,500 lines of code changed (9.3%, `python3 tools/weight.py`), each marked `[one owner]`:

- A record kept in a second place keeps a name, an id or a key instead: `getPlayerData` and `getMonsterData` are gone, and each caller reads `playerDataByName.get(player.Name)` where it needs the record; an equipment slot gives back its item's id; the killed monster, the ranger's stance and a damage's target keep a name or a place.
- The arrows and magic balls live in a pool, `arrowPool`, and each player's list keeps keys; an arrow keeps its weapon's id, not the weapon's record; a walk over a player's arrows walks a copy of its keys, since the walk may take one out (`dropArrow`).
- A player's stats are copied where the original writes `level` into the table its data keeps (5 places, `table.clone`): nothing reads that `level` but these lines.
- `mut` at the three perk calls that change the damage, and `own` on the three parameters `newData` keeps.

## Done when

| What | State |
|---|---|
| The original copied unchanged, with its license and commit | ✓ |
| The port compiles on main, with two switches main already has, each a stand-in (below) | ✓ |
| Both play the same ten seconds and print the same 172 lines | ✓ `expected.out` |
| The original at Luau -O0, -O1, -O2 and natively; the port at each of those and each of Rivet's six levels | ✓ 28 runs, `python3 levels.py`, a case of `tools/test.py` |
| Both timed | ✓ below, [bench.out](bench.out); in pool-key's meaning beside the port before it, [bench-before.out](bench-before.out) |
| Where Rivet hurt, each sorted into the queue | ✓ below |

## What runs

```
python3 run.py original          # the original, unchanged, in the stand-in world
python3 run.py port              # the port, compiled by main's compiler with its two switches
python3 levels.py                # both at every level; each must print expected.out
python3 bench.py 10              # both timed, ten processes each, taking turns
```

- [roblox.luau](roblox.luau): Roblox as far as the file reads it: instances with children, deferred signals, remotes and bindables that print what they send, a clock, `Random`. A `Vector3` is a table with `.magnitude` and `:Dot` for the original (as Roblox's was in 2020) and Luau's `vector` for the port, printed alike.
- [world.luau](world.luau): three players with characters, three monsters, the remotes Vesteria's network module made, the weapons' asset folders and the animations the manager measures at start.
- [modules.luau](modules.luau): Vesteria's other modules for the original: player data, monster data, ability casts, perks, abilities and monsters with their damage steps, the monster manager. The port has the same numbers and steps in its own stand-in section, since a Rivet file can't call a Luau module yet.
- [play.luau](play.luau): what happens: a sword combo of three slashes, a goblin's and a spider's attacks, a bow drawn and three arrows that kill a giant spider, a fireball against a parry, an ability past its hit lockout, a source tag it doesn't know, a target that can't be hit, a staff, an ogre against a block, six arrows that kill a player in the arena place (a level up, a badge), arrows too old, and a player who leaves.

## What was ported, and what not

All of the file but two parts: code commented out in the original, and the sampling of each monster's attack animation at start (83 lines), which writes `monsterDamageValidationData`, a table nothing in the file reads, and needs Studio's animations to run. The port keeps that loop's outer part, which here warns `invalid monster` for each, as the original does in this world.

| | Lines of code |
|---|---|
| The original, comments and blank lines out | 1,247, of which 1,164 ported |
| The port's manager | 984, and 195 of types, shapes and the VIT step at its top |
| The port's stand-ins for Vesteria's other modules | 321 (the original's are in modules.luau, 230) |

The Rivet is about as long as the Luau, plus about 150 lines that declare what the Luau never wrote down: the damage's fields, a player's stats, an arrow, the manifest's children, the remotes.

## Speed

[bench.luau](bench.luau) calls the two handlers directly, three hits a round: a sword on the goblin, a fireball on a player, the goblin on a player. Ten processes each, taking turns, Luau 0.750, the port as written before pool-key ([bench.out](bench.out)):

| | Original | Port | Port's share of the original's speed |
|---|---|---|---|
| Interpreted (-O2) | 30.9 µs a round | 33.3 µs | 92.6% [90.9%, 94.3%] |
| Native | 25.9 µs | 25.6 µs | 101.4% [98.0%, 109.3%], level |

**In pool-key's meaning (2026-12-13):** `python3 bench_before.py 30` times the port beside the port as main had it before pool-key (read with the check off) and the original, thirty processes each, taking turns, on a noisier machine than the table's ([bench-before.out](bench-before.out)):

| | Original | Port, pool-key | Port before | Pool-key's share of before's speed |
|---|---|---|---|---|
| Interpreted (-O2) | 30.1 µs | 33.9 µs (88.7% [80.6, 94.0] of the original) | 32.3 µs (93.3%) | 95.1% [87.3, 100.6] |
| Native | 23.8 µs | 25.5 µs (93.3% [90.2, 99.0]) | 22.8 µs (104.6%) | 89.2% [86.7, 95.7] |

Not traced line by line. What the port does more each round: a copy of the attacker's or the target's stats on each hit (`table.clone`, the form's way to write `level` where the original writes it into its data), and each arrow read through the pool.

What this counts, and what it doesn't:

- **Most of each round is the stand-ins.** The world's instances, signals and the other modules take most of the 30 µs. The original's other modules are Luau and the port's are Rivet, so the bar is not the same work outside the manager. So the share is a first reading, not limit 3's.
- **The 2.4 µs gap interpreted is mostly the children of a manifest, checked at every read.** Counted in one round: the original calls `FindFirstChild` 16 times and `IsA` 3 times; the port 55 and 60. Each `serverHitbox.entityType.Value` in Rivet is `FindFirstChild` and `IsA` (branch P, picked 2026-12-10); the original indexes the child, which errors if it is missing. On Roblox each is a call into the engine. Careful Luau of the same meaning would look a child up once a function where nothing between can move it; whether that is exact is not shown here (below, child-reads).
- No careful hand Luau was written: the gap is read only far enough to name its cause.

## Where Rivet hurt

Each with the original's line and the port's, and where it went in the queue ([../../../sketch/queue.md](../../../sketch/queue.md)). The mark is the one beside the line in [port/damage.rivet](port/damage.rivet), with how many lines carry it.

### Refused, or not built

**fn-value** (7 lines). A function kept in data: a perk's hooks, an ability's and a monster's damage step.
```lua
if perkData.onDamageGiven then perkData.onDamageGiven(sourceManifest, sourceType, sourceId, targetManifest, damageData) end
```
```
perkOnDamageGiven(perkName, damageData)       -- a stand-in function that matches on the name; a field can't hold a function
```
Queue: stage 5, abilities, whose game is four abilities that share one behaviour.

**modules** (7 marks, 321 lines). Every call to another module: `network:invoke("getPlayerData", player)`, the lookups, `require`. The port carries its own copy of each. Queue: stage 4, the arena in modules (areas 13 and 18).

**either** (4 lines). `sourceId` is an ability's number from a client and an attack's name from the monster manager; `playerHasArrowToShoot` gives `true, id` or `false, "arrow not primed"`.
```lua
local function playerRequest_damageEntity(player, serverHitbox, damagePosition, sourceType, sourceId, sourceTag, guid)
```
```
fn playerRequestDamageEntity(player: Player, …, sourceId: int?, …)          -- the remote's
fn playerRequestDamageEntityServer(player: Player, …, attack: string?)      -- the bindable's
```
and `DamageData.sourceId` is text, so a client gets `"9"` where it got `9`. Queue: stage 5 (a backpack that holds any kind of item, area 10).

**while** (4 lines). `while` and `repeat … until` are not built.
```lua
while animationTrack.Length == 0 do wait(0.1) end
```
```
for _ in 1..=1000
    if number(animationTrack.Length) != 0 => break end
    task.wait(0.1)
end
```
Queue: the "Later" item on control flow's pieces, now met.

**remove** (7 lines). `table.remove(list, i)`, which keeps the order, inside a walk over the list. A list has `swapRemove` and `dropFirst` only, so the port builds a new list without the item. Queue: "Later", with collections.

**door** (4 lines). The hit's position, a `Vector3` from the client, is refused at the remote's door on main: read under `client-vector-type`, one of C's inside questions that stage 2's closing page picks. Queue: evidence added to that row.

**case** (4 lines). A table Roblox's chat reads takes `Text`, `Font` and `Color`; Vesteria's stats live under `statistics_final`. A field's name is camelCase: read under `field-any-case` (23 D, held for the first stage that saves data). Queue: stage 7, beside that hold.

**hyphen** (3 lines). The client's shot carries `cast-origin` and `mouse-world-position`; no field can be named so. The play sends each value twice, once under a name the port can declare. Queue: stage 4 (a value from Luau or a client typed at the edge).

**frac-eq** (2 lines). `mitigationData.threshold == threshold`, two fractions read from the same table, is refused (D26 C); written `>=` and `<=`. The function is never called in the original. Queue: evidence on the D27 "Later" item, which said no game meets it.

**absent-value** (3 places). A default read through something that may be absent, inside a value:
```lua
local gold = (killedData and killedData.gold or 0) + (killedData and killedData.level or 1) * 100
```
```
let mut killedGold = 0
let mut killedLevel = 1
if let d = killedData
    killedGold = d.gold
    killedLevel = d.level
end
let gold = killedGold + killedLevel * 100
```
`if let` gives no value, and `killedData?.gold ?? 0` is the switch `absent-chain`, one of the errors pair's inside questions. Queue: evidence added to stage 2's closing page row.

### Holes: it compiled, and should not have, or was typed wrong

- **A method a list doesn't have compiles** and fails in Luau with no Rivet line: `MONSTER_NAMES.contains(name)` wrote `MONSTER_NAMES.contains(name)` and the play stopped with "attempt to call a nil value" (and `list.remove(1)` the same). Already twice in "Later"; this is a third case, and the first in ported code. Refused at compile time since 2026-12-13 (list-methods).
- **`FindFirstChild` is typed as never absent.** `let found = folder.FindFirstChild(name) else return nil end` is refused as "never absent", so a missing child reads on with `nil`. The port writes `let maybe: Instance? = …` first (18 `[roblox]` marks in all). `Parent` is typed `Object` and never absent too. Queue: "Later", beside `FindFirstChildOfClass`.
- **Roblox calls the compiler gives no type**: `Players.GetPlayerFromCharacter` (untyped, so `let p: Player? = …`), `game.PlaceId` (`Object`, compared as text), `AnimationTrack.Length` and `GetTimeOfKeyframe` (`Object`, taken with `number(…)`), `Instance.new` (taken with `as`). Queue: "Later", area 17.
- **A field typed with a name no type has** (`sourceWeaponBaseData: ItemData` before `ItemData` was declared, or `x: Nothing`) is not refused where it is declared, only where a value meets it, as "x is a `Nothing`". Queue: "Later".

### Where Rivet helped

- **undeclared.** The original reads `abilityStatistics["blast radius"]`, a name it declares nowhere; that branch would stop the hit whenever it ran. Rivet refuses the name. (It never runs in the original, since the hit it compares with is never kept.)
- **deprecated.** `AnimationController:LoadAnimation`, `SetPrimaryPartCFrame` and `BadgeService:AwardBadge` are not on the compiler's list of Roblox's API, so the port uses `Animator:LoadAnimation`, `PivotTo` and `AwardBadgeAsync`, as Roblox's pages say now. The last is on the list of calls that may fail, so the port drops its failure on purpose (`let _ =`).
- **door.** A client's values are checked where the hit comes in: a hostile client sending a text as `sourceId`, or a number as `sourceType`, is handed to `onRefused` with why, where the original takes whatever comes.
- **dead.** Two angles worked out and never read (`degreesOffPredictedCourse`, `…3`) compile in Rivet too, with no word: neither language says a value is unused.

### Smaller

- **dot** (2 lines). `a:Dot(b)` is written as Roblox's method, which Luau's own `vector` has not, so it does not run off Roblox; the compiler writes `.Magnitude` and `.Unit` through Luau's `vector` library, which is faster. The port writes the dot product by hand. Stage 3 noted the same; queue: "Later", a speed item for limit 2.
- **child-reads.** Above, under Speed. Queue: "Later", with the counts.
- **nil-out** (6 lines). Where the original gives back nothing, the port gives `false`; no caller reads it.
- **field-by-text** (3 lines). `stats[damageType .. "Damage"]` and `weaponValidationData[weaponType][animationName .. "_animationLength"]` read a field by a name made at run time; the port writes an `if` over the names used. Not sorted: a map is the Rivet way, and the original's shape is what the port kept.
- A value's name can't start with `_` (Rust's way to say a value is not read: the port's first try wrote `_module` for the animations module it reads and drops), nor be `ATK` or `DEF` (camelCase). The port names them `animationsModule` with `let _ =`, and `atk`, `def`.
- Written before the opener pick landed: `if x then y += 1 end` was refused on one line (a guard only), so four such bodies sit on a line of their own. Main's new spelling, `if x => y += 1 end`, takes them; the port's other one-line bodies were moved to it by the pick's move.py.

## What it shows about the starting sheet

Nothing new. The child-reads gap meets limit 2's line on a built slice that costs more than careful Luau of its own meaning; it waits for that careful Luau to be written.
