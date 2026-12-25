# What Rivet can't do yet

What people who come from Luau or another language reach for and don't find, each with what to write instead. Every sample here is tried against today's Rivet with each change: once Rivet can do it, the check fails and the entry goes. The forms that are planned are in [Every form, under Planned](../language.md#planned).

## Walk over every match of a pattern

```rivet,fails
for word in string.gmatch("red green", "%a+") {
    print(word)
}
```

```text
main.rivet:1:13: error[flow]: `for` goes over a range, `1..10`, a list, a map, a set or an `Iterator`, and this is any
  1 | for word in string.gmatch("red green", "%a+") {
    |             ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
```

Until then, cut the text up, or look for one match at a time with `string.find`:

```rivet,new
for word in string.split("red green", " ") {
    print(word)
}
```

## Wait for a Roblox event in the middle of a function

```rivet,fails
let part = Part(Parent: workspace)
part.Touched.Wait()
print("touched")
```

```text
main.rivet:2:14: error[event]: a Roblox event is heard with `on` in Rivet, not waited for
  2 | part.Touched.Wait()
    |              ^^^^
   help: put the lines that come after it in `on part.Touched { ... }`; where it takes a known time, `await task.wait(seconds)`
```

What comes after goes into `on`, with a `var` where it should happen a single time:

```rivet,new
let part = Part(Parent: workspace)
var touched = false

on part.Touched {
    if not touched {
        touched = true
        print("touched")
    }
}
```

## Several cores

Rivet has no form for Parallel Luau, and doesn't stop you from calling `task.desynchronize()`, which only works in a script under an `Actor`. Write that one piece in Luau, as an `Actor` with its script in the game's [`place/`](reference/project.md) folder. First see [whether you need it](guides/speed.md): the crowds of our own games run on one core. (Seen: 2026-12-25.)

## A method on an entity or a tag

```rivet,fails
entity struct Unit {
    at: Vector3

    fn far(self) -> number {
        self.at.Magnitude
    }
}
```

```text
main.rivet:4:8: error[planned]: a method of a tag or entity struct is planned, not built yet
  4 |     fn far(self) -> number {
    |        ^^^
   help: until then: write it outside, with what it is for as its first value: `fn dim(lamp: Lamp) { ... }`
```

A function beside it:

```rivet,new
entity struct Unit {
    at: Vector3
}

fn far(unit: Unit) -> number {
    unit.at.Magnitude
}
```

## A method with a type of its own

```rivet,fails
struct Bag {
    size: int

    fn pick[T](self, items: [T]) -> T {
        items[self.size]
    }
}
```

```text
main.rivet:4:8: error[planned]: a generic method is planned, not built yet
  4 |     fn pick[T](self, items: [T]) -> T {
    |        ^^^^
   help: until then: write it outside the struct, with the struct as its first value: `fn pick[T](bag: Bag, items: [T]) -> T`
```

```rivet,new
struct Bag {
    size: int
}

fn pick[T](bag: Bag, items: [T]) -> T {
    items[bag.size]
}
```

## A range as a value

```rivet,fails
print([1..8].map(|i| i * 2))
```

```text
main.rivet:1:8: error[planned]: a range as a value is planned, not built yet
  1 | print([1..8].map(|i| i * 2))
    |        ^^^^
   help: a range, `a..b`, goes after `for x in`, or in `list[a..b]`
```

```rivet,new
var doubled: [int] = []

for i in 1..8 {
    doubled.push(i * 2)
}
```

## Numbers in a row in a `match`

```rivet,fails
let score = 5

let size = match score {
    1..9 => "few"
    _ => "many"
}
```

```text
main.rivet:4:5: error[planned]: this pattern is planned, not built yet
  4 |     1..9 => "few"
    |     ^^^^
   help: until then: an arm has a case, a number, a string, a bool, or `_` for the rest; a tuple is taken apart before: `let (a, b) = pair`
```

```rivet,new
let score = 5
let size = if score < 10 { "few" } else { "many" }
```

## Take a pair apart in a closure

```rivet,fails
let spots = [(1, 2), (3, 4)]
print(spots.map(|(x, y)| x + y))
```

```text
main.rivet:2:18: error[syntax]: expected a parameter's name or `|`, found `(`
  2 | print(spots.map(|(x, y)| x + y))
    |                  ^
```

```rivet,new
let spots = [(1, 2), (3, 4)]
var sums: [int] = []

for (x, y) in spots {
    sums.push(x + y)
}
```

## A trait for a type that isn't yours

```rivet,fails
trait Priced {
    fn price(self) -> int
}

impl Priced for Part {
    fn price(self) -> int {
        1
    }
}
```

```text
main.rivet:5:1: error[planned]: `impl` is planned, not built yet
  5 | impl Priced for Part {
    | ^^^^^^^^^^^^^^^^^^^^^^
```

A function that takes the type, or a struct of your own that holds it.
