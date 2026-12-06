local M = {}

local modes = {
  n = { "NORMAL", "Directory" },
  i = { "INSERT", "String" },
  v = { "VISUAL", "Statement" },
  V = { "V-LINE", "Statement" },
  ["\22"] = { "V-BLOCK", "Statement" },
  s = { "SELECT", "Statement" },
  R = { "REPLACE", "DiagnosticError" },
  c = { "COMMAND", "Constant" },
  t = { "TERMINAL", "Type" },
}

-- Mode colors come from the theme's groups, on the statusline background
local function set_hl()
  local bg = vim.api.nvim_get_hl(0, { name = "StatusLine", link = false }).bg
  for _, m in pairs(modes) do
    local fg = vim.api.nvim_get_hl(0, { name = m[2], link = false }).fg
    vim.api.nvim_set_hl(0, "StatusMode" .. m[2], { fg = fg, bg = bg, bold = true })
  end
end

local function update_branch(buf)
  local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(buf))
  if dir == "" or not vim.uv.fs_stat(dir) then
    return
  end
  vim.system({ "git", "branch", "--show-current" }, { cwd = dir, text = true }, function(res)
    vim.schedule(function()
      if vim.api.nvim_buf_is_valid(buf) then
        vim.b[buf].git_branch = res.code == 0 and vim.trim(res.stdout) or nil
        vim.cmd.redrawstatus()
      end
    end)
  end)
end

local function diff_summary(buf)
  local s = vim.b[buf].minidiff_summary
  if not s then
    return ""
  end
  local parts = {}
  if (s.add or 0) > 0 then
    table.insert(parts, "+" .. s.add)
  end
  if (s.change or 0) > 0 then
    table.insert(parts, "~" .. s.change)
  end
  if (s.delete or 0) > 0 then
    table.insert(parts, "-" .. s.delete)
  end
  return table.concat(parts, " ")
end

local function lsp_names(buf)
  local names = vim.tbl_map(function(c)
    return c.name
  end, vim.lsp.get_clients({ bufnr = buf }))
  return table.concat(names, ",")
end

function M.render()
  local win = vim.g.statusline_winid
  local buf = vim.api.nvim_win_get_buf(win)
  local active = win == vim.api.nvim_get_current_win()

  local left = { "%<%f %h%w%m%r" }
  if active then
    local m = modes[vim.api.nvim_get_mode().mode:sub(1, 1)] or modes.n
    table.insert(left, 1, "%#StatusMode" .. m[2] .. "# " .. m[1] .. " %*")
    local branch = vim.b[buf].git_branch
    if branch and branch ~= "" then
      table.insert(left, branch)
    end
    local diff = diff_summary(buf)
    if diff ~= "" then
      table.insert(left, diff)
    end
  end

  local right = {}
  if active then
    table.insert(right, vim.ui.progress_status and vim.ui.progress_status() or "")
    if next(vim.diagnostic.count(buf)) then
      table.insert(right, vim.diagnostic.status(buf))
    end
    table.insert(right, lsp_names(buf))
  end
  table.insert(right, vim.bo[buf].filetype)
  table.insert(right, "%-10.(%l,%c%V%) %P")

  local function join(t)
    return table.concat(
      vim.tbl_filter(function(s)
        return s ~= ""
      end, t),
      "  "
    )
  end
  return join(left) .. "%=" .. join(right) .. " "
end

set_hl()
vim.api.nvim_create_autocmd("ColorScheme", { callback = set_hl })
vim.api.nvim_create_autocmd({ "BufEnter", "FocusGained" }, {
  callback = function(ev)
    update_branch(ev.buf)
  end,
})
vim.api.nvim_create_autocmd({ "ModeChanged", "LspAttach", "LspDetach", "DiagnosticChanged" }, {
  callback = function()
    vim.cmd.redrawstatus()
  end,
})

vim.o.statusline = "%!v:lua.require'config.statusline'.render()"
vim.o.showmode = false

return M
