# Anvil in Neovim

Anvil's own language server, `anvil lsp`, in Neovim 0.11 or newer: errors as you type, quick fixes, completion, hover, going to a name, renaming, signature help, type hints, the outline, formatting and the compiler's colours, the same as in VS Code.

`anvil setup` puts this folder in Neovim's packages (`stdpath('data')/site/pack/anvil/start/anvil`) when Neovim has been used on the computer. By hand, put it there, or add it with any plugin manager. Set `vim.g.anvil_path` in `init.lua` if `anvil` isn't on the PATH.

| File | What it does |
|---|---|
| `plugin/anvil.lua` | Starts `anvil lsp` for `.av` files, a game being the folder that holds `main.av`; turns type hints on. |
| `ftdetect/anvil.lua` | `.av` files are Anvil. |
| `ftplugin/anvil.lua` | Four spaces, `--` comments. |
| `syntax/anvil.vim` | Colours before the server answers, written by the compiler from its lexer's words (`compiler/src/editor/grammar.rs`). |

`:AnvilPlay` runs `anvil play` for the current file's game in a terminal below: Studio opens on the game's place and a playtest starts; Studio's output shows there, in Anvil's lines, where `gF` goes to the line.

With [nvim-dap](https://github.com/mfussenegger/nvim-dap), breakpoints on Anvil lines work: the plugin makes `anvil debug` the debugger for `.av` files, so `:DapToggleBreakpoint` on a line and `:DapContinue` run the current file's game's tests and stop there, with each name's value. The tests run off Roblox, as `anvil test` runs them.

Quick fixes are Neovim's own code actions (`gra` in 0.11), hover is `K`, the outline `gO`, signature help `<C-s>` in insert mode.

`test/run.sh` runs Neovim headless with this plugin on a copy of `compiler/tests/editor/game` and checks errors, a quick fix, hover, signature help, the outline, type hints, colours, `:AnvilPlay` with a stand-in Studio and that nvim-dap gets `anvil debug`; CI runs it on Neovim's newest release.
