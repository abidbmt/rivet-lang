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

`copy()` makes a new struct with the same field values:

```rivet
let spare = gold.copy()
spare.value = 1
print("{gold.value} and {spare.value}")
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

There is no `:` beside `.` as in Luau, so there is no call that forgets `self`.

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

A trait is not a type: a list holds one type. Things of several kinds in one list are an enum's cases ([chapter 6](06-enums.md)).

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

A change is a new one, `Seat(row: seat.row + 1, number: seat.number)`. Its fields hold values that never change themselves: numbers, strings, bools, enum cases, Vector3s, Instances and other value structs.

## Taking a struct apart

`let Seat(row, number) = seat` makes a name for each field it names, the field of that name. `number: n` puts the field in a name of your own, and a field left out isn't taken:

```rivet
let seat = Seat(row: 4, number: 12)
let Seat(row, number: n) = seat
print("row {row}, seat {n}")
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

```text
$ rivet run tour/main.rivet
5
6
6 and 1
12
0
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
