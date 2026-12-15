2026-12-15  CI checks the Neovim plugin on Neovim's newest release only
  before:  neovim:
             strategy:
               matrix:
                 nvim: [v0.13.0, v0.11.6]
  after:   neovim:
             - name: Neovim, its newest release
               run: curl -fsSL "https://github.com/neovim/neovim/releases/download/stable/nvim-linux-x86_64.tar.gz" | ...
  why:     the owner, 2026-12-15: "only the newest". The `stable` release is always Neovim's newest, so CI follows it with
           no version to bump. The plugin still says it needs 0.11 or newer, since `vim.lsp.config` came in 0.11, but
           nothing checks 0.11 now.
  undo:    easy: the `neovim` job in .github/workflows/tests.yml, and the Neovim `tools/check.sh` fetches
