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

```luau,beside
local coins = 25

if coins > 30 then
	print("rich")
elseif coins > 0 then
	print("some")
else
	print("none")
end
```

The braces are always there, and the test is always a `bool`.

`if` gives a value, so it does what Luau's `x and y or z` does, without the bug when `y` is `false` or `nil`:

```rivet
let coin_name = if coins > 30 { "RareCoin" } else { "Coin" }
print(coin_name)
```

```luau,beside
local coinName = if coins > 30 then "RareCoin" else "Coin"
print(coinName)
```

Both branches must give the same type, and an `if` that gives a value needs its `else`.

```rivet,fails
let coins = 25
let size = if coins > 30 { "big" }
print(size)
```

```text
main.rivet:2:12: error[flow]: an `if` that gives a value needs an `else`
  2 | let size = if coins > 30 { "big" }
    |            ^^^^^^^^^^^^^^^^^^^^^^^
   help: `else { ... }` has the value for when it isn't so, or `nil`
```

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

```luau,beside
for i = 1, 5 do
	if i % 2 == 0 then
		continue
	end

	print(i)
end
```

`for x in list` goes through a list; [chapter 8](08-collections.md) has lists and maps. `_` names a value you don't need:

```rivet
for _ in 1..2 {
    print("again")
}
```

```luau,beside
for _ = 1, 2 do
	print("again")
end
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

```luau,beside
local score = 0

while score < 100 do
	score += 30
end

while true do
	score -= 7

	if score < 0 then
		break
	end
end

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

```luau,beside
local queue = 3

local function nextTurn(): number?
	if queue == 0 then
		return nil
	end

	queue -= 1
	return queue
end

local left = nextTurn()

while left ~= nil do
	print(`{left} to go`)
	left = nextTurn()
end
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

```luau,beside
local shelves = { { 4, 2 }, { 0, 7 }, { 5 } }

for _, shelf in shelves do
	local empty = false

	for _, jars in shelf do
		if jars == 0 then
			print("an empty place")
			empty = true
			break
		end
	end

	if empty then
		break
	end
end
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

```luau,beside
local size

if score == 0 then
	size = "none"
elseif score == 1 or score == 2 or score == 3 then
	size = "few"
else
	size = "many"
end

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
