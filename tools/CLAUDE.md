# The tools

| Script | What it does |
|---|---|
| `check.sh` | Every check a pull request needs, here, as GitHub runs them |
| `land.py` | A pull request merged once its checks pass |
| `luau-diff.py` | What a change does to a program's Luau, against main |
| `rename-anvil.py` | Rivet renamed to Anvil, and a branch brought across the rename |
| `release-build.sh` | The zips for Windows, macOS and Linux, built on Linux |
| `build-luau.sh` | Luau for the tests |
| `roblox-run.py` | A run on real Roblox, for some seconds, or of a Luau file |
| `roblox-template.py` | The test place as the owner saved it, the template of every place they get |
| `roblox-archive-run.py` | A game built into an archive, run by Roblox from a saved version of the test place, which it then saves back |
| `roblox-api.py` | Roblox's API for the compiler, [compiler/roblox/](../compiler/roblox/README.md) |
| `roblox-watch.py` | The daily watch's run on today's server: `api.txt` moved to its build, every game's checks there |
| `platform-age.py` | The log's age, at session start |
| `cldr.py` | `framework/language.rivet` and `compiler/src/text/cldr.rs`, each language's plurals, numbers, lists and ordinals, from CLDR |
