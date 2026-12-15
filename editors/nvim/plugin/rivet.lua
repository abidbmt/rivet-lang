-- Rivet in Neovim: `rivet lsp`, Rivet's own language server, for every .rivet
-- file. Errors, quick fixes, completion, hover, going to a name, renaming,
-- signature help, type hints, the outline, formatting and colours all come
-- from it, as in VS Code. Needs Neovim 0.11 or newer.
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
