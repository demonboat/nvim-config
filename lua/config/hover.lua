-- LSP hover when the mouse rests on a symbol, like IntelliJ and VS Code.
-- Optional: also when the cursor rests (<leader>uh). K still works as usual.
local api = vim.api
local delay = 500

local timer = assert(vim.uv.new_timer())
local float -- window of the open hover
local anchor -- { win, line, from, to } of the word under the mouse

local function close()
  if float and api.nvim_win_is_valid(float) then
    api.nvim_win_close(float, true)
  end
  float, anchor = nil, nil
end

local function word_at(line, col)
  local from, to = col, col
  while from > 1 and line:sub(from - 1, from - 1):match("[%w_]") do
    from = from - 1
  end
  while to < #line and line:sub(to + 1, to + 1):match("[%w_]") do
    to = to + 1
  end
  return from, to
end

-- row and col are 0-based, col in bytes
local function show(buf, row, col, relative)
  if #vim.lsp.get_clients({ bufnr = buf, method = "textDocument/hover" }) == 0 then
    return
  end
  local line = api.nvim_buf_get_lines(buf, row, row + 1, false)[1] or ""
  vim.lsp.buf_request_all(buf, "textDocument/hover", function(client)
    return {
      textDocument = vim.lsp.util.make_text_document_params(buf),
      position = { line = row, character = vim.str_utfindex(line, client.offset_encoding, col, false) },
    }
  end, function(results)
    local lines = {}
    for _, res in pairs(results) do
      if res.result and res.result.contents then
        if #lines > 0 then
          table.insert(lines, "---")
        end
        vim.list_extend(lines, vim.lsp.util.convert_input_to_markdown_lines(res.result.contents))
      end
    end
    if vim.trim(table.concat(lines)) == "" then
      return
    end
    local keep = anchor
    close()
    anchor = keep
    _, float = vim.lsp.util.open_floating_preview(lines, "markdown", {
      relative = relative,
      max_width = 80,
      max_height = 20,
    })
  end)
end

-- Mouse ------------------------------------------------------------------------

vim.o.mousemoveevent = true

vim.keymap.set({ "n", "x" }, "<MouseMove>", function()
  timer:stop()
  local pos = vim.fn.getmousepos()
  if pos.winid == float then
    return
  end
  if pos.winid == 0 or pos.line == 0 then
    return close()
  end

  local buf = api.nvim_win_get_buf(pos.winid)
  local line = api.nvim_buf_get_lines(buf, pos.line - 1, pos.line, false)[1] or ""
  if pos.column > #line or not line:sub(pos.column, pos.column):match("[%w_]") then
    return close()
  end

  local from, to = word_at(line, pos.column)
  if anchor and anchor.win == pos.winid and anchor.line == pos.line and anchor.from == from then
    return
  end
  close()

  timer:start(
    delay,
    0,
    vim.schedule_wrap(function()
      if vim.bo[buf].buftype ~= "" then
        return
      end
      anchor = { win = pos.winid, line = pos.line, from = from, to = to }
      show(buf, pos.line - 1, pos.column - 1, "mouse")
    end)
  )
end, { desc = "Hover under mouse" })

-- Cursor -----------------------------------------------------------------------

local cursor_hover = false

api.nvim_create_autocmd("CursorHold", {
  callback = function(ev)
    if cursor_hover and vim.fn.mode() == "n" and vim.bo[ev.buf].buftype == "" then
      local row, col = unpack(api.nvim_win_get_cursor(0))
      show(ev.buf, row - 1, col, "cursor")
    end
  end,
})

vim.keymap.set("n", "<leader>uh", function()
  cursor_hover = not cursor_hover
  vim.notify("Hover on cursor " .. (cursor_hover and "on" or "off"))
end, { desc = "Toggle hover on cursor" })
