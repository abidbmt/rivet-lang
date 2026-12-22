# Ids, units and amounts: every library in the collection for pain 66

Read on 2026-12-15. Pain 66: "Ids, units and amounts are bare numbers and strings, so one passes for another: a user id for a place id, seconds for milliseconds" ([plan.md](../plan.md), rank 52 in [pains/ranking.md](pains/ranking.md)). Rivet has an answer for amounts: `type Coins: int`, a kind of its own ([decisions/2026-12-15-1407-a-type-of-its-own.md](../decisions/2026-12-15-1407-a-type-of-its-own.md)), which read Luau's RFCs 123 and 173, @rbxts/brand and @rbxts/timespan. And Rivet types a user id in Roblox's API as Roblox's `User`. This note reads every library in the collection that keeps a duration, a length, an angle or an id apart from a bare number, runs each on the same slips, and asks what is still missing.

The answer first:

- **Games convert by hand, and no game uses a library for it.** 15 of the 25 games write `math.rad` or `math.deg` (263 lines), 12 turn ids into strings by hand (77 lines), 9 read a number out of an Instance's name (53 lines). No project requires a brand or unit library but the library itself; no game brands a type.
- **Two ways exist, and each fails a different slip.** A *brand* (@rbxts/brand, valibot's and rotype's `brand`, Luau's `number & { ... }`, jecs's and Alloy's table types) is a number only the checker tells apart: it costs nothing as it runs and stops a bare number where an id goes, and all but Luau's `number & { ... }` stop a place id where a user id goes; but every one tried also stops coins added to coins. A *value* (timespan, Lute's Duration, cldr's TimeSpan, Nevermore's MetricUnit) is a table that knows its unit: it stops milliseconds added to a duration as it runs, and costs 1.4 to 26 times a number on Roblox. Neither stops the slip in the pain's own words: a number of milliseconds handed to `TimeSpan.fromSeconds` or `time.duration.seconds` is taken as seconds, by every checker.
- **Rivet's kinds already stop more than any of them, at the cost of a number.** Of seven slips, Rivet stops four: milliseconds added to seconds, a place id where a `UserId` goes, a place id where Roblox's `User` goes, coins added to gems. Coins added to coins compile, as they should. Rivet's Luau runs within the timer's noise of the same by hand, off and on Roblox.
- **What Rivet misses is Roblox's own API.** A place id passed as a badge id compiles, since Roblox's ids other than the user's are plain `int`. A kind `Ms` handed to `task.wait` compiles, since a kind goes wherever its base does. `CFrame.Angles(0, 90, 0)` compiles: 90 radians, a turn of 116.6°. Two of Rivet's games declare their own `Degrees` and one writes its own `radians`.
- **Roblox's `User` is half there, and Rivet leans on it.** On Roblox today, two `User` values of one id are equal but are two keys of a map; `User.fromId` takes an account's global id, a fraction, a negative number or a string without a word; and the `User` Roblox gives for global user 1 (`UserService:GetUserFromGlobalUserIdAsync(1)`) is not `User.fromId(1)`, and `GetNameFromUserIdAsync` doesn't know it ("Unknown user"), while it answers `User.fromId(1)` with "Roblox". Roblox's page says `fromId` takes a domain user id "above the global user ID range". Rivet's ports write `User.fromId(source.UserId)`, which works today by that accident.
- **Rivet takes three asks:** Roblox's ids as kinds in Rivet's API (`PlaceId`, `BadgeId`, `AssetId` and the rest); Roblox's units as kinds that a plain number still fits (`Seconds` for `task.wait`, `Radians` for `CFrame.Angles`), so `Ms` and `Degrees` don't; and `User` checked where Roblox's own is loose: no `User` as a map key, `player.User` for `User.fromId(player.UserId)`.

How it was measured. The counts come from [scripts/ids.py](scripts/ids.py), run over the collection's clones (output in `research/out/ids.tsv`): code that is not a test, a fixture, a type file or an installed package, with comments taken out. The bug fixes are the 44 that [pains/fixes.py](pains/fixes.py) matched to pain 66, each read. The slips and costs are [bench/ids.sh](bench/ids.sh): what Rivet's compiler, TypeScript 5.5.3, luau-analyze 0.750 (both solvers) and Alloy say of the same slips, then [bench/ids.luau](bench/ids.luau) with each version in [bench/ids/](bench/ids/), off Roblox and as one Luau execution task on the test place ([bench/ids.out](bench/ids.out)); one call of each, 10,000 at a time, the middle of 5 rounds. Roblox's words are from creator-docs f1ece7c (2026-12-12): `reference/engine/datatypes/User.yaml` and `physics/units.md`.

## What Roblox says

From creator-docs f1ece7c:

- A stud is 28 cm, and 1 m/s is 3.57 studs/s (`physics/units.md`). "Internally, the Roblox physics engine does not use unit conversions."
- `User` "represents a user's domain-scoped identity within a specific domain": "a single account has a unique domain user ID for each experience or app it interacts with". `User.fromId(domainUserId)`: "The ID must be a valid domain user ID (above the global user ID range)". It is "available from `Class.Player.User`". `ToString()` and `fromString()` round-trip it.
- `UserService:GetUserFromGlobalUserIdAsync` is "Pending" in release notes 723 ([platform/sweep/networking-data-services.md](../platform/sweep/networking-data-services.md)); on the test place it answered on 2026-12-15.

Times are seconds in `task.wait`, `task.delay`, `TweenInfo` and `os.clock`, and milliseconds in `DateTime`'s `UnixTimestampMillis` and `fromUnixTimestampMillis` and in four network settings named `...Ms`. A CFrame's angles are radians, `CFrame.Angles`, `fromEulerAngles*`, `fromOrientation`, as `math.sin`'s are, while a part's `Orientation` is "the part's rotation in degrees" (`classes/BasePart.yaml`). Ids are numbers, but in Roblox's API of 0.751, 28 functions take a `User` for a user ([compiler/roblox/api.txt](../compiler/roblox/api.txt)).

What Roblox does with a slip, asked on the test place (`ids.out`): `GetPlayerByUserId(game.PlaceId)` gives `nil` and `UserHasBadgeAsync(1, game.PlaceId)` a `boolean`, with nothing said. A duration value handed to `task.delay` stops: "invalid argument #1 to 'delay' (number expected, got table)". A bare number is taken as seconds, whatever it meant.

## The collection

`ids.py` over every project (games are the 25 that [pains/kinds.tsv](pains/kinds.tsv) calls games):

| Lines | All projects | Games |
|---|---|---|
| `math.rad` or `math.deg` | 1,223 in 143 | 263 in 15 |
| `* 1000` or `/ 1000` beside a clock, a wait or "ms" | 592 in 139 | 16 in 6 |
| an id made a string, `tostring(player.UserId)` | 224 in 57 | 77 in 12 |
| a name made an id, `tonumber(x.Name)` | 79 in 18 | 53 in 9 |
| a number past 2π written out for radians | 2 in 1 | 2 in 1 |
| a wait of 100 s or more written out | 22 in 6 | 12 in 3 |
| Roblox's `User` | 1 in 1 | 0 |
| a brand: `number & {`, `Brand<`, `__brand`, `__nominal` | 88 in 19 | 0 |
| a unit library required | 8 in 2 | 0 |

The two numbers past 2π are in Super Nostalgia Zone, a game that plays Roblox as it was in 2008 (MPL-2.0): its plane tool turns by `CFrame.fromEulerAnglesXYZ(0, 0, 30)` six times and then `CFrame.fromEulerAnglesXYZ(0, 600, 0)` ([Tools/Plane/PlaneTool/init.server.lua L240-L271](https://github.com/MaximumADHD/Super-Nostalgia-Zone/blob/bd97c57/Tools/Plane/PlaneTool/init.server.lua#L240-L271)). 30 radians is a turn of 279°: degrees written for radians, or 2008's code kept as it was; nothing in the code says which. The 22 long waits are minutes meant as minutes (`while wait(1800) do`), not milliseconds. The 19 projects that brand do it for their own ids: jecs's `Entity`, flamework's, NetRay's `u8` to `f64`, bedrock's `RobloxAssetId`. The only unit libraries required are Nevermore's, by Nevermore, and cldr's TimeSpan, by cldr.

The bug fixes. [pains/fixes.py](pains/fixes.py) matched 44 fixes to pain 66 (38 by their diff, 6 by their message). Read one by one, 4 are the pain:

- atlas e7c7739 (2021-05-30), "fixed studs to kilometers": metres made kilometres by `* 1000`, now `/ 1000`.
- jest-lua ccb120e (2023-10-25), "Fix tick and os to use s in fake timers": a time in milliseconds added to a clock in seconds; the fix divides by 1,000 and leaves a comment, "_mockSystemTime is in s, while timeDiff is in ms".
- discord-luau 51724ba0 (2026-05-06): a user id typed `:: string` that was a number, now `tostring(urlParams.userId)`.
- discord-luau 73878395 (2026-05-06), "fix millisecond formatting": milliseconds printed with two digits, `%02d`, now `%03d`.

The other 40 touch a line with `math.rad`, `tostring(UserId)` or `* 1000` while fixing something else. The ranking's own read of the detector found the same: 1 of 26 fixes ([pains/precision.tsv](pains/precision.tsv)).

## The libraries

Each is one version in [bench/ids/](bench/ids/), written as its README writes it.

| Library | What it is | Holds | A slip as it runs |
|---|---|---|---|
| [@rbxts/brand](https://www.npmjs.com/package/@rbxts/brand) 0.0.3 | `type UserId = Brand<number, "UserId">` | a number | nothing; `make<UserId>(validator)` checks a value you write the check for |
| [@rbxts/valibot](https://www.npmjs.com/package/@rbxts/valibot) 0.1.0 | `pipe(number(), integer(), brand("UserId"))` | a number | its schema's checks: "Invalid integer: Received 1.5" |
| [@rbxts/rotype](https://www.npmjs.com/package/@rbxts/rotype) 0.0.5 | `Pipe(Number(), Brand("UserId"))`, `Flavor` | a number | its schema's checks |
| Luau's brand idiom | `type JSONString = string & { ... }` ([jest-lua src/jest-config/src/utils.lua L137](https://github.com/jsdotlua/jest-lua/blob/a5d089a/src/jest-config/src/utils.lua#L137)) | a number or string | nothing |
| [jecs](https://github.com/Ukendio/jecs/blob/6a5ef65/src/jecs.luau#L67-L70) | `Entity<T> = { __T: T }`, a table to the checker | a number | nothing |
| [Alloy](https://github.com/alloy-luau/alloy/blob/3e4db56/crates/alloy/tests/rust_forms.rs#L191-L216) | `struct UserId(number)`, `UserId.raw(id)` | a number, typed `{ read __newtype_UserId: number }` | nothing |
| [@rbxts/timespan](https://github.com/noahwillcrow/roblox-ts_timespan) 1.0.2 | `TimeSpan.fromSeconds(2)`, `a.add(b)` | a table of whole milliseconds | stops on a number added |
| [Lute's Duration](https://github.com/luau-lang/lute/blob/6de7175/definitions/time.luau), [rodeo's copy](https://github.com/revvy02/rodeo/blob/5a4d447/rodeo-adapters/lute/lute/time.luau) | `time.duration.seconds(2)`, `a + b` | a frozen table of seconds and nanoseconds | stops on a number added, on a negative duration |
| Lute's Duration, [Phoenix's copy](https://github.com/5-erin/Phoenix/blob/85ad5d2/resources/scripts/std/time/time.luau) | the same names | a table of seconds | stops on a number added |
| [cldr's TimeSpan](https://github.com/wo-der/cldr/blob/957a4b6/src/Support/DateTime/TimeSpan.lua) | .NET's TimeSpan, `TimeSpan.FromSeconds(2)` | a table of whole milliseconds | stops on a number added |
| [Nevermore's time](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/src/time) 2.13.0 | `TimeDurationUtils.toSeconds(5, "minutes")` | a number of seconds | stops on a unit it doesn't know: `Bad unit "minuts"` |
| [Nevermore's MetricUnit](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/src/metricutils) 2.10.0 | `MetricUnit.studs(10)`, `:In("meter")`, every dimension | a frozen table, SI units and each dimension's power | stops on any mix: "cannot add length and time" |
| [@rbxts/atlas](https://github.com/surfdev7/atlas) 1.1.4 | `Conversions.distance.studsToMeters(studs)` | a number | nothing |
| [@rbxts/mathcat](https://github.com/shrjrd/rbxts-mathcat) 0.0.12-rc | `degreesToRadians(degrees)` | a number | nothing |
| Roblox's `User` | `User.fromId(n)`, `player.User` | a Roblox value | nothing: `fromId` takes 1.5, -1, `"1"` and a place id |

What each gave for the same questions (`ids.out`, the same off and on Roblox):

| | 100 studs in metres | 10 studs/s in mph | 60 frames of 1/60 s | a second plus a bare 250 | user 1 as a map key twice |
|---|---|---|---|---|---|
| by hand, Rivet | 28 | 6.26 | 1 | 251 | one key |
| timespan | | | 1.02 | stops | |
| Lute's Duration, rodeo | | | 0.99999996 | stops | |
| Lute's Duration, Phoenix | | | 1 | stops | |
| cldr's TimeSpan | | | 1 | stops | |
| Nevermore's time | | | 1 | 251 | |
| MetricUnit | 28 | 6.26 | 1 | stops | |
| atlas | **5** | **4,026** | | | |
| brand, valibot, rotype | | | | | one key |
| Roblox's `User` | | | | | **two keys** |

Three answers are wrong. atlas takes a stud as 5 cm, `studs / 20`, against Roblox's 28, and its `mph` hands studs an hour to `kmph`, which takes studs a second, so 10 studs a second is 4,026 miles an hour ([Conversions.ts](https://github.com/surfdev7/atlas/blob/038ffb4/src/Conversions.ts)); its kilometres were the 2021 fix above. timespan rounds every span to a whole millisecond "away from zero", so a frame of 1/60 s is 17 ms and sixty frames make 1.02 s. Roblox's `User` makes a new value each time, and a table keys it by that value: `User.fromId(1) == User.fromId(1)` is true, but a map keyed by one doesn't find the other, nor does one keyed by `GetUserFromGlobalUserIdAsync(1)` find it asked again.

Two make a slip of their own. cldr's `TimeSpan.new(5)` is 5 ms and `TimeSpan.new(0, 0, 5)` is 5 s: one constructor, two units by the count of its arguments. Nevermore's `Time` takes a bare number as Unix seconds ([Time.lua L39-L53](https://github.com/Quenty/NevermoreEngine/blob/3e652188c5/src/time/src/Shared/Time.lua#L39-L53)), so `DateTime.now().UnixTimestampMillis` handed to it is a date 1,000 times as far from 1970.

## What each checker says

The same slips, before they run (`ids.out`, "before it runs"):

| Slip | By hand, Luau | Luau brand `number & {}` | jecs's or Alloy's table type | Lute's Duration | TypeScript brand | timespan | Rivet |
|---|---|---|---|---|---|---|---|
| a place id where a user id goes | nothing | nothing | **error** (new solver) | | **error** | | **error** |
| a bare number where a user id goes | nothing | **error** | **error** | | **error** | | **error** |
| a place id where Roblox's `User` goes | nothing | | | | | | **error** |
| coins added to gems | nothing | **error** (new solver) | **error** | | **error** | | **error** |
| coins added to coins | fine | error | error | | error | | fine |
| a bare number where a duration goes, or added to one | nothing | | | **error** (new solver) | | **error** | **error** |
| milliseconds passed to "from seconds" | nothing | | | nothing | | nothing | nothing |
| a place id where a badge id goes | nothing | | | | | | nothing |
| a kind of milliseconds handed to `task.wait` | | | | | | | nothing |
| degrees where radians go | nothing | | | | nothing (mathcat) | | nothing |

The old solver catches less: Luau's brand idiom stops a bare number but neither a place id for a user id nor coins added to gems, the table type needs `read`, which it doesn't take, and it says nothing of Lute's Duration. The new solver too lets a place id pass for a user id through `number & { ... }`. rotype's `Brand` stops a bare number, but the place id passes, since its `Pipe` gives `any`; its `Flavor` lets a bare number in, as it means to. valibot's brand stops both. Alloy (`alloy flux`, through luau-lsp) stops the place id, the bare number and coins added to gems.

"Coins added to coins" is the line between Rivet and every brand. A brand is a number and a table at once, or a table alone, so `+` has no meaning for it: TypeScript gives back a plain `number`, which no longer fits `Coins`, and Luau's checker has no `__add` for the table. Every sum is written `Coins(Coins.raw(a) + Coins.raw(b))`, or the brand is dropped. Rivet adds two of a kind into that kind, from timespan's arithmetic ([the decision](../decisions/2026-12-15-1407-a-type-of-its-own.md)).

jecs shows what the brand idiom costs to keep. Twelve commits between 2024-08-17 and 2025-08-29 changed its `Entity`: `number & { __T: T }`, `number & { __jecs_value: T }`, `number & { read __T: T }`, `number & { __DO_NOT_USE_OR_YOU_WILL_BE_FIRED: T }` and back, one of them "Improve types for SolverV2" (ec91a5d, 2024-11-10), until `{ __T: T }` alone (af09371, 2025-08-29).

## What it costs

On Roblox, one Luau execution task, µs a call and its multiple of the same by hand (`ids.out`):

| | make | add | compare | to ms | studs to metres | id, make | id, compare |
|---|---|---|---|---|---|---|---|
| by hand | 0.034 | 0.038 | 0.048 | 0.049 | 0.070 | 0.035 | 0.043 |
| Rivet | 0.035 (1.0×) | 0.038 (1.0×) | 0.042 (0.9×) | 0.042 (0.9×) | 0.067 (1.0×) | 0.034 (1.0×) | 0.042 (1.0×) |
| Nevermore's time | 0.037 (1.1×) | 0.127 (3.3×) | 0.041 (0.9×) | 0.091 (1.9×) | | | |
| Lute's Duration, Phoenix | 0.152 (4.5×) | 0.190 (5.0×) | 0.119 (2.5×) | 0.071 (1.4×) | | | |
| Lute's Duration, rodeo | 0.342 (10.1×) | 0.314 (8.3×) | 0.106 (2.2×) | 0.079 (1.6×) | | | |
| timespan | 0.452 (13.3×) | 0.363 (9.6×) | 0.111 (2.3×) | 0.070 (1.4×) | | | |
| cldr's TimeSpan | 0.425 (12.5×) | 0.556 (14.6×) | 0.219 (4.6×) | 0.449 (9.2×) | | | |
| MetricUnit | 0.818 (24.1×) | 0.994 (26.2×) | 0.332 (6.9×) | 0.343 (7.0×) | 1.654 (23.6×) | | |
| atlas | | | | | 0.081 (1.2×) | | |
| brand | | | | | | 0.055 (1.6×) | 0.048 (1.1×) |
| Roblox's `User` | | | | | | 0.104 (3.0×) | 0.072 (1.7×) |
| valibot | | | | | | 0.807 (23.1×) | 0.044 (1.0×) |
| rotype | | | | | | 2.844 (81.3×) | 0.052 (1.2×) |

A call through a function costs about 0.03 µs here, so Rivet's row is by hand's within the timer: Rivet writes a kind as the number it is. Off Roblox, interpreted and native, the order is the same and MetricUnit's add is 54 and 47 times by hand. A brand made with `make<UserId>()` is a call that returns its argument (1.6×); with a check, valibot's and rotype's, it is a parse. A duration made a value costs a table each make and each add: 0.3 to 0.45 µs for timespan and rodeo, under a thirty-thousandth of a frame, so speed decides little here; what decides is what each catches.

## Rivet

What Rivet's compiler says of each slip added to [bench/ids.rivet](bench/ids.rivet) (`ids.out`):

```rivet
type Seconds: number
type UserId: int

pub fn late(start: Seconds) -> Seconds {
    let delay_ms = 250
    start + delay_ms
}
```

```
error[kinds]: `+` on Seconds and int: one would pass for the other
    help: if this int is Seconds, say so where it is made, `x as Seconds`, or give it the type `Seconds`
```

A place id where a `UserId` goes is `expected UserId, and this is int`, with `game.PlaceId as UserId` as the help; `Players.GetPlayerByUserId(game.PlaceId)` is `expected User, and this is int`; `coins + gems` is `` `+` on Coins and Gems: one would pass for the other ``. These say nothing:

```rivet
type Ms: number

pub fn pause(delay: Ms) {
    await task.wait(delay)
}

pub fn spin(part: Part, turn: Degrees) {
    part.CFrame *= CFrame.Angles(0, turn, 0)
    part.CFrame *= CFrame.Angles(0, 90, 0)
}

pub fn has_badge(player: Player) -> bool {
    await BadgeService.UserHasBadgeAsync(player.User, game.PlaceId)
}
```

Rivet's own code shows the same gaps. Two of its games declare `type Degrees: number` ([fairground](../examples/fairground/rules.rivet), [fray](../examples/fray/moves.rivet)), and fairground writes `radians(turn: Degrees) -> number` itself; 13 of its example folders write `math.rad` by hand, 44 lines. Two ports and a conversion write `User.fromId(source.UserId)` and `User.fromId(user_id)` ([ports/vesteria-damage/damage.rivet](../ports/vesteria-damage/damage.rivet), [ports/simple-game/board.rivet](../ports/simple-game/board.rivet)): a global id where Roblox's page asks for a domain id. It works today because `GetNameFromUserIdAsync(User.fromId(1))` answers "Roblox", while the `User` Roblox itself gives for that account answers "Unknown user".

## What Rivet takes

**Missing:** Roblox's ids and units in Rivet's API. Today `game.PlaceId`, a badge id, an asset id and a product id are all `int`; `task.wait` takes any `number`, a kind of milliseconds too; `CFrame.Angles` takes any `number`, 90 too. A map keyed by `User` compiles and misses on Roblox.

**Done:**

- Roblox's ids as kinds in [compiler/roblox/](../compiler/roblox/README.md)'s API: `PlaceId`, `UniverseId`, `BadgeId`, `AssetId`, `GamePassId`, `ProductId`, `GroupId`, `UserId` (an account's global id, `Player.UserId`), each a kind over `int` as `type Coins: int` is, on every property and parameter that holds one. A number written out still fits, as it fits any kind.
- Roblox's units as kinds that a plain number fits but another kind doesn't: `Seconds` for `task.wait`, `task.delay`, `Debris:AddItem`, `TweenInfo`'s time and every other time in seconds; `Radians` for `CFrame.Angles`, `fromEulerAngles*`, `fromOrientation` and `math.sin`; `Ms` for `DateTime`'s milliseconds. So `task.wait(delay)` with `delay: Ms` is an error, fixed as any two kinds are, `(delay / 1000) as Seconds`, and `CFrame.Angles(0, turn, 0)` with `turn: Degrees` an error whose fix is `math.rad(turn)`. A number past 2π written out for radians warns, with `math.rad(90)` as the fix.
- `User` where Roblox is loose: a map or set keyed by `User` is an error, keyed by its `Id` or `ToString()` instead; `User.fromId(x.UserId)` with `x` a `Player` is an error whose fix is `x.User`; a `UserId` (global) where Roblox takes a `User` compiles to the number Roblox takes today, so code written now keeps working when Roblox starts telling the two apart.

**Proof:** the slips in [bench/ids.sh](bench/ids.sh) that say nothing today, `place-for-badge`, `ms-kind-to-wait` and `degrees-for-radians`, are errors, and a map keyed by `User` is one; `rivet fix` writes the fixes; Rivet's row in "What it costs" stays by hand's, since every kind is still its number in Luau. The ports keep printing what their originals print.

## Reliability

From [scripts/reliability.py](scripts/reliability.py) on the clones (2026-12-15):

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | npm a month |
|---|---|---|---|---|---|---|---|---|---|
| Nevermore's time (`src/time`) | 2,525 | 1,507 | MIT | 2026-12-11 | 37 | 4 | 15 of 78 | yes | |
| MetricUnit (`src/metricutils`) | 5,335 | 3,029 | MIT | 2026-12-11 | 25 | 4 | 8 of 63 | yes | |
| jecs | 29,899 | 5,269 | MIT | 2026-12-04 | 75 | 55 | 106 of 818 | yes | |
| Alloy (Rust; tests counted, not lines) | 168,046 | 3,337 | MIT | 2026-12-11 | 977 | 4 | 62 of 962 | yes | |
| Lute's Duration, rodeo (`rodeo-adapters/lute`) | 6,159 | 604 | MIT | 2026-10-14 | 6 | 1 | 0 of 6 | yes | |
| Lute's Duration, Phoenix (`resources/scripts/std/time`) | 189 | 0 | MIT | 2026-08-30 | 3 | 1 | 2 of 3 | yes | |
| cldr's TimeSpan (cldr) | 2,225 | 0 | MIT | 2025-02-25 | 0 | 1 | 1 of 10 | none | 63 |
| timespan (TypeScript; tests counted) | 273 | 88 | MIT (ISC on npm) | 2026-01-23 | 5 | 1 | 0 of 13 | none | 43 |
| atlas (TypeScript) | 478 | 0 | MIT | 2022-01-09 | 0 | 2 | 7 of 43 | none | 139 |
| mathcat (TypeScript) | 6,810 | 656 | MIT | 2026-06-21 | 19 | 2 | 10 of 83 | none | 53 |
| @rbxts/brand | npm only | | MIT | 2024-07-29 (0.0.3) | | | | | 45 |
| @rbxts/valibot | npm only | | MIT | 2024-10-27 (0.1.0) | | | | | 178 |
| @rbxts/rotype | npm only | | MIT | 2025-08-11 (0.0.5) | | | | | 27 |

@rbxts/brand's and @rbxts/valibot's repositories, `mathfox/rbx-brand` and `mathfox/rbx-valibot`, which their packages name, could not be cloned on 2026-12-15; rotype names none, and its README says "I'd probably not recommend you use this". Lute's own time library (C++, `lute/time`) has a test file of 186 lines and 2 fixes in its history. Of the unit libraries, Nevermore's two are tested, upkept and run by their CI, and rodeo's adapters are tested by its CI; timespan has tests its CI doesn't run, and cldr's TimeSpan, Phoenix's copy and atlas have none. atlas has had no commit since 2022, with its miles an hour hundreds of times too large.

## So

A brand stops ids passing for each other and costs nothing, but it stops sums too. A value stops units mixing as it runs and costs a table, but it stops nothing before. Rivet's kinds already sit where neither does: checked before it runs, a number as it runs, and a sum of coins is coins. The pain left in Rivet is at its edge with Roblox: Roblox's ids other than a user's, its seconds and its radians are plain numbers in Rivet's API, and its `User` is new and looser than its page.
