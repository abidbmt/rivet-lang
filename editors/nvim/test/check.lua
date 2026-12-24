-- Inside Neovim: the same language server answers as in VS Code. Run by
-- run.sh on a copy of the compiler's editor game (compiler/tests/editor/game).

local game = os.getenv("RIVET_GAME")
local checks = {}
local function check(name, f)
  table.insert(checks, { name, f })
end

local function say(s)
  io.stdout:write(s .. "\n")
end

local function wait(what, f, ms)
  local got
  local ok = vim.wait(ms or 20000, function()
    got = f()
    return got
  end, 50)
  assert(ok, "waited for " .. what)
  return got
end

local function client()
  return wait("the rivet language server", function()
    local c = vim.lsp.get_clients({ bufnr = 0, name = "rivet" })[1]
    return c and c.initialized and c
  end)
end

local function text()
  return table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n")
end

-- Where a piece of text is in the buffer: 0-based line and column.
local function find(what)
  for i, line in ipairs(vim.api.nvim_buf_get_lines(0, 0, -1, false)) do
    local col = line:find(what, 1, true)
    if col then
      return i - 1, col - 1
    end
  end
  error("no " .. what)
end

local function request(c, method, params)
  local r = c:request_sync(method, params, 10000, 0)
  assert(r and not r.err, method .. ": " .. vim.inspect(r))
  return r.result
end

check("a .rivet file is Rivet, coloured before the server answers", function()
  vim.cmd.edit(game .. "/round.rivet")
  assert(vim.bo.filetype == "rivet", vim.bo.filetype)
  assert(vim.b.current_syntax == "rivet", "the syntax file")
  assert(vim.bo.shiftwidth == 4)
end)

check("an error shows as it is typed, and its quick fix makes it go", function()
  local c = client()
  local good = text()
  local line, col = find("left -= dt")
  vim.api.nvim_buf_set_text(0, line, col, line, col + 4, { "lft" })
  local d = wait("the error", function()
    local d = vim.diagnostic.get(0)
    return #d == 1 and d
  end)
  assert(d[1].message == "no name `lft` here\nhelp: did you mean `left`?", d[1].message)
  assert(d[1].lnum == line and d[1].col == col, vim.inspect(d[1]))
  local actions = request(c, "textDocument/codeAction", {
    textDocument = { uri = vim.uri_from_bufnr(0) },
    range = { start = { line = line, character = col }, ["end"] = { line = line, character = col + 3 } },
    context = { diagnostics = {} },
  })
  assert(actions[1].title == "Change to `left`", vim.inspect(actions))
  vim.lsp.util.apply_workspace_edit(actions[1].edit, c.offset_encoding)
  assert(text() == good, "the fix made")
  wait("the error to go", function()
    return #vim.diagnostic.get(0) == 0
  end)
end)

check("hover, signature help, the outline, type hints and colours", function()
  vim.cmd.edit(game .. "/rules.rivet")
  local c = client()
  local uri = vim.uri_from_bufnr(0)
  local line, col = find("pub fn orb_damage")
  local hover = request(c, "textDocument/hover", {
    textDocument = { uri = uri },
    position = { line = line, character = col + 8 },
  })
  assert(hover.contents.value:find("fn orb_damage(level: int, flown: number) -> int", 1, true), vim.inspect(hover))

  line, col = find("math.min(1, ")
  local help = request(c, "textDocument/signatureHelp", {
    textDocument = { uri = uri },
    position = { line = line, character = col + #"math.min(1, " },
  })
  assert(help.signatures[1].label:find("^math%.min%("), vim.inspect(help))
  assert(help.activeParameter == 1)

  local symbols = request(c, "textDocument/documentSymbol", { textDocument = { uri = uri } })
  local names = {}
  for _, s in ipairs(symbols) do
    names[s.name] = true
  end
  assert(names.Side and names.orb_damage and names.price, vim.inspect(names))

  local hints = request(c, "textDocument/inlayHint", {
    textDocument = { uri = uri },
    range = { start = { line = 0, character = 0 }, ["end"] = { line = vim.api.nvim_buf_line_count(0), character = 0 } },
  })
  local full = find("let full")
  local found = false
  for _, h in ipairs(hints) do
    found = found or (h.position.line == full and h.label == ": int")
  end
  assert(found, vim.inspect(hints))

  local tokens = request(c, "textDocument/semanticTokens/full", { textDocument = { uri = uri } })
  assert(#tokens.data > 100, "colours from the server")
end)

check("the margin says where each line runs, and :RivetChanges lists where state changes", function()
  vim.cmd.edit(game .. "/round.rivet")
  client()
  local ns = vim.api.nvim_create_namespace("rivet_sides")
  local marks = wait("the marks", function()
    local m = vim.api.nvim_buf_get_extmarks(0, ns, 0, -1, { details = true })
    return #m > 0 and m
  end)
  local signs = {}
  for _, m in ipairs(marks) do
    signs[m[2]] = vim.trim(m[4].sign_text)
  end
  local line, col = find("left -= dt")
  assert(signs[line] == "│", vim.inspect(signs))
  vim.api.nvim_win_set_cursor(0, { line + 1, col + 1 })
  vim.cmd("RivetChanges")
  local list = wait("the list", function()
    local l = vim.fn.getqflist()
    return #l > 0 and l
  end)
  local listed = false
  for _, l in ipairs(list) do
    listed = listed or l.lnum == line + 1
  end
  assert(listed, vim.inspect(list))
  vim.cmd("cclose")
end)

check(":RivetPlay opens Studio on the game's place", function()
  vim.cmd.edit(game .. "/rules.rivet")
  vim.cmd("RivetPlay")
  local opened = game .. "/.studio-opened"
  local said = wait("Studio opened", function()
    local f = io.open(opened)
    if not f then
      return nil
    end
    local text = f:read("*a")
    f:close()
    return text ~= "" and text
  end, 60000)
  local place = vim.uv.fs_realpath(game .. "/build/place.rbxl")
  assert(vim.trim(said) == "--task EditFile --localPlaceFile " .. place, said)
end)

check("with nvim-dap, a Rivet file's debugger is `rivet debug`", function()
  -- nvim-dap's tables, as the plugin fills them.
  package.loaded.dap = { adapters = {}, configurations = {} }
  vim.cmd.edit(game .. "/rules.rivet")
  vim.cmd("doautocmd FileType rivet")
  local dap = package.loaded.dap
  assert(dap.adapters.rivet.command == vim.g.rivet_path, vim.inspect(dap.adapters.rivet))
  assert(dap.adapters.rivet.args[1] == "debug")
  assert(dap.configurations.rivet[1].program == "${file}")
  package.loaded.dap = nil
end)

local failed = 0
for _, ch in ipairs(checks) do
  local ok, err = xpcall(ch[2], debug.traceback)
  if ok then
    say("ok    " .. ch[1])
  else
    failed = failed + 1
    say("FAIL  " .. ch[1] .. "\n" .. tostring(err))
  end
end
if failed > 0 then
  say(failed .. " of " .. #checks .. " failed")
  vim.cmd("cquit 1")
else
  say(#checks .. " checks passed in Neovim " .. tostring(vim.version()))
  vim.cmd("qall!")
end
