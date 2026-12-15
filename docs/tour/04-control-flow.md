# 4. Control flow

## if

```rivet
let coins = 25

if coins > 30 {
    print("rich")
} else if coins > 0 {
    print("some")
} else {
    print("none")
}
```

The braces are always there, and the test is always a `bool`.

`if` gives a value, so it does what Luau's `x and y or z` does, without the bug when `y` is `false` or `nil`:

```rivet
let coin_name = if coins > 30 { "RareCoin" } else { "Coin" }
print(coin_name)
```

Both branches must give the same type, and an `if` that gives a value needs its `else`.

## Loops

`for` counts through a range. `1..5` is 1 to 5, both ends included.

```rivet
for i in 1..5 {
    if i % 2 == 0 {
        continue
    }

    print(i)
}
```

`for x in list` goes through a list; [chapter 8](08-collections.md) has lists and maps. `_` names a value you don't need:

```rivet
for _ in 1..2 {
    print("again")
}
```

`while` runs while its test holds. `loop` runs until a `break`:

```rivet
var score = 0

while score < 100 {
    score += 30
}

loop {
    score -= 7

    if score < 0 {
        break
    }
}

print(score)
```

`while let` runs while a function gives a value rather than `nil`, and names it each time ([chapter 7](07-nil.md)):

```rivet
var queue = 3

fn next_turn() -> int? {
    if queue == 0 {
        return nil
    }

    queue -= 1
    queue
}

while let left = next_turn() {
    print("{left} to go")
}
```

A loop can have a name, written before it. `break` and `continue` with the name leave that loop, or go on to its next turn, from a loop inside it:

```rivet
let shelves = [[4, 2], [0, 7], [5]]

shelves: for shelf in shelves {
    for jars in shelf {
        if jars == 0 {
            print("an empty place")
            break shelves
        }
    }
}
```

In Luau, the inner loop sets a flag, breaks, and the outer loop tests the flag after it. Rivet writes that Luau for you.

## match

`match` picks the arm that fits a value. Its full power is in [the next chapter but one](06-enums.md); on numbers and strings it is a tidy `if` chain, and gives a value:

```rivet
let size = match score {
    0 => "none"
    1 | 2 | 3 => "few"
    _ => "many"
}

print(size)
```

## Run it

```text
$ rivet run tour/main.rivet
some
Coin
1
3
5
again
again
-6
2 to go
1 to go
0 to go
an empty place
many
```

Next: [structs](05-structs.md).
