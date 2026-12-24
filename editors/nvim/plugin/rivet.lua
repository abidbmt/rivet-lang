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

-- Where each line runs, beside its number: `S` starts code the server runs,
-- `C` code each player's client runs, `SC` code both run, and a thin line goes
-- down the rest of it. `vim.g.rivet_marks = false` leaves them out.
local sides = vim.api.nvim_create_namespace("rivet_sides")
local MARKS = {
  server = { "S", "│", "RivetServer" },
  client = { "C", "│", "RivetClient" },
  both = { "SC", "││", "RivetBoth" },
}
vim.api.nvim_set_hl(0, "RivetServer", { link = "DiagnosticInfo", default = true })
vim.api.nvim_set_hl(0, "RivetClient", { link = "DiagnosticWarn", default = true })
vim.api.nvim_set_hl(0, "RivetBoth", { link = "Comment", default = true })

local function mark_sides(buf, marks)
  if not vim.api.nvim_buf_is_loaded(buf) then
    return
  end
  vim.api.nvim_buf_clear_namespace(buf, sides, 0, -1)
  local last = vim.api.nvim_buf_line_count(buf) - 1
  for _, m in ipairs(marks) do
    local first, rest, colour = unpack(MARKS[m.side])
    for line = m.from, math.min(m.to, last) do
      -- Under an error's sign, which matters more.
      vim.api.nvim_buf_set_extmark(buf, sides, line, 0, {
        sign_text = line == m.from and first or rest,
        sign_hl_group = colour,
        priority = 1,
      })
    end
  end
end

vim.lsp.config("rivet", {
  cmd = { vim.g.rivet_path or "rivet", "lsp" },
  filetypes = { "rivet" },
  -- A game is the folder that holds main.rivet; a file alone is its own.
  root_markers = { "main.rivet", "rivet.toml", ".git" },
  init_options = { sides = vim.g.rivet_marks ~= false },
  handlers = {
    ["rivet/sides"] = function(_, said)
      mark_sides(vim.uri_to_bufnr(said.uri), said.marks)
    end,
  },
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

-- :RivetChanges lists each line that changes the state under the cursor, or
-- sends the remote there, in the quickfix list, and goes to the first.
vim.api.nvim_create_user_command("RivetChanges", function()
  local client = vim.lsp.get_clients({ bufnr = 0, name = "rivet" })[1]
  if not client then
    vim.notify("No Rivet language server here", vim.log.levels.ERROR)
    return
  end
  local at = vim.lsp.util.make_position_params(0, client.offset_encoding)
  client:request("rivet/changes", at, function(_, found)
    if not found or #found == 0 then
      vim.notify("Nothing changes or sends this")
      return
    end
    local items = vim.lsp.util.locations_to_items(found, client.offset_encoding)
    vim.fn.setqflist({}, " ", { title = "Changes or sends it", items = items })
    vim.cmd.cfirst()
    if #items > 1 then
      vim.cmd("botright copen | wincmd p")
    end
  end)
end, { desc = "List where the state under the cursor changes, or the remote is sent" })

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
