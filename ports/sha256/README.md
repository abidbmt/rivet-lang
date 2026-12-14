# Port: SHA-256 from rbx-cryptography

The queue's row port-sha256, as [research/real-code/](../../../research/real-code/README.md), "How a port runs", says. Ported 2026-12-13 on main `ca9a6881`, Luau 0.750.

**What it is.** [rbx-cryptography](https://github.com/daily3014/rbx-cryptography) (MIT, 2025 to 2026) is a hashing and cipher library tuned for speed. Its SHA-256 (`src/Hashing/SHA2/SHA256.luau`, 271 lines) writes all 64 rounds out by hand, keeps the state in a buffer and marks every function `@native`. The copy is in [original/](original/), unchanged, with its license and commit.

**The result in one line.** Both Rivet forms give the same hash as the original and as Python's `hashlib` on 313 inputs, at every level of Rivet's and of Luau's. Interpreted, the loop form runs at 86 to 88% of the original's speed, and the form written out like the original at 95 to 97%. Native, the loop form runs at 10 to 15%, and the written-out form at 57 to 60% as first ported. Since queue row port-sha256-proofs (2026-12-13) the compiler proves away the 15 checks that can never fire, and the written-out form runs level with the original on long messages, natively too.

## The files

| File | What it is |
|---|---|
| [sha256.rivet](sha256.rivet) | The port as a Rivet writer would write it: 93 lines, the 64 rounds as a loop over a `const` list |
| [sha256-unrolled.rivet](sha256-unrolled.rivet) | The original's rounds written out one by one in Rivet, made by [unrolled.py](unrolled.py) from the original: 578 lines. It asks whether Rivet reaches the original's speed when written the way the original is |
| [hand-loop.luau](hand-loop.luau) | Careful hand-written Luau of the loop form, buffers and no checks: how much of the loop's gap is the loop itself |
| [play.luau](play.luau), [expected.out](expected.out) | The same inputs for every form: five test texts, every length from 0 to 300 bytes, 1,000 bytes and 100,000 `a`s. `expected.out` is Python's `hashlib`'s |
| [bench.luau](bench.luau), [bench.out](bench.out) | The timing: `bulk`, a 64 KB message 8 times; `short`, 4,000 messages of 40 bytes, as a game hashes a key. [bench-before-proofs.out](bench-before-proofs.out) is the first run, with the 15 checks in and a hand-edited form without them |
| [port.py](port.py) | Runs every form at every level and checks it against `hashlib`, and that the written-out form's offsets carry no check; `--bench N` times N full runs |

`python3 tools/test.py ports` compiles both Rivet files, checks their Luau and plays them at every level of Rivet's and Luau's.

## The speed

Seven full runs, each form in its own process, taking turns. Share is the original's time over the form's, with a 95% interval ([bench.out](bench.out), 2026-12-13, with the compiler of port-sha256-proofs).

| Form | bulk, interpreted | short, interpreted | bulk, native | short, native |
|---|---|---|---|---|
| original | 84.7 ms | 44.2 ms | 1.96 ms | 1.54 ms |
| Rivet, loop | 90% [87, 92] | 92% [88, 95] | **11%** [11, 11] | **15%** [14, 17] |
| hand Luau, loop | 91% [89, 93] | 93% [87, 96] | 18% [18, 18] | 25% [24, 28] |
| Rivet, written out | 101% [95, 102] | 99% [97, 102] | **98.5%** [95.6, 100.6] | **80%** [75, 92] |

Before the proofs, the written-out form ran at 60% [57, 63] bulk and 57% [54, 60] short natively, and the same Luau with the 15 checks cut out by hand at 98% and 77% ([bench-before-proofs.out](bench-before-proofs.out), another day's machine, so its milliseconds are not this table's).

What the rows show:

- **The loop is the biggest gap, and it is not the language's alone.** Careful hand Luau of the same loop is also 4 to 5 times slower than the original natively. The original wins by writing each round out, so the eight working values never move between names and each constant sits in the code.
- **The rest of the loop's gap is Rivet's lists and checks.** Rivet's loop is 1.7 times slower than the hand loop natively. It keeps the schedule in a list, and checks each read of it for a missing value; the reads of the constants `K[t]` are proven since port-sha256-proofs.
- **Written out, the checks are gone.** Each `at + 4` to `at + 60` was checked against the `int`'s range, though none can fire: `at` is at most `upTo - 64`, and `upTo` is an `int`. The compiler now proves it (compiler/src/bounds.rs), and long messages run level with the original.
- **What is left on short messages is the port's own setup**, not the language: each call copies the starting values from a list into a new buffer, where the original reuses one.

## Where Rivet hurt

Each item is in the queue, or says why not. Items 1 to 6 were found on 2026-12-13 before pool-key landed; item 7 after.

### 1. Checks that can never fire stayed in (speed, limit 2): proven away since 2026-12-13

```diff
- -- the original: an offset into the block
- local W1 = bit32.byteswap(buffer.readu32(Blocks, Position + 4))
+ -- Rivet wrote it with a check on the int's range
+ local w1; do local _v3 = at + 4; if _v3 > 4503599627370496 or _v3 < -4503599627370496 then _rivet_int_stop(...) end; w1 = ... end
```

Also every `K[t]` in `for t in 1..=64`, though `K` is a `const` list of 64. Queue row **port-sha256-proofs** took both out: the compiler keeps an `int`'s bounds in the names it was worked out from, so `at <= upTo - 64` and `at + 60 <= upTo - 4`, and reads a constant list at an `int` known to be from 1 to its length with no check ([../../levels/bounds.rivet](../../levels/bounds.rivet) holds the corners, the checks that must stay among them). Now it writes the original's line:

```luau
local w1 = bit32.byteswap(buffer.readu32(blocks, at + 4))
```

What stays: `upTo - from`, once a call, since two `int` parameters may be 2^53 apart; and in the loop form, `state[1]` to `state[8]`, since `state` is a parameter the compiler knows no length of, and every read of `w`, a `let mut` list.

### 2. A fixed loop runs far slower natively than the same rounds written out (speed)

```rivet
for t in 1..=64
    ...
    h, g, f, e = g, f, e, (d + t1) % 0x100000000
    d, c, b, a = c, b, a, (t1 + s0 + majority) % 0x100000000
end
```

The original writes these 64 rounds as 64 blocks, 300 characters a line. Rivet can do the same (`sha256-unrolled.rivet`), but then it reads as badly as the original. A compiler that writes a loop of fixed count over a `const` list out round by round would give the speed with the loop's reading. Queue: no stage needs it yet, until a stage's step has such a loop.

### 3. `bit32` and `buffer` give values with no type (catches nothing, criterion 4)

```rivet
let s: string = bit32.rrotate(a, 6)   -- compiles; nothing checks it
```

What Luau's `bit32` and `buffer` give is typed as nothing, so it goes into an `int` or a `string` with no check, and sums of them carry no range check. Typing them as whole numbers from 0 to 2^32 − 1 would catch this, and would let the compiler prove away most of the range checks such sums would then need. Queue: no stage needs it yet, until a stage's game calls `bit32` or `buffer`, or the ByteNet port.

### 4. No bit operators and no 32-bit whole number (reads worse, criteria 2 and 7)

```diff
- -- Rust
- let t1 = h.wrapping_add(s1).wrapping_add(ch).wrapping_add(K[t]).wrapping_add(w[t]);
+ -- Rivet, as the original writes it
+ let t1 = bit32.bor(bit32.bor(bit32.bor(bit32.bor(s7 + 0x428a2f98, 0) + w0, 0) + bit32.bxor(...), 0) + ..., 0)
```

Rust has `u32` with `^`, `&`, `!`, `rotate_right` and `wrapping_add`. Rivet has only Luau's `bit32` calls, and `% 0x100000000` to wrap a sum. Queue: no stage needs it yet, until a game packs bits, hashes or sends packed data.

### 5. No `while`, and no step in a range (reads longer)

```diff
- for Position = Offset, Offset + Length - 1, 64 do
+ for block in 0..<(upTo - from) // 64
+     let at = from + block * 64
```

Two lines where one would do, and two more checked steps. Already in the queue: control flow's `while` and `.step_by(n)`, now marked as met by this port.

### 6. Rivet writes no `@native` (speed in Roblox)

The original marks each function `@native`. Rivet writes neither `@native` nor `--!native`. So in Roblox, a Rivet file runs interpreted unless the game marks it. The native numbers above come from Luau's command line, which compiles every function natively. Interpreted, the original takes 98.7 ms where native takes 2.25 ms. Already in the queue: sheet entry 34, with the code-generation area. This port adds its numbers there.

### 7. A buffer changes with no `mut` (catches less, criteria 3 and 4)

```rivet
fn compress(blocks: buffer, from: int, upTo: int, state: mut [int])   -- a list: `mut` asked for
fn compress(blocks: buffer, from: int, upTo: int, state: buffer)      -- a buffer: changed, no `mut`
    buffer.writeu32(state, 0, …)
```

Since pool-key landed (2026-12-13), a list a function changes is marked `mut` where it is declared, typed and given. A buffer changed through Luau's `buffer` library is marked nowhere, and `mut` on it is refused ("`compress` does not change `state`"). Queue: no stage needs it yet, with item 3.

### Met, and not queued

- `let mut a, mut b, mut c, mut d = …`: each name needs its own `mut` (Set 1, the owner's, sure). It costs 8 words in two lines here.
- `if rest < 56 => 64 else 128 end`: a one-line `if` value opens its value with `=>` and closes with `end` (answer 19, and the opener pick of 2026-12-13).
- Parameter types are not written into the Luau (`compress(blocks, …)`, not `blocks: buffer`). Adding them by hand changed nothing measurable here (24.3 ms against 24.8 ms natively, one run).
- The original checks at run time that its message is a buffer. Rivet's parameter type does it when compiling, so a Rivet caller cannot pass anything else. A Luau caller still can, and then gets Luau's own error from `buffer.len`.

## What it does not cover

HMAC, HKDF, the lazy module table and the cache clearing are not ported: they are module wiring, and modules are not built yet (area 13). SHA-224 shares the digest and is ported with it.
