# Port: SHA-256 from rbx-cryptography

[rbx-cryptography](https://github.com/daily3014/rbx-cryptography) at `d13fd62426` (MIT, [original/LICENSE](original/LICENSE)) is a hashing and cipher library tuned for speed. Its SHA-256 writes all 64 rounds out by hand, keeps the state in a buffer and marks every function `@native`. [original/](original/) holds it as `src/` lays it out, with SHA-224 and the three modules they require, unchanged ([SOURCE](original/SOURCE)).

**Result, 2026-12-14.** [sha256.rivet](sha256.rivet), 102 lines of code with the rounds as a loop, gives the same hash as the original and as Python's `hashlib` on 313 inputs, at every level. Interpreted it runs at about 84% of the original's speed; natively at about 15%.

| File | What it is |
|---|---|
| [drive.luau](drive.luau) | The original's SHA-256 and SHA-224 on 313 inputs: five texts, 0 to 300 bytes, 1,000 bytes, a hundred thousand `a`s |
| [expected.out](expected.out) | What it prints, the same as `hashlib` |
| [sha256.rivet](sha256.rivet), [main.rivet](main.rivet) | The port, and the same drive in Rivet |

## Speed

Measured once by hand, Luau 0.750, the middle of five runs: 8 messages of 64 KB, then 4,000 of 40 bytes.

| | Original | Port |
|---|---|---|
| Interpreted (-O2), 64 KB × 8 | 69 ms | 83 ms |
| Interpreted, 40 B × 4,000 | 36 ms | 43 ms |
| Native, 64 KB × 8 | 1.6 ms | 11.3 ms |
| Native, 40 B × 4,000 | 1.1 ms | 6.4 ms |

Natively the original's 64 rounds written out keep every value in a register; the port's loop reads `ROUNDS[t]` from a list each round, checked against its end (`or rivet_past_end`), and `words[t]` likewise. A loop over a list of constants that the compiler could write out, or at least read unchecked, is the gap.

## Where Rivet hurt

- **No `buffer` type, and `bit32` typed as one value.** Both fixed here: `buffer` is a type, `bit32.band(a, b, c)` takes any count and every `bit32` call and `buffer.read*` gives an `int`.
- **Native speed**, above.
