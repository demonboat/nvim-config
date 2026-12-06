local prettier_ft = {
  typescript = true,
  javascript = true,
  html = true,
  htmlangular = true,
  css = true,
  scss = true,
  json = true,
  jsonc = true,
  yaml = true,
  markdown = true,
}

-- Projektets egen prettier går före Masons, så versionen stämmer med CI.
local function prettier_cmd(buf)
  local root = vim.fs.root(buf, { "package.json" })
  local local_bin = root and vim.fs.joinpath(root, "node_modules", ".bin", "prettier")
  if local_bin and vim.fn.executable(local_bin) == 1 then
    return local_bin
  end
  return vim.fn.executable("prettier") == 1 and "prettier" or nil
end

local function prettier(buf)
  local cmd = prettier_cmd(buf)
  if not cmd then
    vim.notify("prettier hittades inte", vim.log.levels.WARN)
    return
  end
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  local res = vim
    .system({ cmd, "--stdin-filepath", vim.api.nvim_buf_get_name(buf) }, { stdin = table.concat(lines, "\n") .. "\n" })
    :wait()
  if res.code ~= 0 then
    vim.notify(res.stderr, vim.log.levels.ERROR)
    return
  end
  local out = vim.split(res.stdout, "\n", { plain = true })
  if out[#out] == "" then
    table.remove(out)
  end
  local view = vim.fn.winsaveview()
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, out)
  vim.fn.winrestview(view)
end

local function format()
  local buf = vim.api.nvim_get_current_buf()
  if prettier_ft[vim.bo[buf].filetype] then
    prettier(buf)
  else
    vim.lsp.buf.format({ bufnr = buf })
  end
end

vim.keymap.set({ "n", "x" }, "<leader>cf", format, { desc = "Formatera" })
