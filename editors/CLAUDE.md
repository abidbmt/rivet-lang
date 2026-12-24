# The editors

`vscode/` is the VS Code extension: it starts `rivet lsp`, the language server in `compiler/src/editor/`. `xvfb-run -a npm test` there runs VS Code itself on a copy of `compiler/tests/editor/game`. `nvim/` is the same server in Neovim, which `rivet setup` installs; `nvim/test/run.sh` runs Neovim headless on the same game.
