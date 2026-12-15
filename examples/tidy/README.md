# Tidy, a Studio plugin

Not a game: a tool for Studio, written in Rivet. Select some parts in Studio and press a button in
the Tidy toolbar:

| Button | What it does |
|---|---|
| Line up | Spaces the selected parts evenly between the first picked and the last |
| Snap | Moves each selected part onto Studio's grid |

Each press is one step in Studio's undo history.

| File | What it holds |
|---|---|
| [rivet.toml](rivet.toml) | `[plugin]`, which makes the folder a plugin, not a game |
| [main.rivet](main.rivet) | The toolbar and its buttons, which read the selection and record one undo step |
| [tidy.rivet](tidy.rivet) | Where each part goes, and three tests off Roblox |

`rivet dev examples/tidy` builds it, runs its tests and puts `tidy.rbxm` in Studio's plugins folder
on every save. `python3 tests/roblox/run.py tidy` runs its buttons on a real server, with real parts.
