# Tables: every library in the collection for pain 6

Read on 2026-12-14. Pain 6: "One table type does everything: list, map and object. `#t` lies when a list has holes." The census ([census.md](census.md)) puts 34 projects under pain 6. 29 ran, each on the same job as its rivals, on Roblox and off it, beside the same job by hand and in Rivet. The other 5 were read; [the rest](#the-rest-read-and-not-run) says why each was not run.

The answer first:

- **Holes: every library either moves an item, loses one, or leaves a hole. Rivet refuses the hole when it compiles.** A map whose function gives `nil` for `"b"` over `a, b, c`: sift, llama, phantom, iter and R-unic's array move `c` to place 2; Freeze gives `#` 1 with `c` still at 3; TableUtil and OverHash's tableutil leave `nil` at 2; lazy-iterator and rust-classes lose `c`. A filter over a list with a hole at 2: sift, llama, OverHash's tableutil and rust-classes stop at the hole and lose `c`. In Rivet the same map does not build:

  ```rivet
  let out: [string] = []
  for n in names {
      out.push(if n == "b" { nil } else { n })
  }
  ```
  ```
  error: expected string, and this is string?
   help: it may be nil: handle that with `??`
  ```
  and `let out: [string?] = []` is refused too: `a list cannot hold nil, and this holds string?`.
- **List work: Rivet's loops cost what loops by hand cost; the libraries that filter and map cost 6 to 19% more, and iterator chains 1.7 to 6 times.** A scoreboard of 1,000 players on Roblox: by hand 163 µs, Rivet 166, TableKit 172, TableUtil 181, phantom 185, Freeze 187, sift 190, llama 194; lazy-iterator 276, iter 483, rust-classes 977, libopen-sortingby 1,087.
- **Queues: Rivet's `remove(1)` is as slow as Luau's `table.remove(q, 1)`, 2.7 times a list with a head index.** 10,000 in and out on Roblox: head index by hand 751 µs, collections' Ring 910, Rivet 2,027, by hand `table.remove` 1,911. The other five queue libraries take 1,688 to 3,199 µs.
- **Heaps: the heap by hand is the fastest; Rivet's, written the same way, costs 4% more on Roblox and runs 1.6 times faster natively.** 10,000 out and in on Roblox: by hand 3,438 µs, Rivet 3,571, Xuleos's BinaryHeap 4,534, collections' MinHeap 5,377, the two MinPriorityQueues 8,876 and 9,560 (they are sorted lists), noahwillcrow's heap 12,422, minheap 17,731. priorityqueue 3.1.0 stops on the first pop: each `enqueue` counts its item twice and its swap moves nothing.
- **Sets: Rivet's `Set[int]` costs what `{[id] = true}` costs and beats every library.** 174 µs on Roblox, by hand 179, sift 334, phantom 489, collections' SparseSet 611, distinct-array 734, llama 1,565.
- **State that is never changed: a new state per change costs 29 times a change in place, and a draft or a deep copy 24 to 50 times more again.** 1,000 changes to 1,000 entries on Roblox: in place by hand 57 µs, Rivet 61; a new state per change by hand (`table.clone`) 1,648, sift 1,742, remap 1,848, llama 2,203, Freeze 2,272, phantom 15,266; immut 39,487 and better-immut 46,411; a deep copy per change 70,335 to 81,820.
- **Two libraries stop on their own documented use.** R-unic's array 0.3.9 cannot sort what its `Map` or `Filter` gives: `Sort` sorts the list it holds in place, and that list is iter 0.1.4's frozen result. priorityqueue 3.1.0 stops as above.
- **Reliability is thin.** Of the 29 that ran, 10 have tests that CI runs: sift, TableUtil, collections, Bytebit's LinkedLists, StacksAndQueues and ReverseArray, LastTalon's linked-list, lazy-iterator, better-queue and rust-classes. 20 of the 23 with a repository had no commit in the last year; the newest is collections', on 2026-10-25. OverHash's tableutil, the most downloaded (10,753 a month), is archived.

How it was measured. Each library runs from its own code at the commit or npm version read, bundled with the job into one Luau file ([bench/README.md](bench/README.md)), off Roblox with Luau 0.750 (interpreted and native) and as one Luau execution task on the test place, built with `bundle.py --roblox --small`. Nothing is saved there. Each time is the middle of 9 runs of the job, as µs a run. Rivet's rows are the Luau that `rivet luau` writes at -O1 from [tables.rivet](bench/tables.rivet), at main `e765952`. Each form is written as its library's documentation shows. Every form's answer is checked against the form by hand; a wrong answer is not timed. After each form the bench checks that the players' list is as it was, and none changed it. The numbers are in [bench/tables.out](bench/tables.out).

## List work: the scoreboard

The job: 1,000 players, each with a name, a score and whether they are alive. Sum the 10 best scores of the living, find the first player with 990 or more, and make the list backwards. The answer is `9903, p210, p1000`.

| Form | µs on Roblox | interpreted | native |
|---|---|---|---|
| by hand: loops and `table.sort` | 163 | 232 | 214 |
| **Rivet**: `for`, `push`, `table.sort` | 166 | 230 | 215 |
| reverse-array 1.0.3: `reverseArray`; the rest by hand | 165 | 222 | 238 |
| array-utils 1.0.2: `slice`, `reverse`; the rest by hand | 167 | 222 | 230 |
| TableKit: `Filter`; the rest by hand | 172 | 263 | 241 |
| TableUtil (RbxUtil): `Filter`, `Map`, `Truncate`, `Reduce`, `Find`, `Reverse`; `table.sort` by hand | 181 | 255 | 248 |
| phantom 0.7.0: `filter`, `map`, `slice`, `reduce`, `findWhere`, `reverse`; `table.sort` by hand | 185 | 252 | 271 |
| tableutil 2.0.0 (OverHash): `Filter`, `Map`, `Reduce`, `Find`, `Reverse`; sort by hand | 185 | 272 | 248 |
| Freeze 0.1.4: `filter`, `map`, `sort`, `take`, `reduce`, `find`, `reverse` | 187 | 276 | 274 |
| sift 0.0.11: `filter`, `map`, `sort`, `slice`, `reduce`, `findWhere`, `reverse` | 190 | 270 | 273 |
| llama 1.1.1: the same as sift | 194 | 279 | 296 |
| lazy-iterator 1.0.5: `fromArray`, `filter`, `map`, `sort`, `take`, `reduce`, `find` | 276 | 436 | 394 |
| iter 0.1.4: `asMut`, `filter`, `map`, `collectArray`, `take`, `fold`, `find` | 483 | 693 | 687 |
| rust-classes 0.13.0: `Vec`, `iter`, `filter`, `map`, `take`, `fold`, `find`, `reverse` | 977 | 1,491 | 1,483 |
| libopen-sortingby 1.0.0: `sortingBy` for the sort; the rest by hand | 1,087 | 1,091 | 1,071 |
| array (R-unic) 0.3.9: `Array.new`, `Filter`, `Map`, `Sort`, ... | stops | stops | stops |

The same job in sift and in Rivet:

```lua
local alive = Array.filter(players, function(p) return p.alive end)
local scores = Array.map(alive, function(p) return p.score end)
local top = Array.slice(Array.sort(scores, byScore), 1, 10)
local sum = Array.reduce(top, function(acc, v) return acc + v end, 0)
local i = Array.findWhere(players, function(p) return p.score >= 990 end)
return sum, players[i].name, Array.reverse(players)[1].name
```

```rivet
fn top_sum(players: [Player]) -> int {
    let scores: [int] = []
    for p in players {
        if p.alive {
            scores.push(p.score)
        }
    }
    table.sort(scores, |a: int, b: int| a > b)
    var sum = 0
    for i in 1..10 {
        sum += scores[i]
    }
    sum
}
```

The library is shorter to write and 17% slower on Roblox; Rivet has no `filter`, `map`, `sort`, `reverse` or `find` on a list yet (language.md plans `.filter` and `.map`). The list libraries build a new list per step. The iterator libraries build an object per step and call through it for each item. libopen-sortingby's key function gives a table of keys, made again for each comparison.

What surprised:

- **phantom counts from 0, as TypeScript does.** `slice(scores, 0, 10)` takes the first 10 and `findWhere` gives 209 for the 210th player. Its own comment says `slice(array, 2, 3)` gives `{ 2, 3 }`; the code gives `{ 3 }`. Its `reverse` turns the list it is given around, as its comment says, so the form reverses a copy. The first run, before that copy, left every later form's players backwards.
- **R-unic's array cannot sort what its own `Map` gives.** `Map` and `Filter` keep iter's `collectArray` result ([init.luau#L156](https://github.com/R-unic/array/blob/bad95707073797e6920bfb001b9ae49da3aa1028/src/init.luau#L156)), which iter 0.1.4 freezes ([init.lua#L241](https://github.com/chriscerie/iter/blob/96e9623878457a48b8ca25a1d4d6f22874e07aa8/src/init.lua#L242)); `Sort` sorts the list it holds in place ([init.luau#L150](https://github.com/R-unic/array/blob/bad95707073797e6920bfb001b9ae49da3aa1028/src/init.luau#L150)), so it stops with `attempt to modify a readonly table`. On a list it was not given by `Map`, `Sort` changes the original. `Array.new` also checks every item's type.
- **iter freezes what it collects** unless the chain starts with `asMut()`, so the plain chain cannot be sorted after it.

## Queues

The job: a queue starts with 1,000 numbers; each of 100 frames puts 100 in and takes 100 out, 10,000 in all. The answer is the sum of what came out, `50005000`.

| Form | µs on Roblox | interpreted | native |
|---|---|---|---|
| by hand: a list with a head index | 751 | 1,245 | 1,196 |
| collections 0.1.0 (PRMS-magnet): a `Ring` of 1,100, `Push`, `Pop` | 910 | 1,571 | 1,368 |
| datastructures 1.0.12 (Xuleos): `Queue`, `Push`, `Pop` | 1,688 | 2,960 | 2,679 |
| by hand: `table.insert`, `table.remove(q, 1)` | 1,911 | 3,182 | 3,357 |
| better-queue 0.1.1: `enqueue`, `dequeue` | 1,979 | 3,527 | 3,237 |
| **Rivet**: `push`, `remove(1)` | 2,027 | 3,618 | 3,288 |
| linked-lists 1.0.4 (Bytebit): `SinglyLinkedList`, `pushToTail`, `popHeadValue` | 2,202 | 3,672 | 4,000 |
| stacks-and-queues 1.0.5 (Bytebit): `Queue`, `push`, `pop` | 2,683 | 4,661 | 4,404 |
| linked-lists 1.0.4 (Bytebit): `DoublyLinkedList` | 2,993 | 5,185 | 6,593 |
| linked-list 0.1.0 (LastTalon): `Push`, `Shift` | 3,199 | 5,050 | 7,426 |

`remove(1)` moves every item down, so its cost grows with the queue; with 1,000 waiting it is already 2.7 times a head index. The Ring is fixed in size: it holds numbers in a `buffer` by default and refuses, overwrites or stops when full (`OnFull`), here set to stop. datastructures and better-queue keep a head index, as the fastest form by hand does, and take 2.2 and 2.6 times as long. stacks-and-queues, both linked lists and LastTalon's make a table for each item.

## Heaps

The job: 2,000 keys in a heap; 10,000 times, take the lowest out and put it back larger. The answer is the sum of what came out, `140097134`.

| Form | µs on Roblox | interpreted | native |
|---|---|---|---|
| by hand: a binary heap in a list | 3,438 | 5,214 | 5,255 |
| **Rivet**: the same heap | 3,571 | 6,192 | 3,192 |
| datastructures 1.0.12 (Xuleos): `BinaryHeap`, `Push`, `Pop` | 4,534 | 6,765 | 6,404 |
| collections 0.1.0 (PRMS-magnet): `MinHeap`, `Push(key, value)`, `Pop` | 5,377 | 10,477 | 8,339 |
| datastructures 1.0.12 (Xuleos): `MinPriorityQueue` | 8,876 | 10,686 | 10,075 |
| data-structures 1.1.0 (howmanysmall): `MinPriorityQueue` | 9,560 | 11,605 | 11,007 |
| heap 1.0.0 (noahwillcrow): `Heap.min`, `push`, `pop` | 12,422 | 19,006 | 17,328 |
| minheap 0.1.1: `push(key, priority)`, `pop` | 17,731 | 27,985 | 27,458 |
| priorityqueue 3.1.0: `MinHeapPriorityQueue`, `enqueue`, `dequeue` | stops | stops | stops |

Rivet checks each read against the list's end, which costs it 4% on Roblox and 19% interpreted; natively it runs faster than the heap by hand, because Rivet writes the types (`key: number`) that native code uses. Both MinPriorityQueues are sorted lists: an insert searches, then `table.insert` moves the rest. minheap keeps one entry per key, so each number needs an id of its own. Xuleos's `BinaryHeap` is in the package's types but not in its `init.lua` ([src/init.lua](https://github.com/Xuleos/DataStructures/blob/6be944e6b6b8e6700d9e5b944d5f3d1f8f8156e6/src/init.lua)), so `import { BinaryHeap }` gives nil; the bench reaches it by its own module. priorityqueue's `enqueue` (out/init.luau in the npm package) adds 1 to its count twice, and its `swap`, compiled from a TypeScript swap, writes each item back where it was: the first `dequeue` reads past the end and stops with `attempt to index nil with 'index'`.

## Sets

The job: 10,000 ids from 1 to 2,000 with repeats; count how many ids have the next id in the set, and how many ids there are. The answer is `9995 hits, 2000 ids`.

| Form | µs on Roblox | interpreted | native |
|---|---|---|---|
| **Rivet**: `Set[int]`, `add`, `has`, `len` | 174 | 274 | 145 |
| by hand: `{[id] = true}` and a count | 179 | 458 | 296 |
| sift 0.0.11: `Set.fromArray`, `has`, `count` | 334 | 578 | 522 |
| phantom 0.7.0: `Set.fromArray`, `has`; count by hand | 489 | 932 | 740 |
| collections 0.1.0 (PRMS-magnet): `SparseSet`, `Add`, `Has`, `Count` | 611 | 961 | 980 |
| distinct-array 1.1.0: `create`, `has`, `push` | 734 | 1,306 | 1,120 |
| llama 1.1.1: `Set.fromList`, `has`; count by hand | 1,565 | 3,612 | 3,405 |

Rivet's set is the table by hand (`seen[v] = true`); its `len` counts once at the end, where the form by hand counts as it adds. distinct-array stops when the same value is pushed twice, so the form asks `has` first. SparseSet holds whole numbers only.

## State that is never changed

The job: 1,000 entries with a score each; 1,000 changes, each adding 1 to one entry. A form that makes a new state per change must leave the first state as it was. The answer is `sum 1000`, and `first state untouched: true` for the new-state forms.

| Form | µs on Roblox | interpreted | native |
|---|---|---|---|
| by hand: changed in place | 57 | 93 | 100 |
| **Rivet**: a struct in a map, changed in place | 61 | 75 | 78 |
| by hand: `table.clone` and a new entry | 1,648 | 3,221 | 2,816 |
| sift 0.0.11: `Dictionary.update` | 1,742 | 4,151 | 3,042 |
| remap 0.2.2: `Remap.update` | 1,848 | 4,096 | 4,448 |
| llama 1.1.1: `Dictionary.update` | 2,203 | 4,796 | 4,282 |
| Freeze 0.1.4: `Dictionary.update` | 2,272 | 4,763 | 4,361 |
| phantom 0.7.0: `Map.merge` | 15,266 | 24,671 | 24,212 |
| immut 0.4.4: `produce` | 39,487 | 343,656 | 319,562 |
| better-immut 0.3.0: `produce` | 46,411 | 198,695 | 201,338 |
| TableUtil (RbxUtil): `Copy(t, true)`, then changed | 70,335 | 239,664 | 259,682 |
| TableKit: `DeepCopy`, then changed | 74,700 | 397,924 | 390,993 |
| deepcopy 0.1.3: `deepCopy`, then changed | 81,820 | 284,770 | 291,443 |

Rivet has no form for a new state: a game holds one state and changes it. The libraries that copy one level (sift, remap, llama, Freeze) cost 6 to 38% more than `table.clone` by hand. immut copies one level too, then visits every key of each table it copied when the draft is finished. Off Roblox the drafts and deep copies run 3 to 9 times slower than on Roblox, the rest 1.6 to 2.4 times.

## Holes: what `#` says

Two probes per library. The map gives `nil` for `"b"` over `{ "a", "b", "c" }`. The filter keeps everything of a list with a hole at 2, made as `table.create(3)` with `[1] = "a"` and `[3] = "c"`. Each cell is `#` of the result, then its places 1 to 3. The same on Roblox and off it.

| Form | map, `nil` for `"b"` | filter, hole at 2 |
|---|---|---|
| by hand: a loop with `table.insert` | `#2: a, c, nil`, c moved | `#2: a, c, nil` |
| by hand: a loop with `out[i] = ` | `#1: a, nil, c`, `#` wrong | `#2: a, c, nil` |
| sift | `#2: a, c, nil`, c moved | `#1: a, nil, nil`, c lost |
| llama | `#2: a, c, nil`, c moved | `#1: a, nil, nil`, c lost |
| Freeze | `#1: a, nil, c`, `#` wrong | `#2: a, c, nil` |
| phantom | `#2: a, c, nil`, c moved | `#2: a, c, nil` |
| TableUtil (RbxUtil) | `#3: a, nil, c`, a hole | `#2: a, c, nil` |
| tableutil (OverHash) | `#3: a, nil, c`, a hole | `#1: a, nil, nil`, c lost |
| TableKit | no map | `#2: a, c, nil` |
| iter | `#2: a, c, nil`, c moved | `#2: a, c, nil` |
| lazy-iterator | `#1: a, nil, nil`, c lost | `#2: a, c, nil` |
| array (R-unic) | `#2: a, c, nil`, c moved | `#2: a, c, nil` |
| rust-classes | `#1: a, nil, nil`, c lost | `#1: a, nil, nil`, c lost |

sift's and llama's filter walk with `ipairs`, which stops at the first hole ([filter.lua#L34](https://github.com/csqrl/sift/blob/3f2a0f435965bddca008e620f8bdddb655e84ea7/src/Array/filter.lua#L34)). No library refuses the hole or says it found one. A moved `c` is worse than it looks: a list that should line up with another (names beside scores) now does not, and nothing stops. In Rivet a list's item type cannot be optional, `list[i] = v` writes only a place that holds a value (decisions.md, 2026-12-14), and a map that may leave places empty is `[int: T]`, so `len()` on a list is always right.

## The rest: read and not run

| Library | Why not run |
|---|---|
| @rbxts/tableutil2 1.0.2 | A placeholder: its only export is `makeHello`. |
| @rbxts/lua-table-utils 1.2.0 | Helpers for roblox-ts to pass Luau's many values (`Unpacker`, `Injector`, `LuaDispose`), not tables of data. |
| quamatic/fenwick-tree | Prefix sums over a list that changes; no other project in the collection does it, so there is no rival to time it against. |
| shrjrd/rbxts-graph-data-structure | A graph with edges, walks and shortest paths; no rival in the collection. |
| FireTS/rbxts-priority-map | A map that holds many values per key, ordered by priority; no rival in the collection. |

## Reliability

Read from each repository's history on 2026-12-14 by [scripts/reliability.py](scripts/reliability.py). Lines and tests are Luau lines outside and inside test folders, or TypeScript for the roblox-ts packages. Bug fixes are commits whose message says fix; npm downloads are the last month's.

**Those that ran**

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | Notice | npm a month |
|---|---|---|---|---|---|---|---|---|---|---|
| [csqrl/sift](https://github.com/csqrl/sift) | 1,464 | 2,078 | MIT | 2025-03-12 | 0 | 8 | 2 of 40 | yes |  |  |
| [tacheometry/rbxts-llama](https://github.com/tacheometry/rbxts-llama) | 2,073 | 0 | None; package.json says MIT | 2022-04-14 | 0 | 1 | 0 of 9 | none |  | 121 |
| [duckarmor/Freeze](https://github.com/duckarmor/Freeze) | 1,369 | 1,425 | MIT | 2023-05-27 | 0 | 2 | 2 of 28 | none |  |  |
| [@rbxts/phantom](https://www.npmjs.com/package/@rbxts/phantom) | npm only | | | 2024-10-21 (0.7.0) | | | | |  | 217 |
| [TableUtil](https://github.com/Sleitnick/RbxUtil/tree/5437776752/modules/table-util) (`modules/table-util`) | 767 | 397 | MIT | 2024-12-10 | 0 | 6 | 5 of 26 | yes |  |  |
| [tableutil](https://github.com/OverHash/Roblox-TS-Libraries/tree/8a3ce46001/tableutil) (`tableutil`) | 245 | 0 | None; package.json says Apache-2.0, ISC, MIT, mpl-2.0 | 2021-05-12 | 0 | 1 | 1 of 10 | none | archived | 10,753 |
| [ffrostflame/TableKit](https://github.com/ffrostflame/TableKit) | 158 | 98 | MIT | 2024-03-13 | 0 | 4 | 2 of 17 | none |  |  |
| [R-unic/array](https://github.com/R-unic/array) | 270 | 0 | MIT | 2023-10-23 | 0 | 2 | 11 of 32 | none |  |  |
| [@rbxts/array-utils](https://www.npmjs.com/package/@rbxts/array-utils) | npm only | | | 2025-03-19 (1.0.2) | | | | |  | 47 |
| [Bytebit-Org/roblox-ReverseArray](https://github.com/Bytebit-Org/roblox-ReverseArray) | 9 | 25 | MIT | 2022-04-05 | 0 | 1 | 2 of 14 | yes |  | 136 |
| [chriscerie/iter](https://github.com/chriscerie/iter) | 419 | 437 | MIT | 2023-09-20 | 0 | 1 | 1 of 19 | no |  |  |
| [R-unic/rbx-lazy-iterator](https://github.com/R-unic/rbx-lazy-iterator) | 518 | 379 | None; package.json says ISC | 2025-05-31 | 0 | 1 | 2 of 11 | yes |  | 72 |
| [Dionysusnu/rbxts-rust-classes](https://github.com/Dionysusnu/rbxts-rust-classes) | 1,607 | 668 | MPL-2.0 | 2024-09-19 | 0 | 3 | 42 of 232 | yes |  | 633 |
| [@rbxts/libopen-sortingby](https://www.npmjs.com/package/@rbxts/libopen-sortingby) | npm only | | | 2025-03-03 (1.0.0) | | | | |  | 23 |
| [Bytebit-Org/roblox-StacksAndQueues](https://github.com/Bytebit-Org/roblox-StacksAndQueues) | 60 | 206 | MIT | 2022-04-05 | 0 | 1 | 1 of 18 | yes |  | 136 |
| [Bytebit-Org/roblox-LinkedLists](https://github.com/Bytebit-Org/roblox-LinkedLists) | 1,317 | 1,729 | MIT | 2022-04-05 | 0 | 1 | 15 of 76 | yes |  | 110 |
| [LastTalon/linked-list](https://github.com/LastTalon/linked-list) | 132 | 367 | MIT | 2023-08-11 | 0 | 1 | 3 of 14 | yes |  |  |
| [R-unic/better-queue](https://github.com/R-unic/better-queue) | 30 | 61 | None; package.json says ISC | 2025-04-14 | 0 | 1 | 3 of 10 | yes |  | 35 |
| [Xuleos/DataStructures](https://github.com/Xuleos/DataStructures) | 1,334 | 0 | MIT | 2022-05-26 | 0 | 2 | 0 of 20 | none |  | 89 |
| [PRMS-magnet/collections](https://github.com/PRMS-magnet/collections) | 2,646 | 5,763 | MIT | 2026-10-25 | 33 | 1 | 10 of 33 | yes |  |  |
| [noahwillcrow/roblox-ts_heap](https://github.com/noahwillcrow/roblox-ts_heap) | 71 | 222 | MIT | 2026-01-24 | 1 | 1 | 0 of 1 | none |  | 21 |
| [@rbxts/priorityqueue](https://www.npmjs.com/package/@rbxts/priorityqueue) | npm only | | | 2025-01-28 (3.1.0) | | | | |  | 84 |
| [glomdom/minheap](https://github.com/glomdom/minheap) | 65 | 0 | BSD | 2025-04-08 | 0 | 1 | 3 of 12 | none |  | 55 |
| [howmanysmall/data-structures](https://github.com/howmanysmall/data-structures) | 1,304 | 155 | MIT | 2024-04-01 | 0 | 2 | 0 of 5 | none |  | 389 |
| [noahwillcrow/roblox-ts_distinct-array](https://github.com/noahwillcrow/roblox-ts_distinct-array) | 271 | 487 | MIT | 2026-01-28 | 7 | 1 | 0 of 7 | none |  | 29 |
| [littensy/remap](https://github.com/littensy/remap) | 97 | 0 | MIT | 2024-06-13 | 0 | 4 | 2 of 12 | none |  | 1,033 |
| [Scyfren/immut](https://github.com/Scyfren/immut) | 191 | 349 | MIT | 2023-06-15 | 0 | 5 | 7 of 79 | no |  | 478 |
| [@rbxts/better-immut](https://www.npmjs.com/package/@rbxts/better-immut) | npm only | | | 2024-09-15 (0.3.0) | | | | |  | 97 |
| [@rbxts/deepcopy](https://www.npmjs.com/package/@rbxts/deepcopy) | npm only | | | 2023-09-22 (0.1.3) | | | | |  | 82 |

**Read and not run**

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | Notice | npm a month |
|---|---|---|---|---|---|---|---|---|---|---|
| [@rbxts/tableutil2](https://www.npmjs.com/package/@rbxts/tableutil2) | npm only | | | 2023-09-22 (1.0.2) | | | | |  | 44 |
| [@rbxts/lua-table-utils](https://www.npmjs.com/package/@rbxts/lua-table-utils) | npm only | | | 2022-04-06 (1.2.0) | | | | |  | 38 |
| [quamatic/fenwick-tree](https://github.com/quamatic/fenwick-tree) | 94 | 85 | MIT | 2024-12-18 | 0 | 2 | 0 of 8 | none |  | 46 |
| [shrjrd/rbxts-graph-data-structure](https://github.com/shrjrd/rbxts-graph-data-structure) | 735 | 750 | MIT | 2026-02-22 | 1 | 18 | 25 of 236 | none |  | 22 |
| [FireTS/rbxts-priority-map](https://github.com/FireTS/rbxts-priority-map) | 128 | 0 | Apache-2.0 | 2021-04-10 | 0 | 1 | 1 of 7 | none |  | 53 |

The libraries that ran come from npm where a roblox-ts package exists (sift, llama, phantom, OverHash's tableutil and the rest under `@rbxts/`), and from the repository otherwise (Freeze, TableUtil, TableKit, R-unic's array, iter at 0.1.4, which the array's lock file pins, LastTalon's linked-list, collections).

## So

1. **Keep lists that cannot hold `nil`.** It is the whole of pain 6's second half, and no library in the collection answers it: each one moves, loses or hides an item at a hole without a word.
2. **When `.filter` and `.map` are built, write them as the loop by hand.** The library forms cost 6 to 19% more on Roblox and the iterator chains 1.7 to 6 times. A chain should compile to one loop with `push`, as `retain` already does, so the short form costs what the scoreboard by hand costs. `sort` with a key, `reverse` and `find` fit the same way. phantom shows what to avoid: counting from 0 in a language that counts from 1.
3. **A queue needs its own form.** `remove(1)` is 2.7 times a head index at 1,000 waiting, and worse as the queue grows. A list with a head index (or the Ring's buffer for numbers, collections is MIT) is the fastest form here; a `Queue[T]` with `push` and `pop` could compile to it.
4. **Heaps and sets need nothing new now.** Rivet's heap, written as a person writes it, is within 4% of the fastest; `Set[int]` beats every library. A `Heap[T]` waits for a game that needs one; Xuleos's `BinaryHeap` (MIT) is the fastest library to port.
5. **No immutable form for now.** A game's state changes in place, at 61 µs for 1,000 changes. If screens ever need a new state per change, copy one level, as sift and remap do, never a draft or a deep copy: those cost 24 to 50 times the one-level copy.
