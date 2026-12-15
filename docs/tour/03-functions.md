# 3. Functions

```rivet
fn add(a: int, b: int) -> int {
    a + b
}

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

A default is worked out at each call, so a default `[]` is a new list every time.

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

Inside, a `T` can be passed, kept and compared with `==`, so a generic function works for every type it is given. A bound lets it do more: `[T: Priced]` takes only a type that is `Priced`, and calls its methods ([chapter 5](05-structs.md#traits)). `T?` is "a `T` or `nil`": a list may be empty.

## Run it

```text
$ rivet run tour/main.rivet
5
true
ring: 8 at 10
ring: 8 at 20
stars: 8 at 10
9
0
7
14
0
7
9 abc
```

Next: [control flow](04-control-flow.md).
