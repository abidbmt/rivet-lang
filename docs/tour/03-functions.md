# 3. Functions

```rivet
fn add(a: int, b: int) -> int {
    a + b
}

print(add(2, 3))
```

```luau,beside
local function add(a: number, b: number): number
	return a + b
end

print(add(2, 3))
```

A function names each value it takes with its type, and the type it gives back after `->`. Its last line is its value: no `return` needed. One that gives nothing leaves out the `->`.

`return` leaves early:

```rivet
fn sign(x: number) -> int {
    if x < 0 {
        return -1
    }

    if x == 0 { 0 } else { 1 }
}
```

```luau,beside
local function sign(x: number): number
	if x < 0 then
		return -1
	end

	return if x == 0 then 0 else 1
end
```

Every call is checked: the count of values, and each one's type.

```rivet,fails
fn heal(amount: int) -> int {
    amount * 2
}

heal("lots")
```

```text
main.rivet:5:6: error[wrong-type]: expected int, and this is string
  5 | heal("lots")
    |      ^^^^^^
```

## Order

Functions can call each other in any order. A line at the top level runs when the game starts, in order, so it calls only functions declared above it.

```rivet
fn is_even(n: int) -> bool {
    if n == 0 { true } else { is_odd(n - 1) }
}

fn is_odd(n: int) -> bool {
    if n == 0 { false } else { is_even(n - 1) }
}

print(is_even(10))
```

```luau,beside
local isOdd -- named first, since isEven calls it

local function isEven(n: number): boolean
	return if n == 0 then true else isOdd(n - 1)
end

function isOdd(n: number): boolean
	return if n == 0 then false else isEven(n - 1)
end

print(isEven(10))
```

## Defaults and named values

A value can have a default, which a call leaves out. After the values given in order, a call can name the rest, so a call with many options reads clearly:

```rivet
fn spawn_ring(count: int, radius: number = 10, label: string = "ring") -> string {
    "{label}: {count} at {radius}"
}

print(spawn_ring(8))
print(spawn_ring(8, radius: 20))
print(spawn_ring(8, label: "stars"))
```

```luau,beside
local function spawnRing(count: number, options: { radius: number?, label: string? }?): string
	local radius = if options and options.radius then options.radius else 10
	local label = if options and options.label then options.label else "ring"
	return `{label}: {count} at {radius}`
end

print(spawnRing(8))
print(spawnRing(8, { radius = 20 }))
print(spawnRing(8, { label = "stars" }))
```

A default is worked out at each call, so a default `[]` is a new list every time. It can read a `let` whose value is written out, of this file or of another it names with `use`, so a number that several files share is written once:

```rivet
let RADIUS = 10

fn ring_at(place: string, radius: number = RADIUS * 2) -> string {
    "{place}: {radius}"
}

print(ring_at("the gate"))
```

```luau,beside
local RADIUS = 10

local function ringAt(place: string, radius: number?): string
	return `{place}: {if radius == nil then RADIUS * 2 else radius}`
end

print(ringAt("the gate"))
```

## Any number of values

The last value can be any number of values: `scores: int...`. Inside, `scores` is a list of them. A list you have already gives its values with `...` after it:

```rivet
fn best_of(scores: int...) -> int {
    var best = 0

    for s in scores {
        best = math.max(best, s)
    }

    best
}

print(best_of(3, 9, 4))
print(best_of())

let rounds = [7, 2]
print(best_of(rounds...))
```

```luau,beside
local function bestOf(...: number): number
	local best = 0

	for _, s in { ... } do
		best = math.max(best, s)
	end

	return best
end

print(bestOf(3, 9, 4))
print(bestOf())

local rounds = { 7, 2 }
print(bestOf(table.unpack(rounds)))
```

## Function values

`|x| ...` is a function value. Its type is written `fn(int) -> int`. A function's name is a function value too.

```rivet
fn sum_of(items: [int], value: fn(int) -> int) -> int {
    var sum = 0

    for item in items {
        sum += value(item)
    }

    sum
}

print(sum_of([1, 2, 3], |n| n * n))
print(sum_of([-4, 0, 9], sign))
```

```luau,beside
local function sumOf(items: { number }, value: (number) -> number): number
	local sum = 0

	for _, item in items do
		sum += value(item)
	end

	return sum
end

print(sumOf({ 1, 2, 3 }, function(n)
	return n * n
end))
print(sumOf({ -4, 0, 9 }, sign))
```

The types of `n` come from where the function value goes, so you don't write them.

A `fn` inside another is a function value with a name. It reads and changes the names around it:

```rivet
fn total_positive(items: [int]) -> int {
    var total = 0

    fn keep(n: int) {
        if n > 0 {
            total += n
        }
    }

    for item in items {
        keep(item)
    }

    total
}

print(total_positive([3, -1, 4]))
```

```luau,beside
local function totalPositive(items: { number }): number
	local total = 0

	local function keep(n: number)
		if n > 0 then
			total += n
		end
	end

	for _, item in items do
		keep(item)
	end

	return total
end

print(totalPositive({ 3, -1, 4 }))
```

What a function value reads is checked as well. `c` is a `Catch` here, since `bucket` is a list of them:

```rivet,fails
struct Catch {
    weight: number
}

let bucket = [Catch(weight: 2.5), Catch(weight: 4)]
let weights = bucket.map(|c| c.wieght)
print(weights)
```

```text
main.rivet:6:32: error[no-member]: `Catch` has no field `wieght`
  6 | let weights = bucket.map(|c| c.wieght)
    |                                ^^^^^^
   help: did you mean `weight`?
```

In Luau, `c.wieght` is `nil`, so the new list is empty, and nothing says why.

## Generic functions

A function that works for any type names its type parameters in `[ ]`. Each call learns them from its values.

```rivet
fn best[T](items: [T], score: fn(T) -> number) -> T? {
    var top: T? = nil
    var high = 0.0

    for item in items {
        if top == nil or score(item) > high {
            top = item
            high = score(item)
        }
    }

    top
}

let biggest = best([3, 9, 4], |n| n) ?? 0
let longest = best(["a", "abc", "ab"], |s| string.len(s)) ?? ""
print("{biggest} {longest}")
```

```luau,beside
local function best<T>(items: { T }, score: (T) -> number): T?
	local top: T? = nil
	local high = 0

	for _, item in items do
		if top == nil or score(item) > high then
			top = item
			high = score(item)
		end
	end

	return top
end

local biggest = best({ 3, 9, 4 }, function(n)
	return n
end) or 0
local longest = best({ "a", "abc", "ab" }, function(s)
	return #s
end) or ""
print(`{biggest} {longest}`)
```

Inside, a `T` can be passed, kept and compared with `==`, so a generic function works for every type it is given. A bound lets it do more: `[T: Priced]` takes only a type that is `Priced`, and calls its methods ([chapter 5](05-structs.md#traits)). `T?` is "a `T` or `nil`": a list may be empty.

## Run it

```text
$ rivet run tour/main.rivet
5
true
ring: 8 at 10
ring: 8 at 20
stars: 8 at 10
the gate: 20
9
0
7
14
0
7
9 abc
```

Next: [control flow](04-control-flow.md).
