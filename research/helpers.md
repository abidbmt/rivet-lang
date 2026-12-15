# A thin standard library: every library in the collection for pain 58

Read on 2026-12-15. Pain 58: "The standard library is thin, so every project writes its own helpers". The sort of the projects no pain covered ([pains/new/projects.tsv](pains/new/projects.tsv)) files 27 under it, the most of any new pain. A scan of all 1,058 projects ([scripts/helpers.py](scripts/helpers.py), [out/helpers.tsv](out/helpers.tsv)) finds 293 that write one of nine helpers for themselves, 16 of the 25 games among them. 31 libraries do one of the nine jobs, Alloy's own standard library among them; each is run on the same jobs beside Luau's and Roblox's own, the job by hand and the job in Rivet, off Roblox and on Roblox. The rest are read.

The nine jobs: copy a player's save, compare two saves, lerp, round to places, the strings (split, trim, starts-with, ends-with, pad), sort a scoreboard, show a save as text, shuffle, and a weighted pick.

The answer first:

- **Every sort but Rivet's swaps tied scores, and Rivet's turns ties around when given `>=`, without a word.** The nine sorts built on `table.sort`, Alloy's among them, swapped 446 of 999 tied pairs on a board of 1,000, and each that takes a function stopped on `a.score >= b.score` with "invalid order function for sorting". Rivet's `list.sort` keeps ties in join order; given `>=` it swaps 900 of 999 and goes on. R-unic's array sorts with its own quicksort, which swaps ties and runs on `>=`. Three sort the list given as well as giving it back: R-unic's, zycore's and Alloy's. No project's Luau gives `table.sort` a `>=`: Luau stops on it.
- **Roblox's own `Random:Shuffle` is right and the cheapest, and three of the nine shuffle libraries are wrong.** Roblox's shuffles 1,000 in 15.6 µs, the next (Alloy's) in 33.0, the loop by hand in 52.6. On Roblox, sift's `Array.shuffle` gave the same order in all 60,000 shuffles: it seeds `Random.new(os.time() * #array)` at each call, so every shuffle within a second is the same. Off Roblox the bench's stand-in ignores the seed, and sift looked right. array-utils never gives back the order it was given, since it shuffles again until something moves; tool_pack's never gives 2, 3, 1 and holds an item twice in 16.8% of shuffles. The rest, Rivet's Fisher-Yates among them, give each order 16.2 to 17.0% of the time. Rivet compiles `dice.Shuffle(list)` already; its stand-in server, where `rivet test` runs, has no `Shuffle`.
- **Only `math.lerp` is exact at both ends; every lerp written out is off at one.** `a + (b - a) * t` (by hand, Nevermore, tool_pack, @rbxts/math) gives 0.89999999999999991 for lerp(0.2, 0.9, 1); `a * (1 - t) + b * t` (mathcat) gives 0.10000000000000002 between 0.1 and 0.1. All cost the same, 22.6 to 24.5 µs a 1,000 on Roblox. The collection writes the first form out 375 times in 70 projects and calls `math.lerp` 80 times in 25. Harbor writes it out.
- **Rounding to places: `math.round(x * 10 ^ n) / 10 ^ n` is as written on 6 of 7, and of the libraries only mathcat's matches it.** All seven ways give 1 for 1.005 to 2 places, since the number Luau holds is a little under 1.005. Four give -2 for -2.5: `math.floor(x + 0.5)` by hand, Nevermore, luau-polyfill and jsnatives. Nevermore and @rbxts/math multiply by 0.1 at the end and give 0.30000000000000004; jsnatives' `toFixed` gives "2" for 2.5; zycore's `truncate` and round-towards-zero cut. Rivet's is 49.9 µs a 1,000 on Roblox against 42.6 by hand: it checks that `math.round` gave a whole number.
- **Strings: Rivet's are right on all 13 checks at Luau's own cost; Luau's own ends-with is wrong for "", and patterns by hand stop on `[`.** luau-polyfill and Alloy are right too, at 4.6 and 1.3 times the cost (3,351 and 936 µs to split and trim 1,000 lines on Roblox, against 733). jsnatives splits "a.b.c" on "." into six empty strings, since it finds the separator as a pattern; string-utils pads "1234" to "12341234"; zycore's and Nevermore's ends-with say no for "". phantom's `String` doesn't start: its types export it and its Luau doesn't.
- **A copy written out for the save's type is the cheapest, and the libraries differ on what a game would meet.** Rivet's copy, written with `copy()` and `map`, costs 201 µs on Roblox for a save of 1,000 items; the libraries 290 (sift) to 2,048 (jsnatives), by hand 263. Only Nevermore and the two object-utils keep a table held twice as one table and copy a save that holds itself; every other stops with "stack overflow". Six lose an item's metatable.
- **A compare written out costs 2.5 times less than by hand and 2.7 to 217 times less than the libraries.** Rivet's field-by-field compare costs 136 µs on Roblox, by hand 335, object-utils 369, Alloy 380, the rest 1,910 to 29,540 (deep-equal, the only one that compares saves that hold themselves). All are right on the six checks they can be given.
- **Showing a save: Rivet's `"{save}"` gives all of it, strings quoted, the same in any order, in 1,589 µs on Roblox.** `JSONEncode` costs 382 but shows keys in the order the table holds them and stops on a save that holds itself; luau-polyfill and jsnatives cut what is two tables deep to `[Object]`; TableKit shows one level; repr and Alloy are right at 33,504 and 4,864 µs; Nevermore's `stringify` costs 403 ms and, like the one by hand, runs out of memory on a save that holds itself.
- **Every weighted pick is right, 70/20/10/0 over 100,000 picks; the one by hand is the cheapest.** Harbor's, written in Rivet, costs 0.23 µs a pick of 10 on Roblox, by hand 0.21; Nevermore 0.38, luau-rng 0.44, tool_pack 1.74, zycore 2.28, citrate 3.99.
- **Rivet takes four asks:** `rivet check` warns on `>=` or `<=` in a sort's function; a lerp written out warns, and `rivet fix` writes `math.lerp`; `rivet.random`'s `pick` replaces harbor's, cove's and gavel's own; and Rivet's stand-in server gains `Random:Shuffle`, which docs/style.md names for a shuffle. Copy, compare, rounding, strings and show stay as Rivet writes them: they are right, and no game of ours needs more.

How it was measured. [bench/helpers.luau](bench/helpers.luau) builds a player's save (1,250 coins, a level, a name, settings, 1,000 items with two tags each, 100 quests), a board of 1,000 players with scores of 0 to 99, and the strings and numbers each check needs. Each library is used as its README uses it, through one adapter a job. Each check has a known answer; a version that doesn't start, or has no function for a job, is not timed for it. A cost is the middle of 9 runs. Off Roblox it runs in Luau 0.750, interpreted (`-O2`) and native (`--codegen -O2`), on a shared cloud machine of 4 cores; on Roblox 0.751 in two Luau execution tasks ([bench/helpers.sh](bench/helpers.sh)), since all of it is over Roblox's limit of 1 MB a script. A cost on Roblox moves between runs by up to a third (the shuffle by hand took 38.4 µs in one run, 52.6 in this one), so a gap smaller than that is read as none. A save that holds itself is shown by each version in a Luau process of its own, with 1 GB and 60 seconds, since two versions fill the memory. Rivet's is [bench/helpers.rivet](bench/helpers.rivet), compiled at -O1. Its copy is written for the save's type, and its sort and shuffle as a game would write them:

```rivet
fn copy_save(save: Save) -> Save {
    let copy = save.copy()
    copy.settings = save.settings.copy()

    copy.items = save.items.map(|item| {
        let new = item.copy()
        new.tags = item.tags.copy()
        new
    })

    copy.quests = [:]

    for (key, quest) in save.quests {
        copy.quests[key] = quest.copy()
    }

    copy
}

fn sort_scores(players: [Player]) -> [Player] {
    let sorted = players.copy()
    sorted.sort(|a, b| a.score > b.score)
    sorted
}

fn shuffle(list: [int], dice: Random) -> [int] {
    let out = list.copy()
    var i = out.len()

    while i > 1 {
        let j = dice.NextInteger(1, i)
        let held = out[i]
        out[i] = out[j]
        out[j] = held
        i -= 1
    }

    out
}
```

The whole output is [bench/helpers.out](bench/helpers.out); what `JSONEncode` does with a save that holds itself, and sift's seed, are [bench/helpers-probe.out](bench/helpers-probe.out). The tables give the interpreted, native and Roblox costs; the text gives Roblox's, which is what a game pays.

## Each one

### Copy

A copy of the save that a change leaves alone: deep, a tag list held by two items kept as one list or made two, a save that holds itself, an item frozen with `table.freeze`, and an item with a metatable. The cost is one copy of the save of 1,000 items.

| Version | Copy | A table held twice | A save that holds itself | A frozen item | Metatable | µs, interpreted | native | on Roblox |
|---|---|---|---|---|---|---|---|---|
| by hand: table.clone, then each table in it | deep | two | stops: stack overflow | can change | kept | 950 | 989 | 263 |
| Rivet: the save's copy written out with copy() and map | deep | — | — | can change | — | 209 | 230 | 201 |
| sift 0.0.11: Dictionary.copyDeep | deep | two | stops: stack overflow | can change | kept | 860 | 934 | 290 |
| llama 1.1.1: Dictionary.copyDeep | deep | two | stops: stack overflow | can change | lost | 1659 | 1564 | 579 |
| TableUtil (RbxUtil): Copy(t, true) | deep | two | stops: stack overflow | can change | kept | 924 | 925 | 310 |
| tableutil (OverHash) 2.0.0: Copy | deep | two | stops: stack overflow | can change | lost | 977 | 1313 | 407 |
| TableKit: DeepCopy | deep | two | stops: stack overflow | can change | kept | 1531 | 1601 | 305 |
| Nevermore Table: deepCopy | deep | one | copied | can change | lost | 2515 | 2734 | 1307 |
| object-utils 1.0.4: deepCopy | deep | one | copied | can change | lost | 1584 | 1640 | 585 |
| object-utils, mubinets's copy: deepCopy | deep | one | copied | can change | lost | 1678 | 1666 | 592 |
| deepcopy 0.1.3: deepCopy | deep | two | stops: stack overflow | can change | lost | 1126 | 1084 | 445 |
| phantom 0.7.0: Shared.deepClone | deep | two | stops: stack overflow | can change | kept | 1270 | 1291 | 381 |
| jsnatives 1.1.5: Object.dup(t, true) | deep | one | stops: stack overflow | can change | kept | 2589 | 2939 | 2048 |
| tool_pack 2.1.10: DeepCopyData | deep | two | stops: stack overflow | can change | kept | 1323 | 1175 | 912 |

Rivet's copy is given only a `Save`, so the checks that need another shape are not run for it: a `Save` holds no `Save`, and a tag list two items share would come out as two lists, one each, as `map` copies each item's. Its 201 µs is 69% of the cheapest library's, sift's 290. Every version gives a copy of a frozen item that can change, so none keeps a frozen save frozen. Only Nevermore, object-utils and mubinets's copy of it keep a table held twice as one and copy a save that holds itself; Nevermore's is the second dearest. The metatable is kept by sift, TableUtil, TableKit, phantom, jsnatives and tool_pack, and lost by llama, tableutil, Nevermore, object-utils and deepcopy; mubinets's copy of object-utils gives the item a copy of its metatable, so `getmetatable(item)` is no longer the class.

### Compare

Two saves: equal; a count that differs; a key more in either; an item more; a tag more on one item; and two saves that each hold themselves. The cost is two equal saves of 1,000 items, then two that differ at the last item.

| Version | Right | Saves that hold themselves | µs equal / differing, interpreted | native | on Roblox |
|---|---|---|---|---|---|
| by hand: each key both ways | 6 of 6 | stops: stack overflow | 1173 / 1017 | 1178 / 1114 | 335 / 308 |
| Rivet: each field of the save written out | 4 of 4 | — | 123 / 117 | 77.2 / 74.7 | 136 / 131 |
| sift 0.0.11: Dictionary.equalsDeep | 6 of 6 | stops: stack overflow | 9109 / 2163 | 9588 / 2369 | 2762 / 671 |
| llama 1.1.1: Dictionary.equalsDeep | 6 of 6 | stops: stack overflow | 8827 / 2176 | 9262 / 2428 | 2741 / 667 |
| deep-equal 0.8.1: deepEqual(a, b) == nil | 6 of 6 | right | 52862 / 52674 | 53255 / 53097 | 29540 / 29001 |
| object-utils 1.0.4: deepEquals | 6 of 6 | stops: stack overflow | 1190 / 1185 | 1125 / 1138 | 369 / 346 |
| Nevermore Table: deepEquivalent | 6 of 6 | stops: stack overflow | 7259 / 1622 | 6474 / 1607 | 2905 / 726 |
| phantom 0.7.0: Shared.deepEquals | 6 of 6 | stops: stack overflow | 9321 / 4247 | 9459 / 4288 | 3419 / 1592 |
| jsnatives 1.1.5: Object.equals(a, b, true) | 6 of 6 | stops: stack overflow | 2680 / 2536 | 2710 / 2660 | 1910 / 1785 |
| Alloy 0.3.0-rc.2: deep_eq | 6 of 6 | stops: stack overflow | 1040 / 952 | 1180 / 1280 | 380 / 354 |

Rivet's compare is given four checks: a `Save` can't have a key more, or hold itself. The libraries walk any table, both ways; sift, llama and Nevermore cost four times as much on two equal saves as on two that differ at the last item. deep-equal, the only one that compares saves that hold themselves, also builds a report of each difference, and costs 217 times Rivet's.

### Lerp

Three lerps whose answer is exact: 0.9, 0.1 and 0.3. The cost is 1,000 lerps.

| Version | lerp(0.2, 0.9, 1) | lerp(0.1, 0.1, 0.2) | lerp(-0.1, 0.3, 1) | µs a 1,000, interpreted | native | on Roblox |
|---|---|---|---|---|---|---|
| math 1.1.0 (RobloxianDemo): Lerp | does not start: Packages is not a valid member of Math |  |  |  |  |  |
| by hand: a + (b - a) * t | **0.89999999999999991** | 0.1 | **0.30000000000000004** | 28.4 | 45.6 | 22.6 |
| by hand: a * (1 - t) + b * t | 0.9 | **0.10000000000000002** | 0.3 | 29.5 | 49.0 | 24.5 |
| Luau's math.lerp | 0.9 | 0.1 | 0.3 | 28.2 | 51.3 | 24.1 |
| Rivet: math.lerp | 0.9 | 0.1 | 0.3 | 27.6 | 45.7 | 22.9 |
| Nevermore Math: lerp | **0.89999999999999991** | 0.1 | **0.30000000000000004** | 29.5 | 47.8 | 22.8 |
| tool_pack 2.1.10: Lerp | **0.89999999999999991** | 0.1 | **0.30000000000000004** | 29.1 | 45.0 | 22.8 |
| math 1.1.0 (RobloxianDemo): Lerp, from the Wally package it holds | **0.89999999999999991** | 0.1 | **0.30000000000000004** | 28.3 | 32.8 | 22.7 |
| mathcat 0.0.12-rc: lerp | 0.9 | **0.10000000000000002** | 0.3 | 29.9 | 32.9 | 24.2 |

@rbxts/math 1.1.0's own module doesn't start: it requires `script.Packages[...]`, which its npm package doesn't have beside it. The Wally package it holds inside, robloxiandemo's math 0.1.1, does, and is the row that runs.

### Rounding

Seven numbers to places, each with the answer as written. The cost is 1,000 roundings to 2 places.

| Version | -2.5 to 0 | 2.5 to 0 | -1.25 to 1 | 2.675 to 2 | 1.005 to 2 | 0.1 * 3 to 1 | 7.15 to 1 | Not as written | µs a 1,000, interpreted | native | on Roblox |
|---|---|---|---|---|---|---|---|---|---|---|---|
| by hand: math.floor(x * 10 ^ n + 0.5) / 10 ^ n | **-2** | 3 | **-1.2** | 2.68 | **1** | 0.3 | 7.2 | 3 of 7 | 54.2 | 56.2 | 46.2 |
| by hand: math.round(x * 10 ^ n) / 10 ^ n | -3 | 3 | -1.3 | 2.68 | **1** | 0.3 | 7.2 | 1 of 7 | 50.9 | 56.3 | 42.6 |
| Rivet: math.round(x * 10 ^ n) / 10 ^ n | -3 | 3 | -1.3 | 2.68 | **1** | 0.3 | 7.2 | 1 of 7 | 58.3 | 89.0 | 49.9 |
| Nevermore Math: round(x, 10 ^ -n) | **-2** | 3 | **-1.2000000000000002** | 2.68 | **1** | **0.30000000000000004** | 7.2 | 4 of 7 | 73.2 | 87.7 | 59.9 |
| math 1.1.0 (RobloxianDemo): Round(x, 10 ^ -n) | -3 | 3 | -1.3 | 2.68 | **1** | **0.30000000000000004** | 7.2 | 2 of 7 | 76.3 | 113 | 65.2 |
| luau-polyfill 1.1.3: Math.round(x * 10 ^ n) / 10 ^ n | **-2** | 3 | **-1.2** | 2.68 | **1** | 0.3 | 7.2 | 3 of 7 | 206 | 282 | 108 |
| mathcat 0.0.12-rc: round(x * 10 ^ n) / 10 ^ n | -3 | 3 | -1.3 | 2.68 | **1** | 0.3 | 7.2 | 1 of 7 | 77.0 | 110 | 60.8 |
| jsnatives 1.1.5: Number.toFixed(x, n) | **-2** | **2** | **-1.2** | **2.67** | **1.00** | 0.3 | 7.2 | 5 of 7 | 433 | 684 | 269 |
| zycore 2.8.1: Numbers.truncate(x, n) | -3 | **2** | -1.3 | **2.67** | **1** | 0.3 | **7.1** | 4 of 7 | 54.8 | 53.4 | 44.3 |
| round-towards-zero 1.0.0: roundTowardsZero(x * 10 ^ n) / 10 ^ n | **-2** | **2** | **-1.2** | **2.67** | **1** | 0.3 | **7.1** | 6 of 7 | 75.8 | 75.5 | 58.8 |

No version can give 1.01 for 1.005: the number Luau holds is 1.00499999999999989..., and only a version that read the number as written, as text, could. `math.round` rounds half away from zero, and is right on the rest; `math.floor(x + 0.5)` rounds -2.5 up to -2. Dividing by 10 ^ n is exact where multiplying by 10 ^ -n is not: 0.3 to 1 place comes back as 0.30000000000000004 from Nevermore and @rbxts/math. jsnatives gives text; zycore's `truncate` and round-towards-zero cut toward zero, as their names say, and are counted here because projects call them for rounding. Rivet's `math.round` gives an int, and checks the result is a whole number, `_8 * 0 ~= 0`, so an infinity or NaN stops: 7.3 µs a 1,000 on Roblox.

### Strings

Thirteen checks: `split("a,,b", ",")`, `split("a.b.c", ".")`, `split("", ",")`, `split("Ana, 12", ", ")`, a trim of spaces, a tab and a line break, starts-with `"["`, `""` and a prefix longer than the text, ends-with `""`, `".lua"` and `"%"`, and a pad of `"7"` and of `"1234"` to 3. The costs are a split and a trim of 1,000 lines, and 1,000 starts-with. "Has none" is a job the version doesn't do; its checks are left out.

| Version | Wrong | Which | Has none | µs split and trim 1,000 lines / 1,000 starts-with, interpreted | on Roblox |
|---|---|---|---|---|---|
| phantom 0.7.0: String | does not start: attempt to index nil with 'trim' |  |  |  |  |
| Luau's own: string.split, match, sub | 1 of 13 | ends("abc", ""): false | — | 852 / 49.5 | 771 / 39.0 |
| by hand: gmatch("[^,]+"), find(s, p) == 1 | 4 of 11 | split("a,,b", ","): ["a", "b"]; split("", ","): []; starts("[x]", "["): stops: malformed pattern (missing ']'); ends("50%", "%"): false | pad | 1700 / 78.5 | 1355 / 56.6 |
| Rivet: string.split, match, sub | 0 of 13 | — | — | 825 / 52.9 | 733 / 42.8 |
| luau-polyfill 1.1.3: String | 0 of 11 | — | pad | 4609 / 108 | 3351 / 66.6 |
| jsnatives 1.1.5: String | 1 of 13 | split("a.b.c", "."): ["", "", "", "", "", ""] | — | 3186 / 263 | 1352 / 90.1 |
| string-utils 1.0.3 | 1 of 9 | pad("1234", 3, "0"): "12341234" | split | 806 / 66.5 | 643 / 49.0 |
| zycore 2.8.1: Strings | 1 of 9 | ends("abc", ""): false | split | 1034 / 69.7 | 1035 / 57.2 |
| Nevermore String | 1 of 7 | ends("abc", ""): false | pad, split | 897 / 53.3 | 719 / 38.6 |
| Alloy 0.3.0-rc.2: a string's methods | 0 of 13 | — | — | 1427 / 175 | 936 / 95.5 |

Luau's own ends-with, `string.sub(s, -#e) == e`, is wrong only for an empty end: `-0` is `0`, and `string.sub(s, 0)` is all of `s`. Rivet's bench writes `string.sub(text, string.len(text) - string.len(end) + 1)`, which is right; a game that writes Luau's way in Rivet gets Luau's slip. A split by `gmatch("[^,]+")`, the collection's way in 61 projects, drops an empty field, and a starts-with by `find(s, p) == 1` reads `p` as a pattern. Alloy's string methods go through `table_call`, which looks each method up at each call, and cost 2.4 times Luau's for 1,000 starts-with.

### Sort

A board of 1,000 players, scores 0 to 99, joined in order: sorted high to low, ties should stay in join order. Then the same with `>=`, and with only two scores. The cost is one sort of a new copy of the board.

| Version | Ties | The list given | With `>=`, 100 scores | With `>=`, two scores | µs, interpreted | native | on Roblox |
|---|---|---|---|---|---|---|---|
| by hand: table.sort on a copy | 446 of 999 pairs swapped | the list given is left | stops: invalid order function for sorting | stops: invalid order function for sorting | 472 | 496 | 393 |
| Rivet: list.sort on a copy | ties in join order | the list given is left | 900 of 999 pairs swapped | 998 of 999 pairs swapped | 585 | 559 | 449 |
| sift 0.0.11: Array.sort | 446 of 999 pairs swapped | the list given is left | stops: invalid order function for sorting | stops: invalid order function for sorting | 444 | 471 | 397 |
| llama 1.1.1: List.sort | 446 of 999 pairs swapped | the list given is left | stops: invalid order function for sorting | stops: invalid order function for sorting | 475 | 480 | 388 |
| Freeze: List.sort | 446 of 999 pairs swapped | the list given is left | stops: invalid order function for sorting | stops: invalid order function for sorting | 444 | 457 | 370 |
| luau-polyfill 1.1.3: Array.sort, a compare giving a number | 446 of 999 pairs swapped | the list given is left | stops: invalid order function for sorting | stops: invalid order function for sorting | 1915 | 2336 | 1056 |
| lazy-iterator 1.0.5: sort | 446 of 999 pairs swapped | the list given is left | stops: invalid order function for sorting | stops: invalid order function for sorting | 611 | 946 | 519 |
| distinct-array 1.1.0: sort | 446 of 999 pairs swapped | the list given is left | stops: invalid order function for sorting | stops: invalid order function for sorting | 878 | 849 | 682 |
| array (R-unic) 0.3.9: Sort | 450 of 999 pairs swapped | the list given is sorted too | 429 of 999 pairs swapped | 249 of 999 pairs swapped | 1448 | 1565 | 981 |
| zycore 2.8.1: Sorting.sortByProperty(list, "score", SF_DESCENDING) | 446 of 999 pairs swapped | the list given is sorted too | takes its own order | takes its own order | 782 | 776 | 660 |
| Alloy 0.3.0-rc.2: Array.sort_by | 446 of 999 pairs swapped | the list given is sorted too | stops: invalid order function for sorting | stops: invalid order function for sorting | 474 | 455 | 398 |

`table.sort` is not stable, and Luau checks the order function: one that says yes both ways for a tie stops it. The nine versions built on it inherit both; zycore's `sortByProperty` takes its own order, `SF_DESCENDING`, so its `>=` rows are its own sort again. Rivet's `list.sort` is a merge sort (`rivet_sort`, compiler/src/runtime.rs) that keeps items in order where its function says neither goes first, as language.md says; given `>=` it says yes both ways, and the merge puts the later item first. Rivet's costs 14% more than `table.sort` on a copy, 449 µs against 393. R-unic's array sorts with its own quicksort, which neither stops nor keeps ties.

### Show

The save with one item and one quest, as text: how long, whether strings are quoted, whether tables inside are shown or cut, and whether two saves with the same values show the same whatever order their keys went in. Then a save that holds itself. The cost is the save of 1,000 items.

| Version | Characters | Strings | Tables inside | Keys | A save that holds itself | µs, interpreted | native | on Roblox |
|---|---|---|---|---|---|---|---|---|
| HttpService:JSONEncode | 184 | quoted | all of it | order shows | stops: tables cannot be cyclic (the probe) | on Roblox only | — | 382 |
| by hand: each key, tables inside it the same way | 320 | not quoted | all of it | order shows | stops: not enough memory | 3565 | 3452 | 2452 |
| tostring | 25 | no name | a table's address | order shows | 25 characters | 0.19 | 0.19 | 0.86 |
| Rivet: "{save}" | 203 | quoted | all of it | same in any order | — (a `Save` holds no `Save`) | 2026 | 1889 | 1589 |
| repr 1.0.3 | 195 | quoted | all of it | same in any order | 210 characters | 51073 | 49668 | 33504 |
| luau-polyfill 1.1.3: inspect | 124 | quoted | cut | same in any order | 140 characters | 343 | 420 | 146 |
| jsnatives 1.1.5: inspect | 124 | quoted | cut | same in any order | 140 characters | 257 | 327 | 126 |
| Nevermore Table: stringify | 232 | not quoted | all of it | order shows | stops: not enough memory | 182999 | 186903 | 403082 |
| TableKit: ToString | 176 | quoted | a table's address | order shows | 212 characters | 12.3 | 5.95 | 5.14 |
| Alloy 0.3.0-rc.2: show | 209 | quoted | all of it | same in any order | 241 characters | 10460 | 8056 | 4864 |

What each gives is in [bench/helpers.out](bench/helpers.out), on the `shown` lines. Rivet's:

```
Save(coins: 1250, level: 12, name: "Ana", settings: Settings(music: true, volume: 0.8), items: [Item(id: 1, name: "item1", count: 1, tags: ["rare", "set1"])], quests: ["q1": Quest(step: 1, done: false)])
```

Rivet names each struct and keeps its fields in the order written; a map's keys are sorted. Nevermore's `stringify` costs 254 times Rivet's on Roblox. `JSONEncode` is the cheapest that shows all of it, but it is Roblox's alone and shows keys in the order the table holds them.

### Shuffle

60,000 shuffles of 1, 2, 3: each of the six orders should come up a sixth of the time. The cost is a shuffle of 1,000.

| Version | Gives | Each order of 1, 2, 3, off Roblox | on Roblox | µs a 1,000, interpreted | native | on Roblox |
|---|---|---|---|---|---|---|
| Roblox's Random:Shuffle | shuffles the list given | on Roblox only | each 16.5 to 16.9% | — | — | 15.6 |
| by hand: Fisher-Yates with Random | a new list | each 16.2 to 17.0% | each 16.4 to 16.8% | 82.4 | 91.2 | 52.6 |
| Rivet: Fisher-Yates with Random | a new list | each 16.4 to 17.0% | each 16.5 to 16.9% | 113 | 99.5 | 54.7 |
| sift 0.0.11: Array.shuffle | a new list | each 16.4 to 16.8% | 123 0.0%, 132 0.0%, 213 100.0%, 231 0.0%, 312 0.0%, 321 0.0% | 118 | 101 | 52.4 |
| TableUtil (RbxUtil): Shuffle | a new list | each 16.5 to 17.0% | each 16.4 to 16.9% | 114 | 87.1 | 51.5 |
| tableutil (OverHash) 2.0.0: Shuffle | a new list | each 16.5 to 16.9% | each 16.5 to 16.8% | 81.7 | 86.4 | 43.2 |
| array-utils 1.0.2: shuffle | a new list | 123 0.0%, 132 19.9%, 213 19.9%, 231 19.9%, 312 20.2%, 321 20.0% | 123 0.0%, 132 20.0%, 213 19.9%, 231 20.0%, 312 20.0%, 321 20.1% | 76.8 | 94.2 | 87.8 |
| array-utils 1.0.2: shuffle(list, false) | a new list | each 16.6 to 16.8% | each 16.5 to 16.8% | 85.6 | 83.8 | 87.0 |
| zycore 2.8.1: Arrays.shuffle | a new list | each 16.3 to 16.9% | each 16.4 to 17.0% | 160 | 103 | 63.7 |
| tool_pack 2.1.10: Shuffle | a new list | 123 16.4%, 132 16.4%, 213 17.0%, 231 0.0%, 312 16.9%, 321 16.8%, an item twice 16.5% | 123 16.5%, 132 16.4%, 213 17.1%, 231 0.0%, 312 16.7%, 321 16.6%, an item twice 16.8% | 131 | 97.8 | 66.4 |
| Nevermore RandomUtils: shuffledCopy | a new list | each 16.4 to 17.0% | each 16.5 to 16.9% | 44.4 | 40.8 | 52.0 |
| citrate: Rng:shuffle | shuffles the list given | each 16.5 to 17.0% | each 16.5 to 17.0% | 221 | 230 | 161 |
| Alloy 0.3.0-rc.2: table.shuffle | shuffles the list given | each 16.5 to 17.0% | each 16.4 to 17.0% | 38.4 | 38.5 | 33.0 |

sift's seed is the second, times the length: every shuffle of 3 items in one second starts from the same seed, so all 60,000 on Roblox came out the same. The probe shows it: `Random.new(os.time() * 3)` twice in a row gives the same first number, 162,711 both times in its run. array-utils's `reshuffleIfNoChanges` is on unless the call says `false`, which takes the order given out of the six. tool_pack's reads each swap's second item from the list it was given, not the one it is shuffling; its own doc comment marks it deprecated, for Roblox's `Random:Shuffle`. Roblox's own `Random:Shuffle`, citrate's and Alloy's shuffle the list given. Roblox's is the cheapest by half, 15.6 µs, and as even as any. Rivet's Fisher-Yates checks each place it swaps twice, to read it and to write it, and costs what the loop by hand does, 54.7 against 52.6.

### Weighted pick

Four items weighted 7, 2, 1 and 0, picked 100,000 times: 70%, 20%, 10% and never. The cost is a pick of 10 weighted items.

| Version | Of 100,000 picks on Roblox | µs a pick of 10, interpreted | native | on Roblox |
|---|---|---|---|---|
| by hand: a roll times the sum, less each weight | common 70.0%, rare 20.0%, epic 9.9%, none 0.0% | 0.28 | 0.28 | 0.21 |
| Rivet: the same, as harbor writes it | common 70.0%, rare 20.0%, epic 10.0%, none 0.0% | 0.33 | 0.19 | 0.23 |
| zycore 2.8.1: Arrays.pickWeightedRandom | common 70.0%, rare 20.0%, epic 10.0%, none 0.0% | 1.55 | 1.62 | 2.28 |
| tool_pack 2.1.10: WeightedPick | common 70.0%, rare 19.9%, epic 10.1%, none 0.0% | 1.44 | 1.04 | 1.74 |
| Nevermore RandomUtils: weightedChoice | common 70.0%, rare 19.9%, epic 10.1%, none 0.0% | 1.02 | 1.03 | 0.38 |
| luau-rng: weighted(items, weights)() | common 69.9%, rare 20.1%, epic 10.0%, none 0.0% | 1.03 | 1.02 | 0.44 |
| citrate: weighted(weights):sample(rng) | common 69.6%, rare 20.3%, epic 10.2%, none 0.0% | 4.64 | 5.00 | 3.99 |


All are right, the weight of 0 included. A pick by hand, a roll times the sum and each weight taken off in turn, is the cheapest.

## How the collection does it

[scripts/helpers.py](scripts/helpers.py) reads every Luau file of the 1,058 projects that is not a test or an installed package. It counts the functions each defines with a helper's name, and the same helpers written in place.

| Helper | Functions | Projects | Written in place | Projects |
|---|---|---|---|---|
| A deep copy | 87 | 73 | | |
| A deep compare | 44 | 36 | | |
| A lerp | 119 | 52 | 375, `a + (b - a) * t` | 70 |
| Rounding | 69 | 46 | 127, `math.floor(x * n + 0.5) / n` and `math.round(x * n) / n` | 52 |
| A split | 62 | 45 | 218, `gmatch("[^,]+")` | 61 |
| A trim | 81 | 40 | 95, `match("^%s*(.-)%s*$")` | 39 |
| A starts-with or ends-with | 67 | 32 | 95, `:sub(1, #p) == p` | 38 |
| A pad | 18 | 9 | | |
| A shuffle | 27 | 19 | | |
| A weighted pick | 11 | 8 | | |
| A sort by a key | 15 | 12 | | |
| A pretty print | 88 | 63 | | |
| Another table helper: keys, values, merge, map, filter, reduce and the like | 1,595 | 295 | | |

Beside them: `table.sort` with a comparator, 902 calls in 236 projects; `table.clone`, 2,388 in 283; `string.split`, 517 in 111; `math.lerp`, 80 in 25. No `table.sort` in the collection's Luau is given a `>=` or `<=`; roblox-ts's output, which the scan leaves out, gives it `<=` four times, all in rbxts-polybool's `Geometry` and `Segment`.

293 projects write one of the nine for themselves: 245 define one (141 libraries, 68 tools, 16 frameworks, 15 games and 5 others), and 149 write one in place. 16 of the 25 games do, a lerp most often (8 define one and 10 write one in place); TreasureIsland, astral-hatchery and bonk-blocks write a weighted pick. 167 modules, in 117 projects, define two kinds of helper or more, a table helper counted as one kind; the most is Alloy's `std/core.luau`, with seven.

Our own games write four: harbor, cove and gavel each write a weighted pick (harbor's is generic, `pick[T](items, chance, roll)`; cove and gavel take an int roll of 1 to 100 over an enum's cases); harbor and regatta round to tenths as `math.round(x * 10) / 10`; harbor writes a lerp out, `range.X + (range.Y - range.X) * roll`; lanterns trims with `string.match(text, "^%s*(.-)%s*$")`, as language.md shows.

## What Rivet takes

**1. A sort's function with `>=` or `<=` is a warning, and `rivet fix` writes `>` or `<`.** Luau stops such a sort, so the collection's Luau has none; Rivet's runs it and turns ties around, 900 of 999 on the board. language.md says items its function "puts neither way keep the order they had", and `>=` puts a tie both ways. Our games all write `>` or `<`. The warning is for a function that is one comparison:

```rivet
board.sort(|a, b| a.score >= b.score)
```

```rivet
board.sort(|a, b| a.score > b.score)
```

**2. A lerp written out is a warning, and `rivet fix` writes `math.lerp`.** `a + (b - a) * t` misses `b` at `t = 1` by one place in the last digit; `math.lerp` is exact at both ends and costs the same (22.9 µs a 1,000 on Roblox against 22.6). It reached Roblox in release 656 (platform/luau.md). The warning is for `a + (b - a) * t` with the same `a` twice. Harbor's `weigh`, before and after:

```rivet
math.max(0.1, math.round((range.X + (range.Y - range.X) * roll) * 10) / 10)
```

```rivet
math.max(0.1, math.round(math.lerp(range.X, range.Y, roll) * 10) / 10)
```

docs/style.md gains the line: a lerp is `math.lerp(a, b, t)`.

**3. `rivet.random`'s `pick`: one of a list, each as likely as its weight.** Three of our games write one, and three of the collection's games. Every library's pick was right, and harbor's own, 0.23 µs a pick of 10 on Roblox, was second only to the same by hand in Luau (0.21); the libraries cost 0.38 to 3.99. So it moves into the framework as harbor writes it: `pick[T](items: [T], chance: fn(T) -> number, roll: number) -> T?`, a roll between 0 and 1, `nil` for an empty list. Cove, before and after:

```rivet
pub fn pick(roll: int) -> Find {
    var left = roll

    for find in Find.all() {
        left -= find.weight()

        if left <= 0 {
            return find
        }
    }

    Find.BottleCap
}

bury(Vector3(x, 0, z), pick(math.random(1, 100)))
```

```rivet
use rivet.random.{pick}

bury(Vector3(x, 0, z), pick(Find.all(), |find| find.weight(), math.random()) ?? .BottleCap)
```

A test gives the roll, as harbor's do: `pick(Find.all(), |find| find.weight(), 0.4)`.

**4. Rivet's stand-in server gains `Random:Shuffle`, and docs/style.md names it for a shuffle.** Roblox's own shuffle is right and costs 15.6 µs for 1,000 on Roblox, a third of the loop by hand (52.6) and half of the next library (Alloy's, 33.0). Rivet already types it from Roblox's API (`method Shuffle(tb: any)` in compiler/roblox/api.txt) and compiles it, but a test that reaches it stops in the stand-in, "has no `Random.Shuffle`". So the stand-in's `Random` shuffles in place from its own numbers, and tests/standin/probe.luau asks Roblox and the stand-in the same: that the list keeps its items. No game of ours shuffles yet; the first that does writes:

```rivet
let dice = Random.new()
dice.Shuffle(deck)
```

What stays:

- **Copy and compare** are written for the type, as `copy_save` and `same_save` are: the cheapest and right. No game of ours copies deeper than `list.copy()` or compares a struct field by field; a deep `copy` or `==` for plain structs waits for one that does. A `value struct` already compares by value.
- **Rounding** is `math.round(x * 10) / 10`, as right as any version can be. Its check costs 7.3 ns a call.
- **Strings** are Luau's library as Rivet types it, right on all 13.
- **Show** is `"{save}"`: all of it, the same each time. Only `JSONEncode` is cheaper and shows all of it, and only on Roblox.

## Read, not run

- **The rest of the 27 the sort files under pain 58 do none of the nine jobs:** roblox-Lazy (a value made when first read), rbxts-bind (functions bound to signals), rbxts-gameutil (animation, character, opacity, sound and object helpers), rbxts-syn-utils (paths, Studio and a Flamework config), FunctionLib (one function, `Weld`), mutilityts (exports @rbxts/net-ts and store-ts), rbxts-basic-utilities (a stack, a queue, a strict map, a lazy value, a linked list and `reverseArray`), R-unic's diff (diffs of tables) and hash (hash codes), rbx-instance-utility (Instances), rbx-range (a range of numbers), rbxts-vector (angles, clamps and rounding of vectors), roblox-aurora's builders (RaycastParams, OverlapParams, TweenInfo), luau-caching-and-memoization (caches) and Xuleos's utilities (a batcher and a distance poller). luau-regexp is regular expressions, a job of its own, with no split.
- **A copy of one run here:** vetersutil's table package is TableUtil's code, its `Copy` and `Shuffle` line for line, under MIT.
- **Not given out:** Freeze's `utils/equalsDeep` is not in its exports; luauberries' `deep_eq` is in its test kit.
- **Part of something else:** DataScope's `utils/Functional` (`deepClone`, `deepEquals`, `lerp`, a data library's own), lyra's `Tables`, blink's `Table`, and the games' own helpers counted above. seal's `std/str` (trim, starts-with, pads) is the standard library of a Luau runtime for scripts off Roblox. luau-lsp's `globalTypes.d.luau` names Roblox's own `Lerp` and `Shuffle` as types, not code.

## Reliability

From [scripts/reliability.py](scripts/reliability.py), each at the commit or npm version read. "CI runs tests" is the census's test: "yes" for a workflow that names a test tool, "no" for workflows that name none, "none" for no workflow. A package with no repository in the collection shows its version's date and its lines from the package. rbxts-math's one line is `return require(script.Packages[script.Name])`; its code is the Wally package it holds, left out as installed.

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | Notice | npm a month |
|---|---|---|---|---|---|---|---|---|---|---|
| [csqrl/sift](https://github.com/csqrl/sift) | 1,464 | 2,078 | MIT | 2025-03-12 | 0 | 8 | 2 of 40 | yes |  |  |
| [tacheometry/rbxts-llama](https://github.com/tacheometry/rbxts-llama) | 2,073 | 0 | None; package.json says MIT | 2022-04-14 | 0 | 1 | 0 of 9 | none |  | 121 |
| [TableUtil](https://github.com/Sleitnick/RbxUtil/tree/5437776752/modules/table-util) (`modules/table-util`) | 767 | 397 | MIT | 2024-12-10 | 0 | 6 | 5 of 26 | yes |  |  |
| [tableutil](https://github.com/OverHash/Roblox-TS-Libraries/tree/8a3ce46001/tableutil) (`tableutil`) | 245 | 0 | None; package.json says Apache-2.0, ISC, MIT, mpl-2.0 | 2021-05-12 | 0 | 1 | 1 of 10 | none | archived | 10,753 |
| [ffrostflame/TableKit](https://github.com/ffrostflame/TableKit) | 158 | 98 | MIT | 2024-03-13 | 0 | 4 | 2 of 17 | none |  |  |
| [Nevermore Table](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/src/table) (`src/table`) | 462 | 0 | MIT | 2026-12-08 | 15 | 5 | 16 of 84 | yes |  |  |
| [roblox-ts/rbxts-object-utils](https://github.com/roblox-ts/rbxts-object-utils) | 96 | 0 | ISC (package.json) | 2020-11-24 | 0 | 2 | 1 of 14 | none |  | 14,075 |
| [mubinets/object-utils](https://github.com/mubinets/object-utils) | 100 | 0 | ISC (package.json) | 2025-12-05 | 0 | 3 | 1 of 15 | none |  | 20 |
| [@rbxts/deepcopy](https://www.npmjs.com/package/@rbxts/deepcopy) | 23 |  | ISC (package.json) | 2023-09-22 (0.1.3) |  |  |  | no repository |  | 82 |
| [@rbxts/phantom](https://www.npmjs.com/package/@rbxts/phantom) | 2,735 |  | MIT | 2024-10-21 (0.7.0) |  |  |  | a repository outside the collection, not read |  | 217 |
| [RsMan-Dev/rbxts-jsnatives](https://github.com/RsMan-Dev/rbxts-jsnatives) | 1,303 | 158 | MIT | 2025-05-16 | 0 | 3 | 8 of 31 | none |  | 197 |
| [Velover/tool_pack](https://github.com/Velover/tool_pack) | 4,335 | 0 | MIT (package.json) | 2025-06-03 | 0 | 2 | 19 of 120 | none |  | 248 |
| [daymxn/rbxts-deep-equal](https://github.com/daymxn/rbxts-deep-equal) | 2,860 | 457 | Apache-2.0 | 2024-10-05 | 0 | 2 | 2 of 6 | none |  | 111 |
| [Nevermore Math](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/src/math) (`src/math`) | 111 | 0 | MIT | 2026-11-25 | 9 | 3 | 10 of 59 | yes |  |  |
| [rbxts-libraries/rbxts-math](https://github.com/rbxts-libraries/rbxts-math) | 1 | 0 | MIT | 2023-07-13 | 0 | 1 | 4 of 7 | none |  | 50 |
| [shrjrd/rbxts-mathcat](https://github.com/shrjrd/rbxts-mathcat) | 10,432 | 5,625 | MIT | 2026-06-21 | 19 | 2 | 10 of 83 | none |  | 53 |
| [howmanysmall/luau-polyfill](https://github.com/howmanysmall/luau-polyfill) | 2,807 | 158 | MIT | 2025-03-16 | 0 | 2 | 5 of 11 | none |  | 2,646 |
| [noahwillcrow/roblox-ts_round-towards-zero](https://github.com/noahwillcrow/roblox-ts_round-towards-zero) | 7 | 0 | MIT | 2025-04-28 | 0 | 1 | 1 of 5 | none |  | 25 |
| [zyrakia/zycore](https://github.com/zyrakia/zycore) | 2,976 | 1,037 | MIT | 2022-06-16 | 0 | 3 | 73 of 324 | none |  | 420 |
| [roblox-ts/string-utils](https://github.com/roblox-ts/string-utils) | 71 | 0 | ISC (package.json) | 2021-08-06 | 0 | 2 | 1 of 8 | none |  | 2,962 |
| [Nevermore String](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/src/string) (`src/string`) | 180 | 193 | MIT | 2026-12-08 | 31 | 6 | 17 of 84 | yes |  |  |
| [duckarmor/Freeze](https://github.com/duckarmor/Freeze) | 1,369 | 1,425 | MIT | 2023-05-27 | 0 | 2 | 2 of 28 | none |  |  |
| [R-unic/rbx-lazy-iterator](https://github.com/R-unic/rbx-lazy-iterator) | 518 | 379 | None; package.json says ISC | 2025-05-31 | 0 | 1 | 2 of 11 | yes |  | 72 |
| [noahwillcrow/roblox-ts_distinct-array](https://github.com/noahwillcrow/roblox-ts_distinct-array) | 271 | 487 | MIT | 2026-01-28 | 7 | 1 | 0 of 7 | none |  | 29 |
| [R-unic/array](https://github.com/R-unic/array) | 270 | 0 | MIT | 2023-10-23 | 0 | 2 | 11 of 32 | none |  |  |
| [R-unic/repr](https://github.com/R-unic/repr) | 348 | 0 | ISC (package.json) | 2025-08-17 | 0 | 2 | 3 of 9 | none |  | 2,355 |
| [@rbxts/array-utils](https://www.npmjs.com/package/@rbxts/array-utils) | 119 |  | ISC (package.json) | 2025-03-19 (1.0.2) |  |  |  | a repository outside the collection, not read |  | 47 |
| [Nevermore RandomUtils](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/src/randomutils) (`src/randomutils`) | 328 | 41 | MIT | 2026-12-11 | 48 | 6 | 19 of 129 | yes |  |  |
| [CavefulGames/luau-rng](https://github.com/CavefulGames/luau-rng) | 210 | 0 | MIT | 2025-02-24 | 0 | 1 | 0 of 4 | none |  |  |
| [aidan-epperly/citrate](https://github.com/aidan-epperly/citrate) | 61,659 | 15,329 | MPL-2.0 | 2026-10-29 | 101 | 1 | 4 of 101 | yes |  |  |
| [Alloy's std](https://github.com/alloy-luau/alloy/tree/3e4db567de/crates/alloy/std) (`crates/alloy/std`) | 6,625 | 3,711 | MIT | 2026-12-11 | 31 | 2 | 15 of 31 | yes |  |  |

Fifteen of the 31 have tests: citrate (15,329 lines of them), mathcat (5,625), Alloy's std (3,711), sift (2,078) and Freeze (1,425) most. Nevermore's Table, the dearest copy and a show that runs out of memory, has none; nor has Nevermore's Math, off on 4 of 7 roundings, or tool_pack, whose shuffle holds an item twice. Two of the most downloaded have not changed in years: roblox-ts's object-utils (14,075 a month, last changed in 2020) and string-utils (2,962, 2021), the one that pads "1234" to "12341234". OverHash's tableutil (10,753 a month, the whole repository's) is archived.

## So

The pain is right that every project writes its own: 293 of 1,058 do, 16 of 25 games. What they write by hand is mostly right, and cheaper than the libraries: the libraries add a walk over any table, where the game knows its type, and a dozen of them carry slips a game would meet, sift's shuffle the worst. Rivet already has most of what they write: `copy()` and `map` for a copy, `math.lerp`, `string.split`, `"{x}"`, a stable sort. What it lacks is a word when a sort's function says yes to a tie, a word when a lerp is written out, a weighted pick in its framework, and Roblox's own shuffle in its stand-in server.
