# 5. Structs

A struct is a type of your own: named fields, each with its type.

```rivet
struct Coin {
    name: string
    value: int
    size: number = 2
}

let gold = Coin(name: "Gold", value: 5)
print(gold.value)
```

```luau,beside
type Coin = {
	name: string,
	value: number,
	size: number,
}

local function newCoin(name: string, value: number, size: number?): Coin
	return { name = name, value = value, size = size or 2 }
end

local gold = newCoin("Gold", 5)
print(gold.value)
```

A struct is made with its fields named, in any order. A field with a default can be left out. Leaving out one that has none, naming one it doesn't have, or reading a field with a typo is a compile error:

```rivet,fails
struct Coin {
    value: int
    size: number = 2
}

let coin = Coin(value: 5)
print(coin.valeu)
```

```text
main.rivet:7:12: error[no-member]: `Coin` has no field `valeu`
  7 | print(coin.valeu)
    |            ^^^^^
   help: did you mean `value`?
```

In Luau, `coin.valeu` is `nil`, and the game goes on with it until something breaks somewhere else.

## Fields change, and a struct is shared

A struct's fields can change, even through a `let`: the name always holds the same struct, and the struct changes. Every name for a struct sees the change, as with a Luau table.

```rivet
let same = gold
same.value += 1
print(gold.value)
```

```luau,beside
local same = gold
same.value += 1
print(gold.value)
```

`copy()` makes a new struct with the same field values:

```rivet
let spare = gold.copy()
spare.value = 1
print("{gold.value} and {spare.value}")
```

```luau,beside
local spare = table.clone(gold)
spare.value = 1
print(`{gold.value} and {spare.value}`)
```

It copies one level: a list, map or struct in a field is still the one both hold. Writing to it through the copy would change the first one too, so Rivet warns, and the copy gets one of its own first:

```rivet
struct Chest {
    coins: [int] = [1, 5]
}

let old = Chest()
let new = old.copy()
new.coins = new.coins.copy()
new.coins.push(25)
print("{old.coins.len()} and {new.coins.len()}")
```

```luau,beside
local old = { coins = { 1, 5 } }
local new = table.clone(old)
new.coins = table.clone(new.coins)
table.insert(new.coins, 25)
print(`{#old.coins} and {#new.coins}`)
```

## Methods

A struct's functions go inside it. One whose first value is `self` is a method, called on a struct with `.`. One without is called on the struct's name.

```rivet
struct Token {
    value: int
    spent: bool = false

    fn worth(self, bonus: int) -> int {
        if self.spent { 0 } else { self.value + bonus }
    }

    fn spend(self) {
        self.spent = true
    }

    fn gold() -> Token {
        Token(value: 10)
    }
}

let token = Token.gold()
print(token.worth(2))
token.spend()
print(token.worth(2))
```

```luau,beside
local Token = {}
Token.__index = Token

function Token.new(value: number)
	return setmetatable({ value = value, spent = false }, Token)
end

function Token.gold()
	return Token.new(10)
end

function Token:worth(bonus: number): number
	return if self.spent then 0 else self.value + bonus
end

function Token:spend()
	self.spent = true
end

local token = Token.gold()
print(token:worth(2))
token:spend()
print(token:worth(2))
```

There is no `:` beside `.` as in Luau, so there is no call that forgets `self`.

A field that only the struct's own methods should change says `@private`. The file the struct is in reads and sets it, and no other does:

```rivet
struct Fuel {
    @private
    litres: number = 0

    fn fill(self, litres: number) {
        self.litres = math.min(self.litres + litres, 50)
    }

    fn left(self) -> number {
        self.litres
    }
}

let tank = Fuel()
tank.fill(80)
print(tank.left())
```

```luau,beside
local Fuel = {}
Fuel.__index = Fuel

function Fuel.new()
	-- The `_` asks others not to touch it. Nothing stops them.
	return setmetatable({ _litres = 0 }, Fuel)
end

function Fuel:fill(litres: number)
	self._litres = math.min(self._litres + litres, 50)
end

function Fuel:left(): number
	return self._litres
end

local tank = Fuel.new()
tank:fill(80)
print(tank:left())
```

## Generic structs

A struct can take type parameters, as a function does:

```rivet
struct Stack[T] {
    items: [T] = []

    fn push(self, item: T) {
        self.items.push(item)
    }

    fn size(self) -> int {
        self.items.len()
    }
}

let names: Stack[string] = Stack()
names.push("Ana")
names.push("Bo")
print(names.size())
```

```luau,beside
local Stack = {}
Stack.__index = Stack

type Stack<T> = typeof(setmetatable({} :: { items: { T } }, Stack))

function Stack.new<T>(): Stack<T>
	return setmetatable({ items = {} :: { T } }, Stack)
end

function Stack.push<T>(self: Stack<T>, item: T)
	table.insert(self.items, item)
end

function Stack.size<T>(self: Stack<T>): number
	return #self.items
end

local names: Stack<string> = Stack.new()
names:push("Ana")
names:push("Bo")
print(names:size())
```

`type` gives one of them a name, which makes it and calls its functions as the struct's own name does: `type Names = Stack[string]`, then `let names = Names()`.

## Traits

A trait names methods several structs have. A struct says it is one after `:`, and writes each method the trait names; a method the trait writes with a body is a default it may leave out. A generic function whose type parameter is bound by the trait, `[T: Priced]`, takes any struct that is one and calls its methods.

```rivet
trait Priced {
    fn price(self) -> int

    fn label(self) -> string {
        "{self.price()} coins"
    }
}

struct Ware: Priced {
    cost: int

    fn price(self) -> int {
        self.cost
    }
}

struct Crate: Priced {
    wares: [Ware]

    fn price(self) -> int {
        var sum = 0

        for ware in self.wares {
            sum += ware.price()
        }

        sum
    }
}

fn total[T: Priced](items: [T]) -> int {
    var sum = 0

    for item in items {
        sum += item.price()
    }

    sum
}

let wares = [Ware(cost: 4), Ware(cost: 9)]
print(total(wares))
print(Crate(wares: wares).label())
```

```luau,beside
type Priced = { price: (any) -> number }

-- The default, called on whatever has a price.
local function label(item: Priced): string
	return `{item:price()} coins`
end

local Ware = {}
Ware.__index = Ware

function Ware.new(cost: number)
	return setmetatable({ cost = cost }, Ware)
end

function Ware:price(): number
	return self.cost
end

local Crate = {}
Crate.__index = Crate

function Crate.new(wares: { Priced })
	return setmetatable({ wares = wares }, Crate)
end

local function total(items: { Priced }): number
	local sum = 0

	for _, item in items do
		sum += item:price()
	end

	return sum
end

function Crate:price(): number
	return total(self.wares)
end

local wares = { Ware.new(4), Ware.new(9) }
print(total(wares))
print(label(Crate.new(wares)))
```

A trait is not a type: a list holds one type. Things of several kinds in one list are an enum's cases ([chapter 6](06-enums.md)).

A struct that says it is one and leaves a method out doesn't compile. In Luau, the missing method is `nil`, and the call stops the first time such an item is in the list:

```rivet,fails
trait Priced {
    fn price(self) -> int
}

struct Ware: Priced {
    cost: int
}

print(Ware(cost: 4).cost)
```

```text
main.rivet:5:8: error[no-member]: `Ware` is `Priced`, and has no `price`
  5 | struct Ware: Priced {
    |        ^^^^
   help: write `fn price(self) -> int { ... }` inside `Ware`
```

## Walking a struct with for

A struct that says it is an `Iterator`, a trait of Rivet's own, has `fn next(self) -> T?`, and `for` walks it: it calls `next` until it gives `nil`. A struct whose `next` is for something else is never walked by chance.

```rivet
struct Countdown: Iterator {
    left: int

    fn next(self) -> int? {
        if self.left == 0 {
            return nil
        }

        self.left -= 1
        self.left + 1
    }
}

for n in Countdown(left: 3) {
    print(n)
}
```

```luau,beside
local function countdown(left: number): () -> number?
	return function()
		if left == 0 then
			return nil
		end

		left -= 1
		return left + 1
	end
end

for n in countdown(3) do
	print(n)
end
```

## Value structs

Two structs are `==` when they are the same struct, not when their fields match. A `value struct` is its values instead: its fields are fixed once it is made, and two made with the same values are the same one. So `==` compares values, and a map or a set finds one by its values:

```rivet
value struct Seat {
    row: int
    number: int
}

let taken: [Seat: string] = [:]
taken[Seat(row: 2, number: 7)] = "Ana"
print(taken[Seat(row: 2, number: 7)] ?? "free")
print(Seat(row: 1, number: 1) == Seat(row: 1, number: 1))
```

```luau,beside
type Seat = { row: number, number: number }

-- Two tables are never the same key, so the seat becomes a string.
local function seatKey(seat: Seat): string
	return `{seat.row},{seat.number}`
end

local taken: { [string]: string } = {}
taken[seatKey({ row = 2, number = 7 })] = "Ana"
print(taken[seatKey({ row = 2, number = 7 })] or "free")
print(seatKey({ row = 1, number = 1 }) == seatKey({ row = 1, number = 1 }))
```

A change is a new one, `Seat(row: seat.row + 1, number: seat.number)`. Its fields hold values that never change themselves: numbers, strings, bools, enum cases, Vector3s, Instances and other value structs.

Setting a field of one is an error:

```rivet,fails
value struct Seat {
    row: int
    number: int
}

let seat = Seat(row: 2, number: 7)
seat.row = 3
```

```text
main.rivet:7:1: error[read-only]: `Seat` is a value struct, so its fields are fixed once it is made
  7 | seat.row = 3
    | ^^^^^^^^
   help: make a new one with the field changed: `Seat(row: ...)`
```

## Taking a struct apart

`let Seat(row, number) = seat` makes a name for each field it names, the field of that name. `number: n` puts the field in a name of your own, and a field left out isn't taken:

```rivet
let seat = Seat(row: 4, number: 12)
let Seat(row, number: n) = seat
print("row {row}, seat {n}")
```

```luau,beside
local seat: Seat = { row = 4, number = 12 }
local row, n = seat.row, seat.number
print(`row {row}, seat {n}`)
```

It works after `for` and `if let` too, as a tuple's pattern does.

## Operators

A struct says what `+` does to it with a method named `+`, which takes `self` and the value on the right. `a += b` comes with it. `- * / // % ^` work the same way, and `fn -(self)` gives `-a`:

```rivet
value struct Purse {
    coins: int

    fn +(self, other: Purse) -> Purse {
        Purse(coins: self.coins + other.coins)
    }
}

var bag = Purse(coins: 5)
bag += Purse(coins: 7)
print(bag)
```

```luau,beside
local Purse = {}
Purse.__index = Purse

function Purse.new(coins: number)
	return table.freeze(setmetatable({ coins = coins }, Purse))
end

function Purse.__add(a, b)
	return Purse.new(a.coins + b.coins)
end

function Purse.__eq(a, b)
	return a.coins == b.coins
end

function Purse.__tostring(purse)
	return `Purse(coins: {purse.coins})`
end

local bag = Purse.new(5)
bag += Purse.new(7)
print(bag)
```

```text
$ rivet run tour/main.rivet
5
6
6 and 1
2 and 3
12
0
50
2
13
13 coins
3
2
1
Ana
true
row 4, seat 12
Purse(coins: 12)
```

Next: [enums and match](06-enums.md).
