-- Rivet in Neovim: `rivet lsp`, Rivet's own language server, for every .rivet
-- file. Errors, quick fixes, completion, hover, going to a name, renaming,
-- signature help, type hints, the outline, formatting and colours all come
-- from it, as in VS Code. With nvim-dap, breakpoints on Rivet lines stop the
-- game's tests, through `rivet debug`. Needs Neovim 0.11 or newer.
--
-- `vim.g.rivet_path`, set in init.lua, names the rivet command; by default,
-- `rivet` on the PATH.

if vim.fn.has("nvim-0.11") == 0 then
  vim.notify("Rivet needs Neovim 0.11 or newer for its language server", vim.log.levels.WARN)
  return
end

vim.lsp.config("rivet", {
  cmd = { vim.g.rivet_path or "rivet", "lsp" },
  filetypes = { "rivet" },
  -- A game is the folder that holds main.rivet; a file alone is its own.
  root_markers = { "main.rivet", "rivet.toml", ".git" },
})
vim.lsp.enable("rivet")

-- Type hints beside names declared without a type.
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("rivet", { clear = true }),
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client.name == "rivet" and vim.lsp.inlay_hint then
      vim.lsp.inlay_hint.enable(true, { bufnr = args.buf })
    end
  end,
})

-- :RivetPlay runs `rivet play` for the game of the current file in a terminal
-- below: Studio opens on the game's place, or the Studio that has it plays,
-- and Studio's output shows there, where `gF` on `main.rivet:12` goes to it.
vim.api.nvim_create_user_command("RivetPlay", function()
  local file = vim.api.nvim_buf_get_name(0)
  local root = vim.fs.root(file ~= "" and file or vim.fn.getcwd(), "main.rivet")
  if not root then
    vim.notify("No Rivet game here: a game is a folder with main.rivet", vim.log.levels.ERROR)
    return
  end
  vim.cmd("silent! wall")
  vim.cmd("botright 12split")
  vim.cmd.enew()
  vim.fn.jobstart({ vim.g.rivet_path or "rivet", "play", "." }, { term = true, cwd = root })
  vim.cmd.wincmd("p")
end, { desc = "Play the Rivet game in Studio" })

-- Breakpoints on Rivet lines, with nvim-dap: `rivet debug` runs the tests of
-- the current file's game and stops at them.
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("rivet_debug", { clear = true }),
  pattern = "rivet",
  callback = function()
    local ok, dap = pcall(require, "dap")
    if not ok then
      return
    end
    dap.adapters.rivet = { type = "executable", command = vim.g.rivet_path or "rivet", args = { "debug" } }
    dap.configurations.rivet = dap.configurations.rivet
      or { { type = "rivet", request = "launch", name = "Rivet: debug the tests", program = "${file}" } }
  end,
})
