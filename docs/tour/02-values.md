# 2. Values and types

Every value has a type, known when Rivet compiles. You rarely write one: a name's type comes from its value.

| Type | Holds | Written |
|---|---|---|
| `int` | a whole number | `40`, `-3`, `1_000_000`, `0xff`, `0b1010` |
| `number` | any number | `2.5`, `1.0`, `2.5e-3` |
| `string` | text | `"coins"` |
| `bool` | `true` or `false` | `true` |

## Whole numbers and numbers

A number written whole is an `int`. One with a `.` or an exponent is a `number`. An `int` goes anywhere a `number` does, never the other way.

```rivet
let coins = 40
let speed = 2.5
let both = coins * speed
```

```luau,beside
local coins = 40
local speed = 2.5
local both = coins * speed
```

On two ints, `+ - * // %` give an int. `/` and `^` always give a number, since `7 / 2` is `3.5`. `//` divides and rounds down.

```rivet
let halves = coins // 3
let left = coins % 3
let exact = coins / 3
print("{halves} each, {left} left, or {exact}")
```

```luau,beside
local halves = coins // 3
local left = coins % 3
local exact = coins / 3
print(`{halves} each, {left} left, or {exact}`)
```

An int stays whole. A value that might not be is a compile error, not a quiet `13.333`:

```rivet,fails
var gold = 40
gold = gold / 3
```

```text
main.rivet:2:8: error[numbers]: expected int, and this is number
  2 | gold = gold / 3
    |        ^^^^^^^^
   help: `/` always gives a number; `//` divides ints into an int: `gold // 3`
```

`math.floor`, `math.ceil` and `math.round` turn a number into an int. `math.max`, `min`, `abs`, `clamp` and `sign` give an int when every value they are given is one.

```rivet
let price: int = math.round(coins * 1.5)
let capped = math.min(coins, 25)
print(price + capped)
```

```luau,beside
local price = math.round(coins * 1.5) -- a number: nothing keeps it whole
local capped = math.min(coins, 25)
print(price + capped)
```

## Operators

From loosest to tightest:

| | |
|---|---|
| `??` | a value for `nil` ([chapter 7](07-nil.md)) |
| `or`, `and`, `not` | on `bool`s only |
| `== != < <= > >=` | comparisons |
| `+ -` | add, subtract, join strings |
| `* / // %` | multiply and divide |
| `as?` | check a type ([chapter 7](07-nil.md)) |
| `-` | negate |
| `^` | power |
| calls, `[ ]`, `.` | |

`and`, `or`, `not` and `if` take a `bool`, never a number or a value that may be `nil`. Luau's `x and y or z` trick is an `if` in Rivet ([chapter 4](04-control-flow.md)).

```rivet,fails
let lives = 3

if lives {
    print("still in")
}
```

```text
main.rivet:3:4: error[wrong-type]: expected bool, and this is int
  3 | if lives {
    |    ^^^^^
   help: ask something of it, such as `lives > 0`
```

Write what you mean: `if lives > 0`.

Changing a `var` has a short form for each operator: `+= -= *= /= //= %= ^=`.

```rivet
var score = 10
score += 5
score *= 2
score //= 4
print(score)
```

```luau,beside
local score = 10
score += 5
score *= 2
score //= 4
print(score)
```

## Writing a type down

After a name, `:` and the type. You need it when the value alone doesn't say, such as an empty list, or to make a whole number a `number`:

```rivet
let ratio: number = 1
let empty: [string] = []
let found: Part? = nil
print("{ratio}, {empty.len()} names, nothing found: {found == nil}")
```

```luau,beside
local ratio: number = 1
local empty: { string } = {}
local found: Part? = nil
print(`{ratio}, {#empty} names, nothing found: {found == nil}`)
```

`Part?` is a `Part` or `nil`. [Chapter 7](07-nil.md) is all about `?`.

`type` gives a type a second name, which reads better where the same type is written often. `type PlayerId: int` makes a type of its own: an id is an int, but no other int passes for one, so a place's id can't go where a player's should. A number written out still fits, and `x as PlayerId` says an int is one:

```rivet
type PlayerId: int

type Tally = [PlayerId: int]

let tally: Tally = [:]
tally[7] = 30
print(tally)
```

```luau,beside
type PlayerId = number -- the same type as any other number

type Tally = { [PlayerId]: number }

local tally: Tally = {}
tally[7] = 30

for id, points in tally do
	print(`[{id}: {points}]`)
end
```

`print` and `{}` in a string show any value as Rivet writes it: a list as `[2, 3]`, a map as `[7: 30]`, a struct with its fields named.

Two such types never mix, though both are whole numbers underneath:

```rivet,fails
type Coins: int

type Tickets: int

let coins: Coins = 40
var tickets: Tickets = 0
tickets += coins
print(tickets)
```

```text
main.rivet:7:1: error[kinds]: `+` on Tickets and Coins: one would pass for the other
  7 | tickets += coins
    | ^^^^^^^^^^^^^^^^
   help: Tickets and Coins are two kinds; say how one becomes the other: `(x * RATE) as Tickets`
```

In Luau both are numbers, so this runs, and every game of the fair pays as many tickets as the player has coins. Where one does become the other, `as` says so: `tickets += (coins // 5) as Tickets`.

## Strings to numbers

`int.parse` and `number.parse` read a number from text. Text might not hold one, so they give `int?` and `number?`: you must say what happens when it doesn't. `??` gives a value for that case.

```rivet
let typed = int.parse("123") ?? 0
let given = number.parse("2.5") ?? 1.0
print(typed + given)
```

```luau,beside
local typed = tonumber("123") or 0
local given = tonumber("2.5") or 1
print(typed + given)
```

## Run it

Every sample on this page, run together:

```rivet
print(both)
```

```text
$ rivet run tour/main.rivet
13 each, 1 left, or 13.333333333333334
85
7
1, 0 names, nothing found: true
[7: 30]
125.5
100
```

Next: [functions](03-functions.md).
