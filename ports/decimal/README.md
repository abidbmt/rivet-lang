# Port: decimal

[omarcoaraujo/decimal](https://github.com/omarcoaraujo/decimal) at `b7dee3d518` (MIT, [original/LICENSE](original/LICENSE)): exact money in whole cents, rates with 14 decimals and percents with 12, as whole numbers that must never round. The original is [original/decimal.luau](original/decimal.luau), unchanged, with its own tests.

**Result, 2026-12-14.** [decimal.rivet](decimal.rivet) prints the original's 102 lines at every level, the band from 2^52 to 2^53 and every error's text included. It is 114 lines of code against 131.

| File | What it is |
|---|---|
| [drive.luau](drive.luau) | The original driven with the cases its tests check, each printed instead of asserted |
| [expected.out](expected.out) | What it prints |
| [decimal.rivet](decimal.rivet) | The port: every function gives a `Result[_, string]` where the original raises its text |
| [main.rivet](main.rivet) | The same drive in Rivet |

## Where Rivet hurt

- **No `tonumber`.** The digits were read by hand: `value * 10 + (string.byte(text, i) - 48)`. Without the brackets, `value * 10 + byte` passed 2^53 before the `- 48` and rounded, which put 8 lines of the band from 2^52 to 2^53 off by one. Rivet said nothing. Fixed after: `int.parse(text)`, which gives `nil` past 2^53 - 1, so the port's "too large" error comes from it.
- **A driver can't print any `Result`.** `show`, `show_int` and `show_bool` are the same function three times; a generic `fn show[T]` would need `T` to be printable.

## Where it helped

- **`try` and `Result` carry the original's errors.** The original's `error(...)` calls became `return fail(...)`, and `try` passes a failure up, where the original let an error fly through the stack.
- **`string.match` is typed by its pattern.** `^([+-]?)(%d+)(%.?)(%d*)$` gives four strings or `nil`, so the parse is `let (sign, whole, dot, fraction) = string.match(...) ?? return fail(...)`; `^(.-)0*$` always matches, so it gives a `string`.

Not timed in this Rivet.
