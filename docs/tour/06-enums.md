# 6. Enums and match

An enum is a type with a fixed set of cases.

```rivet
enum Tool {
    Sword
    Bow
    Staff
}

var held = Tool.Sword
held = .Bow
```

`.Bow` is short for `Tool.Bow` wherever the type is already known. A typo in a case is a compile error, where a Luau string such as `"Bwo"` would quietly match nothing.

## Cases that carry values

A case can hold values of its own, which only that case has:

```rivet
struct Wall {
    health: number = 40
}

enum Goal {
    Walking
    Hitting(wall: Wall, next_swing: number)
    Stunned(until_time: number)
}

var goal = Goal.Walking
goal = .Stunned(until_time: 12)
goal = Goal.Hitting(Wall(), next_swing: 3)
```

An enemy that is hitting has a wall and a time to swing again. One that is walking has neither, so no code can read a wall it doesn't have. In Luau this is a table with a `kind` string and fields that are `nil` most of the time.

## match

`match` takes a value apart by its case. It must cover every case:

```rivet
fn describe(goal: Goal) -> string {
    match goal {
        Walking => "walking"
        Hitting(wall, next_swing) => "hitting a wall at {wall.health}, again at {next_swing}"
        Stunned(until_time) => "stunned until {until_time}"
    }
}

print(describe(goal))
```

Add a case to `Goal` later, and every `match` that doesn't handle it stops compiling, each one named. This is the main reason to use enums:

```rivet,fails
enum Tool {
    Sword
    Bow
    Staff
}

fn reach(tool: Tool) -> int {
    match tool {
        Sword => 4
        Bow => 30
    }
}
```

```text
main.rivet:8:5: error[match]: this `match` misses `Staff`
  8 |     match tool {
    |     ^^^^^^^^^^^^
   help: add `Staff => ...`, or `_ => ...` for the rest
```

An arm can test more with `if`, join cases with `|`, and skip a value with `_`. Arms are tried in order:

```rivet
fn urgent(goal: Goal) -> bool {
    match goal {
        Hitting(_, next_swing) if next_swing < 1 => true
        Hitting(_, _) | Stunned(_) => false
        Walking => false
    }
}

print(urgent(goal))
```

`match` works on ints and strings too, where `_` takes the rest.

## Methods

What each case is worth or says goes inside the enum, after its cases, as a struct's methods do ([chapter 5](05-structs.md)). `self` is the case:

```rivet
enum Gem {
    Ruby
    Pearl
    Opal

    fn worth(self) -> int {
        match self {
            Ruby => 50
            Pearl => 20
            Opal => 35
        }
    }

    fn dearest() -> Gem {
        .Ruby
    }
}

let found = Gem.Pearl
print(found.worth())
print(Gem.dearest())
```

A function without `self`, such as `dearest`, is called on the enum's name. In Luau, a table of worths keyed by string sits beside the enum, and a typo in a key gives `nil`. An enum can be a trait's too, `enum Gem: Priced`, as a struct is.

## Every case

`Gem.cases` is every case of an enum whose cases hold nothing, in the order they are written:

```rivet
for gem in Gem.cases {
    print("{gem} is worth {gem.worth()}")
}

print(Gem.cases.len())
```

A case added to the enum later is in it too. In Luau, a list of every name sits beside the enum, and a name left out of it is skipped with no word. Rivet warns at a list of every case written out, and `rivet fix` writes `Gem.cases` for it.

## Comparing cases

`==` compares with a case that holds nothing:

```rivet
if held == .Bow {
    print("aim")
}
```

A case that holds values is taken apart with `match`, or with `if let` ([chapter 7](07-nil.md)).

## States that go somewhere

A case can say which cases may follow it, after `->`. The enum is then a state machine, and Rivet checks every move:

```rivet
enum Door {
    Shut -> Open | Locked
    Open -> Shut
    Locked -> Shut
}

var door = Door.Shut
door = .Open
door = .Shut
door = .Locked
print(door)
```

A move its case doesn't name is an error where Rivet can see the case, as here, and stops the game at its line where it can't:

```rivet,fails
enum Door {
    Shut -> Open | Locked
    Open -> Shut
    Locked -> Shut
}

var door = Door.Locked
door = .Open
```

```text
main.rivet:8:1: error[goes]: `door` can't go from Locked to Open: Locked goes to Shut
  8 | door = .Open
    | ^^^^^^^^^^^^
   help: if it may, name it after `Locked ->` in `enum Door`
```

In Luau, a door's state is a string set anywhere, and a locked door that opens is found by a player. What belongs to one state, such as a timer that closes an open door, can end with it: `after(5) until door` ([lifetimes](../guides/lifetimes.md#until-a-state)).

## Generic enums

An enum can take type parameters. Rivet's own `Result` is one ([chapter 9](09-results.md)).

```rivet
enum Loaded[T] {
    Ready(value: T)
    Waiting
    Failed(reason: string)
}

let level: Loaded[int] = .Ready(3)

let shown = match level {
    Ready(value) => "level {value}"
    Waiting => "loading"
    Failed(reason) => reason
}

print(shown)
```

```text
$ rivet run tour/main.rivet
hitting a wall at 40, again at 3
false
20
Ruby
Ruby is worth 50
Pearl is worth 20
Opal is worth 35
3
aim
Locked
level 3
```

Next: [nil and optional values](07-nil.md).
