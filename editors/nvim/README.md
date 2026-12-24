# Rivet in Neovim

Rivet's own language server, `rivet lsp`, in Neovim 0.11 or newer: errors as you type, quick fixes, completion, hover, going to a name, renaming, signature help, type hints, the outline, formatting and the compiler's colours, the same as in VS Code.

`rivet setup` puts this folder in Neovim's packages (`stdpath('data')/site/pack/rivet/start/rivet`) when Neovim has been used on the computer. By hand, put it there, or add it with any plugin manager. Set `vim.g.rivet_path` in `init.lua` if `rivet` isn't on the PATH.

| File | What it does |
|---|---|
| `plugin/rivet.lua` | Starts `rivet lsp` for `.rivet` files, a game being the folder that holds `main.rivet`; turns type hints on; marks where each line runs. |
| `ftdetect/rivet.lua` | `.rivet` files are Rivet. |
| `ftplugin/rivet.lua` | Four spaces, `--` comments. |
| `syntax/rivet.vim` | Colours before the server answers, written by the compiler from its lexer's words (`compiler/src/editor/grammar.rs`). |

`:RivetPlay` runs `rivet play` for the current file's game in a terminal below: Studio opens on the game's place and a playtest starts; Studio's output shows there, in Rivet's lines, where `gF` goes to the line.

In the sign column, `S` starts code the server runs, `C` code each player's client runs, and `SC` code both run; `vim.g.rivet_marks = false` in `init.lua` leaves them out.

`:RivetChanges` lists each line that changes the state under the cursor, or sends the remote there, in the quickfix list.

With [nvim-dap](https://github.com/mfussenegger/nvim-dap), breakpoints on Rivet lines work: the plugin makes `rivet debug` the debugger for `.rivet` files, so `:DapToggleBreakpoint` on a line and `:DapContinue` run the current file's game's tests and stop there, with each name's value. The tests run off Roblox, as `rivet test` runs them.

Quick fixes are Neovim's own code actions (`gra` in 0.11), hover is `K`, the outline `gO`, signature help `<C-s>` in insert mode.

`test/run.sh` runs Neovim headless with this plugin on a copy of `compiler/tests/editor/game` and checks errors, a quick fix, hover, signature help, the outline, type hints, colours, the marks, `:RivetChanges`, `:RivetPlay` with a stand-in Studio and that nvim-dap gets `rivet debug`; CI runs it on Neovim's newest release.
