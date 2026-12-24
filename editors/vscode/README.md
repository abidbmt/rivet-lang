# Rivet for VS Code

Rivet in your editor, from Rivet's own compiler: colours, errors as you type, quick fixes, completion, signature help, type hints, the outline, go to definition, find every use, rename, hover and format. The same server runs in Neovim (`editors/nvim`). The extension only starts `rivet lsp`; everything it shows comes from the compiler (compiler/src/editor/).

## Install

Install in one line, with no sign-in. Windows, in PowerShell:

```
irm https://raw.githubusercontent.com/abidbmt/rivet-lang/main/install.ps1 | iex
```

macOS and Linux:

```
curl -fsSL https://raw.githubusercontent.com/abidbmt/rivet-lang/main/install.sh | sh
```

Main is released once a day, numbered, [Rivet 0.2.N](https://github.com/abidbmt/rivet-lang/releases/latest), with `rivet-windows.zip`, `rivet-macos.zip` and `rivet-linux.zip` (`.github/workflows/release.yml`). Unzip yours and run `rivet setup` there: rivet and luau go on your PATH and this extension is installed, replacing an older one. After that, `rivet update` moves to each newer release. The `.vsix` for each system is also on the release alone: in VS Code, Extensions, `...`, Install from VSIX. It carries its own `rivet`. Then open a game's folder, such as `examples/beacons`.

To use another `rivet`, set `rivet.path`. Without the setting, the extension uses the one inside it, then `rivet` on the PATH.

## What it does

- **Errors as you type**, in every file of the game, before you save. A change in one file shows where it breaks another.
- **Colours** from how the compiler reads the code: a name is coloured as what it is (a field, a case, a parameter, a Roblox class). A TextMate grammar the compiler writes colours words, strings and numbers before the server answers, and Rivet blocks in Markdown.
- **Completion** starts with what fits: after `.`, the fields, cases, properties and methods of that value; after `Part(`, its properties, those it needs first; after `is .`, the cases left; for a value, those of the type wanted there. Then the names in scope, Rivet's and Roblox's. A name from another file brings its `use`.
- **Where each line runs**, in the margin: `S` starts code the server runs, `C` code each player's client runs, and `SC` code both run. `rivet.marks` turns it off.
- **Go to definition** and **find all references**, across files.
- **Rename** across files. A saved field keeps loading old saves: renaming `coins` to `gold` adds `@was(coins)`. A saved struct, a tag struct and a case a save holds are not renamed, since their names are in players' saves or in the place.
- **Quick fixes**: an error or warning whose help names one edit offers it on the light bulb, or `Ctrl+.`: a name mistyped (`lft` to `left`), a `match` missing a case (its arm added, giving `error("not written yet")` until written), a package not brought in (`use` added), a name another file has (its `use` added), a name never read (its line taken out, or `_`), a `var` never set again (`let`), a name a `use` brings in for nothing.
- **Signature help** while a call is written: its values, the one being written marked, by its name too (`Kind(size: `). For the game's own functions it works while the line doesn't parse yet.
- **Type hints** after a name declared without a type: `let full: int = 10 + level * 3`. None where the value names the type, as `let shop = Shop(...)`.
- **Outline**: what each file declares, in the Outline view and the breadcrumbs, even while it doesn't parse.
- **Hover** shows what a name is, with its type; for a remote or a `synced var`, to whom it goes, how many bytes, and when; for state, where it changes; for a word of Rivet's own, such as `until`, what the docs say of it.
- **Go to Where It Changes or Is Sent**, in the menu of a right click: each line that changes the state under the cursor, or sends the remote there.
- **Format** is `rivet fmt`, and runs on save.
- **Breakpoints on Rivet lines**: click beside a line of a `.rivet` file and press F5. `rivet debug` runs the game's tests, off Roblox as `rivet test` does, and stops there: the call stack in Rivet's functions, each name with its value as Rivet writes it (`Kind(value: 3)`, `.Hitting(target: "x")`, `["a": 1]`), and Step Over, Into and Out go by Rivet lines. `"test": "its name"` in a launch configuration runs one test.
- **Play in Studio**: ▶ at the top of a `.rivet` file runs `rivet play` in a terminal: Studio opens on the game's place (or the Studio that has it open plays), and a playtest starts once the place has the build. Studio's output shows in the terminal, each line of the game's Luau named by its Rivet line, `main.rivet:12`, a link to it. ▶ again, while it runs, plays again.

## Build and test

```sh
cd compiler && cargo build && cd ../editors/vscode
npm install
xvfb-run -a npm test          # VS Code itself, on a copy of compiler/tests/editor/game; drop xvfb-run where there is a display
npm run package               # rivet.vsix, using `rivet` from the PATH
```

The Windows package carries `bin/rivet.exe`: `vsce package --target win32-x64 --no-dependencies`. CI builds it on each system, as `vsce package --target win32-x64`, `darwin-arm64` or `linux-x64`; off Windows, `cargo build --release --target x86_64-pc-windows-gnu` with MinGW's linker makes a `rivet.exe` too.
