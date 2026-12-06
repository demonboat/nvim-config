-- :FixImports / <leader>ci adds missing imports and removes unused ones.
-- Java goes through jdtls (asks when a type name is ambiguous), everything else through LSP source actions.
local kinds = { "source.addMissingImports", "source.organizeImports" }

-- Runs one source action synchronously, so the next one sees the result
local function apply(buf, client, kind)
  local params = {
    textDocument = vim.lsp.util.make_text_document_params(buf),
    range = {
      start = { line = 0, character = 0 },
      ["end"] = { line = vim.api.nvim_buf_line_count(buf), character = 0 },
    },
    context = { only = { kind }, diagnostics = {}, triggerKind = 1 },
  }
  local res = client:request_sync("textDocument/codeAction", params, 3000, buf)
  for _, action in ipairs(res and res.result or {}) do
    if not action.edit and client:supports_method("codeAction/resolve") then
      local resolved = client:request_sync("codeAction/resolve", action, 3000, buf)
      action = resolved and resolved.result or action
    end
    if action.edit then
      vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding)
    end
    -- Skip editor-side commands like _typescript.didOrganizeImports that the server doesn't run itself
    local cmd = type(action.command) == "table" and action.command or (action.command and action)
    local supported = vim.tbl_get(client.server_capabilities, "executeCommandProvider", "commands") or {}
    if cmd and vim.tbl_contains(supported, cmd.command) then
      client:exec_cmd(cmd, { bufnr = buf })
    end
  end
end

local function fix_imports()
  local buf = vim.api.nvim_get_current_buf()
  if vim.bo[buf].filetype == "java" then
    return require("jdtls").organize_imports()
  end
  local clients = vim.lsp.get_clients({ bufnr = buf, method = "textDocument/codeAction" })
  if #clients == 0 then
    return vim.notify("No language server for this file", vim.log.levels.WARN)
  end
  for _, kind in ipairs(kinds) do
    for _, client in ipairs(clients) do
      apply(buf, client, kind)
    end
  end
end

vim.api.nvim_create_user_command("FixImports", fix_imports, { desc = "Add missing and remove unused imports" })
vim.keymap.set("n", "<leader>ci", fix_imports, { desc = "Fix imports" })
