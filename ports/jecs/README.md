# Port: jecs's archetype table and query walk

The queue's row port-jecs-query, as [research/real-code/](../../../research/real-code/README.md), "How a port runs", says. Done 2026-12-13 on main at ca9a6881, with Luau 0.750.

**In one line:** the piece ports, runs and prints what jecs prints at every level; it is 96% of the speed of its own careful hand form; and writing it hurt in nine places, each sorted into the queue below.

**Since 2026-12-13, pool-key:** the port was written in shared-mut's meaning, and pool-key, how values are shared since that day, refused it in 88 places. Pool-key's finishing work moved it the same day ([../../../sketch/stages/1-wave-step/sharing/finish/](../../../sketch/stages/1-wave-step/sharing/finish/README.md), "2"): it compiles under pool-key's check, prints the same, and 155 of its 363 lines changed, each marked `[one owner]`. Its step takes 1.7 times shared-mut's port's time interpreted and 1.5 times native, and it is 83.2% and 89.1% of its own hand form. The numbers below, under "Speed", are shared-mut's port's, from the first timing; the port as it was is kept in [bench/shared-mut/](bench/shared-mut/query.rivet), and `bench.py` times both.

## What is here

| File | What it is |
|---|---|
| [original/jecs.luau](original/jecs.luau), [original/LICENSE](original/LICENSE) | jecs unchanged, at commit `6a5ef656fb` (2026-12-04) of [Ukendio/jecs](https://github.com/Ukendio/jecs), MIT |
| [drive.luau](drive.luau) | Drives the original through its own API: 300 entities, all with a position, every second with a velocity, every third with health; four steps that move what has a velocity (`world:set` in the walk, as jecs's users write it) and wear down health where there is no velocity; then each walk counted, summed and hashed in the order it runs |
| [query.rivet](query.rivet) | The piece in Rivet, with the same driver at its bottom: the entity index, component records, archetypes made and found by their ids, the edges that cache a move, the row's move, `set`, `get`, which archetypes a query matches, and the walk. Each function names the jecs lines it ports. Left out, as the walk here meets none of them: pairs and wildcards, tags, hooks, components that don't fragment, inherited components, deleting, ranges and generations |
| [store.rivet](store.rivet) | The same work in Rivet's own store of entities (`component`, `spawn`, `query(…)`, stage 1's pick), for the speed beside it |
| [bench/](bench/bench.py) | The timing: `bench.py`, its output `bench.out`, `hand.luau`, the port's hand form in pool-key's meaning, written by `hand.py`, and in `shared-mut/` the port and its hand form as they were |
| [found/](found/) | Two holes in the compiler the port met, each as a file that shows it |

`python3 tools/test.py tests/ports` runs it: `query.rivet` and `store.rivet` at each of Luau's levels and each of Rivet's, and the original at each of Luau's, all printing the same (`store.rivet` prints the counts and sums only, see "Where it hurt", item 9). 3 cases, all pass.

The Rivet piece is 371 lines; the jecs functions it ports are 1,137, since each carries the cases left out, and jecs writes its walk nine times (item 6).

## Speed

Shared-mut's port, timed on 2026-12-13 before pool-key moved it (pool-key's port is timed in [the finishing work's note](../../../sketch/stages/1-wave-step/sharing/finish/README.md); `bench.out` is now that run). `python3 tests/ports/jecs/bench/bench.py 7`: 50,000 entities, 20 steps, each form alone in its own process, taking turns, seven full runs; the middle of the runs, with a 95% interval by resampling ([bench/bench.out](bench/bench.out)). Nanoseconds an entity a step.

| Form | Interpreted | Native |
|---|---|---|
| jecs, the original | 96.1 | 61.7 |
| The port, as the compiler writes it | 90.3 | 53.0 |
| The port by hand ([bench/hand.luau](bench/hand.luau)) | 87.1 | 50.9 |
| The same work in Rivet's own store | 8.3 | 5.3 |

- **The port against its own bar: 96.5% interpreted (93.2 to 98.3) and 96.0% native (94.0 to 98.2).** Both intervals are below 100%, so the compiler's Luau is short of careful Luau of the same meaning, by about 4%. The hand form is the compiler's Luau with six checks taken out that a careful writer proves never fire, every other check kept word for word: `i - 1` after `i > 0`; `lastArchetype + 1`, bounded by the test against the list's length below it; `compatible[lastArchetype]` read after that test; `entities[row]` read at a place from 1 to the list's length, in a list changed only by `add` and `swapRemove`; `ids[k]` inside the branch that knows the count of ids; and the `type(entity)` guard around `entity % ENTITY_MASK` written in place, where `entity` is an `int`. Item 8 below.
- **The port against jecs is not the same work.** The port is faster than jecs (106.5% and 116.3% of jecs's speed) because it leaves out what jecs's `set` also does: hooks, pairs, components that don't fragment. jecs is the bar only for the work it does, so this is no lead for Rivet.
- **Rivet's own store does the same game work eleven times faster than jecs** (1,153% and 1,157%). It knows each mix of components when it compiles, so a walk writes the field in place, with no entity index, no `set` and no archetype found while the game runs. That is a different form, not a port: it can't add a component to an entity that exists, nor walk "without" one (item 9), and those are what jecs's archetype table is for. It is evidence beside stage 1's entities pick, not a lead on any pick.

## Where it hurt

Each with the two versions side by side and where it went in [the queue](../../../sketch/queue.md). The marks are the ones beside the lines in `query.rivet`.

**1. No `while`.** [while] Rivet has no loop on a condition. The walk's "find the next archetype with rows" is a range far past any count, left with `break`.

```
-- jecs                                   -- Rivet
while e == nil do                         'find: for _ in 1..=ENTITY_MASK
                                              if i > 0 then break 'find end
```
Queue: "No stage needs it yet", until a stage's game loops on a condition.

**2. A function's type can't be written.** [fn] No `fn(…): …` type, so jecs's `query.next` can't be a field of `Query`, and `iter`, which gives back a function, has no result type. Queue: Stage 4, which finishes functions (area 6).

**3. A `for` takes at most two names.** [three]

```
-- jecs                                   -- Rivet
for e, p, v in world:query(P, V) do       let next = iter(newQuery(world, [position, velocity]))
    world:set(e, P, p + v * DT)           'walk: for _ in 1..=ENTITY_MASK
end                                           let e, p, v = next()
                                              if e == nil then break 'walk end
                                              set(world, e, position, p + v * DT)
                                          end
```
Two names (`for (e, h) in iter(…)`) compile. Queue: Stage 5, which finishes collections (area 8).

**4. No generic types.** [any] A column holds any value, `[any]` where jecs writes `{ T }` for each component. A value read back is given its type by a `let` that checks nothing, so a column holding something else would stop in Luau's words, not Rivet's:

```
let p: Vector3 = value                    -- Luau: local p = value
```
and `value as Vector3` is refused (`as` takes only an instance). Queue: Stage 5, which takes generic code (area 7).

**5. `component` and `query` are words of Rivet's.** [word] They are its store's words, so a library can't name its functions so: `world_component` is `newComponent` here and `world_query` is `newQuery`. Reading them after `.` from a Luau library is fine. Queue: Stage 4, whose game declares modules' names and calls a community library.

**6. No way to give back a count of values not known.** [many] jecs writes one `next` for each count of ids, nine by hand (500 lines), since Luau can't; Rivet can't either, so the port writes three. Queue: Stage 5, beside generic code.

**7. Two holes in the compiler**, each a file in [found/](found/):

- [found/several-or-nil.rivet](found/several-or-nil.rivet): a function that gives two values in one `return` and `nil` in another is typed as giving two values, neither absent. `b + 1` compiles, and stops in Luau with "attempt to perform arithmetic (add) on nil and number", naming a line of the Luau. With one value, the same function is `int?` and `b + 1` is refused. Queue: Stage 4, with functions' types.
- [found/list-get.rivet](found/list-get.rivet): `xs.get(1)` on a list compiles to `xs.get(1)`, which stops in Luau with "attempt to call a nil value". Refused at compile time since 2026-12-13 (list-methods, `tests/types/collection-call-refused.rivet`).

**8. About 4% slower than careful Luau of its meaning**, from six checks the compiler doesn't prove away (above, "Speed"). The proofs are of one family with take-out-proof's (a count of a list's walk can't pass 2^52). Queue: "No stage needs it yet", beside take-out-proof, until a stage's step meets one of these forms.

**9. Rivet's own store can't do what jecs's table is for** (`store.rivet`): [without] `query(…)` has no "without", so the entities with health and no velocity carry a component of their own, `resting`; [kinds] a `spawn` names its components where it is written, so each mix is a `spawn` of its own (four here), and no component is added to an entity that exists; [order] a walk goes table by table in the order the file first writes each `spawn`, where jecs walks archetypes in the order they were made, so the store prints counts and sums and not the walk's hash. Queue: Stage 5, whose buffs stack and run out, which is adding and taking off a component.

Not an item: a body on its `if`'s line is only a guard (17 C and 18 A, sure), so `if ids.len() >= 1 then col0 = … end` is three lines in Rivet, six times in `iter`. A settled answer, and one the owner answered sure; counted here, not marked for going back.

## What this shows about the starting sheet

Nothing new. The port against jecs was read as the sheet's speed target reads idiomatic Luau, as the first bar, and found to be different work; the share that counts is against the port's own careful hand form, as limit 3 reads a bar.
