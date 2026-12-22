# 1. A first script

```anvil
print("Hello from Anvil")
```

```text
$ anvil run tour/main.av
Hello from Anvil
```

`anvil run` compiles a file to Luau and runs it on Luau's own runtime, off Roblox. In a game, the same line prints to Studio's Output.

## Names

`let` names a value that never changes. `var` names one that can.

```anvil
let name = "Ana"
var coins = 10
coins += 5
coins -= 1
print(coins)
```

Setting a `let` again is a compile error, not a surprise later:

```anvil,fails
let lives = 3
lives -= 1
```

```text
main.av:2:1: error[read-only]: `lives` is a `let`, which never changes
  2 | lives -= 1
    | ^^^^^
   help: declare it with `var lives` to change it
```

Every error looks like this: the file, line and column, what is wrong, the line with the place marked, and often a `help` that says how to fix it.

## Strings

A string holds values between `{ }`.

```anvil
print("{name} has {coins} coins")
print("{name} will have {coins * 2} after the bonus")
```

`\n` is a new line, `\t` a tab, `\"` a quote, and `\{` a brace. `+` joins two strings, though a string with `{ }` reads better.

```anvil
let title = "Captain {name}"
print("{title}\n\t\"ahoy\" \{not a value}")
```

## Comments and lines

`--` starts a comment that runs to the end of the line.

A line is one statement. A long one goes on to the next line when it ends in an operator, a comma or an open bracket, or when the next line starts with `and`, `or`, `??`, `.` or `else`:

```anvil
let rich = coins > 100
    or name == "Ana" -- the next line goes on, since it starts with `or`

let total = coins +
    25
```

```text
$ anvil run tour/main.av
Hello from Anvil
14
Ana has 14 coins
Ana will have 28 after the bonus
Captain Ana
	"ahoy" {not a value}
main.av:15:5: warning: `rich` is never read
  15 | let rich = coins > 100
     |     ^^^^
    help: remove it
main.av:18:5: warning: `total` is never read
  18 | let total = coins +
     |     ^^^^^
    help: remove it
```

The two warnings are Anvil noticing that `rich` and `total` are never read, which is usually a slip. A warning never stops a build or a run; `anvil check` fails on one, for CI. A name that starts with `_` is unused on purpose.

Next: [values and types](02-values.md).
