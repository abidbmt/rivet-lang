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

```luau,beside
type Tool = "Sword" | "Bow" | "Staff"

local held: Tool = "Sword"
held = "Bow"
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

```luau,beside
type Wall = { health: number }

type Goal =
	{ kind: "Walking" }
	| { kind: "Hitting", wall: Wall, nextSwing: number }
	| { kind: "Stunned", untilTime: number }

local goal: Goal = { kind = "Walking" }
goal = { kind = "Stunned", untilTime = 12 }
goal = { kind = "Hitting", wall = { health = 40 }, nextSwing = 3 }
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

```luau,beside
local function describe(goal: Goal): string
	if goal.kind == "Walking" then
		return "walking"
	elseif goal.kind == "Hitting" then
		return `hitting a wall at {goal.wall.health}, again at {goal.nextSwing}`
	elseif goal.kind == "Stunned" then
		return `stunned until {goal.untilTime}`
	end

	error(`no words for {goal.kind}`) -- found when an enemy gets there
end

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

An arm can test more with `if`, join cases with `|`, and skip a value with `_`. A case whose values the arm doesn't read is its name alone, `Stunned`. Arms are tried in order:

```rivet
fn urgent(goal: Goal) -> bool {
    match goal {
        Hitting(_, next_swing) if next_swing < 1 => true
        Hitting | Stunned => false
        Walking => false
    }
}

print(urgent(goal))
```

```luau,beside
local function urgent(goal: Goal): boolean
	return goal.kind == "Hitting" and goal.nextSwing < 1
end

print(urgent(goal))
```

`match` works on ints and strings too, where `_` takes the rest.

On an enum, name the cases and leave `_` out: with a `_`, a case added later goes there without a word, as it does to the `else` of `if tool == .Bow { ... } else { ... }`. `rivet uses Tool` lists each place that would take a new case so.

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

```luau,beside
type Gem = "Ruby" | "Pearl" | "Opal"

local WORTH: { [Gem]: number } = {
	Ruby = 50,
	Pearl = 20,
	Opal = 35,
}

local function dearest(): Gem
	return "Ruby"
end

local found: Gem = "Pearl"
print(WORTH[found])
print(dearest())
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

```luau,beside
local GEMS: { Gem } = { "Ruby", "Pearl", "Opal" } -- kept in step by hand

for _, gem in GEMS do
	print(`{gem} is worth {WORTH[gem]}`)
end

print(#GEMS)
```

A case added to the enum later is in it too. In Luau, a list of every name sits beside the enum, and a name left out of it is skipped with no word. Rivet warns at a list of every case written out, and `rivet fix` writes `Gem.cases` for it.

## Asking for one case

`match` is for every case. To ask about one, an enum whose cases hold nothing is compared with `==`, as a number is:

```rivet
if held == .Bow {
    print("aim")
}
```

```luau,beside
if held == "Bow" then
	print("aim")
end
```

Where cases hold values, `is` asks which case it is, whatever it holds, `is not` the opposite, and `==` asks for the case with just those values in it. `if let` takes what one case holds, and `else` is every other case:

```rivet
print(goal is .Hitting)
print(goal is not .Walking)
print(goal == .Stunned(until_time: 12))

if let Hitting(wall, _) = goal {
    wall.health -= 10
    print("{wall.health} left")
} else if let Stunned(until_time) = goal {
    print("stunned until {until_time}")
}
```

```luau,beside
print(goal.kind == "Hitting")
print(goal.kind ~= "Walking")
print(goal.kind == "Stunned" and goal.untilTime == 12)

if goal.kind == "Hitting" then
	goal.wall.health -= 10
	print(`{goal.wall.health} left`)
elseif goal.kind == "Stunned" then
	print(`stunned until {goal.untilTime}`)
end
```

So `goal == .Hitting` is an error, since a wall and a time belong to it, and the help writes `goal is .Hitting`. A `match` that asks for one case and gives `false` or nothing for the rest warns, and `rivet fix` writes the shorter form.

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

```luau,beside
type Door = "Shut" | "Open" | "Locked"

local MOVES: { [Door]: { [Door]: boolean } } = {
	Shut = { Open = true, Locked = true },
	Open = { Shut = true },
	Locked = { Shut = true },
}

local door: Door = "Shut"

local function go(to: Door)
	if not MOVES[door][to] then
		error(`a door can't go from {door} to {to}`)
	end

	door = to
end

go("Open")
go("Shut")
go("Locked")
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

```luau,beside
type Loaded<T> =
	{ kind: "Ready", value: T }
	| { kind: "Waiting" }
	| { kind: "Failed", reason: string }

local level: Loaded<number> = { kind = "Ready", value = 3 }
local shown

if level.kind == "Ready" then
	shown = `level {level.value}`
elseif level.kind == "Waiting" then
	shown = "loading"
else
	shown = level.reason
end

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
true
true
false
30 left
Locked
level 3
```

Next: [nil and optional values](07-nil.md).
