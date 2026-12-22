-- Anvil in Neovim: `anvil lsp`, Anvil's own language server, for every .av
-- file. Errors, quick fixes, completion, hover, going to a name, renaming,
-- signature help, type hints, the outline, formatting and colours all come
-- from it, as in VS Code. With nvim-dap, breakpoints on Anvil lines stop the
-- game's tests, through `anvil debug`. Needs Neovim 0.11 or newer.
--
-- `vim.g.anvil_path`, set in init.lua, names the anvil command; by default,
-- `anvil` on the PATH.

if vim.fn.has("nvim-0.11") == 0 then
  vim.notify("Anvil needs Neovim 0.11 or newer for its language server", vim.log.levels.WARN)
  return
end

vim.lsp.config("anvil", {
  cmd = { vim.g.anvil_path or "anvil", "lsp" },
  filetypes = { "anvil" },
  -- A game is the folder that holds main.av; a file alone is its own.
  root_markers = { "main.av", "anvil.toml", ".git" },
})
vim.lsp.enable("anvil")

-- Type hints beside names declared without a type.
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("anvil", { clear = true }),
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client.name == "anvil" and vim.lsp.inlay_hint then
      vim.lsp.inlay_hint.enable(true, { bufnr = args.buf })
    end
  end,
})

-- :AnvilPlay runs `anvil play` for the game of the current file in a terminal
-- below: Studio opens on the game's place, or the Studio that has it plays,
-- and Studio's output shows there, where `gF` on `main.av:12` goes to it.
vim.api.nvim_create_user_command("AnvilPlay", function()
  local file = vim.api.nvim_buf_get_name(0)
  local root = vim.fs.root(file ~= "" and file or vim.fn.getcwd(), "main.av")
  if not root then
    vim.notify("No Anvil game here: a game is a folder with main.av", vim.log.levels.ERROR)
    return
  end
  vim.cmd("silent! wall")
  vim.cmd("botright 12split")
  vim.cmd.enew()
  vim.fn.jobstart({ vim.g.anvil_path or "anvil", "play", "." }, { term = true, cwd = root })
  vim.cmd.wincmd("p")
end, { desc = "Play the Anvil game in Studio" })

-- Breakpoints on Anvil lines, with nvim-dap: `anvil debug` runs the tests of
-- the current file's game and stops at them.
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("anvil_debug", { clear = true }),
  pattern = "anvil",
  callback = function()
    local ok, dap = pcall(require, "dap")
    if not ok then
      return
    end
    dap.adapters.av = { type = "executable", command = vim.g.anvil_path or "anvil", args = { "debug" } }
    dap.configurations.av = dap.configurations.av
      or { { type = "anvil", request = "launch", name = "Anvil: debug the tests", program = "${file}" } }
  end,
})
