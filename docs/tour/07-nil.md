# 7. Nil and optional values

In Luau, any value can be `nil`, and a `nil` you didn't expect stops the game at run time, far from where it came from. In Rivet, a value can be `nil` only when its type says so: `int?` is an `int` or `nil`. Plain `int` is never `nil`.

So the checker knows each place a `nil` can come from, and makes you say what happens there.

```rivet
let ages: [string: int] = ["Ana": 9, "Bo": 4]
let age = ages["Cy"]
```

```luau,beside
local ages: { [string]: number } = { Ana = 9, Bo = 4 }
local age = ages["Cy"] -- typed number, and it is nil
```

Reading a map gives `int?`, since the key may not be there. Using it as an `int` is a compile error:

```rivet,fails
fn double(n: int) -> int {
    n * 2
}

let ages: [string: int] = ["Ana": 9]
let age = ages["Cy"]
print(double(age))
```

```text
main.rivet:7:14: error[maybe-nil]: expected int, and this is int?
  7 | print(double(age))
    |              ^^^
   help: handle the nil where `age` is made: `if let age = ages["Cy"] { ... }`
```

There are a few ways to handle it.

## ?? gives a value instead

```rivet
print((age ?? 0) + 1)
```

```luau,beside
print((age or 0) + 1)
```

The brackets say what the 1 is added to. Without them `??` would take all of `0 + 1`, which few would guess, so Rivet asks for brackets there too: `age ?? (0 + 1)`.

`??` can also leave instead of giving a value: `?? return` leaves the function, `?? continue` and `?? break` the loop, and `?? error("...")` stops with a message. After the line, the name is plain `int`:

```rivet
fn age_next_year(name: string) -> int {
    let now = ages[name] ?? return 0
    now + 1
}

for name in ["Ana", "Cy", "Bo"] {
    let found = ages[name] ?? continue
    print("{name} is {found}")
}

print(age_next_year("Ana"))
```

```luau,beside
local function ageNextYear(name: string): number
	local now = ages[name]

	if now == nil then
		return 0
	end

	return now + 1
end

for _, name in { "Ana", "Cy", "Bo" } do
	local found = ages[name]

	if found == nil then
		continue
	end

	print(`{name} is {found}`)
end

print(ageNextYear("Ana"))
```

This is the shape most Rivet code has: take what you need at the top, leave when it isn't there, and the rest of the block is free of `nil`.

## if let

`if let` runs its block only when the value is there, with the value named:

```rivet
if let bo = ages["Bo"] {
    print("Bo is {bo}")
} else {
    print("no Bo")
}
```

```luau,beside
local bo = ages["Bo"]

if bo ~= nil then
	print(`Bo is {bo}`)
else
	print("no Bo")
end
```

`while let` does the same in a loop ([chapter 4](04-control-flow.md)).

## A name you tested

A `let`, a parameter or a loop's name never changes. So where a test said it isn't `nil`, it is there, and is written as it is:

```rivet
fn older(one: string, other: string) -> string {
    let a = ages[one]
    let b = ages[other]

    if a == nil {
        print("no age for {one}")
        return other
    }

    if b != nil and b > a { other } else { one }
}

print(older("Ana", "Bo"))
print(older("Cy", "Bo"))
```

```luau,beside
local function older(one: string, other: string): string
	local a = ages[one]
	local b = ages[other]

	if a == nil then
		print(`no age for {one}`)
		return other
	end

	return if b ~= nil and b > a then other else one
end

print(older("Ana", "Bo"))
print(older("Cy", "Bo"))
```

A `var`, a field and a call may give something else the next time they are read, so a test says nothing of them, and `if let` takes the value once:

```rivet,fails
struct Rider {
    name: string
    horse: string? = nil
}

fn say(rider: Rider) {
    if rider.horse != nil {
        print("{rider.name} rides {string.upper(rider.horse)}")
    }
}
```

```text
main.rivet:8:49: error[maybe-nil]: expected string, and this is string?
  8 |         print("{rider.name} rides {string.upper(rider.horse)}")
    |                                                 ^^^^^^^^^^^
   help: a field can change after the test, so it isn't sure: name it first, `let horse = rider.horse`, and test `horse`
```

So there are three ways, and which one depends on what happens when the value is missing:

- `let age = ages[name] ?? return` when nothing else happens then.
- `if age == nil { ... return }` when something does, such as a message.
- `if let` for a `var`, a field or a call, and when both sides do something.

## A type that may be nil

Write `?` after a type to allow `nil`. A function that might have no answer says so in its type:

```rivet
struct Player2 {
    name: string
    best: int? = nil
}

fn best_of(p: Player2) -> int {
    p.best ?? 0
}

let ana = Player2(name: "Ana")
print(best_of(ana))
ana.best = 12
print(best_of(ana))
```

```luau,beside
type Player2 = { name: string, best: number? }

local function bestOf(p: Player2): number
	return p.best or 0
end

local ana: Player2 = { name = "Ana" }
print(bestOf(ana))
ana.best = 12
print(bestOf(ana))
```

## ! when you know better

`!` takes the value out, and stops with an error naming the expression if it is `nil`. Use it where `nil` would be a bug, not a case to handle:

```rivet
let nine = ages["Ana"]!
print(nine)
```

```luau,beside
local nine = assert(ages["Ana"], "Ana has no age")
print(nine)
```

If `ages` had no `"Ana"`, the game would stop with ``main.rivet:52: `ages["Ana"]` is nil``, at that line.

```text
$ rivet run tour/main.rivet
1
Ana is 9
Bo is 4
10
Bo is 4
Ana
no age for Cy
Bo
0
12
9
```

## Instances that may not be there

Roblox gives `nil` all the time: a child that isn't there, a part that isn't a player's. Rivet types these as optional, so the same tools apply.

```rivet,new
on workspace.ChildAdded |child| {
    let model = child as? Model ?? return
    let head = model.FindFirstChild("Head") as? BasePart ?? return
    head.Color = Color3.fromRGB(255, 0, 0)
}
```

```luau,beside
workspace.ChildAdded:Connect(function(child)
	if not child:IsA("Model") then
		return
	end

	local head = child:FindFirstChild("Head")

	if head == nil or not head:IsA("BasePart") then
		return
	end

	head.Color = Color3.fromRGB(255, 0, 0)
end)
```

`as?` checks an Instance's class: `child as? Model` is a `Model?`, the child if it is a Model and `nil` if not. `x is Model` asks the same as a `bool`.

`?.` reads a field or calls a method through a value that may be `nil`, giving `nil`, and skips the rest of the chain:

```rivet
let found = workspace.FindFirstChild("Tree") as? Model
let leaves = found?.FindFirstChild("Leaves") as? BasePart
let top = leaves?.CFrame.Position
leaves?.Destroy()
print(top?.Y ?? 0)
```

```luau,beside
local found = workspace:FindFirstChild("Tree")
local leaves = if found then found:FindFirstChild("Leaves") else nil
local top: Vector3? = nil

if leaves and leaves:IsA("BasePart") then
	top = leaves.Position
	leaves:Destroy()
end

print(if top then top.Y else 0)
```

`found?.FindFirstChild("Leaves")` is `nil` when there is no tree, instead of the error Luau gives for indexing `nil`. Chains of `FindFirstChild` with a check at each step become one line.

[Chapter 10](10-instances.md) shows types that name a model's children, so most of these checks happen once.

Next: [lists, maps, sets and tuples](08-collections.md).
