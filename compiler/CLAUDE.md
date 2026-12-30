# Working on the compiler

Only one thread at a time changes the core (`check.rs`, `luau.rs`, `typed.rs`, `effects.rs`, `share.rs`, `syntax/`, `runtime.rs`). `owner.md` names it ([the first page](../CLAUDE.md) says where); ask it before a small change of yours. If nobody holds it, write yourself in, and out again when it has landed. **A wrong result is mended at once,** in any stage, by whoever finds it. **New forms wait for stages 6 and 7 of the plan:** until then a wish goes on the farm's list for the compiler in `owner.md`, and the game does it by hand. The files are large: find the place with `grep -n 'fn '`. [README.md](README.md) is the map, 18,000 words: `grep -n 'saved struct' README.md` finds the stage and its files.

**The hard limits** ([this repository's plan.md](../plan.md), "The sheet"): the same behaviour at every optimization level, as fast as careful Luau written by hand, and large games.

## The loop

```sh
eval "$(sh ../tools/build-luau.sh)"          # Luau for the tests, once a session
cargo build --release
RIVET_CASES=patterns cargo test --test cases # the cases with that in their name
cargo fmt && cargo clippy --all-targets -- -D warnings   # never with `| tail` behind it: that hides a failure
cargo test                                   # everything, once, at the end; then only what failed
python3 ../tools/luau-diff.py beacons        # what this checkout does to a program's Luau, against main
```

[commands.md](commands.md) has every other command, each with a line.

- **A case** is `../tests/cases/<name>.rivet` with what it prints, or the error it gives. It runs at every level and must print the same.
- **Expected files change only on purpose:** `RIVET_ACCEPT=1 cargo test`, then read the diff. After a conflict with main never merge one by hand (`.out`, `.err`, `.warn`, `.tests`, a case's `.luau`): take either side, run the same, and read the diff.
- **After a change to the test server** (`src/standin/`, `stand/`) run three things before it is handed in: `cargo test --test cases the_stand_in`, `RIVET_CASES=tests/cases cargo test --test cases tests_written_in_rivet`, and the tests of the game that leads. A Mac and Windows check it on GitHub alone: they print a small number, or the sign of `nan`, otherwise, and `../tests/standin/elsewhere.txt` names where. After one to `screen.luau` also `python3 ../tests/screens/check.py`: it lays out random screens there and on Roblox, and no nightly run can, since none has the key.
- **Code shown to the owner** is laid out as `rivet fmt` does, before and after in separate blocks.
- **A mistake is an error** where the compiler can be sure, and a warning where it is only likely. The message says what to write. A new code gets its section in `docs/errors.md`.
- **What costs a game's step** is measured on a real server, on three runs, against the Luau an expert writes.

## When it changes how Rivet looks

One new thing at a time, because the leading game needed it. The owner sees the code before and after before it lands. All in one pull request:

1. [language.md](../language.md) shows the form: its code, a sentence on each line.
2. A new file in [docs/changed/](../docs/changed/README.md) has the code before and after.
3. The old form stays as an error whose fix writes the new one (`Diagnostic::old_form`), and `rivet fix` rewrites the games and tests.
4. [docs/style.md](../docs/style.md) gets a line if the form is the one to write for a job, `docs/today.md` its few lines, and the pages that show it change. `rivet convert` writes it.
5. Try it on real game code first. Two fresh readers understand a new word, or it isn't added. It uses up nothing a planned form needs (language.md, "Planned").
