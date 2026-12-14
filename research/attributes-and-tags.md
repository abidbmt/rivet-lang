# Attributes, names and tags: every library in the collection for pain 26

Read on 2026-12-14. Pain 26: "Attributes, Instance names and tags are strings with no types." The census ([census.md](census.md)) puts 29 projects under pain 26. 27 ran on Roblox, each on the same job as its rivals, beside the same job by hand and in Rivet: 14 libraries read typed attributes, 15 bind by a tag, 5 check named children (with t from [types-and-checks.md](types-and-checks.md) beside them). The other 2 were read; [the rest](#the-rest-read-and-not-run) says why.

The answer first:

- **A wrong write or a misspelt name: Rivet stops the build. No library does.** Rivet's tag struct, and what its build says of three mistakes:

  ```rivet
  tag struct Turret: BasePart {
      range: number = 50
      team: string = "red"
      armed: bool = false
  }
  ```
  ```
  t.range = "far"      error: expected number, and this is string
  t.rnge               error: `Turret` has no field `rnge`, and BasePart has no `rnge`
                        help: did you mean `range`?
  on Bund.added |b|    error: no name `Bund` here
                        help: did you mean `Bound`?
  ```
  Of the 14 libraries, a misspelt `rnge` gives `nil` in 9, "fails" in 3, and stops in 1 (areshaistg, at run time). Nevermore's AttributeValue makes a new attribute `rnge = 50` on the part.
- **A wrong value a designer typed: Rivet reads the default and leaves the part alone. The libraries pass it on, hide it, or overwrite it.** A part whose `range` is `"far"`: 8 libraries give `"far"` to code that adds it; zycore and conf give `nil`; 3 fail; Flamework gives 50 and writes 50 over the designer's `"far"`. Rivet gives 50 without a word.
- **Reading: Rivet costs 13 to 25% more than `GetAttribute` by hand, for the type check and the default.** The sum of 1,000 turrets' ranges on Roblox, run 1: by hand 255 µs, Rivet 318, KashTheKing's Attributor 335, strict-instances 340, zycore 388, Nevermore 437, attribute-util 466; attributes-validate 1,641, Predicates 1,937, instance-parser 4,661. Two read a cached table at a fifth of the cost: @rbxts/attribute (38 µs) and Flamework (53). Both go wrong: @rbxts/attribute's writes never reach the part, and with one defaults table for every part, every part reads the last part's values. Flamework keeps 7 when another script sets `"far"`, and takes 14 times as long as the code by hand to start.
- **Binding by tag: Rivet's `on Bound.added` costs about what the code by hand costs.** Adding and removing a tag on 1,000 parts on Roblox: by hand 1.5 and 1.2 ms, Rivet 1.8 and 1.9, red-blox 1.5 and 1.2, Roblox's own Collections 3.4 and 4.1, Flamework 16.3 and 11.0. @rbxts/component takes 270 ms to remove 1,000, since each component listens to every removal.
- **Where a tag binds: no two libraries agree, and nothing says so.** A part tagged and untagged in one frame stays bound for good in RbxUtil's Component, @rbxts/component and Fabric. A part moved to ServerStorage stays bound everywhere but RbxUtil's Component and scoped-collection. Flamework never binds a part tagged in ServerStorage, but keeps one moved there. A Folder with a part's tag reaches code written for a part in 14 of the 16 library forms; Rivet never hands it on.
- **Children: Rivet's `as? Body` checks what the code by hand checks, at 1.4 to 1.5 times its cost, because it finds the Humanoid twice.** 1,000 models on Roblox, run 1: by hand 839 µs, Rivet 1,171, KashTheKing's Predicates 2,269, t 3,015, instance-parser 6,110. A `QueryDescendants` query through QueryBuilder finds them in a folder at 707. Three forms check names only, and stop on a Folder named `Humanoid`: `Health is not a valid member of Folder "ServerStorage.Bodies.Body50.Humanoid"`.
- **Rivet's hole: a raw `p.SetAttribute("range", "far")` still builds.** A tag struct is typed only where the code goes through it.
- **Reliability is thin.** Of the 27 that ran, 3 have tests that CI runs: RbxUtil, Nevermore and @rbxts/binder (Nevermore's Binder with typings). 16 of the 24 with a repository had no commit in the last year. Flamework, the most downloaded (11,762 a month, 5,358 for its components), has no tests in either repository.

How it was measured. Each library runs from its own code at the commit or npm version read, bundled with the jobs into one Luau file ([bench/README.md](bench/README.md)), as Luau execution tasks on the test place. Nothing is saved there. Off Roblox the libraries only load: the jobs need Roblox's attributes, tags and Instances. Rivet's rows are the Luau that `rivet luau` writes at -O1 from [instances.rivet](bench/instances.rivet), at main `4f4ab64`; what its build says comes from adding each mistake to a copy. Each form is written as its library's README or types show. Flamework's components run with `@flamework/core` as roblox-ts compiles them, with what its transformer writes for `@Component` written in by hand. In jobs 1 and 3 the forms take turns, 10 passes at a time, and each time is the middle of 9, as µs a pass. They ran three times, each a new server: the times moved by up to 2.3 times between servers (by hand: 255, 133 and 309 µs), so the tables give run 1's time and the ratio to the code by hand in each run. Job 2 is the middle of 9 adds and removes on one server. The numbers are in [bench/instances.out](bench/instances.out).

## Reading typed attributes

The job: 1,000 parts, each with `range`, `team` and `armed`. Sum the range of the armed red ones. The answer is 16,334. Then four probes on one red armed part: `range` missing, `range` set to `"far"`, writing `"far"` through the library, and reading the misspelt `rnge` on a part whose range is 7.

| Form | µs, run 1 | to by hand, runs 1 to 3 | missing | `"far"` | writing `"far"` | misspelt `rnge` |
|---|---|---|---|---|---|---|
| by hand: `GetAttribute` | 255 | 1 | nil | "far" | stored | nil |
| by hand: `GetAttributes()` once a part | 426 | 1.62 to 2.75 | nil | "far" | stored | nil |
| **Rivet**: a tag struct's fields | 318 | 1.13 to 1.25 | 50 | 50 | the build stops | the build stops |
| @rbxts/attribute 1.0.0: `new Attributes(part, defaults).Values` | 38 | 0.14 to 0.19 | 50 | "far" | never reaches the part | nil |
| the same, one defaults table for every part | 43 | 0.16 to 0.18 | | | | |
| @rbxts/attributes 1.0.0: a proxy table | 334 | 1.15 to 1.31 | nil | "far" | stored | nil |
| @rbxts/attribute-util 1.0.1: `getAttribute(part)(name)` | 466 | 1.59 to 1.83 | nil | "far" | stored | nil |
| @rbxts/strict-instances 1.0.0: `TypedAttributes` | 340 | 1.17 to 1.33 | nil | "far" | stored | nil |
| KashTheKing's Attributor: a proxy table | 335 | 1.13 to 1.31 | nil | "far" | stored | nil |
| KashTheKing's Predicates 0.2.3: `Combine { Attribute(name, type) }` | 1,937 | 7.05 to 8.16 | fails | fails | reads only | fails |
| @rbxts/zycore 2.8.1: `Attributes.get(part, name, guard)` | 388 | 1.43 to 1.52 | nil | nil | stored, read as nil | nil |
| @rbxts/attributes-validate 1.3.0: `validate`, then `GetAttribute` | 1,641 | 5.79 to 6.59 | fails | fails | checks only | fails |
| areshaistg's component: `Attributes = { range = t.number, ... }` | 380 | 1.42 to 1.53 | nil | "far" | stops | stops |
| Flamework components 1.3.2: `this.attributes` | 53 | 0.20 to 0.23 | 50, written onto the part | 50, written over "far" | stored | nil |
| Nevermore AttributeValue 14.43.0: `.Value`, with a default | 437 | 1.59 to 1.74 | 50, written onto the part | "far" | stored | 50, and the part gets `rnge = 50` |
| flamework-instance-parser 0.1.1: `parseInstanceTree` | 4,661 | 17.7 to 20.4 | fails | fails | reads only | fails |
| by hand: a Configuration's values, `cfg.range.Value` | 635 | 2.29 to 3.47 | stops | "far" | the NumberValue gets 0 | stops |
| @rbxts/conf 0.0.1: `get(name, type)` over a Configuration | 1,044 | 3.62 to 4.09 | nil | nil | adds a StringValue beside the NumberValue | nil |
| @rbxts/config 0.0.1: `Config.new(name, part).range` | 705 | 2.45 to 2.76 | nil | "far" | the NumberValue gets 0 | nil |

"Stored" means the part then holds `"far"` and a read gives `"far"`. The two forms by hand show what the libraries wrap. What each probe printed is in [bench/instances.out](bench/instances.out), the same in all three runs.

The same job in Flamework, as a person writes it, and in Rivet:

```ts
interface Attributes { range: number; team: string; armed: boolean }

@Component({ tag: "Turret", defaults: { range: 50, team: "red", armed: false } })
class Turret extends BaseComponent<Attributes, BasePart> {}

let sum = 0
for (const t of turrets) {
	if (t.attributes.armed && t.attributes.team === "red") sum += t.attributes.range
}
```
```rivet
fn red_range(turrets: [Turret]) -> number {
    var sum = 0.0
    for t in turrets {
        if t.armed and t.team == "red" {
            sum += t.range
        }
    }
    sum
}
```

What Rivet writes for `t.range`, and why it costs more than `GetAttribute`:

```lua
local function rivet_Turret_range(i: Instance): any
	local v = i:GetAttribute("range")
	if type(v) == "number" and v * 0 == 0 then
		return v
	end
	return 50
end
```

What the probes found, library by library:

- **@rbxts/attribute** reads every attribute into its defaults table and keeps that table as `Values` ([index.ts#L13](https://github.com/cmumme/rbxts-attribute/blob/9ed85962d883f5f48793b8c3a9a2a4a4874273a1/src/index.ts#L13)). Given one defaults table, every part reads the last part's values: the sum is 0. A write to `Values` changes the table, never the part.
- **strict-instances** writes its defaults onto the part as it is made ([TypedAttributes.ts#L6-L9](https://github.com/backslashkeys/strict-instances/blob/a1f3616fcdd4d666fd0262dedff4201b5fb2ae04/src/TypedAttributes.ts#L6-L9)): made with defaults on a part whose range is 7, the part then holds 50.
- **KashTheKing's Attributor**, called for every attribute as its README shows, gives `{}`: it takes `GetAttributes()`'s values as names ([init.luau#L48-L49](https://github.com/KashTheKing/library/blob/32376378c512a26ec0612cacd4d7031dfe33e3d2/packages/src/Attributor/init.luau#L48-L49)).
- **KashTheKing's Predicates**: `Attribute("armed", "boolean")` fails on a part whose `armed` is `false`.
- **attributes-validate** gets a list of types backwards: range 7 against `{"number", "string"}` fails, since the loop gives `false` when a type matches. Its message for `"far"` says "Expected attribute 'range' to exist, but it didn't" (`out/init.lua`, lines 49 to 52 and 71 to 72).
- **areshaistg's component** checks writes with t and names against its list ([init.lua#L13-L29](https://github.com/areshaistg/component/blob/3dbb6d1084bfe6b5ca0b10f82a85174979487c06/lib/init.lua#L13-L29)), but reads without a check: `"far"` comes back as `"far"`.
- **Flamework** checks each attribute with the guard its transformer writes. A part missing `range`, or holding `"far"`, gets the default written onto it. When another script later sets `"far"`, the guard fails and `this.attributes.range` keeps 7 while the part holds `"far"`.
- **Nevermore's AttributeValue** writes its default onto the part when the attribute is missing ([AttributeValue.lua#L86-L87](https://github.com/Quenty/NevermoreEngine/blob/3e652188c5edb92311bbf2147d1b4fccfc26c317/src/attributeutils/src/Shared/AttributeValue.lua#L86-L87)), so a misspelt name makes a new attribute.
- **Configuration values** stop on a missing name, as `cfg.range` does by hand; writing `"far"` to a NumberValue gives 0. conf adds a second value named `range`, a StringValue, and keeps reading the NumberValue's 7.

## Binding by a tag

The job: 1,000 parts in Workspace. Start the library with all 1,000 tagged already, then add the tag to all 1,000 and remove it, 9 times on a tag of its own. Each time is the code's own loop plus the callbacks after it, as ms for 1,000; the middle of 9. Then five probes, each on a new part: tagged and untagged in the same frame, destroyed while bound, moved to ServerStorage while bound, tagged in ServerStorage, and a Folder tagged.

| Form | start | add | remove | tagged and untagged at once | moved to ServerStorage | tagged in ServerStorage | a Folder tagged |
|---|---|---|---|---|---|---|---|
| by hand: `GetInstanceAddedSignal`, `GetTagged` | 1.5 | 1.5 | 1.2 | let go | bound | bound | bound |
| **Rivet**: `on Bound.added`, `on Bound.removed` | 2.1 | 1.8 | 1.9 | let go | bound | bound | never bound |
| Roblox: `CollectionService:CreateCollection("BasePart.tag", game)` | 3.9 | 3.4 | 4.1 | never bound | bound | bound | never bound |
| RbxUtil Component 2.4.10: `Component.new { Tag }`, `Start`, `Stop` | 2.4, a frame later | 2.1 | 4.5 | **left bound** | let go | never bound | bound |
| RbxObservers 1.0.0: `observeTag` | 1.0, a frame later | 1.8 | 3.1 | never bound | bound | bound | bound |
| @rbxts/roblox-observers 1.0.13: `observeTag` | 0.8, a frame later | 1.9 | 3.2 | never bound | bound | bound | bound |
| Nevermore Binder 14.52.0: `Binder.new(tag, constructor):Start()` | 1.8 | 1.9 | 1.6 | let go | bound | bound | bound |
| @rbxts/binder 6.0.0-ts.3: the same, typed | 1.6 | 1.8 | 1.5 | let go | bound | bound | bound |
| KashTheKing's Binder 0.6.3: `Binder.new(constructor, { Tags })` | 5.5 | 4.5 | 4.6 | never bound | bound | bound | bound |
| Praxis Binder: `Binder.new(tag, class)` | 1.7 | 2.0 | 2.8 | let go | bound | bound | bound |
| scoped-collection: `new(tag, { workspace })`, `start()` | 2.6 | 2.5 | 1.7 | let go | let go | never bound | bound |
| red-blox Collection (and @rbxts/redblox-ts 1.0.1, the same file) | 0.6 | 1.5 | 1.2 | let go | bound | bound | bound |
| areshaistg's component: `Component.Create`, `Register` | 1.2 | 1.8 | 1.4 | let go | bound | bound | bound |
| @rbxts/component 1.2.0: `@Component({ Tag })`, `TagComponent` | 13.5, a frame later | 1.6 | **269.7** | **left bound** | bound | bound | bound |
| Fabric 1.1.11 (@rbxts/fabric): a unit with a tag | 4.6 | 9.0 | 9.6 | **left bound** | bound | bound | bound |
| Flamework components 1.3.2: `@Component({ tag })`, `onStart`, `destroy` | 20.6 | 16.3 | 11.0 | let go | bound | never bound | never bound |
| Moonlets Wrapper 0.1.0: `Wrapper(construct):Tag(tag)` | 0.7 | 1.9 | 1.6 | let go | bound | bound | bound |
| @rbxts/zycore 2.8.1: `Tags.onAdded`, `Tags.onRemoved` | binds 0 of 1,000 | 1.6 | 1.3 | let go | bound | bound | bound |

A part destroyed while bound was let go in every form. Rivet's `on` connects as its file loads, so its start is the file loading again with 1,000 parts tagged: 2.1 ms, and all 1,000 bound.

The same in RbxUtil's Component and in Rivet:

```lua
local Turret = Component.new({ Tag = "Bound" })
function Turret:Start() bind(self.Instance) end
function Turret:Stop() unbind(self.Instance) end
```
```rivet
on Bound.added |b| { on_bind(b) }
on Bound.removed |b| { on_unbind(b) }
```

What the probes found:

- **Left bound.** RbxUtil's Component builds a component a frame after the tag comes ([init.luau#L447-L471](https://github.com/Sleitnick/RbxUtil/blob/5437776752daaeb2f6e43b23c03be2ee5af71a56/modules/component/init.luau#L447-L471)); when the tag goes first, there is no component yet to take down ([init.luau#L473-L477](https://github.com/Sleitnick/RbxUtil/blob/5437776752daaeb2f6e43b23c03be2ee5af71a56/modules/component/init.luau#L473-L477)), and the one built after runs on a part with no tag. @rbxts/component and Fabric end the same way.
- **Never bound.** Collections, both Observers and KashTheKing's Binder skip a part tagged and untagged at once. Nothing runs, and nothing is left.
- **Where.** RbxUtil's Component binds under Workspace and Players only ([init.luau#L178](https://github.com/Sleitnick/RbxUtil/blob/5437776752daaeb2f6e43b23c03be2ee5af71a56/modules/component/init.luau#L178)) and lets go when a part leaves; scoped-collection does the same under the roots it is given. Flamework checks its blacklist (ServerStorage, ReplicatedStorage and the Starter folders) once, when the tag comes ([components.ts#L224-L228](https://github.com/rbxts-flamework/components/blob/e1556fed10ff319d69d2a861491bf9dbc82792bd/src/components.ts#L224-L228)), so a part moved there stays bound. The rest, and the code by hand, bind anywhere. So does Rivet: a tagged template kept in ServerStorage runs a game's `on` code.
- **A Folder.** Rivet's `Bound: BasePart`, Collections' `BasePart.tag` and Flamework's instance guard turn the Folder down. The other 14 hand it to code written for a part.
- **Slow.** @rbxts/component gives each component its own `GetInstanceRemovedSignal` connection, which returns at once unless the part is its own ([TagComponent.ts#L20-L24](https://github.com/cmumme/rbxts-component/blob/6346e077721ac9a47381c886a65d81e2db3423cd/src/TagComponent.ts#L20-L24)): removing 1,000 runs a million callbacks. KashTheKing's Binder starts by going through `game:GetDescendants()` ([init.luau#L706-L710](https://github.com/KashTheKing/library/blob/32376378c512a26ec0612cacd4d7031dfe33e3d2/packages/src/Binder/init.luau#L706-L710)), so its start grows with the place, not the tag. zycore's `Tags.onAdded` is the added signal alone ([Tags.ts#L77-L79](https://github.com/zyrakia/zycore/blob/ca3c441d66fa8706747975f643f024ac56b25823/src/Tags.ts#L77-L79)): parts tagged before it are never seen.

## Checking named children

The job: 1,000 models in ServerStorage, each meant to hold a `Humanoid`, a `HumanoidRootPart` and maybe a `Head`. Every 50th has a Folder named `Humanoid`, every 100th has no root, every 10th no Head. Count the whole ones and those with a Head, and add up their health. The answer is 970 whole, 870 with a Head, health 49,900. Then five probes: a whole model, one with no Head, one whose `Humanoid` is a Folder, one with no root, and a whole one checked with the name misspelt `Humanod`.

| Form | µs, run 1 | to by hand, runs 1 to 3 | Humanoid a Folder | misspelt `Humanod` |
|---|---|---|---|---|
| by hand: `FindFirstChild` and `IsA` | 839 | 1 | turned down | turned down |
| by hand: names only, `m.Humanoid.Health` | stops | | taken | turned down |
| **Rivet**: `m as? Body` | 1,171 | 1.40 to 1.49 | turned down | the build stops |
| flamework-instance-parser 0.1.1: `parseInstanceTree<Body>` | 6,110 | 6.36 to 7.90 | turned down | turned down |
| t 3.2.1: `t.children { Humanoid = t.instanceIsA("Humanoid"), ... }` | 3,015 | 3.42 to 4.21 | turned down | turned down |
| KashTheKing's Predicates 0.2.3: `Combine { Child(name, class) }` | 2,269 | 2.60 to 3.12 | turned down | turned down |
| Praxis Child: `FromPathOptional(model, { name })` | stops | | taken | turned down |
| @rbxts/rquery 1.2.0: `UnreliablePath<Humanoid>(name, model)` | stops | | taken | turned down |
| QueryBuilder 0.2.7: `QueryDescendants("Model:has(> Humanoid#Humanoid):has(> BasePart#HumanoidRootPart)")` | 707 | 0.81 to 0.92 | turned down | turned down |

Every form took the whole model and the one with no Head, and turned down the one with no root. The three that check names only stop on the 50th model: `Health is not a valid member of Folder "ServerStorage.Bodies.Body50.Humanoid"`. A misspelt name turns a good model down in every form that runs, without a word; in Rivet the build stops:

```
error: `Body` has no child `Humanod`, and Model has no `Humanod`
 help: did you mean `Humanoid`?
```

QueryBuilder is the one form faster than by hand, since Roblox finds the models in the folder; the others check a list they are given. Chaining two `:Child` calls keeps only the last ([init.luau#L304-L308](https://github.com/notpoiu/QueryBuilder/blob/572d36e363ec579732f798a35d6833fac65f9aab/src/init.luau#L304-L308)): `Model`, `:Child(Humanoid#Humanoid)`, `:Child(BasePart#HumanoidRootPart)` gives `"Model > BasePart#HumanoidRootPart"`, so the bench writes the query with `fromOperation`.

Why Rivet costs 1.4 times the code by hand: `as? Body` looks up each child and checks its class, then `body.Humanoid` looks it up again.

```rivet
let body = m as? Body ?? continue
health += body.Humanoid.Health
```
```lua
local body = rivet_as_kids(m, rivet_kids_Body, false)
if body == nil then
	continue
end
health = health + rivet_child_sure(body, "Humanoid").Health
```

## The rest: read and not run

| Library | Why not run |
|---|---|
| @rbxts/query 1.1.2 | Deprecated on npm. `$(x)` wraps a number or a string and gives an Instance back as it is; its Humanoid, Sound and SoundGroup wrappers are never returned. Nothing in it types an attribute, a child or a tag. |
| Tesmi-Develop/shared-component-flamework | Its components extend Flamework's `BaseComponent`, whose attributes and tags ran above. What it adds is a component's state sent to clients through remotes, which needs players: pain 14's ground. |

FireTS/rbxts-flamework is `@flamework/core`, which ran under Flamework's components.

## Reliability

Read from each repository's history on 2026-12-14 by [scripts/reliability.py](scripts/reliability.py). Lines and tests are Luau lines outside and inside test folders, or TypeScript for the roblox-ts packages. Bug fixes are commits whose message says fix; npm downloads are the last month's. The large repositories (RbxUtil, Nevermore, KashTheKing's library, Praxis, red-blox's Util, Moonlets) are read for the folder that ran.

**Those that ran**

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | Notice | npm a month |
|---|---|---|---|---|---|---|---|---|---|---|
| [RbxUtil Component](https://github.com/Sleitnick/RbxUtil/tree/5437776752/modules/component) (`modules/component`) | 624 | 261 | MIT | 2026-11-20 | 5 | 6 | 8 of 42 | yes |  |  |
| [Sleitnick/RbxObservers](https://github.com/Sleitnick/RbxObservers) | 449 | 0 | MIT | 2026-08-11 | 11 | 4 | 5 of 55 | no |  | 724 |
| [@rbxts/roblox-observers](https://www.npmjs.com/package/@rbxts/roblox-observers) | npm only | | | 2026-02-09 (1.0.13) | | | | |  | 93 |
| [Nevermore Binder](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/src/binder) (`src/binder`) | 1,225 | 1,521 | MIT | 2026-12-11 | 94 | 5 | 38 of 319 | yes |  |  |
| [Nevermore AttributeValue](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/src/attributeutils) (`src/attributeutils`) | 628 | 781 | MIT | 2026-12-11 | 64 | 5 | 25 of 258 | yes |  |  |
| [memothelemo/rbxts-binder](https://github.com/memothelemo/rbxts-binder) | 323 | 77 | None; package.json says MIT | 2022-08-07 | 0 | 6 | 8 of 48 | yes |  | 148 |
| [KashTheKing Binder](https://github.com/KashTheKing/library/tree/32376378c5/packages/src/Binder) (`packages/src/Binder`) | 568 | 0 | MIT | 2026-09-26 | 4 | 2 | 0 of 4 | none |  |  |
| [KashTheKing Attributor](https://github.com/KashTheKing/library/tree/32376378c5/packages/src/Attributor) (`packages/src/Attributor`) | 86 | 0 | MIT | 2026-09-26 | 4 | 2 | 0 of 4 | none |  |  |
| [KashTheKing Predicates](https://github.com/KashTheKing/library/tree/32376378c5/packages/src/Predicates) (`packages/src/Predicates`) | 446 | 0 | MIT | 2026-09-28 | 6 | 2 | 1 of 6 | none |  |  |
| [Praxis Binder](https://github.com/MiaGobble/Praxis/tree/2e1d721e01/src/Packages/Binder) (`src/Packages/Binder`) | 154 | 0 | MIT | 2026-09-17 | 6 | 3 | 1 of 6 | no |  |  |
| [Praxis Child](https://github.com/MiaGobble/Praxis/tree/2e1d721e01/src/Packages/Child) (`src/Packages/Child`) | 38 | 0 | MIT | 2026-09-17 | 8 | 3 | 2 of 8 | no |  |  |
| [MarioChao/scoped-collection](https://github.com/MarioChao/scoped-collection) | 145 | 60 | MIT | 2026-11-17 | 3 | 1 | 0 of 3 | none |  |  |
| [red-blox Collection](https://github.com/red-blox/Util/tree/1722554b81/libs/Collection) (`libs/Collection`) | 27 | 0 | MIT (the folder's own) | 2023-06-06 | 0 | 1 | 2 of 4 | no |  |  |
| [AcurrzDev/rbxts-redblox-ts](https://github.com/AcurrzDev/rbxts-redblox-ts) | 105 | 0 | None; package.json says ISC | 2025-02-17 | 0 | 1 | 2 of 9 | none |  | 23 |
| [areshaistg/component](https://github.com/areshaistg/component) | 103 | 0 | MIT | 2024-01-22 | 0 | 1 | 0 of 12 | none |  |  |
| [cmumme/rbxts-component](https://github.com/cmumme/rbxts-component) | 79 | 4 | None; package.json says MIT | 2023-06-20 | 0 | 1 | 0 of 8 | none |  | 98 |
| [@rbxts/fabric](https://www.npmjs.com/package/@rbxts/fabric) | npm only | | | 2022-04-06 (1.1.11) | | | | |  | 100 |
| [rbxts-flamework/components](https://github.com/rbxts-flamework/components) | 812 | 0 | MIT | 2025-09-03 | 0 | 2 | 10 of 82 | none |  | 5,358 |
| [FireTS/rbxts-flamework](https://github.com/FireTS/rbxts-flamework) | 872 | 0 | MIT | 2025-09-03 | 0 | 3 | 10 of 120 | none |  | 11,762 |
| [Moonlets Wrapper](https://github.com/ImAvafe/Moonlets/tree/a2f46c2cfb/modules/Wrapper) (`modules/Wrapper`) | 97 | 30 | MIT | 2025-01-17 | 0 | 1 | 2 of 7 | no |  |  |
| [zyrakia/zycore](https://github.com/zyrakia/zycore) | 2,976 | 1,037 | MIT | 2022-06-16 | 0 | 3 | 73 of 324 | none |  | 420 |
| [cmumme/rbxts-attribute](https://github.com/cmumme/rbxts-attribute) | 32 | 0 | None; package.json says MIT | 2022-11-15 | 0 | 1 | 0 of 2 | none |  | 28 |
| [hero-ku/attributes](https://github.com/hero-ku/attributes) | 24 | 0 | MIT | 2021-09-24 | 0 | 1 | 1 of 2 | none |  | 34 |
| [jackTabsCode/attribute-util](https://github.com/jackTabsCode/attribute-util) | 25 | 0 | MIT | 2023-04-17 | 0 | 1 | 0 of 4 | none |  | 45 |
| [backslashkeys/strict-instances](https://github.com/backslashkeys/strict-instances) | 175 | 0 | None; package.json says ISC | 2022-10-05 | 0 | 1 | 0 of 3 | none |  | 29 |
| [@rbxts/attributes-validate](https://www.npmjs.com/package/@rbxts/attributes-validate) | npm only | | | 2022-04-06 (1.3.0) | | | | |  | 48 |
| [Fireboltofdeath/flamework-instance-parser](https://github.com/Fireboltofdeath/flamework-instance-parser) | 282 | 0 | None; package.json says ISC | 2025-04-22 | 0 | 1 | 0 of 3 | none |  | 35 |
| [zyrakia/rbxts-conf](https://github.com/zyrakia/rbxts-conf) | 152 | 0 | MIT | 2024-06-07 | 0 | 1 | 2 of 10 | none |  | 30 |
| [@rbxts/config](https://www.npmjs.com/package/@rbxts/config) | npm only | | | 2022-04-06 (0.0.1) | | | | |  | 23 |
| [shysolocup/rbxts-rquery](https://github.com/shysolocup/rbxts-rquery) | 138 | 11 | MIT | 2025-11-24 | 0 | 1 | 2 of 50 | no |  | 53 |
| [notpoiu/QueryBuilder](https://github.com/notpoiu/QueryBuilder) | 1,107 | 645 | MIT | 2026-06-30 | 4 | 1 | 6 of 39 | no |  |  |

**Read and not run**

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | Notice | npm a month |
|---|---|---|---|---|---|---|---|---|---|---|
| [@rbxts/query](https://www.npmjs.com/package/@rbxts/query) | npm only | | | 2023-10-25 (1.1.2) | | | | | deprecated on npm | 83 |
| [Tesmi-Develop/shared-component-flamework](https://github.com/Tesmi-Develop/shared-component-flamework) | 1,020 | 156 | MIT | 2025-12-03 | 0 | 2 | 18 of 71 | none |  | 593 |

The roblox-ts libraries ran from npm (@rbxts/attribute is cmumme's, @rbxts/attributes hero-ku's, @rbxts/binder memothelemo's, @rbxts/component cmumme's, @rbxts/conf zyrakia's), the Luau ones from the repository. Six have no license file and name one in package.json, which counts as their license, as in the notes before.

## So

1. **Keep tag structs as they are.** They are the only form here that refuses a wrong write and a misspelt name before the game runs, gives the default for a wrong value without writing over the designer's, and turns away an Instance of the wrong class. They cost 13 to 25% more than `GetAttribute`: 17 to 63 µs a frame, in the three runs, for a game reading three fields of 1,000 parts each frame.
2. **Say when a designer's value is wrong.** Rivet's read gives 50 for `"far"` without a word, so the mistake in Studio is never seen. A warning once per part and field, naming both, costs nothing on the fast path, which only reaches it when the type is wrong. No library does this; Flamework and Nevermore write over the value instead.
3. **Close the raw path.** `p.SetAttribute("range", "far")` builds. When the name is a literal and a tag struct has a field of that name, the value's type can be checked as the field's is.
4. **Keep the children `as?` found.** `body.Humanoid` after `as? Body` looks the child up again; holding what `as?` found in locals makes the form cost what the code by hand costs, 1.4 times less than now.
5. **Decide where `on Tag.added` binds.** Rivet binds anywhere, like the code by hand, so a tagged template in ServerStorage runs the game's code. RbxUtil's Component (under Workspace and Players) and scoped-collection (under the roots given) bind only there and let go when a part leaves; both are MIT. Flamework's check made once, when the tag comes, is the shape to avoid.
6. **No cached reads for now.** @rbxts/attribute and Flamework read at a fifth of the cost, and both are wrong in the probes: writes lost, values shared, a value kept stale. Flamework pays for it at the start, 14 times the code by hand. A cache waits for a game whose profile shows attribute reads.
7. **Binding needs nothing new.** Rivet's `on` is within 0.7 ms of the code by hand for 1,000 parts, handles every probe as its type says, and beats Collections, as [bench/tags](../bench/tags/README.md) found at 10,000.
