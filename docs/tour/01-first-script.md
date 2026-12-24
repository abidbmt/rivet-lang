# 1. A first script

```rivet
print("Hello from Rivet")
```

```text
$ rivet run tour/main.rivet
Hello from Rivet
```

`rivet run` compiles a file to Luau and runs it on Luau's own runtime, off Roblox. In a game, the same line prints to Studio's Output.

## Names

`let` names a value that never changes. `var` names one that can.

```rivet
let name = "Ana"
var coins = 10
coins += 5
coins -= 1
print(coins)
```

```luau,beside
local name = "Ana"
local coins = 10
coins += 5
coins -= 1
print(coins)
```

Setting a `let` again is a compile error, not a surprise later:

```rivet,fails
let lives = 3
lives -= 1
```

```text
main.rivet:2:1: error[read-only]: `lives` is a `let`, which never changes
  2 | lives -= 1
    | ^^^^^
   help: declare it with `var lives` to change it
```

Every error looks like this: the file, line and column, what is wrong, the line with the place marked, and often a `help` that says how to fix it.

## Strings

A string holds values between `{ }`.

```rivet
print("{name} has {coins} coins")
print("{name} will have {coins * 2} after the bonus")
```

```luau,beside
print(`{name} has {coins} coins`)
print(`{name} will have {coins * 2} after the bonus`)
```

`\n` is a new line, `\t` a tab, `\"` a quote, and `\{` a brace. `+` joins two strings, though a string with `{ }` reads better.

```rivet
let title = "Captain {name}"
print("{title}\n\t\"ahoy\" \{not a value}")
```

```luau,beside
local title = `Captain {name}`
print(`{title}\n\t"ahoy" \{not a value}`)
```

## Comments and lines

`--` starts a comment that runs to the end of the line.

A line is one statement. A long one goes on to the next line when it ends in an operator, a comma or an open bracket, or when the next line starts with `and`, `or`, `??`, `.` or `else`:

```rivet
let rich = coins > 100
    or name == "Ana" -- the next line goes on, since it starts with `or`

let total = coins +
    25
```

```luau,beside
local rich = coins > 100
	or name == "Ana"

local total = coins +
	25
```

```text
$ rivet run tour/main.rivet
Hello from Rivet
14
Ana has 14 coins
Ana will have 28 after the bonus
Captain Ana
	"ahoy" {not a value}
main.rivet:15:5: warning: `rich` is never read
  15 | let rich = coins > 100
     |     ^^^^
    help: remove it
main.rivet:18:5: warning: `total` is never read
  18 | let total = coins +
     |     ^^^^^
    help: remove it
```

The two warnings are Rivet noticing that `rich` and `total` are never read, which is usually a slip. A warning never stops a build or a run; `rivet check` fails on one, for CI. A name that starts with `_` is unused on purpose.

Next: [values and types](02-values.md).
