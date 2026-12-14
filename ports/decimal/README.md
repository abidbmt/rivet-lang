# Port: decimal

[omarcoaraujo/decimal](https://github.com/omarcoaraujo/decimal) at `b7dee3d518` (MIT, [original/LICENSE](original/LICENSE)): exact money in whole cents, rates and percents as whole numbers with 14 and 12 decimals. Picked in [research/real-code/](../../../research/real-code/README.md) as small and nothing but whole numbers that must not round. Ported 2026-12-13 (queue row port-decimal), as that page's "How a port runs" says. A port is evidence, not a decision (rule 2).

| File | What it is |
|---|---|
| [original/decimal.luau](original/decimal.luau), [original/tests.luau](original/tests.luau) | The library and its tests, unchanged |
| [drive.luau](drive.luau), [original.out](original.out), [drive.txt](drive.txt) | The original driven with the cases its own tests check, each printed instead of asserted |
| [decimal.rivet](decimal.rivet), [decimal.out](decimal.out) | The port, with a driver below its library that prints the same lines |
| [decimal-refused.rivet](decimal-refused.rivet), [.err](decimal-refused.err) | The original's tests the port refuses to compile |
| [bench/](bench/) | The same work on each side, timed: `python3 tests/ports/decimal/bench/bench.py`, its last run in [bench.out](bench/bench.out) |

`tools/test.py ports` runs both drivers: the original prints `original.out` at Luau -O0, -O1, -O2 and natively; the port prints `decimal.out` at each of those and at each of Rivet's levels. [drive.txt](drive.txt) names `original.out`, and `decimal.out` as apart, since 8 of its lines differ on purpose (below).

## What came out

- **The same output on 94 of the drivers' 102 lines.** The other 8 are the band from 2^52 to 2^53 and one overflow's text (below, items 1 and 2). `diff original.out decimal.out` shows them.
- **4 of the original's 53 tests can't be written in Rivet.** A cent's fraction, 2^53 and a NaN handed to `format`, and 9007199254740991 written out, are compile errors ([decimal-refused.err](decimal-refused.err)). The original checks each when it runs.
- **The library is 90 lines of code against 131.** Its `check_safe` and `check_exact` calls, 13 lines, are gone: the `int` type makes them.
- **The port is faster.** On the ledger work (summing, converting and adding), the original takes 156% of the port's time interpreted and 174% natively. On parsing and formatting text, 106% and 112%. With the original's functions called as locals, as the one-file port calls its own, still 129% and 127% on the ledger. Every interval is clear of 100% but the locals' texts interpreted ([bench/bench.out](bench/bench.out)). Part of the lead is the original calling `check_safe`, a function, on each argument; the port's checks are inline comparisons. No careful hand Luau was written, since the port is not slower.

## Where Rivet hurt

Each item has the original's line, the port's line, and where it went in [the queue](../../../sketch/queue.md).

**1. The `int` holds ±2^52; decimal holds ±2^53.** Amounts past 45,035,996,273,704.96, rates past 45.03599627370496 and percents past 4503.599627370496 are refused where the original takes them. A rate of 50 cannot be held.

```diff
- parse_rate 90.07199254740991: 9007199254740991
+ parse_rate 90.07199254740991: error decimal: rate "90.07199254740991" is too large to be represented exactly
```

Queue: evidence on row 26, D8 B, the int's range.

**2. An overflow says the library's inside, not the library's words.** The original raises its own text; the port's `int` stops name an expression the caller never wrote.

```diff
- 4503599627370495 x 5: error decimal: result is too large to be computed exactly
+ 4503599627370495 x 5: error past the int's range: magnitudeHigh * factorHigh gives 22517998100000000 (decimal.rivet:55)
```

Rivet has no stop in the game's own words: `error(…)` compiles and is Luau's error, not a stop a `catch` takes. Queue: evidence on "Whether `assert` and `error` … are stops of Rivet's" (No stage needs it yet).

**3. No type for a function.** The driver wants one helper that runs a case and prints its value or its failure. A parameter typed as a function is refused, and the one unknown token gives 16 reports.

```
fn said(what: string, run: fn(): string | Invalid)     -- refused: "expected a type", then 15 more
```

So each case is a `match` of four lines instead, 25 in the driver. Queue: Later, stage 4 (finishes area 6, functions).

**4. A value that may fail can't be handed on whole,** even to a parameter of its own type.

```
fn said(what: string, result: string | Invalid)
said("round trip {text}", roundTrip(text))            -- refused: "a value is needed here"
```

Queue: No stage needs it yet.

**5. `?` only ends a statement or a `let`'s value, and `let … else` takes no failure.** Rust writes `f(g()?)`.

```diff
- return format(subtract(parse(left)?, parse(right)?))
+ let l = parse(left)?
+ let r = parse(right)?
+ return format(subtract(l, r))
```

The driver's 9 such functions take 15 `let`s. `let l = parse(left) else return end` is refused too, with "a value that may fail is taken apart with `match`". Queue: Worth going back?

**6. An `int` can hold −0.** `-magnitude` of 0 is −0, as Luau's numbers are; `1 / x` shows it. The port keeps the original's `withSign` by hand for its test "should_not_return_negative_zero". Rust's integers have no −0. Queue: No stage needs it yet.

**7. Luau's string library gives `any`.** `string.match(text, pattern)` gives four values of no type; `whole .. fraction` compiles whatever they are, and nothing says a capture may be absent. The port tests only `sign == nil`, as the original's one pattern allows. Queue: Later, stage 4 (area 18, existing Luau).

**8. A refusal's title reads like the rule.** `Invalid("bad")` is refused with the title "`Invalid`'s values are given by position", which is what the line did, not the rule, and the label says "a case's values are named". Queue: No stage needs it yet, beside the other message wording item.

**9. Small checks that never fire are kept.** `decimals + 1 - string.len(digits)` is checked twice for the int's range. `decimals` is only ever 2, 12 or 14, and a text's length is under 2^31. Not in hot code here, and the port is ahead. Queue: No stage needs it yet.

**Read, not counted as a hurt.** The one-line value `if` needs its `end` (`if value < 0 => "-" else "" end`, answer 19, the owner's, with the opener pick's `=>`). A `for` head carried over lines opens its body with `do` alone (the owner's 2.11); the port put its long lists in constants instead. The library and its driver share one file, since Rivet has no modules yet (stage 4). `"{text:?}"` wrote the original's `"{text}"` in quotes exactly, and `"{x}"` replaced `string.format("%.0f", x)`.

## What it shows about the sheet

Nothing new. Item 1 is a range question the sheet already sends to criterion 4 and limit 3.
