# Studio's large-file rule and the Luau Anvil writes

Read on 2026-11-24, after the deep platform watch found Roblox release 738 (Live): "Disables type checking for extremely large scripts to reduce the memory impact on Roblox Studio", with no size given ([log.md](../log.md), the 738 row). The question here: how large is "extremely large", does the Luau that `anvil build` writes reach it, and what would that mean for Anvil. Nothing here is an Anvil decision.

## What Studio does

1. **Since release 582 (Live)** the script editor "turns off language features for very long scripts or scripts with very long lines, per script" ([release notes 582](https://create.roblox.com/docs/release-notes/release-notes-582)). It was taken back the day it was reported, 2023-07-28, and came back with two settings, "and we'll set the defaults to high enough that it shouldn't surprise anyone" (Roblox staff, [t/2491959](https://devforum.roblox.com/t/2491959), posts 4 and 6). The editor shows a banner: "We have disabled certain language features because the script is too long and it's affecting system performance" (same topic, post 1).
2. **Since release 738**, the same rule also turns off type checking. Roblox staff, 2026-09-01, on a report of Studio filling memory with a few big scripts ([t/4806887](https://devforum.roblox.com/t/4806887), post 4): "For extremely large scripts like the ones in your place, we already skip syntax highlighting, but we weren't skipping type checking, which consumes quite a bit of memory. We've now added a new rule: if a script is too large for Studio to do syntax highlighting, we'll also opt out of type checking, autocomplete, etc. for anything related to that script. Your other scripts should be unaffected." The 738 note above went Live on 2026-09-09.

So "extremely large" is the threshold of item 1, nothing new.

## The two settings

They are Studio settings of each person's own Studio (File, Studio Settings, Script Editor), not settings of a place, and anyone can raise or lower them.

| Setting | What Roblox's reference says | Default |
|---|---|---|
| `LargeFileLineCountThreshold` | "Sets the line count at which a script is treated as a large file by the script editor." | 5000 |
| `LargeFileThreshold`, shown as "Large File Character Threshold" | "Sets the byte size at which a script is treated as a large file by the script editor." | 1000000 |

The names and descriptions are from the `Studio` class in Roblox's [creator-docs](https://github.com/Roblox/creator-docs/blob/main/content/en-us/reference/engine/classes/Studio.yaml) (main, read 2026-11-24), and both properties are in the API dump of the client tracker's `roblox` branch the same day. The defaults are read from two screenshots of the settings panel posted to the DevForum, one on 2023-09-23 ([t/2491959](https://devforum.roblox.com/t/2491959), post 9) and one on 2024-08-19 ([t/3125141](https://devforum.roblox.com/t/3125141), post 1): both show 5000 and 1000000. Whether the defaults are the same in Studio 748 was not confirmed: no Studio was opened, and the client tracker's `FVariables.txt` holds no flag that names either.

**The reading is not settled.** Two of Roblox's own texts read the other way:

- The release 582 note speaks of "very long lines", and the 2024 screenshot shows a tooltip on one of the two rows: "To preserve system performance, certain language features will be disabled for a script when a line in that script exceeds this many characters." Which row it belongs to cannot be told from the picture.
- The staff author of the 2023 announcement ([t/2651827](https://devforum.roblox.com/t/2651827), post 6, 2023-10-18): "It starts at 1,000,000 lines or 5,000 characters on a line."

So there are two readings, and Anvil's Luau is measured under both:

- **The reference's reading**: a file of more than 5,000 lines, or more than 1,000,000 bytes. The names, the descriptions and the two screenshots agree with it.
- **The staff reply's reading**: a file with one line of more than 5,000 characters (and the 1,000,000 for the file as a whole). A 2025 report of the banner on a 122-line script ([t/3963304](https://devforum.roblox.com/t/3963304)) and a 2023 one on a small script with "a long array" ([t/2491959](https://devforum.roblox.com/t/2491959), post 7) fit it better, though a very large string or table on few lines fits either.

**How to settle it**, in about two minutes in Studio with the default settings: paste a script of 10 lines, one of them a string of 6,000 characters. If the banner shows and highlighting stops, the staff reply's reading holds.

## What Anvil's Luau measures

[measure.py](measure.py) builds every Anvil file in `tests/`, `sketch/` and `docs/` with the compiler of this commit and measures what it writes. Its output, [measure.out](measure.out):

- 150 different Luau files. The most lines in one is 376, the most bytes 112,775. **None crosses 5,000 lines or 1,000,000 bytes.**
- **20 of the 150 have a line longer than 5,000 characters**, the longest 63,533. Every such line holds the checked forms of D29 B's runs, `_anvil_checked[n] = function … end`, which the compiler writes on one line at the end of a line that is already there, so that no line of the Luau moves and the text a game catches names the statement's line ([compiler/README.md](../../compiler/README.md), "D29 B's checks in one test" and "Answer 1-D, the statement's line"; limit 1). They are the size test's programs: `world-*`, `moved-*`, `crowded-edge`.
- The Luau keeps the Anvil file's lines: it has from 76 fewer to 47 more lines than its Anvil file. So **the 5,000-line threshold falls where the Anvil file passes about 5,000 lines**, as it would for a Luau file written by hand.
- Bytes grow with the checks. The size test's programs, dense arithmetic of the kind limit 3 sizes, write about **9.6 times** their Anvil bytes; the two game-like programs, `blaster` and `hill-built`, about 2 times. At 9.6 times, an Anvil file of that kind passes 1,000,000 bytes at about 104 KB of Anvil, near 2,600 lines at those files' 40 bytes a line, before it reaches 5,000 lines. Hand-written Luau of the same program was not measured for size.

## What it means for Anvil

Under the reference's reading, nothing Anvil writes today is touched; a very large Anvil file, above all one dense with checked arithmetic, would lose Studio's editor features about where a hand-written file of twice its length would. Under the staff reply's reading, every file that holds one of D29 B's runs with a long checked form loses them today.

What a file over the threshold loses, from the staff post: syntax highlighting, type checking and autocomplete in Studio "for anything related to that script". Whether a script written by hand that `require`s such a file still sees its types is not said there, and was not tested.

What it does not touch:

- **The game as it runs.** Both texts are about Studio's script editor and its analysis. Nothing in either says the script runs differently.
- **Native code's types.** Luau's compiler reads type annotations from the syntax tree itself (`buildTypeMap` in `Compiler/src/Types.cpp`) and its library links only `Luau.Ast` and `Luau.Bytecode`, not the type checker (`CMakeLists.txt`), at the tag 0.748 the tests run on. So a file Studio does not type-check still gets the same native code. Read in Luau's source, not in Roblox's build of it.
- **Anvil's own checks.** Anvil refuses a program before it writes Luau, and the Luau it writes carries no `--!strict` (every one of the 150 opens with `--!optimize 2` only), so it does not lean on Studio's type checker for anything.

Who it reaches, then: someone reading compiled Luau in Studio, and Luau written by hand that uses an Anvil module through Studio's autocomplete and types. Both belong to areas not yet reached, 18 "Using existing Luau code" and 24 "Tooling" ([sketch/areas.md](../../sketch/areas.md)). It is carried there as evidence, not as a question now: no case or answer leans on it, and no limit is met. Skipping the type check of a large generated file also saves Studio memory, which is the reason Roblox gave.

If the staff reply's reading is the one Studio uses, one way to keep every line under 5,000 characters without moving a line would be to write the checked forms below the file's last line, where adding lines moves nothing. That is an idea, not built or tried: the forms must be assigned before the first run that may need them, which a program's top-level statements can reach first, and `_anvil_checked.at` counts lines from the form's own line.
