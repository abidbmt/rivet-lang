# The editors

`vscode/` is the VS Code extension: it starts `rivet lsp`, the language server in `compiler/src/editor/`. `xvfb-run -a npm test` there runs VS Code itself on a copy of `compiler/tests/editor/game`. `nvim/` is the same server in Neovim, which `rivet setup` installs; `nvim/test/run.sh` runs Neovim headless on the same game.

`first-five.py` measures completion on a game's own code: it cuts each line at each word, asks `rivet lsp` what fits, and counts how often the word that was there is among the first five. Run it before and after a change to `compiler/src/editor/complete.rs`:

```sh
python3 editors/first-five.py compiler/target/release/rivet examples/farm --part 0/20
```
