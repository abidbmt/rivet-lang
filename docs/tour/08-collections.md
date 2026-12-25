# 8. Lists, maps, sets and tuples

Luau has one table for everything. Rivet has a type for each job, and each says what it holds.

| | Type | Made with |
|---|---|---|
| list | `[int]` | `[2, 3, 5]` |
| map | `[string: int]` | `["Ana": 9]`, `[:]` |
| set | `Set[string]` | `Set(["red", "blue"])` |
| tuple | `(int, string)` | `(1, "one")` |

## Lists

```rivet
let primes = [2, 3, 5, 7]
print(primes[1])
print(primes.len())
```

```luau,beside
local primes = { 2, 3, 5, 7 }
print(primes[1])
print(#primes)
```

A list counts from 1, as Luau and Roblox do. Reading past either end stops with an error naming the line, so `primes[i]` is always a value, never `nil`, and a list never holds `nil` or has holes.

An empty list needs its type, since there is nothing in it to tell:

```rivet,fails
let spots = []
```

```text
main.rivet:1:13: error[needs-type]: an empty list needs its type: `let spots: [string] = []`
  1 | let spots = []
    |             ^^
```

```rivet
let names: [string] = []
names.push("Ana")
names.push("Bo")
names.push("Cy")
print(names.join(", "))
```

```luau,beside
local names: { string } = {}
table.insert(names, "Ana")
table.insert(names, "Bo")
table.insert(names, "Cy")
print(table.concat(names, ", "))
```

A list named with `let` can still change its items: the name always holds the same list. A place changes in place with `+=`, as a name does:

```rivet
let laps = [0, 0, 0]
laps[2] += 1
print(laps)
```

```luau,beside
local laps = { 0, 0, 0 }
laps[2] += 1
print(`[{table.concat(laps, ", ")}]`) -- print(laps) shows an address
```

The methods:

| | |
|---|---|
| `push(x)` | adds `x` at the end |
| `pop()` | takes the last item out and gives it, or `nil` when there is none |
| `remove(i)` | takes the item at `i` out and gives it; the rest move down |
| `retain(f)` | keeps the items `f` says yes to |
| `len()` | counts the items |
| `join(sep)` | joins a list of strings |
| `copy()` | a new list of the same items |
| `sort(f)` | puts it in order: `a` before `b` where `f(a, b)` says yes |
| `clear()` | empties it |
| `first()`, `last()` | the item at that end, or `nil` when there is none |
| `contains(x)` | whether an item is `==` to `x` |
| `any(f)` | whether `f` says yes to an item |
| `all(f)` | whether `f` says yes to every item |
| `count(f)` | how many items `f` says yes to |
| `find(f)` | the first item `f` says yes to, or `nil` |
| `least(f)` | the item `f` gives the least number for, or `nil` when there is none |
| `filter(f)` | a new list of the items `f` says yes to |
| `map(f)` | a new list of what `f` gives for each item |

```rivet
let first = names.remove(1)
names.retain(|n| n != "Cy")
print("{first}, then {names.join(", ")}")

let scores = [40, 75, 10]
scores.sort(|a, b| a > b)
print("best {scores[1]}")

var sum = 0

for p in primes {
    sum += p
}

print(sum)
```

```luau,beside
local first = table.remove(names, 1)

for i = #names, 1, -1 do -- backwards, since each removal moves the rest
	if names[i] == "Cy" then
		table.remove(names, i)
	end
end

print(`{first}, then {table.concat(names, ", ")}`)

local scores = { 40, 75, 10 }
table.sort(scores, function(a, b)
	return a > b
end)
print(`best {scores[1]}`)

local sum = 0

for _, p in primes do
	sum += p
end

print(sum)
```

These take the place of most loops that look for something or build a list. A function written in place runs in place, as a loop's body would, so they cost no more than the loop:

```rivet
let big = primes.find(|p| p > 4) ?? 0
let odd = primes.filter(|p| p % 2 == 1)
let labels = primes.map(|p| "#{p}")
print("{big}, {odd}, {labels}, has 5: {primes.contains(5)}")
```

```luau,beside
local big = 0

for _, p in primes do
	if p > 4 then
		big = p
		break
	end
end

local odd = {}

for _, p in primes do
	if p % 2 == 1 then
		table.insert(odd, p)
	end
end

local labels = {}

for _, p in primes do
	table.insert(labels, `"#{p}"`)
end

local hasFive = table.find(primes, 5) ~= nil
print(`{big}, [{table.concat(odd, ", ")}], [{table.concat(labels, ", ")}], has 5: {hasFive}`)
```

`least` finds the nearest, the cheapest or the weakest. A `-` before the number finds the greatest, and an item `f` gives `nil` for doesn't count:

```rivet
struct Sheep {
    name: string
    away: number
    found: bool = false
}

let flock = [
    Sheep(name: "Dot", away: 30, found: true),
    Sheep(name: "Pip", away: 45),
    Sheep(name: "Fay", away: 80),
]

let nearest = flock.least(|sheep| sheep.away)
let furthest = flock.least(|sheep| -sheep.away)
let next = flock.least(|sheep| if sheep.found { nil } else { sheep.away })
print("{nearest?.name ?? "none"}, {furthest?.name ?? "none"}, {next?.name ?? "none"}")
print("{flock.count(|sheep| sheep.found)} found, all: {flock.all(|sheep| sheep.found)}")
```

```luau,beside
type Sheep = { name: string, away: number, found: boolean }

local flock: { Sheep } = {
	{ name = "Dot", away = 30, found = true },
	{ name = "Pip", away = 45, found = false },
	{ name = "Fay", away = 80, found = false },
}

local nearest: Sheep? = nil
local furthest: Sheep? = nil
local next: Sheep? = nil
local found = 0

for _, sheep in flock do
	if nearest == nil or sheep.away < nearest.away then
		nearest = sheep
	end

	if furthest == nil or sheep.away > furthest.away then
		furthest = sheep
	end

	if sheep.found then
		found += 1
	elseif next == nil or sheep.away < next.away then
		next = sheep
	end
end

print(`{if nearest then nearest.name else "none"}, {if furthest then furthest.name else "none"}, {if next then next.name else "none"}`)
print(`{found} found, all: {found == #flock}`)
```

When the place matters too, as a row's number, `enumerate()` gives each item with its place, counted from 1, so `names[i]` is `name`. It walks the list as `for name in names` does, and it is written only after `for ... in`:

```rivet
for (i, name) in names.enumerate() {
    print("{i}. {name}")
}
```

```luau,beside
for i, name in names do
	print(`{i}. {name}`)
end
```

`list[a..b]` is a new list of the items at `a` to `b`, counted as `for i in a..b` counts. A range that counts nothing gives an empty list; a place past either end stops, as `list[i]` does:

```rivet
let middle = primes[2..3]
let all_but_last = primes[1..primes.len() - 1]
print("{middle}, {all_but_last}")
```

```luau,beside
local middle = table.move(primes, 2, 3, 1, {})
local allButLast = table.move(primes, 1, #primes - 1, 1, {})
print(`[{table.concat(middle, ", ")}], [{table.concat(allButLast, ", ")}]`)
```

## Maps

A map holds a value for each key. Reading one gives an optional, since the key may not be there ([chapter 7](07-nil.md)).

```rivet
let prices: [string: int] = ["wall": 5, "turret": 20]
prices["mine"] = 12
print(prices["turret"] ?? 0)
prices.remove("wall")

for (item, price) in prices {
    print("{item} costs {price}")
}
```

```luau,beside
local prices: { [string]: number } = { wall = 5, turret = 20 }
prices["mine"] = 12
print(prices["turret"] or 0)
prices["wall"] = nil

for item, price in prices do
	print(`{item} costs {price}`)
end
```

A count kept per key is `+=`: a missing entry starts at 0, so there is nothing to test first. `-=` does the same. Any other change reads the entry with `??` first, `bonus[k] = (bonus[k] ?? 1) * 2`, since there is no number to start from.

```rivet
let caught: [string: int] = [:]

for fish in ["cod", "eel", "cod"] {
    caught[fish] += 1
}

print(caught)
```

```luau,beside
local caught: { [string]: number } = {}

for _, fish in { "cod", "eel", "cod" } do
	caught[fish] = (caught[fish] or 0) + 1
end

print(`["cod": {caught.cod}, "eel": {caught.eel}]`)
```

`for` goes over a map's entries in no set order, over the map as it was when the loop began, so the loop can set and remove keys. `len()` counts the keys, `copy()` and `clear()` work as for lists. A key written twice in one map is a compile error, since one value would be lost.

A key of two parts is a [`value struct`](05-structs.md), which a map finds by its values. A tuple, a Vector2 or a Color3 is a new one each time it is made, so a map doesn't find it again: `steps[(1, 2)] += 1` twice leaves two entries of 1. The compiler warns.

```rivet
value struct Cell {
    x: int
    y: int
}

let steps: [Cell: int] = [:]
steps[Cell(x: 1, y: 2)] += 1
steps[Cell(x: 1, y: 2)] += 1
print(steps[Cell(x: 1, y: 2)] ?? 0)
```

## Sets

A set holds each value once:

```rivet
let visited: Set[string] = Set(["spawn"])
visited.add("cave")
visited.add("cave")
print(visited.has("cave"))
print(visited.len())
```

```luau,beside
local visited: { [string]: true } = { spawn = true }
visited["cave"] = true
visited["cave"] = true
print(visited["cave"] == true)

local count = 0

for _ in visited do -- # counts a list, not a set
	count += 1
end

print(count)
```

`add`, `remove`, `has`, `len`, `copy`, `clear`, and `for x in set`. In the Luau, a set is the table you would write, `{[value] = true}`.

## The same one

`==` asks whether two are the same list, map or set, not whether they hold the same: a second name for a list is `==` to it, and a copy is not. Compare what they hold item by item:

```rivet
let route = ["spawn", "cave"]
let walked = route
let planned = route.copy()
print(walked == route)
print(planned.len() == route.len() and planned[2] == route[2])
```

```luau,beside
local route = { "spawn", "cave" }
local walked = route
local planned = table.clone(route)
print(walked == route)
print(#planned == #route and planned[2] == route[2])
```

So one written out in place is never `==` to another, and Rivet says so:

```rivet,fails
let bag: [string] = []
print(bag == [])
```

```text
main.rivet:2:7: error[same]: this is always false: `[]` makes a new list, and `==` asks whether two are the same list
  2 | print(bag == [])
    |       ^^^^^^^^^
   help: to ask whether it is empty: `bag.len() == 0`
```

A struct is the same way ([chapter 5](05-structs.md)), and a value struct is compared by its values. A map's or set's `len() == 0` asks whether it is empty without counting its keys.

## Tuples

A tuple holds a few values of their own types. A function gives back several values as a tuple, and `let (a, b) = ...` takes one apart:

```rivet
fn low_high(items: [int]) -> (int, int) {
    var low = items[1]
    var high = items[1]

    for n in items {
        low = math.min(low, n)
        high = math.max(high, n)
    }

    (low, high)
}

let (low, high) = low_high([4, 9, 2])
print("{low} to {high}")

for (who, points) in [("Ana", 3), ("Bo", 5)] {
    print("{who}: {points}")
}
```

```luau,beside
local function lowHigh(items: { number }): (number, number)
	local low = items[1]
	local high = items[1]

	for _, n in items do
		low = math.min(low, n)
		high = math.max(high, n)
	end

	return low, high
end

local low, high = lowHigh({ 4, 9, 2 })
print(`{low} to {high}`)

for _, entry in { { "Ana", 3 }, { "Bo", 5 } } :: { { any } } do
	local who, points = entry[1], entry[2]
	print(`{who}: {points}`)
end
```

A tuple is Luau's several return values, so nothing is made for it. When a tuple grows past three or four values, or its parts need names, make it a struct.

## The pieces of a text

A round's enemies or a map's rows are often written as one text. `string.match` finds the first piece that fits a pattern, and `for ... in string.gmatch(...)` goes through every one. Each `( )` in the pattern is a capture, and the captures come as a tuple:

```rivet
let wave = "goblin x12, ogre x2"

for (kind, count) in string.gmatch(wave, "(%a+) x(%d+)") {
    print("{int.parse(count) ?? 0} of {kind}")
}

for word in string.gmatch("hold the gate", "%a+") {
    print(string.upper(word))
}

let (first, _) = string.match(wave, "(%a+) x(%d+)") ?? ("nobody", "0")
print("{first} comes first")
```

```luau,beside
local wave = "goblin x12, ogre x2"

for kind, count in string.gmatch(wave, "(%a+) x(%d+)") do
	print(`{tonumber(count) or 0} of {kind}`)
end

for word in string.gmatch("hold the gate", "%a+") do
	print(string.upper(word))
end

local first = string.match(wave, "(%a+) x(%d+)") or "nobody"
print(`{first} comes first`)
```

The compiler counts the captures. In Luau a name too many is `nil` in every turn, and nothing says so:

```rivet,fails
let wave = "goblin x12, ogre x2"

for (kind, count) in string.gmatch(wave, "(%a+) x%d+") {
    print("{count} of {kind}")
}
```

```text
main.rivet:3:5: error[values]: this pattern has 1 capture, and `for` names 2
  3 | for (kind, count) in string.gmatch(wave, "(%a+) x%d+") {
    |     ^^^^^^^^^^^^^
   help: put `( )` around each piece of the pattern that a name is for: `"(%w+)=(%w*)"`
```

```text
$ rivet run tour/main.rivet
2
4
Ana, Bo, Cy
[0, 1, 0]
Ana, then Bo
best 75
17
5, [3, 5, 7], ["#2", "#3", "#5", "#7"], has 5: true
Dot, Fay, Pip
1 found, all: false
1. Bo
[3, 5], [2, 3, 5]
20
turret costs 20
mine costs 12
["cod": 2, "eel": 1]
2
true
2
true
true
2 to 9
Ana: 3
Bo: 5
12 of goblin
2 of ogre
HOLD
THE
GATE
goblin comes first
```

Next: [results and errors](09-results.md).
